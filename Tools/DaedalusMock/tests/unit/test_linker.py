from pathlib import Path

import pytest

from daedalus_mock.linker import (
    DuplicateSymbolError,
    LinkError,
    Linker,
    load_external_symbols,
)
from daedalus_mock.parser import parse_document, parse_source
from daedalus_mock.source_loader import load_manifest
from daedalus_mock.symbols import SymbolKind, SymbolTable
from daedalus_mock.values import TypeSpec, default_value


def test_symbol_table_is_case_insensitive_and_preserves_spelling() -> None:
    table = SymbolTable()
    symbol = table.declare("MIS_Active", SymbolKind.CONSTANT, TypeSpec("int"))

    assert table["mis_active"] is symbol
    assert table["MIS_ACTIVE"].name == "MIS_Active"


def test_duplicate_declarations_differing_only_by_case_are_rejected() -> None:
    modules = [
        parse_source("var int StoryFlag;", "one.d"),
        parse_source("var int storyflag;", "two.d"),
    ]

    with pytest.raises(DuplicateSymbolError, match="storyflag"):
        Linker().link(modules)


@pytest.mark.parametrize(
    ("type_name", "expected"),
    [
        ("int", 0),
        ("float", 0.0),
        ("string", ""),
        ("func", None),
        ("C_NPC", None),
    ],
)
def test_type_defaults(type_name: str, expected: object) -> None:
    assert default_value(TypeSpec(type_name)) == expected


def test_linker_resolves_fields_inheritance_and_function_references() -> None:
    module = parse_source(
        """
        class C_BASE { var int value; };
        prototype Base(C_BASE) { value = 1; };
        prototype Child(Base) { value = 2; };
        func void Callback() {};
        instance Item(Child) { value = 3; };
        class C_INFO { var func information; };
        instance Info(C_INFO) { information = Callback; };
        """
    )

    program = Linker().link([module])

    assert program.symbols["item"].type == TypeSpec("C_BASE")
    assert program.symbols["child"].parent is program.symbols["base"]
    assert program.symbols["info"].references["information"].kind is SymbolKind.FUNCTION


def test_unknown_data_is_an_error_but_unknown_call_becomes_fallback() -> None:
    unknown_data = parse_source("var int flag; func void Run() { flag = Missing; };")
    with pytest.raises(LinkError, match="Missing"):
        Linker().link([unknown_data])

    unknown_call = parse_source("func int Run() { return EngineCall(1); };")
    program = Linker().link([unknown_call])

    fallback = program.symbols["enginecall"]
    assert fallback.kind is SymbolKind.FALLBACK_FUNCTION
    assert fallback.type == TypeSpec("int")


def test_function_call_cannot_reference_a_later_declaration() -> None:
    module = parse_source(
        """
        func void First() {
            Second();
        };

        func void Second() {};
        """,
        "forward.d",
    )

    with pytest.raises(
        LinkError,
        match=r"forward\.d:3: direct call to function Second "
        r"before its declaration",
    ):
        Linker().link([module])


def test_function_call_can_reference_an_earlier_declaration_and_itself() -> None:
    module = parse_source(
        """
        func void First() {};

        func void Second() {
            First();
            Second();
        };
        """
    )

    Linker().link([module])


def test_module_order_controls_declaration_visibility() -> None:
    modules = [
        parse_source("func void First() { Second(); };", "first.d"),
        parse_source("func void Second() {};", "second.d"),
    ]

    with pytest.raises(LinkError, match="first.d:1.*function Second"):
        Linker().link(modules)


def test_function_value_can_reference_a_later_declaration() -> None:
    module = parse_source(
        """
        class C_CALLBACK { var func callback; };
        instance CallbackHolder(C_CALLBACK) {
            callback = LaterFunction;
        };
        func void LaterFunction() {};
        """
    )

    Linker().link([module])


def test_initializer_can_reference_earlier_field_value_by_name() -> None:
    module = parse_source(
        """
        class C_ITEM {
            var string name, description;
        };
        instance Item(C_ITEM) {
            name = "Soup";
            description = name;
        };
        """
    )

    Linker().link([module])


def test_external_symbols_resolve_data_types_and_function_signatures(
    tmp_path: Path,
) -> None:
    config = tmp_path / "external.toml"
    config.write_text(
        """
        [[types]]
        name = "C_EXTERNAL"

        [[data]]
        name = "ExternalItem"
        type = "C_EXTERNAL"

        [[functions]]
        name = "ExternalCall"
        returns = "string"
        """,
        encoding="utf-8",
    )
    externals = load_external_symbols(config)
    module = parse_source(
        """
        var C_EXTERNAL item;
        func string Run() {
            item = ExternalItem;
            return ExternalCall();
        };
        """
    )

    program = Linker(externals).link([module])

    assert program.symbols["externalitem"].kind is SymbolKind.EXTERNAL_DATA
    assert program.symbols["externalcall"].type == TypeSpec("string")


def test_audit_report_is_stable_and_grouped_by_file_and_kind() -> None:
    modules = [
        parse_source("func void A() { Zeta(); Alpha(); };", "z_file.d"),
        parse_source("func void B() { Beta(); };", "a_file.d"),
    ]

    report = Linker().link(modules).audit_report()

    assert report.splitlines() == [
        "a_file.d",
        "  fallback_function: Beta",
        "z_file.d",
        "  fallback_function: Alpha, Zeta",
    ]


def test_thereef_mvp_links_without_unresolved_data_symbols() -> None:
    project_dir = Path(__file__).parents[2]
    corpus = load_manifest(project_dir / "config" / "thereef_mvp.toml")
    modules = [parse_document(document) for document in corpus.documents]
    externals = load_external_symbols(project_dir / "config" / "external_symbols.toml")

    program = Linker(externals).link(modules)

    assert program.unresolved_data == ()
    assert not [
        symbol
        for symbol in program.symbols
        if symbol.kind is SymbolKind.FALLBACK_FUNCTION
    ]

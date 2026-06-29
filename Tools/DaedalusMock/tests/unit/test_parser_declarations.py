from pathlib import Path

from daedalus_mock import ast
from daedalus_mock.parser import parse_source


def test_parses_declaration_kinds_and_preserves_source_order() -> None:
    module = parse_source(
        """
        const int FLAG = 1 << 3;
        var int count, values[8];
        class C_TEST { var int guild, level; var func callback; };
        prototype Proto(C_TEST) { level = 2; };
        instance First, Second(Proto) { callback = Run; };
        func int Run(var C_TEST target, var int slots[2]) { return target.level; };
        """,
        Path("declarations.d"),
    )

    assert [type(item) for item in module.declarations] == [
        ast.ConstDecl,
        ast.VarDecl,
        ast.ClassDecl,
        ast.PrototypeDecl,
        ast.InstanceDecl,
        ast.FunctionDecl,
    ]
    instance = module.declarations[4]
    assert isinstance(instance, ast.InstanceDecl)
    assert instance.names == ("First", "Second")
    function = module.declarations[5]
    assert isinstance(function, ast.FunctionDecl)
    assert [parameter.name for parameter in function.parameters] == ["target", "slots"]


def test_parses_comments_function_references_and_ikarus_dereference() -> None:
    module = parse_source(
        """
        /* declaration comment */
        func void Spawn(var C_NPC beast)
        {
            var zCVob vob;
            vob = _^(MEM_InstToPtr(beast)); // Ikarus host expression
            AI_StartState(self, ZS_Done, 1, "");
        };
        """,
        "hunt.d",
    )

    function = module.declarations[0]
    assert isinstance(function, ast.FunctionDecl)
    assert function.body is not None
    assignment = function.body.statements[1]
    assert isinstance(assignment, ast.Assignment)
    assert isinstance(assignment.value, ast.Unary)
    assert assignment.value.operator == "_^"


def test_parses_const_array_declarations_with_array_literals() -> None:
    module = parse_source(
        """
        const string TXT_GUILDS[GIL_MAX] = { "NONE", "PAL" };
        """,
        "Story/Text.d",
    )

    declaration = module.declarations[0]
    assert isinstance(declaration, ast.ConstDecl)
    assert declaration.name == "TXT_GUILDS"
    assert isinstance(declaration.size, ast.Name)
    assert declaration.size.value == "GIL_MAX"
    assert isinstance(declaration.value, ast.ArrayLiteral)
    assert [item.value for item in declaration.value.values] == ["NONE", "PAL"]

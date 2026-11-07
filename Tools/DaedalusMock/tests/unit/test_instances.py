from pathlib import Path
import warnings

from daedalus_mock.builtins import UnimplementedBuiltinWarning
from daedalus_mock.interpreter import Interpreter
from daedalus_mock.linker import ExternalSymbols, Linker, load_external_symbols
from daedalus_mock.parser import parse_document, parse_source
from daedalus_mock.source_loader import load_manifest
from daedalus_mock.symbols import Symbol
from daedalus_mock.values import RuntimeObject, TypeSpec


def _interpreter(source: str) -> Interpreter:
    return Interpreter(Linker().link([parse_source(source)]))


def test_class_layout_applies_defaults_and_copies_fixed_arrays() -> None:
    interpreter = _interpreter(
        """
        const int SLOTS = 3;
        class C_TEST {
            var int value;
            var string label;
            var int values[SLOTS];
        };
        instance First, Second(C_TEST);
        """
    )

    first = interpreter.get_instance("First")
    second = interpreter.get_instance("Second")

    assert first.type == TypeSpec("C_TEST")
    assert first["value"] == 0
    assert first["label"] == ""
    assert first["values"] == [0, 0, 0]
    assert first["values"] is not second["values"]


def test_prototype_initializers_run_from_base_to_instance() -> None:
    interpreter = _interpreter(
        """
        class C_TEST {
            var int value;
            var int values[2];
        };
        var C_TEST self;
        prototype Base(C_TEST) {
            value = 1;
            values[0] = 2;
        };
        prototype Child(Base) {
            value += 2;
            values[1] = self.values[0] + 1;
        };
        instance Item(Child) {
            value += 4;
        };
        """
    )

    item = interpreter.get_instance("Item")

    assert item["value"] == 7
    assert item["values"] == [2, 3]


def test_instance_initializers_bind_self_and_store_references() -> None:
    interpreter = _interpreter(
        """
        class C_NPC { var int id; };
        class C_INFO {
            var C_NPC npc;
            var func condition;
            var func information;
        };
        var C_NPC self;
        instance Actor(C_NPC) { self.id = 17; };
        instance Info(C_INFO) {
            npc = Actor;
            condition = CanTalk;
            information = Talk;
        };
        func int CanTalk() { return 1; };
        func void Talk() {};
        """
    )

    actor = interpreter.get_instance("Actor")
    info = interpreter.get_instance("Info")

    assert actor["id"] == 17
    assert info["npc"] is actor
    assert isinstance(info["condition"], Symbol)
    assert info["condition"].name == "CanTalk"
    assert isinstance(info["information"], Symbol)
    assert info["information"].name == "Talk"


def test_external_class_data_receives_a_typed_runtime_object() -> None:
    module = parse_source(
        """
        class C_ITEM {
            var int id;
            var int damage[2];
        };
        """
    )
    externals = ExternalSymbols(
        data=(("TestSword", TypeSpec("C_ITEM")),)
    )

    interpreter = Interpreter(Linker(externals).link([module]))
    sword = interpreter.get_global("TestSword")

    assert isinstance(sword, RuntimeObject)
    assert sword.name == "TestSword"
    assert sword.type == TypeSpec("C_ITEM")
    assert sword["id"] == 0
    assert sword["damage"] == [0, 0]


def test_thereef_manifest_materializes_all_dialogue_infos() -> None:
    project_dir = Path(__file__).parents[2]
    corpus = load_manifest(project_dir / "config" / "thereef_mvp.toml")
    modules = [parse_document(document) for document in corpus.documents]
    externals = load_external_symbols(
        project_dir / "config" / "external_symbols.toml"
    )

    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        interpreter = Interpreter(Linker(externals).link(modules))
    infos = interpreter.instances("C_INFO")

    assert infos
    assert all(isinstance(info, RuntimeObject) for info in infos)
    assert all(isinstance(info["npc"], RuntimeObject) for info in infos)
    assert all(isinstance(info["condition"], Symbol) for info in infos)
    for info in infos:
        if info.name == "DIA_Baron_PrepareHarpieAttackHook":
            # This hook runs in the condition and never opens a dialogue.
            assert info["information"] is None
        else:
            assert isinstance(info["information"], Symbol)

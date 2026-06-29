import pytest

from daedalus_mock.interpreter import (
    InstructionLimitExceeded,
    Interpreter,
    PersistentLocalRecursionError,
)
from daedalus_mock.linker import Linker
from daedalus_mock.parser import parse_source


def _interpreter(source: str, **kwargs: object) -> Interpreter:
    program = Linker().link([parse_source(source)])
    return Interpreter(program, **kwargs)


def test_globals_and_arrays_receive_type_defaults() -> None:
    interpreter = _interpreter(
        """
        var int counter;
        var float ratio;
        var string label;
        var int items[3];
        """
    )

    assert interpreter.get_global("counter") == 0
    assert interpreter.get_global("ratio") == 0.0
    assert interpreter.get_global("label") == ""
    assert interpreter.get_global("items") == [0, 0, 0]


def test_const_arrays_are_initialized_from_array_literals() -> None:
    interpreter = _interpreter(
        """
        const string TXT_GUILDS[2] = { "NONE", "PAL" };
        """
    )

    assert interpreter.get_global("TXT_GUILDS") == ["NONE", "PAL"]


def test_parameters_are_fresh_and_shadow_globals() -> None:
    interpreter = _interpreter(
        """
        var int value;
        func int Read(var int value) { return value; };
        """
    )
    interpreter.set_global("value", 9)

    assert interpreter.call("Read", 3) == 3
    assert interpreter.get_global("value") == 9


def test_function_locals_persist_between_calls() -> None:
    interpreter = _interpreter(
        """
        func int Counter() {
            var int count;
            count += 1;
            return count;
        };
        """
    )

    assert interpreter.call("Counter") == 1
    assert interpreter.call("Counter") == 2


def test_dynamic_bindings_are_visible_to_the_call_frame() -> None:
    interpreter = _interpreter(
        """
        class C_HOLDER { var int value; };
        instance Self(C_HOLDER);
        func int Read() { return self.value; };
        """
    )

    assert interpreter.call("Read", bindings={"self": {"value": 42}}) == 42


def test_reentering_function_with_persistent_locals_is_rejected() -> None:
    interpreter = _interpreter(
        """
        func int Recursive() {
            var int state;
            state += 1;
            return Recursive();
        };
        """
    )

    with pytest.raises(PersistentLocalRecursionError, match="Recursive"):
        interpreter.call("Recursive")


def test_recursion_without_locals_is_stopped_by_instruction_limit() -> None:
    interpreter = _interpreter(
        "func int Recursive() { return Recursive(); };",
        max_instructions=10,
    )

    with pytest.raises(InstructionLimitExceeded, match="10"):
        interpreter.call("Recursive")


def test_top_level_call_has_deterministic_instruction_limit() -> None:
    interpreter = _interpreter(
        """
        var int value;
        func void Run() {
            value = 1;
            value = 2;
            value = 3;
            value = 4;
        };
        """,
        max_instructions=3,
    )

    with pytest.raises(InstructionLimitExceeded, match="3"):
        interpreter.call("Run")

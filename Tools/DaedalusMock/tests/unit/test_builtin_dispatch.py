from pathlib import Path
import warnings

import pytest

from daedalus_mock.builtins import (
    BuiltinRegistry,
    UnimplementedBuiltinError,
    UnimplementedBuiltinWarning,
)
from daedalus_mock.events import EventLog
from daedalus_mock.interpreter import Interpreter
from daedalus_mock.linker import ExternalSymbols, Linker
from daedalus_mock.parser import parse_source
from daedalus_mock.values import TypeSpec


def _interpreter(
    source: str,
    *,
    functions: tuple[tuple[str, TypeSpec], ...] = (),
    registry: BuiltinRegistry | None = None,
) -> Interpreter:
    program = Linker(ExternalSymbols(functions=functions)).link(
        [parse_source(source, Path("Story/Test.d"))]
    )
    return Interpreter(program, builtin_registry=registry)


def test_stateful_builtin_registration_is_case_insensitive() -> None:
    registry = BuiltinRegistry()
    registry.register("ExternalSum", lambda left, right: left + right)
    interpreter = _interpreter(
        "func int Run() { return EXTERNALSUM(2, 3); };",
        functions=(("ExternalSum", TypeSpec("int")),),
        registry=registry,
    )

    assert interpreter.call("Run") == 5
    assert interpreter.diagnostics.fallback_calls == ()


def test_recorded_noop_creates_event_without_warning() -> None:
    registry = BuiltinRegistry()
    registry.register_recorded_noop("AI_Output")
    interpreter = _interpreter(
        'func void Run() { AI_OUTPUT("hello"); };',
        functions=(("AI_Output", TypeSpec("void")),),
        registry=registry,
    )

    with warnings.catch_warnings(record=True) as caught:
        interpreter.call("Run")

    assert caught == []
    assert len(interpreter.events) == 1
    event = interpreter.events[0]
    assert event.kind == "builtin_noop"
    assert event.name == "AI_Output"
    assert event.arguments == ("'hello'",)
    assert event.source == "Story/Test.d:1"


def test_registry_uses_injected_event_log() -> None:
    events = EventLog()
    registry = BuiltinRegistry(events=events)

    assert registry.events is events


@pytest.mark.parametrize(
    ("return_type", "expected"),
    [
        ("int", 0),
        ("float", 0.0),
        ("string", ""),
        ("func", None),
        ("C_NPC", None),
    ],
)
def test_fallback_returns_neutral_value_by_declared_type(
    return_type: str, expected: object
) -> None:
    class_declaration = (
        "class C_NPC { var int id; };"
        if return_type == "C_NPC"
        else ""
    )
    interpreter = _interpreter(
        f"{class_declaration} func void Run() {{ Unknown(); }};",
        functions=(("Unknown", TypeSpec(return_type)),),
    )

    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        result = interpreter.call("Unknown")

    assert result == expected


def test_fallback_warns_once_but_records_every_call() -> None:
    interpreter = _interpreter(
        """
        func void Run() {
            Missing(7, "hello");
            Missing(8, "again");
        };
        """
    )

    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        interpreter.call("Run")

    fallback_warnings = [
        warning
        for warning in caught
        if issubclass(warning.category, UnimplementedBuiltinWarning)
    ]
    assert len(fallback_warnings) == 1
    assert len(interpreter.diagnostics.fallback_calls) == 2
    first = interpreter.diagnostics.fallback_calls[0]
    assert first.symbol == "Missing"
    assert first.arguments == ("7", "'hello'")
    assert first.source.path == Path("Story/Test.d")
    assert first.source.line == 3
    assert "Story/Test.d:3" in str(fallback_warnings[0].message)
    assert "7, 'hello'" in str(fallback_warnings[0].message)


def test_strict_mode_records_then_rejects_fallback() -> None:
    registry = BuiltinRegistry(strict=True)
    interpreter = _interpreter(
        "func void Run() { Missing(1); };",
        registry=registry,
    )

    with pytest.raises(UnimplementedBuiltinError, match="Missing"):
        interpreter.call("Run")

    assert len(interpreter.diagnostics.fallback_calls) == 1

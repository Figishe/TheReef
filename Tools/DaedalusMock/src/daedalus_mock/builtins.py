from __future__ import annotations

from dataclasses import dataclass
from enum import Enum
from pathlib import Path
from typing import Callable
import warnings

from daedalus_mock.diagnostics import Diagnostics, SourceLocation
from daedalus_mock.events import Event, EventLog
from daedalus_mock.symbols import Symbol
from daedalus_mock.values import RuntimeObject, default_value


class UnimplementedBuiltinWarning(UserWarning):
    pass


class UnimplementedBuiltinError(RuntimeError):
    pass


class BuiltinKind(str, Enum):
    STATEFUL = "stateful"
    RECORDED_NOOP = "recorded_noop"


@dataclass(frozen=True, slots=True)
class _Builtin:
    name: str
    kind: BuiltinKind
    handler: Callable[..., object] | None = None


TIER_B_RECORDED_NOOPS = (
    "AI_Output",
    "AI_OutputSVM_Overlay",
    "AI_Wait",
    "AI_WaitTillEnd",
    "AI_TurnToNpc",
    "AI_StandUp",
    "AI_StandUpQuick",
    "AI_PlayAni",
    "AI_UseItemToState",
    "AI_SetWalkmode",
    "Npc_ClearAIQueue",
    "AI_ContinueRoutine",
    "AI_StartState",
    "Wld_SendTrigger",
    "PlayVideo",
    "PrintScreen",
    "PrintDebug",
    "LogOnscreen",
    "Mdl_SetVisual",
    "Mdl_SetVisualBody",
    "Mdl_ApplyOverlayMds",
    "Npc_SetTalentSkill",
    "Npc_SetTalentValue",
    "TRIA_Invite",
    "TRIA_Start",
    "TRIA_Next",
    "TRIA_Finish",
)


class BuiltinRegistry:
    def __init__(
        self,
        *,
        strict: bool = False,
        diagnostics: Diagnostics | None = None,
        events: EventLog | None = None,
    ) -> None:
        self.strict = strict
        self.diagnostics = (
            diagnostics if diagnostics is not None else Diagnostics()
        )
        self.events = events if events is not None else EventLog()
        self._builtins: dict[str, _Builtin] = {}
        self._warned: set[str] = set()

    def register(
        self, name: str, handler: Callable[..., object]
    ) -> None:
        self._builtins[name.casefold()] = _Builtin(
            name, BuiltinKind.STATEFUL, handler
        )

    def register_recorded_noop(self, name: str) -> None:
        self._builtins[name.casefold()] = _Builtin(
            name, BuiltinKind.RECORDED_NOOP
        )

    def dispatch(
        self,
        symbol: Symbol,
        arguments: tuple[object, ...],
        source: SourceLocation | None,
    ) -> object:
        location = source or SourceLocation(Path("<python>"), 0)
        normalized = tuple(normalize_argument(argument) for argument in arguments)
        builtin = self._builtins.get(symbol.key)
        if builtin is not None:
            if builtin.kind is BuiltinKind.STATEFUL:
                assert builtin.handler is not None
                return builtin.handler(*arguments)
            self.events.record(
                Event(
                    "builtin_noop",
                    builtin.name,
                    normalized,
                    str(location),
                )
            )
            return default_value(symbol.type)

        call = self.diagnostics.record_fallback(
            symbol.name, normalized, location
        )
        message = _fallback_message(call.symbol, call.arguments, call.source)
        if self.strict:
            raise UnimplementedBuiltinError(message)
        if symbol.key not in self._warned:
            self._warned.add(symbol.key)
            warnings.warn(
                message,
                UnimplementedBuiltinWarning,
                stacklevel=3,
            )
        return default_value(symbol.type)


def default_builtin_registry(*, strict: bool = False) -> BuiltinRegistry:
    registry = BuiltinRegistry(strict=strict)
    for name in TIER_B_RECORDED_NOOPS:
        registry.register_recorded_noop(name)
    return registry


def normalize_argument(value: object) -> str:
    if isinstance(value, RuntimeObject):
        return value.name
    if isinstance(value, Symbol):
        return value.name
    if isinstance(value, str):
        return repr(value)
    if value is None:
        return "null"
    return str(value)


def _fallback_message(
    symbol: str,
    arguments: tuple[str, ...],
    source: SourceLocation,
) -> str:
    summary = ", ".join(arguments)
    return f"{source}: unimplemented builtin {symbol}({summary})"

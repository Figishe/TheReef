from __future__ import annotations

from daedalus_mock.builtins import GothicRuntime
from daedalus_mock.interpreter import Interpreter, InterpreterError
from daedalus_mock.symbols import Symbol, SymbolKind
from daedalus_mock.values import RuntimeObject
from daedalus_mock.world import Entity, RoutineEntry


class RoutineCoordinator:
    def __init__(
        self, interpreter: Interpreter, runtime: GothicRuntime
    ) -> None:
        self.interpreter = interpreter
        self.runtime = runtime
        self._collecting: list[RoutineEntry] | None = None
        self._routines: dict[int, tuple[str, Symbol]] = {}
        for symbol in interpreter.program.symbols:
            if (
                symbol.name.casefold().startswith("ta_")
                and symbol.kind
                in {
                    SymbolKind.EXTERNAL_FUNCTION,
                    SymbolKind.FALLBACK_FUNCTION,
                }
            ):
                runtime.registry.register(
                    symbol.name,
                    lambda *arguments, action=symbol.name: self._collect(
                        action, arguments
                    ),
                )
        runtime.routine_handler = self.exchange
        runtime.time_handler = self.apply_all

    def apply_initial_all(self) -> None:
        for entity in self.runtime.world.entities:
            if not entity.template.has_field("daily_routine"):
                continue
            symbol = entity.template["daily_routine"]
            if isinstance(symbol, Symbol):
                routine = _routine_name(symbol.name, entity)
                entries = self._collect_entries(entity, symbol)
                active = _active_entry(
                    entries, self.runtime.hour, self.runtime.minute
                )
                if (
                    active is not None
                    and entity.waypoint is not None
                    and active.waypoint.casefold()
                    == entity.waypoint.casefold()
                ):
                    self._apply(entity, routine, symbol, entries)

    def exchange(self, entity: Entity, routine: str) -> None:
        symbol = self._resolve_exchange(entity, routine)
        self._evaluate(entity, routine, symbol)

    def apply_all(self) -> None:
        for entity in self.runtime.world.entities:
            current = self._routines.get(entity.entity_id)
            if current is not None:
                routine, symbol = current
                self._evaluate(entity, routine, symbol)

    def _resolve_exchange(self, entity: Entity, routine: str) -> Symbol:
        npc_id = (
            entity.template["id"]
            if entity.template.has_field("id")
            else None
        )
        candidates = [routine]
        if not routine.casefold().startswith("rtn_"):
            candidates.insert(0, f"Rtn_{routine}_{npc_id}")
        for candidate in candidates:
            symbol = self.interpreter.program.symbols.get(candidate)
            if symbol is not None and symbol.kind is SymbolKind.FUNCTION:
                return symbol
        raise InterpreterError(
            f"cannot resolve routine {routine!r} for {entity.template.name}"
        )

    def _evaluate(
        self, entity: Entity, routine: str, symbol: Symbol
    ) -> None:
        entries = self._collect_entries(entity, symbol)
        self._apply(entity, routine, symbol, entries)

    def _collect_entries(
        self, entity: Entity, symbol: Symbol
    ) -> tuple[RoutineEntry, ...]:
        if self._collecting is not None:
            raise RuntimeError("nested routine evaluation is not supported")
        entries: list[RoutineEntry] = []
        self._collecting = entries
        try:
            self.interpreter.call(
                symbol.name,
                bindings={"self": entity},
            )
        finally:
            self._collecting = None
        return tuple(entries)

    def _apply(
        self,
        entity: Entity,
        routine: str,
        symbol: Symbol,
        entries: tuple[RoutineEntry, ...],
    ) -> None:
        self.runtime.world.apply_routine(
            entity,
            routine,
            entries,
            self.runtime.hour,
            self.runtime.minute,
        )
        self._routines[entity.entity_id] = (routine, symbol)

    def _collect(
        self, action: str, arguments: tuple[object, ...]
    ) -> None:
        if self._collecting is None:
            raise RuntimeError(f"{action} called outside routine evaluation")
        offset = (
            1
            if arguments
            and isinstance(arguments[0], (Entity, RuntimeObject))
            else 0
        )
        if len(arguments) < offset + 5:
            raise ValueError(f"{action} has invalid routine arguments")
        start_hour, start_minute, end_hour, end_minute = (
            int(value) for value in arguments[offset : offset + 4]
        )
        waypoint = arguments[-1]
        if not isinstance(waypoint, str):
            raise ValueError(f"{action} routine location must be a string")
        self._collecting.append(
            RoutineEntry(
                action,
                start_hour,
                start_minute,
                end_hour,
                end_minute,
                waypoint,
            )
        )


def _routine_name(symbol_name: str, entity: Entity) -> str:
    name = symbol_name
    prefix = "rtn_"
    if name.casefold().startswith(prefix):
        name = name[len(prefix) :]
    if entity.template.has_field("id"):
        suffix = f"_{entity.template['id']}"
        if name.casefold().endswith(suffix.casefold()):
            name = name[: -len(suffix)]
    return name


def _active_entry(
    entries: tuple[RoutineEntry, ...], hour: int, minute: int
) -> RoutineEntry | None:
    return next(
        (entry for entry in entries if entry.is_active(hour, minute)),
        None,
    )

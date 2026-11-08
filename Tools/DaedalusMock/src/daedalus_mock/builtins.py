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
from daedalus_mock.waynet import MissingWaypointError
from daedalus_mock.world import Entity, World


class UnimplementedBuiltinWarning(UserWarning):
    pass


class UnimplementedBuiltinError(RuntimeError):
    pass


class MissingWaypointWarning(UserWarning):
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
    "AI_Function_SS",
    "AI_OutputSVM_Overlay",
    "AI_Wait",
    "AI_WaitTillEnd",
    "AI_TurnToNpc",
    "AI_LookAtNpc",
    "AI_StopLookAt",
    "TRIA_Barrier",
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
    "Log_CreateTopic",
    "Log_SetTopicStatus",
    "Log_AddEntry",
    "B_LogEntry",
    "Mdl_SetVisual",
    "Mdl_SetVisualBody",
    "Mdl_ApplyOverlayMds",
    "Mdl_RemoveOverlayMDS",
    "Npc_SetTalentSkill",
    "Npc_SetTalentValue",
    "TRIA_Invite",
    "TRIA_Start",
    "TRIA_Next",
    "TRIA_Finish",
)

TIER_A_BUILTINS = (
    "STR_SplitCount",
    "STR_Split",
    "STR_Upper",
    "Hlp_StrCmp",
    "ConcatStrings",
    "Npc_GetDistToWP",
    "Npc_GetDistToNpc",
    "AI_Teleport",
    "AI_GotoWP",
    "AI_GotoNpc",
    "Wld_InsertNpc",
    "Hlp_GetNpc",
    "Hlp_IsValidNpc",
    "Hlp_GetInstanceID",
    "Npc_IsDead",
    "Npc_ExchangeRoutine",
    "Npc_KnowsInfo",
    "Npc_CheckInfo",
    "Info_AddChoice",
    "Info_ClearChoices",
    "AI_StopProcessInfos",
    "AI_ProcessInfos",
    "CreateInvItem",
    "CreateInvItems",
    "Npc_HasItems",
    "Npc_RemoveInvItems",
    "Npc_GiveItem",
    "B_GiveInvItems",
    "EquipItem",
    "Npc_GetEquippedArmor",
    "Hlp_IsItem",
    "MIS_Debug_SetKnowsInfo",
    "Wld_SetTime",
    "Wld_IsTime",
)


@dataclass(frozen=True, slots=True)
class DialogueChoice:
    text: str
    callback: Symbol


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

    def is_registered(self, name: str) -> bool:
        return name.casefold() in self._builtins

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


class GothicRuntime:
    def __init__(
        self,
        world: World,
        *,
        registry: BuiltinRegistry | None = None,
        missing_distance: int = 2_147_483_647,
    ) -> None:
        self.world = world
        self.missing_distance = missing_distance
        self.registry = registry or default_builtin_registry()
        self._template_ids: dict[int, int] = {}
        self._next_template_id = 1
        self._known_infos: set[int] = set()
        self._available_infos: dict[int, RuntimeObject] = {}
        self._choices: dict[int, list[DialogueChoice]] = {}
        self.dialogue_active = False
        self.dialogue_npc: Entity | None = None
        self.hour = 0
        self.minute = 0
        self.routine_handler: Callable[[Entity, str], None] | None = None
        self.time_handler: Callable[[], None] | None = None
        _register_tier_a(self.registry, self)

    def exchange_routine(self, entity: Entity, routine: str) -> None:
        if self.routine_handler is None:
            self.world.set_routine(entity, routine)
            return
        self.routine_handler(entity, routine)

    def set_time(self, hour: int, minute: int) -> None:
        if not 0 <= hour < 24 or not 0 <= minute < 60:
            raise ValueError("world time must be within 00:00 and 23:59")
        self.hour = hour
        self.minute = minute
        if self.time_handler is not None:
            self.time_handler()

    def set_info_available(
        self, info: RuntimeObject, available: bool
    ) -> None:
        key = id(info)
        if available:
            self._available_infos[key] = info
        else:
            self._available_infos.pop(key, None)

    def choices(self, info: RuntimeObject) -> tuple[DialogueChoice, ...]:
        return tuple(self._choices.get(id(info), ()))

    def mark_info_known(self, info: RuntimeObject) -> None:
        self._known_infos.add(id(info))

    def forget_info(self, info: RuntimeObject) -> None:
        self._known_infos.discard(id(info))

    def knows_info(self, info: RuntimeObject) -> bool:
        return id(info) in self._known_infos

    def clear_available_infos(self) -> None:
        self._available_infos.clear()

    def begin_dialogue(self, npc: Entity) -> None:
        if not self.world.contains(npc):
            raise ValueError(
                f"entity {npc.entity_id} does not belong to this world"
            )
        self.dialogue_npc = npc
        self.dialogue_active = True

    def end_dialogue(self) -> None:
        self.dialogue_active = False
        self.dialogue_npc = None

    def _resolve_entity(self, value: object) -> Entity | None:
        if isinstance(value, Entity):
            return value if self.world.contains(value) else None
        if isinstance(value, RuntimeObject):
            return self.world.lookup_npc(value)
        return None

    def _require_entity(self, value: object) -> Entity:
        entity = self._resolve_entity(value)
        if entity is None:
            name = value.name if isinstance(value, RuntimeObject) else repr(value)
            raise ValueError(f"NPC {name} is not spawned")
        return entity

    def _template(self, value: object) -> RuntimeObject | None:
        if isinstance(value, Entity):
            return value.template
        if isinstance(value, RuntimeObject):
            return value
        return None

    def _instance_id(self, value: object) -> int:
        template = self._template(value)
        if template is None:
            return 0
        key = id(template)
        instance_id = self._template_ids.get(key)
        if instance_id is None:
            instance_id = self._next_template_id
            self._next_template_id += 1
            self._template_ids[key] = instance_id
        return instance_id

    def _resolve_entity_for_death(self, value: object) -> Entity | None:
        if isinstance(value, Entity):
            return value if self.world.contains(value) else None
        if isinstance(value, RuntimeObject):
            return self.world.lookup_any_npc(value)
        return None

    def _require_entity_for_death(self, value: object) -> Entity:
        entity = self._resolve_entity_for_death(value)
        if entity is None:
            raise ValueError("NPC is not spawned")
        return entity

    def _distance_to_waypoint(self, npc: object, waypoint: str) -> int:
        entity = self._resolve_entity(npc)
        if entity is None:
            name = npc.name if isinstance(npc, RuntimeObject) else repr(npc)
            self.registry.diagnostics.record(
                f"cannot measure distance: NPC {name} is not spawned"
            )
            return self.missing_distance
        try:
            return int(self.world.distance_to_waypoint(entity, waypoint))
        except MissingWaypointError:
            self.registry.diagnostics.record(
                f"cannot measure distance: waypoint {waypoint!r} is missing"
            )
            return self.missing_distance

    def _distance_between(self, left: object, right: object) -> int:
        left_entity = self._resolve_entity(left)
        right_entity = self._resolve_entity(right)
        if left_entity is None or right_entity is None:
            self.registry.diagnostics.record(
                "cannot measure distance between unspawned NPCs"
            )
            return self.missing_distance
        return int(self.world.distance_between(left_entity, right_entity))

    def _info_matches(
        self, info: RuntimeObject, npc: object, important: int
    ) -> bool:
        if info.type.key != "c_info":
            return False
        info_npc = info["npc"] if info.has_field("npc") else None
        info_important = info["important"] if info.has_field("important") else 0
        return (
            self._template(info_npc) is self._template(npc)
            and bool(info_important) == bool(important)
            and id(info) not in self._known_infos
        )

    def _warn_missing_waypoint(
        self,
        *,
        action: str,
        subject: str,
        waypoint: str,
    ) -> None:
        message = f"cannot {action} {subject}: waypoint {waypoint!r} is missing"
        self.registry.diagnostics.record(message)
        warnings.warn(message, MissingWaypointWarning, stacklevel=3)


def gothic_builtin_registry(runtime: GothicRuntime) -> BuiltinRegistry:
    return runtime.registry


def _register_tier_a(
    registry: BuiltinRegistry, runtime: GothicRuntime
) -> None:
    registry.register(
        "STR_SplitCount",
        lambda value, separator: len(str(value).split(str(separator))),
    )
    registry.register(
        "STR_Split",
        lambda value, separator, offset: str(value).split(str(separator))[
            int(offset)
        ],
    )
    registry.register("STR_Upper", lambda value: str(value).upper())
    registry.register(
        "Hlp_StrCmp",
        lambda left, right: int(str(left) == str(right)),
    )
    registry.register(
        "ConcatStrings",
        lambda left, right: f"{left}{right}",
    )
    registry.register("Npc_GetDistToWP", runtime._distance_to_waypoint)
    registry.register("Npc_GetDistToNpc", runtime._distance_between)
    registry.register(
        "AI_Teleport",
        lambda npc, waypoint: _move_to_waypoint(runtime, npc, waypoint),
    )
    registry.register(
        "AI_GotoWP",
        lambda npc, waypoint: _move_to_waypoint(runtime, npc, waypoint),
    )
    registry.register(
        "AI_GotoNpc",
        lambda npc, target: runtime.world.move_to_entity(
            runtime._require_entity(npc), runtime._require_entity(target)
        ),
    )
    registry.register(
        "Wld_InsertNpc",
        lambda template, waypoint: _insert_npc(runtime, template, waypoint),
    )
    registry.register(
        "Hlp_GetNpc",
        lambda template: runtime.world.lookup_npc(_require_template(template)),
    )
    registry.register(
        "Hlp_IsValidNpc",
        lambda npc: int(runtime._resolve_entity(npc) is not None),
    )
    registry.register("Hlp_GetInstanceID", runtime._instance_id)
    registry.register(
        "Npc_IsDead",
        lambda npc: int(
            runtime.world.is_dead(runtime._require_entity_for_death(npc))
        ),
    )
    registry.register(
        "Npc_ExchangeRoutine",
        lambda npc, routine: runtime.exchange_routine(
            runtime._require_entity(npc), str(routine)
        ),
    )
    registry.register(
        "Npc_KnowsInfo",
        lambda _npc, info: int(id(_require_template(info)) in runtime._known_infos),
    )
    registry.register(
        "Npc_CheckInfo",
        lambda npc, important: int(
            any(
                runtime._info_matches(info, npc, important)
                for info in runtime._available_infos.values()
            )
        ),
    )
    registry.register(
        "Info_AddChoice",
        lambda info, text, callback: runtime._choices.setdefault(
            id(_require_template(info)), []
        ).append(DialogueChoice(text, _require_function(callback))),
    )
    registry.register(
        "Info_ClearChoices",
        lambda info: runtime._choices.pop(id(_require_template(info)), None),
    )
    registry.register(
        "AI_ProcessInfos",
        lambda npc: _start_dialogue(runtime, npc),
    )
    registry.register(
        "AI_StopProcessInfos",
        lambda _npc: _stop_dialogue(runtime),
    )
    registry.register(
        "CreateInvItem",
        lambda npc, item: _add_items(
            runtime, npc, _require_template(item), 1
        ),
    )
    registry.register(
        "CreateInvItems",
        lambda npc, item, count: _add_items(
            runtime, npc, _require_template(item), int(count)
        ),
    )
    registry.register(
        "Npc_HasItems",
        lambda npc, item: _item_count(
            runtime, npc, _require_template(item)
        ),
    )
    registry.register(
        "Npc_RemoveInvItems",
        lambda npc, item, count: runtime.world.remove_items(
            runtime._require_entity(npc), _require_template(item), int(count)
        ),
    )
    registry.register(
        "Npc_GiveItem",
        lambda npc, item: _add_items(
            runtime, npc, _require_template(item), 1
        ),
    )
    registry.register(
        "B_GiveInvItems",
        lambda source, target, item, count: _transfer_items(
            runtime,
            source,
            target,
            _require_template(item),
            int(count),
        ),
    )
    registry.register(
        "EquipItem",
        lambda npc, item: _equip_item(
            runtime, npc, _require_template(item)
        ),
    )
    registry.register(
        "Npc_GetEquippedArmor",
        lambda npc: runtime.world.equipped_armor(runtime._require_entity(npc)),
    )
    registry.register(
        "Hlp_IsItem",
        lambda item, template: int(
            runtime._template(item) is runtime._template(template)
        ),
    )
    registry.register(
        "MIS_Debug_SetKnowsInfo",
        lambda info, knows: _set_knows_info(runtime, info, knows),
    )
    registry.register(
        "Wld_SetTime",
        lambda hour, minute: _set_time(runtime, hour, minute),
    )
    registry.register(
        "Wld_IsTime",
        lambda start_hour, start_minute, end_hour, end_minute: int(
            _is_time(
                runtime,
                start_hour,
                start_minute,
                end_hour,
                end_minute,
            )
        ),
    )


def _require_template(value: object) -> RuntimeObject:
    if not isinstance(value, RuntimeObject):
        raise TypeError(f"expected instance template, got {value!r}")
    return value


def _require_function(value: object) -> Symbol:
    if not isinstance(value, Symbol):
        raise TypeError(f"expected function reference, got {value!r}")
    return value


def _start_dialogue(runtime: GothicRuntime, npc: object) -> None:
    runtime.begin_dialogue(runtime._require_entity(npc))


def _stop_dialogue(runtime: GothicRuntime) -> None:
    runtime.end_dialogue()


def _move_to_waypoint(
    runtime: GothicRuntime, npc: object, waypoint: object
) -> None:
    entity = runtime._require_entity(npc)
    waypoint_name = str(waypoint)
    try:
        runtime.world.move_to_waypoint(entity, waypoint_name)
    except MissingWaypointError:
        runtime._warn_missing_waypoint(
            action="move",
            subject=entity.template.name,
            waypoint=waypoint_name,
        )


def _insert_npc(
    runtime: GothicRuntime, template: object, waypoint: object
) -> Entity | None:
    npc_template = _require_template(template)
    waypoint_name = str(waypoint)
    try:
        return runtime.world.insert_npc(npc_template, waypoint_name)
    except MissingWaypointError:
        runtime._warn_missing_waypoint(
            action="insert",
            subject=npc_template.name,
            waypoint=waypoint_name,
        )
        return None


def _transfer_items(
    runtime: GothicRuntime,
    source: object,
    target: object,
    item: RuntimeObject,
    count: int,
) -> None:
    if count == 0:
        return
    source_entity = runtime._require_entity(source)
    target_entity = runtime._require_entity(target)
    runtime.world.remove_items(source_entity, item, count)
    runtime.world.add_items(target_entity, item, count)


def _add_items(
    runtime: GothicRuntime,
    npc: object,
    item: RuntimeObject,
    count: int,
) -> None:
    entity = runtime._resolve_entity(npc)
    if entity is not None:
        runtime.world.add_items(entity, item, count)
        return
    runtime.world.add_template_items(_require_template(npc), item, count)


def _item_count(
    runtime: GothicRuntime, npc: object, item: RuntimeObject
) -> int:
    entity = runtime._resolve_entity(npc)
    if entity is not None:
        return runtime.world.item_count(entity, item)
    return runtime.world.template_item_count(_require_template(npc), item)


def _equip_item(
    runtime: GothicRuntime, npc: object, item: RuntimeObject
) -> None:
    entity = runtime._resolve_entity(npc)
    if entity is not None:
        runtime.world.equip_armor(entity, item)
        return
    runtime.world.equip_template_armor(_require_template(npc), item)


def _set_knows_info(
    runtime: GothicRuntime, info: object, knows: object
) -> None:
    template = _require_template(info)
    if bool(knows):
        runtime.mark_info_known(template)
    else:
        runtime.forget_info(template)


def _set_time(runtime: GothicRuntime, hour: object, minute: object) -> None:
    runtime.set_time(int(hour), int(minute))


def _is_time(
    runtime: GothicRuntime,
    start_hour: object,
    start_minute: object,
    end_hour: object,
    end_minute: object,
) -> bool:
    start = int(start_hour) * 60 + int(start_minute)
    end = int(end_hour) * 60 + int(end_minute)
    current = runtime.hour * 60 + runtime.minute
    if start <= end:
        return start <= current < end
    return current >= start or current < end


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

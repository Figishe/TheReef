from __future__ import annotations

from dataclasses import dataclass, field
from math import dist
from typing import Callable

from daedalus_mock.values import RuntimeObject
from daedalus_mock.waynet import Waynet


@dataclass(frozen=True, slots=True)
class RoutineEntry:
    action: str
    start_hour: int
    start_minute: int
    end_hour: int
    end_minute: int
    waypoint: str

    def __post_init__(self) -> None:
        _validate_time(self.start_hour, self.start_minute, endpoint=False)
        _validate_time(self.end_hour, self.end_minute, endpoint=True)

    def is_active(self, hour: int, minute: int) -> bool:
        _validate_time(hour, minute, endpoint=False)
        current = hour * 60 + minute
        start = self.start_hour * 60 + self.start_minute
        end = self.end_hour * 60 + self.end_minute
        if start == end:
            return True
        if end > start:
            return start <= current < end
        return current >= start or current < end


@dataclass(slots=True)
class _InventorySlot:
    template: RuntimeObject
    count: int


@dataclass(slots=True)
class _TemplateLoadout:
    inventory: dict[int, _InventorySlot] = field(default_factory=dict)
    equipped_armor: RuntimeObject | None = None


@dataclass(slots=True, eq=False)
class Entity:
    entity_id: int
    template: RuntimeObject
    position: tuple[float, float, float]
    waypoint: str | None = None
    routine: str | None = None
    action: str | None = None
    routine_interval: tuple[tuple[int, int], tuple[int, int]] | None = None
    routine_location_resolved: bool = True
    alive: bool = True
    _inventory: dict[int, _InventorySlot] = field(default_factory=dict)
    _equipped_armor: RuntimeObject | None = None

    def __getattr__(self, name: str) -> object:
        template = object.__getattribute__(self, "template")
        if template.has_field(name):
            return template[name]
        raise AttributeError(
            f"{type(self).__name__!s} object has no attribute {name!r}"
        )

    def __setattr__(self, name: str, value: object) -> None:
        try:
            template = object.__getattribute__(self, "template")
        except AttributeError:
            object.__setattr__(self, name, value)
            return
        if name not in type(self).__slots__ and template.has_field(name):
            template[name] = value
            return
        object.__setattr__(self, name, value)


class World:
    def __init__(self, waynet: Waynet) -> None:
        self.waynet = waynet
        self._entities: list[Entity] = []
        self._movement_listeners: list[Callable[[Entity], None]] = []
        self._next_entity_id = 1
        self._template_loadouts: dict[int, _TemplateLoadout] = {}

    @property
    def entities(self) -> tuple[Entity, ...]:
        return tuple(self._entities)

    def insert_npc(self, template: RuntimeObject, waypoint: str) -> Entity:
        entity = Entity(
            self._next_entity_id,
            template,
            self.waynet.position(waypoint),
            waypoint,
        )
        loadout = self._template_loadouts.get(id(template))
        if loadout is not None:
            entity._inventory = {
                key: _InventorySlot(slot.template, slot.count)
                for key, slot in loadout.inventory.items()
            }
            entity._equipped_armor = loadout.equipped_armor
        self._next_entity_id += 1
        self._entities.append(entity)
        self._notify_moved(entity)
        return entity

    def add_movement_listener(
        self, listener: Callable[[Entity], None]
    ) -> None:
        self._movement_listeners.append(listener)

    def place_npc(self, template: RuntimeObject, waypoint: str) -> Entity:
        entity = self.lookup_npc(template)
        if entity is None:
            return self.insert_npc(template, waypoint)
        self.move_to_waypoint(entity, waypoint)
        return entity

    def lookup_npc(self, template: RuntimeObject) -> Entity | None:
        return next(
            (
                entity
                for entity in self._entities
                if entity.template is template and entity.alive
            ),
            None,
        )

    def lookup_any_npc(self, template: RuntimeObject) -> Entity | None:
        return next(
            (
                entity
                for entity in self._entities
                if entity.template is template
            ),
            None,
        )

    def contains(self, entity: Entity) -> bool:
        return any(candidate is entity for candidate in self._entities)

    def move_to_waypoint(self, entity: Entity, waypoint: str) -> None:
        self._require_entity(entity)
        entity.position = self.waynet.position(waypoint)
        entity.waypoint = self.waynet[waypoint].name
        entity.routine_location_resolved = True
        self._notify_moved(entity)

    def move_to_entity(self, entity: Entity, target: Entity) -> None:
        self._require_entity(entity)
        self._require_entity(target)
        entity.position = target.position
        entity.waypoint = target.waypoint
        entity.routine_location_resolved = target.routine_location_resolved
        self._notify_moved(entity)

    def distance_to_waypoint(self, entity: Entity, waypoint: str) -> float:
        self._require_entity(entity)
        return dist(entity.position, self.waynet.position(waypoint))

    def distance_between(self, left: Entity, right: Entity) -> float:
        self._require_entity(left)
        self._require_entity(right)
        return dist(left.position, right.position)

    def set_routine(self, entity: Entity, routine: str) -> None:
        self._require_entity(entity)
        entity.routine = routine.casefold()

    def apply_routine(
        self,
        entity: Entity,
        routine: str,
        entries: tuple[RoutineEntry, ...],
        hour: int,
        minute: int,
    ) -> None:
        self._require_entity(entity)
        active = next(
            (entry for entry in entries if entry.is_active(hour, minute)),
            None,
        )
        if active is None:
            raise ValueError(
                f"routine {routine!r} has no entry active at "
                f"{hour:02d}:{minute:02d}"
            )
        self.set_routine(entity, routine)
        if active.waypoint in self.waynet:
            self.move_to_waypoint(entity, active.waypoint)
        else:
            entity.waypoint = active.waypoint
            entity.routine_location_resolved = False
        entity.action = active.action
        entity.routine_interval = (
            (active.start_hour, active.start_minute),
            (active.end_hour, active.end_minute),
        )

    def set_alive(self, entity: Entity, alive: bool) -> None:
        self._require_entity(entity)
        entity.alive = alive

    def is_dead(self, entity: Entity) -> bool:
        self._require_entity(entity)
        return not entity.alive

    def add_items(
        self, entity: Entity, template: RuntimeObject, count: int
    ) -> None:
        self._require_entity(entity)
        _require_positive_count(count)
        key = id(template)
        slot = entity._inventory.get(key)
        if slot is None:
            entity._inventory[key] = _InventorySlot(template, count)
        else:
            slot.count += count

    def remove_items(
        self, entity: Entity, template: RuntimeObject, count: int
    ) -> None:
        self._require_entity(entity)
        _require_positive_count(count)
        current = self.item_count(entity, template)
        if current < count:
            raise ValueError(
                f"{entity.template.name} only has {current} of {template.name}"
            )
        key = id(template)
        remaining = current - count
        if remaining:
            entity._inventory[key].count = remaining
        else:
            del entity._inventory[key]

    def item_count(self, entity: Entity, template: RuntimeObject) -> int:
        self._require_entity(entity)
        slot = entity._inventory.get(id(template))
        return slot.count if slot is not None else 0

    def equip_armor(
        self, entity: Entity, template: RuntimeObject | None
    ) -> None:
        self._require_entity(entity)
        entity._equipped_armor = template

    def equipped_armor(self, entity: Entity) -> RuntimeObject | None:
        self._require_entity(entity)
        return entity._equipped_armor

    def add_template_items(
        self,
        npc_template: RuntimeObject,
        item_template: RuntimeObject,
        count: int,
    ) -> None:
        _require_positive_count(count)
        loadout = self._template_loadouts.setdefault(
            id(npc_template), _TemplateLoadout()
        )
        key = id(item_template)
        slot = loadout.inventory.get(key)
        if slot is None:
            loadout.inventory[key] = _InventorySlot(item_template, count)
        else:
            slot.count += count

    def template_item_count(
        self, npc_template: RuntimeObject, item_template: RuntimeObject
    ) -> int:
        loadout = self._template_loadouts.get(id(npc_template))
        if loadout is None:
            return 0
        slot = loadout.inventory.get(id(item_template))
        return slot.count if slot is not None else 0

    def equip_template_armor(
        self,
        npc_template: RuntimeObject,
        item_template: RuntimeObject | None,
    ) -> None:
        loadout = self._template_loadouts.setdefault(
            id(npc_template), _TemplateLoadout()
        )
        loadout.equipped_armor = item_template

    def _require_entity(self, entity: Entity) -> None:
        if not self.contains(entity):
            raise ValueError(
                f"entity {entity.entity_id} does not belong to this world"
            )

    def _notify_moved(self, entity: Entity) -> None:
        for listener in tuple(self._movement_listeners):
            listener(entity)


def _require_positive_count(count: int) -> None:
    if count <= 0:
        raise ValueError("item count must be positive")


def _validate_time(hour: int, minute: int, *, endpoint: bool) -> None:
    max_hour = 24 if endpoint else 23
    if not 0 <= hour <= max_hour or not 0 <= minute <= 59:
        raise ValueError(f"invalid time {hour:02d}:{minute:02d}")
    if hour == 24 and minute != 0:
        raise ValueError(f"invalid time {hour:02d}:{minute:02d}")

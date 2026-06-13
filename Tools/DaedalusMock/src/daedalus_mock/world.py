from __future__ import annotations

from dataclasses import dataclass, field
from math import dist

from daedalus_mock.values import RuntimeObject
from daedalus_mock.waynet import Waynet


@dataclass(slots=True)
class _InventorySlot:
    template: RuntimeObject
    count: int


@dataclass(slots=True, eq=False)
class Entity:
    id: int
    template: RuntimeObject
    position: tuple[float, float, float]
    routine: str | None = None
    alive: bool = True
    _inventory: dict[int, _InventorySlot] = field(default_factory=dict)
    _equipped_armor: RuntimeObject | None = None


class World:
    def __init__(self, waynet: Waynet) -> None:
        self.waynet = waynet
        self._entities: list[Entity] = []
        self._next_entity_id = 1

    @property
    def entities(self) -> tuple[Entity, ...]:
        return tuple(self._entities)

    def insert_npc(self, template: RuntimeObject, waypoint: str) -> Entity:
        entity = Entity(
            self._next_entity_id,
            template,
            self.waynet.position(waypoint),
        )
        self._next_entity_id += 1
        self._entities.append(entity)
        return entity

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

    def move_to_waypoint(self, entity: Entity, waypoint: str) -> None:
        self._require_entity(entity)
        entity.position = self.waynet.position(waypoint)

    def move_to_entity(self, entity: Entity, target: Entity) -> None:
        self._require_entity(entity)
        self._require_entity(target)
        entity.position = target.position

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

    def _require_entity(self, entity: Entity) -> None:
        if not any(candidate is entity for candidate in self._entities):
            raise ValueError(f"entity {entity.id} does not belong to this world")


def _require_positive_count(count: int) -> None:
    if count <= 0:
        raise ValueError("item count must be positive")

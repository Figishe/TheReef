from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path


STAT_NAMES = ("strength", "dexterity", "max_mana", "max_hp")


@dataclass(frozen=True)
class WorldObject:
    object_id: str
    instance: str
    position: tuple[float, float, float]
    source: str


@dataclass(frozen=True)
class Waypoint:
    name: str
    position: tuple[float, float, float]


@dataclass(frozen=True)
class ZenWorld:
    path: Path
    objects: tuple[WorldObject, ...]
    waypoints: tuple[Waypoint, ...]


@dataclass(frozen=True)
class ItemDefinition:
    instance: str
    category: str
    discovery_probability: float
    boosts: dict[str, int]


@dataclass(frozen=True)
class WeaponDefinition:
    instance: str
    display_name: str
    weapon_type: str
    damage: int
    required_stat: str
    required_value: int


@dataclass(frozen=True)
class StageDefinition:
    name: str
    chapter: int
    order: int


@dataclass(frozen=True)
class SectorDefinition:
    name: str
    chapter: int
    order: int
    anchors: tuple[str, ...]
    stage: str = ""

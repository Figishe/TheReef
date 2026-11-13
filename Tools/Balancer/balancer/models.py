from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path


STAT_NAMES = ("strength", "dexterity", "max_mana", "max_hp", "protection")


@dataclass(frozen=True)
class WorldObject:
    object_id: str
    instance: str
    position: tuple[float, float, float]
    source: str
    stage_override: str = ""


@dataclass(frozen=True)
class Waypoint:
    name: str
    position: tuple[float, float, float]


@dataclass(frozen=True)
class ZenWorld:
    path: Path
    objects: tuple[WorldObject, ...]
    waypoints: tuple[Waypoint, ...]
    freepoints: tuple[Waypoint, ...] = ()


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
    damage_type: str = "edge"
    light_one_handed: bool = False
    required_dexterity: int = 0


@dataclass(frozen=True)
class ArmorDefinition:
    instance: str
    display_name: str
    protection_blunt: int
    protection_edge: int
    protection_point: int
    protection_fire: int
    protection_magic: int


@dataclass(frozen=True)
class MonsterDefinition:
    instance: str
    display_name: str
    source_mst: str
    spawn_count: int
    strength: int
    hitpoints: int
    protection_blunt: int
    protection_edge: int
    protection_point: int
    protection_fire: int
    protection_fly: int
    protection_magic: int
    damage_type: str = "edge"


@dataclass(frozen=True)
class CombatPreset:
    name: str
    damage_type: str
    strength: int
    weapon_damage: int
    ranged: bool = False
    attacks_per_minute: int = 88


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


@dataclass(frozen=True)
class LootableNpcDefinition:
    instance: str
    source: Path
    waypoint: str
    stage: str = ""

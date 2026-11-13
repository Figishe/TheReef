from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
import tomllib

from .models import (
    CombatPreset,
    ItemDefinition,
    LootableNpcDefinition,
    STAT_NAMES,
    SectorDefinition,
    StageDefinition,
)


@dataclass(frozen=True)
class BalanceConfig:
    items: dict[str, ItemDefinition]
    sectors: tuple[SectorDefinition, ...]
    baseline: dict[str, int]
    stages: tuple[StageDefinition, ...] = ()
    combat_presets: tuple[CombatPreset, ...] = ()
    melee_critical_chance: float = 0.10
    ranged_critical_chance: float = 0.0
    lootable_npcs: tuple[LootableNpcDefinition, ...] = ()
    attack_rates: dict[str, int] = field(default_factory=lambda: {
        "bow": 52, "melee_2h": 73, "melee_1h": 88, "light_1h": 123,
    })
    resource_excluded_spawn_points: frozenset[str] = frozenset()


def _upper(value: str) -> str:
    return value.strip().upper()


def load_config(path: str | Path) -> BalanceConfig:
    config_path = Path(path)
    with config_path.open("rb") as stream:
        raw = tomllib.load(stream)

    baseline_raw = raw.get("baseline", {})
    baseline = {stat: int(baseline_raw.get(stat, 0)) for stat in STAT_NAMES}
    melee_critical_chance = float(
        baseline_raw.get("melee_critical_chance", 0.10)
    )
    ranged_critical_chance = float(
        baseline_raw.get("ranged_critical_chance", 0.0)
    )
    for name, chance in (
        ("melee_critical_chance", melee_critical_chance),
        ("ranged_critical_chance", ranged_critical_chance),
    ):
        if not 0.0 <= chance <= 1.0:
            raise ValueError(f"{name} must be between 0 and 1")
    rates = {key: int(value) for key, value in raw.get("attack_rates", {
        "bow": 52, "melee_2h": 73, "melee_1h": 88, "light_1h": 123,
    }).items()}
    required_rates = {"bow", "melee_2h", "melee_1h", "light_1h"}
    if set(rates) != required_rates or any(rate <= 0 for rate in rates.values()):
        raise ValueError("attack_rates must define positive bow, melee_2h, melee_1h, light_1h rates")

    items: dict[str, ItemDefinition] = {}
    for entry in raw.get("items", []):
        instance = _upper(entry["instance"])
        if instance in items:
            raise ValueError(f"Duplicate item definition: {instance}")
        probability = float(entry["discovery_probability"])
        if not 0.0 <= probability <= 1.0:
            raise ValueError(
                f"discovery_probability for {instance} must be between 0 and 1"
            )
        unknown_stats = set(entry.get("boosts", {})) - set(STAT_NAMES)
        if unknown_stats:
            raise ValueError(
                f"Unknown stats for {instance}: {', '.join(sorted(unknown_stats))}"
            )
        boosts = {
            stat: int(entry.get("boosts", {}).get(stat, 0)) for stat in STAT_NAMES
        }
        items[instance] = ItemDefinition(
            instance=instance,
            category=str(entry["category"]),
            discovery_probability=probability,
            boosts=boosts,
        )

    stages: list[StageDefinition] = []
    seen_stage_keys: set[tuple[int, str]] = set()
    seen_stage_orders: set[int] = set()
    for entry in raw.get("stages", []):
        name = str(entry["name"])
        chapter = int(entry["chapter"])
        order = int(entry["order"])
        stage_key = (chapter, name)
        if stage_key in seen_stage_keys:
            raise ValueError(f"Duplicate stage name in chapter {chapter}: {name}")
        if order in seen_stage_orders:
            raise ValueError(f"Duplicate stage order: {order}")
        seen_stage_keys.add(stage_key)
        seen_stage_orders.add(order)
        stages.append(
            StageDefinition(
                name=name,
                chapter=chapter,
                order=order,
            )
        )
    stages.sort(key=lambda stage: stage.order)

    sectors: list[SectorDefinition] = []
    seen_names: set[str] = set()
    seen_orders: set[int] = set()
    for entry in raw.get("sectors", []):
        name = str(entry["name"])
        order = int(entry["order"])
        if name in seen_names:
            raise ValueError(f"Duplicate sector name: {name}")
        if order in seen_orders:
            raise ValueError(f"Duplicate sector order: {order}")
        seen_names.add(name)
        seen_orders.add(order)
        sectors.append(
            SectorDefinition(
                name=name,
                chapter=int(entry["chapter"]),
                order=order,
                anchors=tuple(_upper(anchor) for anchor in entry.get("anchors", [])),
                stage=str(entry.get("stage", name)),
            )
        )

    sectors.sort(key=lambda sector: sector.order)
    combat_presets: list[CombatPreset] = []
    seen_preset_names: set[str] = set()
    for entry in raw.get("combat_presets", []):
        name = str(entry["name"])
        if name in seen_preset_names:
            raise ValueError(f"Duplicate combat preset: {name}")
        seen_preset_names.add(name)
        damage_type = str(entry["damage_type"]).casefold()
        if damage_type not in {"blunt", "edge", "point"}:
            raise ValueError(
                f"Unknown damage type for combat preset {name}: {damage_type}"
            )
        ranged = bool(entry.get("ranged", damage_type == "point"))
        strength = int(entry.get("strength", 0))
        weapon_damage = int(entry["weapon_damage"])
        if strength < 0 or weapon_damage < 0:
            raise ValueError(f"Combat preset values must be non-negative: {name}")
        combat_presets.append(
            CombatPreset(
                name=name,
                damage_type=damage_type,
                strength=strength,
                weapon_damage=weapon_damage,
                ranged=ranged,
                attacks_per_minute=int(entry.get("attacks_per_minute", rates["bow" if ranged else "melee_1h"])),
            )
        )
        if combat_presets[-1].attacks_per_minute <= 0:
            raise ValueError(f"Combat preset attack rate must be positive: {name}")

    lootable_npcs: list[LootableNpcDefinition] = []
    seen_lootable_npcs: set[str] = set()
    for entry in raw.get("lootable_npcs", []):
        instance = _upper(entry["instance"])
        if instance in seen_lootable_npcs:
            raise ValueError(f"Duplicate lootable NPC: {instance}")
        seen_lootable_npcs.add(instance)
        lootable_npcs.append(
            LootableNpcDefinition(
                instance=instance,
                source=Path(str(entry["source"])),
                waypoint=_upper(entry["waypoint"]),
                stage=str(entry.get("stage", "")),
            )
        )
    if not items:
        raise ValueError("The item registry is empty")
    if not sectors:
        raise ValueError("The sector registry is empty")
    if any(not sector.anchors for sector in sectors):
        raise ValueError("Every sector must define at least one anchor waypoint")
    if not stages:
        stages = [
            StageDefinition(sector.name, sector.chapter, sector.order)
            for sector in sectors
        ]
    else:
        stage_by_key = {
            (stage.chapter, stage.name): stage for stage in stages
        }
        unknown_stages = {
            (sector.chapter, sector.stage)
            for sector in sectors
            if (sector.chapter, sector.stage) not in seen_stage_keys
        }
        if unknown_stages:
            raise ValueError(
                "Sectors reference unknown stages: "
                + ", ".join(
                    f"chapter {chapter}: {name}"
                    for chapter, name in sorted(unknown_stages)
                )
            )

    return BalanceConfig(
        items=items,
        sectors=tuple(sectors),
        baseline=baseline,
        stages=tuple(stages),
        combat_presets=tuple(combat_presets),
        melee_critical_chance=melee_critical_chance,
        ranged_critical_chance=ranged_critical_chance,
        lootable_npcs=tuple(lootable_npcs),
        attack_rates=rates,
        resource_excluded_spawn_points=frozenset(
            _upper(point) for point in raw.get("resources", {}).get("excluded_spawn_points", [])
        ),
    )

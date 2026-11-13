from __future__ import annotations

from collections import Counter, defaultdict
from collections.abc import Sequence
from dataclasses import dataclass
import math
import warnings

import pandas as pd

from .config import BalanceConfig
from .models import (
    ArmorDefinition,
    CombatPreset,
    MonsterDefinition,
    STAT_NAMES,
    SectorDefinition,
    StageDefinition,
    Waypoint,
    WeaponDefinition,
    WorldObject,
    ZenWorld,
)


PROFILES = (("rusher", 0.10), ("median", 0.50), ("explorer", 0.95))


ITEM_COLUMNS = [
    "object_id",
    "instance",
    "category",
    "source",
    "x",
    "y",
    "z",
    "nearest_wp",
    "distance_to_wp_m",
    "anchor_wp",
    "distance_to_anchor_m",
    "sector",
    "sector_order",
    "stage",
    "stage_order",
    "chapter",
    "discovery_probability",
    *STAT_NAMES,
]

WEAPON_COLUMNS = [
    "object_id",
    "instance",
    "display_name",
    "weapon_type",
    "attacks_per_minute",
    "source",
    "x",
    "y",
    "z",
    "nearest_wp",
    "distance_to_wp_m",
    "anchor_wp",
    "distance_to_anchor_m",
    "sector",
    "sector_order",
    "stage",
    "stage_order",
    "chapter",
    "damage",
    "damage_type",
    "required_stat",
    "required_value",
    "required_dexterity",
    "rusher_entry_stat",
    "rusher_entry_gap",
    "rusher_exit_stat",
    "rusher_exit_gap",
    "rusher_stage_status",
    "rusher_dex_entry_gap",
    "rusher_dex_exit_gap",
    "median_entry_stat",
    "median_entry_gap",
    "median_exit_stat",
    "median_exit_gap",
    "median_stage_status",
    "median_dex_entry_gap",
    "median_dex_exit_gap",
    "explorer_entry_stat",
    "explorer_entry_gap",
    "explorer_exit_stat",
    "explorer_exit_gap",
    "explorer_stage_status",
    "explorer_dex_entry_gap",
    "explorer_dex_exit_gap",
]

ARMOR_COLUMNS = [
    "object_id",
    "instance",
    "display_name",
    "discovery_probability",
    "source",
    "nearest_wp",
    "anchor_wp",
    "sector",
    "sector_order",
    "stage",
    "stage_order",
    "chapter",
    "protection_blunt",
    "protection_edge",
    "protection_point",
    "protection_fire",
    "protection_magic",
]

MONSTER_COLUMNS = [
    "instance",
    "display_name",
    "source_mst",
    "spawn_count",
    "strength",
    "hitpoints",
    "damage_type",
    "protection_blunt",
    "protection_edge",
    "protection_point",
    "protection_fire",
    "protection_fly",
    "protection_magic",
]

COMBAT_COLUMNS = [
    "preset",
    "damage_type",
    "strength",
    "weapon_damage",
    "ranged",
    "attacks_per_minute",
    "normal_power",
    "critical_power",
    "monster",
    "monster_name",
    "hitpoints",
    "protection",
    "normal_damage",
    "normal_hits",
    "critical_damage",
    "critical_hits",
    "expected_damage",
    "expected_dps",
]

PLAYER_POWER_COLUMNS = [
    "chapter",
    "stage",
    "stage_order",
    "chapter_end",
    "profile",
    "damage_type",
    "player_stat",
    "weapon_instance",
    "weapon_name",
    "weapon_damage",
    "weapon_requirement",
    "weapon_dexterity_requirement",
    "attacks_per_minute",
    "critical_chance",
    "expected_power",
    "expected_dps",
    "normal_power",
    "critical_power",
]

PLAYER_SURVIVAL_COLUMNS = [
    "chapter",
    "stage",
    "stage_order",
    "profile",
    "hitpoints",
    "permanent_protection",
    "armor_instance",
    "armor_name",
    "armor_stage",
    "armor_protection",
    "total_protection",
    "enemy",
    "enemy_name",
    "damage_type",
    "incoming_power",
    "damage_per_hit",
    "hits_to_kill_player",
]


def _distance(
    left: tuple[float, float, float], right: tuple[float, float, float]
) -> float:
    return math.dist(left, right)


def _nearest(
    position: tuple[float, float, float], candidates: Sequence[Waypoint]
) -> tuple[Waypoint, float]:
    if not candidates:
        raise ValueError("Cannot find a nearest waypoint in an empty collection")
    return min(
        ((candidate, _distance(position, candidate.position)) for candidate in candidates),
        key=lambda pair: (pair[1], pair[0].name),
    )


@dataclass(frozen=True)
class _LocationIndex:
    waypoints: tuple[Waypoint, ...]
    anchors: tuple[Waypoint, ...]
    anchor_sector: dict[str, SectorDefinition]
    sector_stage: dict[str, StageDefinition]


def _effective_stages(config: BalanceConfig) -> tuple[StageDefinition, ...]:
    if config.stages:
        return config.stages
    return tuple(
        StageDefinition(sector.name, sector.chapter, sector.order)
        for sector in config.sectors
    )


def _build_location_index(world: ZenWorld, config: BalanceConfig) -> _LocationIndex:
    stages = _effective_stages(config)
    stage_by_key = {
        (stage.chapter, stage.name): stage for stage in stages
    }
    sector_stage: dict[str, StageDefinition] = {}
    for sector in config.sectors:
        stage_name = sector.stage or sector.name
        try:
            sector_stage[sector.name] = stage_by_key[(sector.chapter, stage_name)]
        except KeyError as error:
            raise ValueError(
                f"Sector {sector.name} references unknown stage {stage_name}"
            ) from error

    waypoint_by_name: dict[str, Waypoint] = {}
    for waypoint in world.waypoints:
        if waypoint.name in waypoint_by_name:
            raise ValueError(f"Duplicate waypoint in ZEN: {waypoint.name}")
        waypoint_by_name[waypoint.name] = waypoint

    anchor_sector = {}
    anchors: list[Waypoint] = []
    missing: list[str] = []
    for sector in config.sectors:
        for anchor_name in sector.anchors:
            waypoint = waypoint_by_name.get(anchor_name)
            if waypoint is None:
                missing.append(anchor_name)
                continue
            if anchor_name in anchor_sector:
                raise ValueError(f"Anchor belongs to multiple sectors: {anchor_name}")
            anchor_sector[anchor_name] = sector
            anchors.append(waypoint)
    if missing:
        raise ValueError(f"Anchor waypoints missing from ZEN: {', '.join(sorted(missing))}")

    return _LocationIndex(
        waypoints=world.waypoints,
        anchors=tuple(anchors),
        anchor_sector=anchor_sector,
        sector_stage=sector_stage,
    )


def _location_fields(
    obj: WorldObject, index: _LocationIndex
) -> tuple[dict[str, object], SectorDefinition]:
    nearest_wp, waypoint_distance = _nearest(obj.position, list(index.waypoints))
    nearest_anchor, anchor_distance = _nearest(obj.position, list(index.anchors))
    sector = index.anchor_sector[nearest_anchor.name]
    stage = index.sector_stage[sector.name]
    if obj.stage_override:
        matching_stages = [
            candidate
            for candidate in index.sector_stage.values()
            if candidate.chapter == stage.chapter
            and candidate.name == obj.stage_override
        ]
        if not matching_stages:
            raise ValueError(
                f"Object {obj.object_id} references unknown stage "
                f"{obj.stage_override} in chapter {stage.chapter}"
            )
        stage = matching_stages[0]
    return (
        {
            "object_id": obj.object_id,
            "instance": obj.instance,
            "source": obj.source,
            "x": obj.position[0],
            "y": obj.position[1],
            "z": obj.position[2],
            "nearest_wp": nearest_wp.name,
            "distance_to_wp_m": waypoint_distance / 100.0,
            "anchor_wp": nearest_anchor.name,
            "distance_to_anchor_m": anchor_distance / 100.0,
            "sector": sector.name,
            "sector_order": sector.order,
            "stage": stage.name,
            "stage_order": stage.order,
            "chapter": stage.chapter,
        },
        sector,
    )


def build_item_frame(world: ZenWorld, config: BalanceConfig) -> pd.DataFrame:
    location_index = _build_location_index(world, config)
    rows: list[dict[str, object]] = []
    for obj in world.objects:
        definition = config.items.get(obj.instance)
        if definition is None or definition.category == "armor":
            continue
        row, _ = _location_fields(obj, location_index)
        row.update(
            {
                "category": definition.category,
                "discovery_probability": definition.discovery_probability,
            }
        )
        row.update({stat: int(definition.boosts.get(stat, 0)) for stat in STAT_NAMES})
        rows.append(row)

    frame = pd.DataFrame(rows, columns=ITEM_COLUMNS)
    if frame.empty:
        return frame
    return frame.sort_values(
        [
            "stage_order",
            "sector_order",
            "distance_to_anchor_m",
            "instance",
            "object_id",
        ],
        kind="stable",
        ignore_index=True,
    )


def build_armor_frame(
    world: ZenWorld,
    config: BalanceConfig,
    definitions: dict[str, ArmorDefinition],
) -> pd.DataFrame:
    location_index = _build_location_index(world, config)
    rows: list[dict[str, object]] = []
    for obj in world.objects:
        definition = definitions.get(obj.instance)
        if definition is None:
            continue
        item = config.items.get(obj.instance)
        row, _ = _location_fields(obj, location_index)
        row.update(
            {
                "display_name": definition.display_name,
                "discovery_probability": item.discovery_probability if item is not None else 0.0,
                "protection_blunt": definition.protection_blunt,
                "protection_edge": definition.protection_edge,
                "protection_point": definition.protection_point,
                "protection_fire": definition.protection_fire,
                "protection_magic": definition.protection_magic,
            }
        )
        rows.append(row)
    frame = pd.DataFrame(rows, columns=ARMOR_COLUMNS)
    if frame.empty:
        return frame
    return frame.sort_values(
        ["stage_order", "sector_order", "instance", "object_id"],
        kind="stable",
        ignore_index=True,
    )


def build_weapon_frame(
    world: ZenWorld,
    config: BalanceConfig,
    definitions: dict[str, WeaponDefinition],
    progression: pd.DataFrame,
) -> pd.DataFrame:
    if progression[["chapter", "stage"]].duplicated().any():
        raise ValueError("Progression contains duplicate stages")
    progression_by_stage = progression.set_index(["chapter", "stage"])
    missing_stages = {
        (stage.chapter, stage.name)
        for stage in _effective_stages(config)
        if (stage.chapter, stage.name) not in progression_by_stage.index
    }
    if missing_stages:
        raise ValueError(
            "Progression is missing stages: "
            + ", ".join(
                f"chapter {chapter}: {name}"
                for chapter, name in sorted(missing_stages)
            )
        )

    location_index = _build_location_index(world, config)
    rows: list[dict[str, object]] = []
    for obj in world.objects:
        definition = definitions.get(obj.instance)
        if definition is None:
            continue

        row, _ = _location_fields(obj, location_index)
        row.update(
            {
                "display_name": definition.display_name,
                "weapon_type": definition.weapon_type,
                "attacks_per_minute": config.attack_rates[
                    "light_1h" if definition.light_one_handed
                    else "bow" if definition.weapon_type == "bow"
                    else "melee_2h" if definition.weapon_type == "melee_2h"
                    else "melee_1h"
                ],
                "damage": definition.damage,
                "damage_type": definition.damage_type,
                "required_stat": definition.required_stat,
                "required_value": definition.required_value,
                "required_dexterity": definition.required_dexterity,
            }
        )
        for profile in ("rusher", "median", "explorer"):
            entry_column = f"{profile}_{definition.required_stat}_entry"
            exit_column = f"{profile}_{definition.required_stat}_exit"
            for column in (entry_column, exit_column):
                if column not in progression_by_stage.columns:
                    raise ValueError(f"Progression is missing column: {column}")
            stage_key = (row["chapter"], row["stage"])
            entry_stat = int(progression_by_stage.at[stage_key, entry_column])
            exit_stat = int(progression_by_stage.at[stage_key, exit_column])
            entry_gap = definition.required_value - entry_stat
            exit_gap = definition.required_value - exit_stat
            dex_entry_gap = definition.required_dexterity - int(
                progression_by_stage.at[stage_key, f"{profile}_dexterity_entry"]
            )
            dex_exit_gap = definition.required_dexterity - int(
                progression_by_stage.at[stage_key, f"{profile}_dexterity_exit"]
            )
            row[f"{profile}_entry_stat"] = entry_stat
            row[f"{profile}_entry_gap"] = entry_gap
            row[f"{profile}_exit_stat"] = exit_stat
            row[f"{profile}_exit_gap"] = exit_gap
            row[f"{profile}_dex_entry_gap"] = dex_entry_gap
            row[f"{profile}_dex_exit_gap"] = dex_exit_gap
            if entry_gap <= 0 and dex_entry_gap <= 0:
                stage_status = "available_on_entry"
            elif exit_gap <= 0 and dex_exit_gap <= 0:
                stage_status = "unlocked_during_stage"
            else:
                stage_status = "ahead_after_stage"
            row[f"{profile}_stage_status"] = stage_status
        rows.append(row)

    frame = pd.DataFrame(rows, columns=WEAPON_COLUMNS)
    if frame.empty:
        return frame
    return frame.sort_values(
        [
            "stage_order",
            "sector_order",
            "distance_to_anchor_m",
            "instance",
            "object_id",
        ],
        kind="stable",
        ignore_index=True,
    )


def build_monster_frame(
    definitions: dict[str, MonsterDefinition],
) -> pd.DataFrame:
    rows = [
        {
            "instance": definition.instance,
            "display_name": definition.display_name,
            "source_mst": definition.source_mst,
            "spawn_count": definition.spawn_count,
            "strength": definition.strength,
            "hitpoints": definition.hitpoints,
            "damage_type": definition.damage_type,
            "protection_blunt": definition.protection_blunt,
            "protection_edge": definition.protection_edge,
            "protection_point": definition.protection_point,
            "protection_fire": definition.protection_fire,
            "protection_fly": definition.protection_fly,
            "protection_magic": definition.protection_magic,
        }
        for definition in definitions.values()
    ]
    frame = pd.DataFrame(rows, columns=MONSTER_COLUMNS)
    if frame.empty:
        return frame
    return frame.sort_values(
        ["hitpoints", "instance"], kind="stable", ignore_index=True
    )


def _hits_to_kill(hitpoints: int, damage: int) -> object:
    if damage <= 0:
        return pd.NA
    return math.ceil(hitpoints / damage)


def build_resource_frame(
    world: ZenWorld,
    config: BalanceConfig,
    progression: pd.DataFrame,
    weapons: pd.DataFrame,
    healing: dict[str, int],
    monsters: dict[str, MonsterDefinition],
    spawns: list[tuple[str, str]],
) -> pd.DataFrame:
    locations = _build_location_index(world, config)
    supplies: dict[str, Counter[str]] = defaultdict(Counter)
    for obj in world.objects:
        if obj.source not in ("world", "container"):
            continue
        if obj.instance == "ITAMARROW" or obj.instance in healing:
            _, sector = _location_fields(obj, locations)
            supplies[sector.name][obj.instance] += 1

    positions = {point.name: point.position for point in world.freepoints}
    positions.update({point.name: point.position for point in world.waypoints})
    enemies: dict[str, Counter[str]] = defaultdict(Counter)
    missing_points: Counter[str] = Counter()
    for instance, point in spawns:
        if point in config.resource_excluded_spawn_points or instance == "MEATBUG":
            continue
        if instance not in monsters and instance.startswith("HARPIE_"):
            instance = "HARPIE"
        if instance not in monsters:
            continue
        if point not in positions:
            missing_points[point] += 1
            continue
        anchor, _ = _nearest(positions[point], locations.anchors)
        enemies[locations.anchor_sector[anchor.name].name][instance] += 1
    if missing_points:
        points = ", ".join(
            f"{point} ({count})" for point, count in sorted(missing_points.items())
        )
        warnings.warn(f"Resource report skipped spawns at missing ZEN points: {points}")

    bows = weapons[weapons["weapon_type"] == "bow"].sort_values(
        ["damage", "instance"], ascending=[False, True]
    )
    rows = []
    for stage in progression.itertuples(index=False):
        available = bows[
            (bows["stage_order"] <= stage.stage_order)
            & (bows["required_value"] <= stage.median_dexterity_exit)
            & (bows["required_dexterity"] <= stage.median_dexterity_exit)
        ]
        bow = next(available.itertuples(index=False), None)
        damage = int(bow.damage) if bow is not None else 0
        sectors = [
            sector.name for sector in config.sectors
            if locations.sector_stage[sector.name].order == stage.stage_order
        ]
        for sector, members in [(None, sectors), *((name, [name]) for name in sectors)]:
            items = sum((supplies[name] for name in members), Counter())
            mobs = sum((enemies[name] for name in members), Counter())
            arrows = items["ITAMARROW"]
            hits = blocked = 0
            for instance, count in mobs.items():
                monster = monsters[instance]
                effective_damage = damage - monster.protection_point if bow is not None else 0
                per_kill = _hits_to_kill(monster.hitpoints, effective_damage)
                if pd.isna(per_kill):
                    blocked += count
                else:
                    hits += count * per_kill
            half_hits = (hits + 1) // 2 if hits else None
            rows.append({
                "chapter": stage.chapter,
                "stage": stage.stage,
                "sector": sector,
                "best_bow": bow.instance if bow is not None else None,
                "best_bow_damage": damage,
                "num_arrows": arrows,
                "cumm_ranged_damage": arrows * damage,
                "num_mobs": mobs.total(),
                "blocked_mobs": blocked,
                "hits_to_clear_shootable": hits if hits else None,
                "arrows_for_half": half_hits,
                "arrows_vs_half": arrows - half_hits if half_hits is not None else None,
                "hit_coverage_pct": round(100 * arrows / hits, 1) if hits else None,
                "num_heal_items": sum(items[instance] for instance in healing),
                "cumm_healed_hp": sum(items[instance] * hp for instance, hp in healing.items()),
            })
    return pd.DataFrame(rows).convert_dtypes()


def select_armor(armors, stage_order, profile, damage_type):
    """Quantile of the best discovered armor's matching protection."""
    if armors.empty:
        return None
    available = armors[armors.stage_order <= stage_order]
    column = f"protection_{damage_type}"
    quantile = dict(PROFILES)[profile]
    for protection in sorted({0, *available[column]}):
        better = available[available[column] > protection]
        if float((1 - better.discovery_probability).prod()) + 1e-12 >= quantile:
            if protection == 0:
                return None
            return available[
                (available[column] == protection) & (available.discovery_probability > 0)
            ].sort_values(["discovery_probability", "instance"], ascending=[False, True]).iloc[0]
    raise ValueError("Armor distribution has no quantile")


def build_player_survival_frame(
    progression: pd.DataFrame,
    armors: pd.DataFrame,
    monsters: pd.DataFrame,
    *,
    enemy_instances: tuple[str, ...] = (
        "WOLF",
        "BLACKGOBBOMACE",
        "SNAPPER",
        "HARPIE",
    ),
) -> pd.DataFrame:
    monster_by_instance = monsters.set_index(monsters["instance"].str.upper())
    missing = [
        instance
        for instance in enemy_instances
        if instance.upper() not in monster_by_instance.index
    ]
    if missing:
        raise ValueError(f"Monster report is missing {', '.join(missing)}")
    armor_options = [
        {
            "instance": "NONE",
            "display_name": "No armor",
            "stage": "start",
            "stage_order": -1,
            "protection_edge": 0,
        }
    ]
    if not armors.empty:
        for _, armor in armors.drop_duplicates("instance").iterrows():
            armor_options.append(
                {
                    "instance": armor["instance"],
                    "display_name": armor["display_name"],
                    "stage": armor["stage"],
                    "stage_order": int(armor["stage_order"]),
                    "protection_edge": int(armor["protection_edge"]),
                }
            )

    rows: list[dict[str, object]] = []
    for enemy_instance in enemy_instances:
        enemy = monster_by_instance.loc[enemy_instance.upper()]
        incoming_power = int(enemy["strength"])
        damage_type = str(enemy["damage_type"])
        armor_protection_column = f"protection_{damage_type}"
        for stage in progression.itertuples(index=False):
            for profile in ("rusher", "median", "explorer"):
                hitpoints = int(getattr(stage, f"{profile}_max_hp_exit"))
                permanent = int(getattr(stage, f"{profile}_protection_exit"))
                selected = select_armor(armors, stage.stage_order, profile, damage_type)
                for armor in armor_options:
                    if int(armor["stage_order"]) > int(stage.stage_order):
                        continue
                    if armor["instance"] == "NONE":
                        armor_row = selected
                    else:
                        if selected is not None and armor["instance"] == selected["instance"]:
                            continue
                        armor_row = armors[armors["instance"] == armor["instance"]].iloc[0]
                    armor_protection = (
                        0
                        if armor_row is None
                        else int(armor_row[armor_protection_column])
                    )
                    total_protection = armor_protection + permanent
                    damage = max(incoming_power - total_protection, 0)
                    rows.append({
                        "chapter": int(stage.chapter),
                        "stage": stage.stage,
                        "stage_order": int(stage.stage_order),
                        "profile": profile,
                        "hitpoints": hitpoints,
                        "permanent_protection": permanent,
                        "armor_instance": armor_row["instance"] if armor_row is not None else "NONE",
                        "armor_name": armor_row["display_name"] if armor_row is not None else "No armor",
                        "armor_stage": armor_row["stage"] if armor_row is not None else "start",
                        "armor_protection": armor_protection,
                        "total_protection": total_protection,
                        "enemy": enemy["instance"],
                        "enemy_name": enemy["display_name"],
                        "damage_type": damage_type,
                        "incoming_power": incoming_power,
                        "damage_per_hit": damage,
                        "hits_to_kill_player": _hits_to_kill(hitpoints, damage),
                    })
    return pd.DataFrame(rows, columns=PLAYER_SURVIVAL_COLUMNS)


def build_combat_frame(
    monsters: pd.DataFrame,
    presets: tuple[CombatPreset, ...],
    melee_critical_chance: float = 0.10,
    ranged_critical_chance: float = 0.0,
) -> pd.DataFrame:
    rows: list[dict[str, object]] = []
    for preset in presets:
        normal_power = preset.weapon_damage
        critical_power = 2 * preset.weapon_damage
        if not preset.ranged:
            normal_power += preset.strength
            critical_power += preset.strength
        protection_column = f"protection_{preset.damage_type}"
        if protection_column not in monsters.columns:
            raise ValueError(f"Monster report is missing {protection_column}")
        for monster in monsters.itertuples(index=False):
            protection = int(getattr(monster, protection_column))
            normal_damage = max(normal_power - protection, 0)
            critical_damage = max(critical_power - protection, 0)
            critical_chance = ranged_critical_chance if preset.ranged else melee_critical_chance
            expected_damage = normal_damage + critical_chance * (critical_damage - normal_damage)
            rows.append(
                {
                    "preset": preset.name,
                    "damage_type": preset.damage_type,
                    "strength": preset.strength,
                    "weapon_damage": preset.weapon_damage,
                    "ranged": preset.ranged,
                    "attacks_per_minute": preset.attacks_per_minute,
                    "normal_power": normal_power,
                    "critical_power": critical_power,
                    "monster": monster.instance,
                    "monster_name": monster.display_name,
                    "hitpoints": int(monster.hitpoints),
                    "protection": protection,
                    "normal_damage": normal_damage,
                    "normal_hits": _hits_to_kill(
                        int(monster.hitpoints), normal_damage
                    ),
                    "critical_damage": critical_damage,
                    "critical_hits": _hits_to_kill(
                        int(monster.hitpoints), critical_damage
                    ),
                    "expected_damage": expected_damage,
                    "expected_dps": expected_damage * preset.attacks_per_minute / 60,
                }
            )
    return pd.DataFrame(rows, columns=COMBAT_COLUMNS)


def build_player_power_frame(
    progression: pd.DataFrame,
    weapons: pd.DataFrame,
    melee_critical_chance: float = 0.10,
    ranged_critical_chance: float = 0.0,
) -> pd.DataFrame:
    if progression.empty:
        return pd.DataFrame(columns=PLAYER_POWER_COLUMNS)
    chapter_end_orders = progression.groupby("chapter")["stage_order"].max().to_dict()
    rows: list[dict[str, object]] = []
    for stage in progression.itertuples(index=False):
        available = weapons[weapons["stage_order"] <= stage.stage_order]
        for profile in ("rusher", "median", "explorer"):
            for damage_type in ("melee", "point"):
                ranged = damage_type == "point"
                stat_name = "dexterity" if ranged else "strength"
                player_stat = int(
                    getattr(stage, f"{profile}_{stat_name}_exit")
                )
                player_dexterity = int(getattr(stage, f"{profile}_dexterity_exit"))
                matching_damage_types = (
                    ("point",) if ranged else ("edge", "blunt")
                )
                candidates = available[
                    available["damage_type"].isin(matching_damage_types)
                    & (available["required_value"] <= player_stat)
                    & (
                        (available["required_dexterity"] <= player_dexterity)
                        if "required_dexterity" in available else True
                    )
                ].drop_duplicates("instance")
                if candidates.empty:
                    continue
                candidates = candidates.copy()
                if "required_dexterity" not in candidates:
                    candidates["required_dexterity"] = 0
                if "attacks_per_minute" not in candidates:
                    candidates["attacks_per_minute"] = 52 if ranged else 88
                candidates["_normal_power"] = candidates["damage"] + (
                    0 if ranged else player_stat
                )
                candidates["_critical_power"] = 2 * candidates["damage"] + (
                    0 if ranged else player_stat
                )
                critical_chance = (
                    ranged_critical_chance if ranged else melee_critical_chance
                )
                candidates["_expected_power"] = (
                    candidates["_normal_power"]
                    + critical_chance
                    * (
                        candidates["_critical_power"]
                        - candidates["_normal_power"]
                    )
                )
                candidates["_expected_dps"] = (
                    candidates["_expected_power"] * candidates["attacks_per_minute"] / 60
                )
                best = candidates.sort_values(
                    ["_expected_dps", "_expected_power", "damage", "required_value", "instance"],
                    ascending=[False, False, False, True, True],
                    kind="stable",
                ).iloc[0]
                rows.append(
                    {
                        "chapter": int(stage.chapter),
                        "stage": stage.stage,
                        "stage_order": int(stage.stage_order),
                        "chapter_end": (
                            int(stage.stage_order)
                            == int(chapter_end_orders[int(stage.chapter)])
                        ),
                        "profile": profile,
                        "damage_type": damage_type,
                        "player_stat": player_stat,
                        "weapon_instance": best["instance"],
                        "weapon_name": best["display_name"],
                        "weapon_damage": int(best["damage"]),
                        "weapon_requirement": int(best["required_value"]),
                        "weapon_dexterity_requirement": int(best["required_dexterity"]),
                        "attacks_per_minute": int(best["attacks_per_minute"]),
                        "critical_chance": critical_chance,
                        "expected_power": float(best["_expected_power"]),
                        "expected_dps": float(best["_expected_dps"]),
                        "normal_power": int(best["_normal_power"]),
                        "critical_power": int(best["_critical_power"]),
                    }
                )
    return pd.DataFrame(rows, columns=PLAYER_POWER_COLUMNS)


def _quantile_of_weighted_bernoulli(
    items: list[tuple[int, float]], quantile: float
) -> int:
    distribution: dict[int, float] = {0: 1.0}
    for boost, probability in items:
        if boost == 0:
            continue
        updated: defaultdict[int, float] = defaultdict(float)
        for total, mass in distribution.items():
            updated[total] += mass * (1.0 - probability)
            updated[total + boost] += mass * probability
        distribution = dict(updated)

    cumulative = 0.0
    for total in sorted(distribution):
        cumulative += distribution[total]
        if cumulative + 1e-12 >= quantile:
            return total
    return max(distribution)


def build_progression_frame(
    items: pd.DataFrame, config: BalanceConfig
) -> pd.DataFrame:
    rows: list[dict[str, object]] = []
    for stage in _effective_stages(config):
        entry_items = items[items["stage_order"] < stage.order]
        exit_items = items[items["stage_order"] <= stage.order]
        stage_sectors = [
            sector.name
            for sector in config.sectors
            if sector.chapter == stage.chapter
            and (sector.stage or sector.name) == stage.name
        ]
        row: dict[str, object] = {
            "chapter": stage.chapter,
            "stage": stage.name,
            "stage_order": stage.order,
            "sectors": ", ".join(stage_sectors),
            "available_items_entry": len(entry_items),
            "available_items_exit": len(exit_items),
        }
        for profile_name, quantile in PROFILES:
            for stat in STAT_NAMES:
                for boundary, available in (
                    ("entry", entry_items),
                    ("exit", exit_items),
                ):
                    samples = [
                        (int(boost), float(probability))
                        for boost, probability in zip(
                            available[stat],
                            available["discovery_probability"],
                            strict=True,
                        )
                    ]
                    gain = _quantile_of_weighted_bernoulli(samples, quantile)
                    row[f"{profile_name}_{stat}_{boundary}_gain"] = gain
                    row[f"{profile_name}_{stat}_{boundary}"] = (
                        config.baseline.get(stat, 0) + gain
                    )
        rows.append(row)
    return pd.DataFrame(rows)

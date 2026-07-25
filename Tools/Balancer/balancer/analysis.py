from __future__ import annotations

from collections import defaultdict
from dataclasses import dataclass
import math

import pandas as pd

from .config import BalanceConfig
from .models import (
    STAT_NAMES,
    SectorDefinition,
    StageDefinition,
    Waypoint,
    WeaponDefinition,
    WorldObject,
    ZenWorld,
)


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
    "required_stat",
    "required_value",
    "rusher_entry_stat",
    "rusher_entry_gap",
    "rusher_exit_stat",
    "rusher_exit_gap",
    "rusher_stage_status",
    "median_entry_stat",
    "median_entry_gap",
    "median_exit_stat",
    "median_exit_gap",
    "median_stage_status",
    "explorer_entry_stat",
    "explorer_entry_gap",
    "explorer_exit_stat",
    "explorer_exit_gap",
    "explorer_stage_status",
]


def _distance(
    left: tuple[float, float, float], right: tuple[float, float, float]
) -> float:
    return math.dist(left, right)


def _nearest(
    position: tuple[float, float, float], candidates: list[Waypoint]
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
    stage_by_name = {stage.name: stage for stage in stages}
    sector_stage: dict[str, StageDefinition] = {}
    for sector in config.sectors:
        stage_name = sector.stage or sector.name
        try:
            sector_stage[sector.name] = stage_by_name[stage_name]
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
        if definition is None:
            continue
        row, _ = _location_fields(obj, location_index)
        row.update(
            {
                "category": definition.category,
                "discovery_probability": definition.discovery_probability,
            }
        )
        row.update(definition.boosts)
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


def build_weapon_frame(
    world: ZenWorld,
    config: BalanceConfig,
    definitions: dict[str, WeaponDefinition],
    progression: pd.DataFrame,
) -> pd.DataFrame:
    if progression["stage"].duplicated().any():
        raise ValueError("Progression contains duplicate stages")
    progression_by_stage = progression.set_index("stage")
    missing_stages = {
        stage.name
        for stage in _effective_stages(config)
        if stage.name not in progression_by_stage.index
    }
    if missing_stages:
        raise ValueError(
            "Progression is missing stages: " + ", ".join(sorted(missing_stages))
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
                "damage": definition.damage,
                "required_stat": definition.required_stat,
                "required_value": definition.required_value,
            }
        )
        for profile in ("rusher", "median", "explorer"):
            entry_column = f"{profile}_{definition.required_stat}_entry"
            exit_column = f"{profile}_{definition.required_stat}_exit"
            for column in (entry_column, exit_column):
                if column not in progression_by_stage.columns:
                    raise ValueError(f"Progression is missing column: {column}")
            entry_stat = int(progression_by_stage.at[row["stage"], entry_column])
            exit_stat = int(progression_by_stage.at[row["stage"], exit_column])
            entry_gap = definition.required_value - entry_stat
            exit_gap = definition.required_value - exit_stat
            row[f"{profile}_entry_stat"] = entry_stat
            row[f"{profile}_entry_gap"] = entry_gap
            row[f"{profile}_exit_stat"] = exit_stat
            row[f"{profile}_exit_gap"] = exit_gap
            if entry_gap <= 0:
                stage_status = "available_on_entry"
            elif exit_gap <= 0:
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
    profiles = (("rusher", 0.25), ("median", 0.50), ("explorer", 0.75))
    rows: list[dict[str, object]] = []
    for stage in _effective_stages(config):
        entry_items = items[items["stage_order"] < stage.order]
        exit_items = items[items["stage_order"] <= stage.order]
        stage_sectors = [
            sector.name
            for sector in config.sectors
            if (sector.stage or sector.name) == stage.name
        ]
        row: dict[str, object] = {
            "chapter": stage.chapter,
            "stage": stage.name,
            "stage_order": stage.order,
            "sectors": ", ".join(stage_sectors),
            "available_items_entry": len(entry_items),
            "available_items_exit": len(exit_items),
        }
        for profile_name, quantile in profiles:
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
                        config.baseline[stat] + gain
                    )
        rows.append(row)
    return pd.DataFrame(rows)

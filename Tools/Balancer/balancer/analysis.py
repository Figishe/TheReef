from __future__ import annotations

from collections import defaultdict
import math

import pandas as pd

from .config import BalanceConfig
from .models import STAT_NAMES, Waypoint, ZenWorld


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
    "chapter",
    "discovery_probability",
    *STAT_NAMES,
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


def build_item_frame(world: ZenWorld, config: BalanceConfig) -> pd.DataFrame:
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

    all_waypoints = list(world.waypoints)
    rows: list[dict[str, object]] = []
    for obj in world.objects:
        definition = config.items.get(obj.instance)
        if definition is None:
            continue
        nearest_wp, waypoint_distance = _nearest(obj.position, all_waypoints)
        nearest_anchor, anchor_distance = _nearest(obj.position, anchors)
        sector = anchor_sector[nearest_anchor.name]
        row: dict[str, object] = {
            "object_id": obj.object_id,
            "instance": obj.instance,
            "category": definition.category,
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
            "chapter": sector.chapter,
            "discovery_probability": definition.discovery_probability,
        }
        row.update(definition.boosts)
        rows.append(row)

    frame = pd.DataFrame(rows, columns=ITEM_COLUMNS)
    if frame.empty:
        return frame
    return frame.sort_values(
        ["sector_order", "distance_to_anchor_m", "instance", "object_id"],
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
    for sector in config.sectors:
        available = items[items["sector_order"] <= sector.order]
        row: dict[str, object] = {
            "chapter": sector.chapter,
            "sector": sector.name,
            "sector_order": sector.order,
            "available_items": len(available),
        }
        for profile_name, quantile in profiles:
            for stat in STAT_NAMES:
                samples = [
                    (int(boost), float(probability))
                    for boost, probability in zip(
                        available[stat], available["discovery_probability"], strict=True
                    )
                ]
                gain = _quantile_of_weighted_bernoulli(samples, quantile)
                row[f"{profile_name}_{stat}_gain"] = gain
                row[f"{profile_name}_{stat}"] = config.baseline[stat] + gain
        rows.append(row)
    return pd.DataFrame(rows)


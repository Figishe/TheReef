from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
import tomllib

from .models import ItemDefinition, STAT_NAMES, SectorDefinition, StageDefinition


@dataclass(frozen=True)
class BalanceConfig:
    items: dict[str, ItemDefinition]
    sectors: tuple[SectorDefinition, ...]
    baseline: dict[str, int]
    stages: tuple[StageDefinition, ...] = ()


def _upper(value: str) -> str:
    return value.strip().upper()


def load_config(path: str | Path) -> BalanceConfig:
    config_path = Path(path)
    with config_path.open("rb") as stream:
        raw = tomllib.load(stream)

    baseline_raw = raw.get("baseline", {})
    baseline = {stat: int(baseline_raw.get(stat, 0)) for stat in STAT_NAMES}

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
    seen_stage_names: set[str] = set()
    seen_stage_orders: set[int] = set()
    for entry in raw.get("stages", []):
        name = str(entry["name"])
        order = int(entry["order"])
        if name in seen_stage_names:
            raise ValueError(f"Duplicate stage name: {name}")
        if order in seen_stage_orders:
            raise ValueError(f"Duplicate stage order: {order}")
        seen_stage_names.add(name)
        seen_stage_orders.add(order)
        stages.append(
            StageDefinition(
                name=name,
                chapter=int(entry["chapter"]),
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
        stage_by_name = {stage.name: stage for stage in stages}
        unknown_stages = {
            sector.stage
            for sector in sectors
            if sector.stage not in seen_stage_names
        }
        if unknown_stages:
            raise ValueError(
                "Sectors reference unknown stages: "
                + ", ".join(sorted(unknown_stages))
            )
        chapter_mismatches = [
            f"{sector.name} ({sector.chapter} != {stage_by_name[sector.stage].chapter})"
            for sector in sectors
            if sector.stage in stage_by_name
            and sector.chapter != stage_by_name[sector.stage].chapter
        ]
        if chapter_mismatches:
            raise ValueError(
                "Sector/stage chapter mismatch: "
                + ", ".join(chapter_mismatches)
            )

    return BalanceConfig(
        items=items,
        sectors=tuple(sectors),
        baseline=baseline,
        stages=tuple(stages),
    )

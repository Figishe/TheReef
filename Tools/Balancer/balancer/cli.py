from __future__ import annotations

import argparse
from pathlib import Path

import pandas as pd

from .analysis import build_item_frame, build_progression_frame
from .config import load_config
from .zen import parse_zen


TOOL_ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = TOOL_ROOT.parents[1]
DEFAULT_CONFIG = TOOL_ROOT / "config" / "reefcoast.toml"
DEFAULT_WORLD = (
    REPO_ROOT / "Gothic" / "_work" / "data" / "Worlds" / "TheReef" / "REEFCOAST_UC.ZEN"
)


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Audit permanent stat items in a Gothic ASCII ZEN."
    )
    parser.add_argument(
        "report",
        nargs="?",
        choices=("items", "progression", "all"),
        default="all",
    )
    parser.add_argument("--world", type=Path, default=DEFAULT_WORLD)
    parser.add_argument("--config", type=Path, default=DEFAULT_CONFIG)
    parser.add_argument(
        "--csv",
        type=Path,
        help="Also write the selected report to CSV (use separate calls for all).",
    )
    return parser


def _print_frame(title: str, frame: pd.DataFrame) -> None:
    print(title)
    if frame.empty:
        print("(no matching items)")
    else:
        print(frame.to_string(index=False))


def _progression_console_frame(frame: pd.DataFrame) -> pd.DataFrame:
    compact = frame[["chapter", "sector", "available_items"]].copy()
    for profile in ("rusher", "median", "explorer"):
        compact[profile] = frame.apply(
            lambda row: (
                f"STR {row[f'{profile}_strength']} (+{row[f'{profile}_strength_gain']}), "
                f"DEX {row[f'{profile}_dexterity']} (+{row[f'{profile}_dexterity_gain']}), "
                f"MANA {row[f'{profile}_max_mana']} (+{row[f'{profile}_max_mana_gain']}), "
                f"HP {row[f'{profile}_max_hp']} (+{row[f'{profile}_max_hp_gain']})"
            ),
            axis=1,
        )
    return compact


def main(argv: list[str] | None = None) -> int:
    args = _parser().parse_args(argv)
    config = load_config(args.config)
    world = parse_zen(args.world)
    items = build_item_frame(world, config)
    progression = build_progression_frame(items, config)

    if args.report in ("items", "all"):
        _print_frame("Permanent stat items", items)
    if args.report in ("progression", "all"):
        if args.report == "all":
            print()
        _print_frame("Cumulative progression", _progression_console_frame(progression))
    if args.csv:
        if args.report == "all":
            raise SystemExit("--csv requires either the items or progression report")
        selected = items if args.report == "items" else progression
        args.csv.parent.mkdir(parents=True, exist_ok=True)
        selected.to_csv(args.csv, index=False)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

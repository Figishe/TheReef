from __future__ import annotations

import argparse
from pathlib import Path

import pandas as pd

from .analysis import build_item_frame, build_progression_frame, build_weapon_frame
from .config import load_config
from .zen import parse_zen


TOOL_ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = TOOL_ROOT.parents[1]
DEFAULT_CONFIG = TOOL_ROOT / "config" / "reefcoast.toml"
DEFAULT_ITEM_MANIFEST = TOOL_ROOT / "config" / "item_sources.toml"
DEFAULT_ITEM_EXTERNALS = TOOL_ROOT / "config" / "item_external_symbols.toml"
DEFAULT_WORLD = (
    REPO_ROOT / "Gothic" / "_work" / "data" / "Worlds" / "TheReef" / "REEFCOAST_UC.ZEN"
)
WHOLE_NUMBER_MARKDOWN_COLUMNS = {
    "x",
    "y",
    "z",
    "distance_to_wp_m",
    "distance_to_anchor_m",
}


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Audit permanent stat items in a Gothic ASCII ZEN."
    )
    parser.add_argument(
        "report",
        nargs="?",
        choices=("items", "progression", "weapons", "all"),
        default="all",
    )
    parser.add_argument("--world", type=Path, default=DEFAULT_WORLD)
    parser.add_argument("--config", type=Path, default=DEFAULT_CONFIG)
    parser.add_argument(
        "--item-manifest",
        type=Path,
        default=DEFAULT_ITEM_MANIFEST,
        help="Daedalus source manifest used to evaluate item instances.",
    )
    parser.add_argument(
        "--item-externals",
        type=Path,
        default=DEFAULT_ITEM_EXTERNALS,
        help="External symbols for the focused Daedalus item manifest.",
    )
    parser.add_argument(
        "--csv",
        type=Path,
        help="Also write the selected report to CSV (use separate calls for all).",
    )
    parser.add_argument(
        "--markdown",
        "--md",
        type=Path,
        help="Write the selected report to Markdown instead of the console.",
    )
    return parser


def _print_frame(title: str, frame: pd.DataFrame) -> None:
    print(title)
    if frame.empty:
        print("(no matching items)")
    else:
        print(frame.to_string(index=False))


def _progression_console_frame(frame: pd.DataFrame) -> pd.DataFrame:
    compact = frame[["chapter", "stage", "sectors"]].copy()
    compact["available_items"] = frame.apply(
        lambda row: (
            f"{row['available_items_entry']}→{row['available_items_exit']}"
        ),
        axis=1,
    )
    for profile in ("rusher", "median", "explorer"):
        compact[profile] = frame.apply(
            lambda row: (
                f"STR {row[f'{profile}_strength_entry']}"
                f"→{row[f'{profile}_strength_exit']}, "
                f"DEX {row[f'{profile}_dexterity_entry']}"
                f"→{row[f'{profile}_dexterity_exit']}, "
                f"MANA {row[f'{profile}_max_mana_entry']}"
                f"→{row[f'{profile}_max_mana_exit']}, "
                f"HP {row[f'{profile}_max_hp_entry']}"
                f"→{row[f'{profile}_max_hp_exit']}"
            ),
            axis=1,
        )
    return compact


def _gap_label(gap: int) -> str:
    if gap > 0:
        return f"ahead {gap}"
    if gap < 0:
        return f"behind {-gap}"
    return "on curve"


def _requirement_profile(
    entry_stat: object,
    entry_gap: object,
    exit_stat: object,
    exit_gap: object,
    stage_status: object,
) -> str:
    entry = int(entry_stat)
    exit_value = int(exit_stat)
    entry_label = _gap_label(int(entry_gap))
    exit_label = _gap_label(int(exit_gap))
    if stage_status == "available_on_entry":
        status = "entry"
    elif stage_status == "unlocked_during_stage":
        status = "unlocks"
    else:
        status = "still ahead"
    return f"{entry} ({entry_label}) → {exit_value} ({exit_label}); {status}"


def _weapon_console_frame(frame: pd.DataFrame) -> pd.DataFrame:
    columns = [
        "chapter",
        "stage",
        "sector",
        "nearest_wp",
        "instance",
        "display_name",
        "weapon_type",
        "damage",
    ]
    compact = frame[columns].copy()
    compact["requirement"] = frame.apply(
        lambda row: (
            f"{row['required_value']} "
            f"{'STR' if row['required_stat'] == 'strength' else 'DEX'}"
        ),
        axis=1,
    )
    for profile in ("rusher", "median", "explorer"):
        compact[profile] = frame.apply(
            lambda row: _requirement_profile(
                row[f"{profile}_entry_stat"],
                row[f"{profile}_entry_gap"],
                row[f"{profile}_exit_stat"],
                row[f"{profile}_exit_gap"],
                row[f"{profile}_stage_status"],
            ),
            axis=1,
        )
    return compact


def _markdown_cell(column: str, value: object) -> str:
    if pd.isna(value):
        return ""
    if column in WHOLE_NUMBER_MARKDOWN_COLUMNS:
        return str(int(float(value)))
    return str(value).replace("|", "\\|").replace("\n", "<br>")


def _markdown_table(frame: pd.DataFrame) -> str:
    columns = [str(column) for column in frame.columns]
    header = "| " + " | ".join(columns) + " |"
    separator = "| " + " | ".join("---" for _ in columns) + " |"
    rows = [
        "| "
        + " | ".join(
            _markdown_cell(column, value) for column, value in zip(columns, row)
        )
        + " |"
        for row in frame.itertuples(index=False, name=None)
    ]
    return "\n".join((header, separator, *rows))


def _markdown_report(
    report: str,
    items: pd.DataFrame,
    progression: pd.DataFrame,
    weapons: pd.DataFrame,
) -> str:
    sections: list[str] = ["# TheReef balance report"]
    if report in ("items", "all"):
        body = "_No matching items._" if items.empty else _markdown_table(items)
        sections.append(f"## Permanent stat items\n\n{body}")
    if report in ("progression", "all"):
        compact = _progression_console_frame(progression)
        body = "_No progression sectors._" if compact.empty else _markdown_table(compact)
        sections.append(f"## Cumulative progression\n\n{body}")
    if report in ("weapons", "all"):
        compact = _weapon_console_frame(weapons)
        body = "_No placed weapons._" if compact.empty else _markdown_table(compact)
        sections.append(f"## Placed weapons\n\n{body}")
    return "\n\n".join(sections) + "\n"


def main(argv: list[str] | None = None) -> int:
    args = _parser().parse_args(argv)
    config = load_config(args.config)
    world = parse_zen(args.world)
    items = build_item_frame(world, config)
    progression = build_progression_frame(items, config)
    weapons = pd.DataFrame()
    if args.report in ("weapons", "all"):
        from .daedalus_items import load_weapon_definitions

        definitions = load_weapon_definitions(
            args.item_manifest, args.item_externals
        )
        weapons = build_weapon_frame(world, config, definitions, progression)

    if args.markdown:
        args.markdown.parent.mkdir(parents=True, exist_ok=True)
        args.markdown.write_text(
            _markdown_report(args.report, items, progression, weapons),
            encoding="utf-8",
        )
    else:
        if args.report in ("items", "all"):
            _print_frame("Permanent stat items", items)
        if args.report in ("progression", "all"):
            if args.report == "all":
                print()
            _print_frame("Cumulative progression", _progression_console_frame(progression))
        if args.report in ("weapons", "all"):
            if args.report == "all":
                print()
            _print_frame("Placed weapons", _weapon_console_frame(weapons))
    if args.csv:
        if args.report == "all":
            raise SystemExit(
                "--csv requires the items, progression, or weapons report"
            )
        selected = {
            "items": items,
            "progression": progression,
            "weapons": weapons,
        }[args.report]
        args.csv.parent.mkdir(parents=True, exist_ok=True)
        selected.to_csv(args.csv, index=False)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

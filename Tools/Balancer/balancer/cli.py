from __future__ import annotations

import argparse
from pathlib import Path

import pandas as pd

from .analysis import (
    build_armor_frame,
    build_combat_frame,
    build_item_frame,
    build_monster_frame,
    build_player_power_frame,
    build_progression_frame,
    build_resource_frame,
    build_player_survival_frame,
    build_weapon_frame,
)
from .config import load_config
from .npc_loot import add_lootable_npc_weapons, add_meatbug_loot
from .zen import parse_zen


TOOL_ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = TOOL_ROOT.parents[1]
DEFAULT_CONFIG = TOOL_ROOT / "config" / "reefcoast.toml"
DEFAULT_ITEM_MANIFEST = TOOL_ROOT / "config" / "item_sources.toml"
DEFAULT_ITEM_EXTERNALS = TOOL_ROOT / "config" / "item_external_symbols.toml"
DEFAULT_MONSTER_EXTERNALS = TOOL_ROOT / "config" / "monster_external_symbols.toml"
DEFAULT_CONTENT_ROOT = REPO_ROOT / "Gothic" / "_work" / "data" / "Scripts" / "Content"
DEFAULT_STARTUP = DEFAULT_CONTENT_ROOT / "Story" / "Startup.d"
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
ITEM_STAT_MARKDOWN_SECTIONS = (
    ("STR boosts", "strength"),
    ("DEX boosts", "dexterity"),
    ("MANA boosts", "max_mana"),
    ("HP boosts", "max_hp"),
    ("PROT boosts", "protection"),
)
ITEM_STAT_COLUMNS = tuple(stat for _, stat in ITEM_STAT_MARKDOWN_SECTIONS)
RESOURCE_REPORT_NOTE = (
    "Blank sector cells give stage totals. The bow is the strongest one usable "
    "at median stage exit. Coverage is local arrows divided by ordinary hits "
    "to clear shootable mobs. The 50% target rounds up to a whole arrow. "
    "Blocked mobs are shown separately. Healing sums nominal HP from placed consumables."
)


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description=(
            "Audit stat progression, placed weapons, and monster durability "
            "for TheReef."
        )
    )
    parser.add_argument(
        "report",
        nargs="?",
        choices=(
            "items",
            "progression",
            "weapons",
            "monsters",
            "combat",
            "power",
            "survival",
            "resources",
            "final-battle",
            "all",
        ),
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
    parser.add_argument("--content-root", type=Path, default=DEFAULT_CONTENT_ROOT)
    parser.add_argument("--startup", type=Path, default=DEFAULT_STARTUP)
    parser.add_argument(
        "--monster-externals",
        type=Path,
        default=DEFAULT_MONSTER_EXTERNALS,
        help="External symbols for the focused Mst_* Daedalus source slice.",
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
                f"→{row[f'{profile}_max_hp_exit']}, "
                f"PROT {row[f'{profile}_protection_entry']}"
                f"→{row[f'{profile}_protection_exit']}"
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


def _dual_requirement_profile(row: pd.Series, profile: str) -> str:
    primary_entry = int(row[f"{profile}_entry_stat"])
    primary_exit = int(row[f"{profile}_exit_stat"])
    dex_entry_gap = int(row[f"{profile}_dex_entry_gap"])
    dex_exit_gap = int(row[f"{profile}_dex_exit_gap"])
    required_dexterity = int(row["required_dexterity"])
    status = {
        "available_on_entry": "entry",
        "unlocked_during_stage": "unlocks",
        "ahead_after_stage": "still ahead",
    }[row[f"{profile}_stage_status"]]
    return (
        f"STR {primary_entry} ({_gap_label(int(row[f'{profile}_entry_gap']))}), "
        f"DEX {required_dexterity - dex_entry_gap} ({_gap_label(dex_entry_gap)}) → "
        f"STR {primary_exit} ({_gap_label(int(row[f'{profile}_exit_gap']))}), "
        f"DEX {required_dexterity - dex_exit_gap} ({_gap_label(dex_exit_gap)}); "
        f"{status}"
    )


def _weapon_console_frame(frame: pd.DataFrame) -> pd.DataFrame:
    columns = [
        "chapter",
        "stage",
        "sector",
        "nearest_wp",
        "source",
        "instance",
        "display_name",
        "weapon_type",
        "damage_type",
        "damage",
        "attacks_per_minute",
    ]
    compact = frame[columns].copy()
    compact["requirement"] = frame.apply(
        lambda row: (
            f"{row['required_value']} "
            f"{'STR' if row['required_stat'] == 'strength' else 'DEX'}"
            + (
                f" + {int(row['required_dexterity'])} DEX"
                if int(row.get('required_dexterity', 0)) > 0 else ""
            )
        ),
        axis=1,
    )
    for profile in ("rusher", "median", "explorer"):
        compact[profile] = frame.apply(
            lambda row: _dual_requirement_profile(row, profile)
            if int(row.get("required_dexterity", 0)) > 0 else _requirement_profile(
                row[f"{profile}_entry_stat"],
                row[f"{profile}_entry_gap"],
                row[f"{profile}_exit_stat"],
                row[f"{profile}_exit_gap"],
                row[f"{profile}_stage_status"],
            ),
            axis=1,
        )
    return compact


def _monster_console_frame(frame: pd.DataFrame) -> pd.DataFrame:
    compact = frame[
        [
            "instance",
            "display_name",
            "spawn_count",
            "strength",
            "hitpoints",
            "damage_type",
        ]
    ].copy()
    compact["resists"] = frame.apply(
        lambda row: (
            f"B {row['protection_blunt']}, E {row['protection_edge']}, "
            f"P {row['protection_point']}, FI {row['protection_fire']}, "
            f"FL {row['protection_fly']}, M {row['protection_magic']}"
        ),
        axis=1,
    )
    compact["mst"] = frame["source_mst"].map(lambda value: Path(value).name)
    return compact


def _hit_label(value: object) -> str:
    return "blocked" if pd.isna(value) else str(int(value))


def _combat_console_frame(frame: pd.DataFrame) -> pd.DataFrame:
    if frame.empty:
        return frame
    base = frame[
        ["monster", "monster_name", "hitpoints"]
    ].drop_duplicates("monster")
    compact = base.set_index("monster")
    for preset in frame["preset"].drop_duplicates():
        rows = frame[frame["preset"] == preset].set_index("monster")
        compact[str(preset)] = rows.apply(
            lambda row: (
                f"{_hit_label(row['normal_hits'])}/"
                f"{_hit_label(row['critical_hits'])}; "
                f"{row['expected_dps']:.1f} DPS"
            ),
            axis=1,
        )
    return compact.reset_index()


def _player_power_console_frame(frame: pd.DataFrame) -> pd.DataFrame:
    if frame.empty:
        return frame
    base = frame[
        ["chapter", "stage", "chapter_end", "profile"]
    ].drop_duplicates()
    compact = base.set_index(["chapter", "stage", "chapter_end", "profile"])
    for damage_type in ("melee", "point"):
        rows = frame[frame["damage_type"] == damage_type].set_index(
            ["chapter", "stage", "chapter_end", "profile"]
        )
        compact[damage_type] = rows.apply(
            lambda row: (
                f"{row['expected_dps']:.1f} DPS @ {row['attacks_per_minute']}/min; "
                f"{row['expected_power']:.1f} expected "
                f"[{row['normal_power']}/{row['critical_power']}] "
                f"{row['weapon_name']} ({row['weapon_damage']})"
            ),
            axis=1,
        )
    return compact.reset_index().fillna("-")


def _armor_console_frame(frame: pd.DataFrame) -> pd.DataFrame:
    if frame.empty:
        return frame
    return frame[
        [
            "chapter", "stage", "sector", "nearest_wp", "source",
            "instance", "display_name", "discovery_probability", "protection_blunt",
            "protection_edge", "protection_point", "protection_fire",
            "protection_magic",
        ]
    ]


def _survival_console_frame(frame: pd.DataFrame) -> pd.DataFrame:
    if frame.empty:
        return frame
    index = [
        "enemy", "enemy_name", "incoming_power", "damage_type", "chapter",
        "stage", "profile", "hitpoints", "permanent_protection",
    ]
    compact = frame[index].drop_duplicates().set_index(index)
    for armor_instance in frame["armor_instance"].drop_duplicates():
        rows = frame[frame["armor_instance"] == armor_instance].set_index(index)
        compact[str(armor_instance)] = rows.apply(
            lambda row: (
                ("blocked; " if pd.isna(row["hits_to_kill_player"]) else
                 f"{int(row['hits_to_kill_player'])} hits; ")
                + f"DEF {int(row['total_protection'])}; "
                + f"DMG {int(row['damage_per_hit'])}"
            ),
            axis=1,
        )
    return compact.reset_index().fillna("-")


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


def _item_markdown_body(items: pd.DataFrame) -> str:
    items = items.copy()
    for stat in ITEM_STAT_COLUMNS:
        if stat not in items.columns:
            items[stat] = 0
    sections: list[str] = []
    for title, stat in ITEM_STAT_MARKDOWN_SECTIONS:
        excluded_columns = {
            "distance_to_wp_m",
            *(column for column in ITEM_STAT_COLUMNS if column != stat),
        }
        matching = items.loc[
            items[stat] > 0,
            [column for column in items.columns if column not in excluded_columns],
        ]
        body = "_No matching items._" if matching.empty else _markdown_table(matching)
        sections.append(f"### {title}\n\n{body}")
    return "\n\n".join(sections)


def _weapon_markdown_body(weapons: pd.DataFrame) -> str:
    compact = _weapon_console_frame(weapons)
    if compact.empty:
        return "_No placed weapons._"

    sections: list[str] = []
    for weapon_type, matching in compact.groupby("weapon_type", sort=False):
        table = _markdown_table(matching.drop(columns="weapon_type"))
        sections.append(f"### {weapon_type}\n\n{table}")
    return "\n\n".join(sections)


def _final_battle_markdown_body(frame: pd.DataFrame) -> str:
    outgoing = frame[[
        "profile", "strength", "dexterity", "baron_hp", "attack_kind",
        "player_weapon", "player_normal_damage", "player_critical_damage",
        "hits_to_kill_baron_normal", "hits_to_kill_baron_critical",
        "expected_hits_to_kill_baron",
    ]].drop_duplicates()
    incoming = frame[[
        "scenario", "profile", "player_hp", "player_armor", "player_defense",
        "baron_critical_chance", "baron_normal_damage", "baron_critical_damage",
        "hits_to_kill_player_normal", "hits_to_kill_player_critical",
        "expected_hits_to_kill_player",
    ]].drop_duplicates()
    return (
        "### Player hits to kill Baron\n\n"
        "_Baron's protection is the same in both equipment scenarios._\n\n"
        + _markdown_table(outgoing.round(2))
        + "\n\n### Baron hits to kill player\n\n"
        "_Counts include the lethal hit._\n\n"
        + _markdown_table(incoming.round(2))
    )


def _markdown_report(
    report: str,
    items: pd.DataFrame,
    progression: pd.DataFrame,
    weapons: pd.DataFrame,
    monsters: pd.DataFrame,
    combat: pd.DataFrame,
    power: pd.DataFrame,
    armors: pd.DataFrame,
    survival: pd.DataFrame,
    final_battle: pd.DataFrame | None = None,
    resources: pd.DataFrame | None = None,
) -> str:
    sections: list[str] = ["# TheReef balance report"]
    if report in ("items", "all"):
        body = _item_markdown_body(items)
        sections.append(f"## Permanent stat items\n\n{body}")
    if report in ("progression", "all"):
        compact = _progression_console_frame(progression)
        body = "_No progression sectors._" if compact.empty else _markdown_table(compact)
        sections.append(f"## Cumulative progression\n\n{body}")
    if report in ("weapons", "all"):
        body = _weapon_markdown_body(weapons)
        sections.append(f"## Placed weapons\n\n{body}")
    if report in ("monsters", "all"):
        compact = _monster_console_frame(monsters)
        body = "_No monsters._" if compact.empty else _markdown_table(compact)
        sections.append(f"## Monster durability\n\n{body}")
    if report in ("combat", "all"):
        compact = _combat_console_frame(combat)
        body = "_No combat presets._" if compact.empty else _markdown_table(compact)
        sections.append(
            "## Hits to kill\n\n"
            "_Cells are normal/critical hits and expected DPS after protection; "
            "blocked means zero effective damage._\n\n"
            f"{body}"
        )
    if report in ("power", "all"):
        compact = _player_power_console_frame(power)
        body = "_No player power rows._" if compact.empty else _markdown_table(compact)
        sections.append(
            "## Player damage power\n\n"
            "_Cells lead with expected raw DPS at the configured critical chance; "
            "normal/critical power extremes are shown in brackets. "
            "DPS uses uninterrupted observed attacks per minute and ignores target protection._\n\n"
            f"{body}"
        )
    if report in ("survival", "all"):
        armor_body = (
            "_No placed armor._"
            if armors.empty
            else _markdown_table(_armor_console_frame(armors))
        )
        compact = _survival_console_frame(survival)
        survival_body = (
            "_No player survival rows._"
            if compact.empty
            else _markdown_table(compact)
        )
        sections.append(f"## Placed armor\n\n{armor_body}")
        sections.append(
            "## Enemy hits to kill player\n\n"
            "_Each armor cell shows hits to kill, total matching defense, and "
            "damage per hit. Permanent PROT is added to the equipped armor._\n\n"
            f"{survival_body}"
        )
    if report in ("resources", "all") and resources is not None:
        sections.append(
            f"## Arrows and healing by stage and sector\n\n_{RESOURCE_REPORT_NOTE}_\n\n"
            + _markdown_table(resources)
        )
    if report in ("final-battle", "all") and final_battle is not None:
        sections.append(
            "## Final Baron duel\n\n"
            "_Solo duel, full player HP; Baron at full / 75% HP (greedy Rigger branch). "
            "Weapons maximize expected DPS after protection; armor follows configured discovery probabilities. "
            "Expected hits include critical chance; blank counts mean blocked. "
            "The outro equips the crossbow when MIS_Crossbow_status != MIS_FAILED._\n\n"
            + _final_battle_markdown_body(final_battle)
        )
    return "\n\n".join(sections) + "\n"


def main(argv: list[str] | None = None) -> int:
    args = _parser().parse_args(argv)
    config = load_config(args.config)
    world = parse_zen(args.world)
    world = add_lootable_npc_weapons(world, args.content_root, config.lootable_npcs)
    world = add_meatbug_loot(world, args.content_root)
    items = build_item_frame(world, config)
    progression = build_progression_frame(items, config)
    weapons = pd.DataFrame()
    armors = pd.DataFrame()
    if args.report in ("weapons", "power", "survival", "resources", "final-battle", "all"):
        from .daedalus_items import load_item_definitions

        definitions, armor_definitions = load_item_definitions(
            args.item_manifest, args.item_externals
        )
        if args.report in ("weapons", "power", "resources", "final-battle", "all"):
            weapons = build_weapon_frame(world, config, definitions, progression)
        if args.report in ("survival", "final-battle", "all"):
            armors = build_armor_frame(world, config, armor_definitions)
    monsters = pd.DataFrame()
    combat = pd.DataFrame()
    if args.report in ("monsters", "combat", "survival", "resources", "all"):
        from .daedalus_monsters import load_monster_definitions

        monster_definitions = load_monster_definitions(
            args.content_root,
            args.startup,
            args.monster_externals,
        )
        monsters = build_monster_frame(monster_definitions)
    if args.report in ("combat", "all"):
        combat = build_combat_frame(
            monsters, config.combat_presets,
            config.melee_critical_chance, config.ranged_critical_chance,
        )
    power = pd.DataFrame()
    if args.report in ("power", "all"):
        power = build_player_power_frame(
            progression,
            weapons,
            melee_critical_chance=config.melee_critical_chance,
            ranged_critical_chance=config.ranged_critical_chance,
        )
    survival = pd.DataFrame()
    if args.report in ("survival", "all"):
        survival = build_player_survival_frame(progression, armors, monsters)

    resources = pd.DataFrame()
    if args.report in ("resources", "all"):
        from .daedalus_items import load_healing_definitions
        from .daedalus_monsters import load_monster_spawn_points

        healing = load_healing_definitions(
            args.item_manifest, args.item_externals,
            {obj.instance for obj in world.objects if obj.source in ("world", "container")},
        )
        spawns = load_monster_spawn_points(args.content_root, args.startup)
        resources = build_resource_frame(
            world, config, progression, weapons, healing, monster_definitions, spawns,
        )

    final_battle = pd.DataFrame()
    if args.report in ("final-battle", "all"):
        from .final_battle import load_baron, build_final_battle_frame

        baron = load_baron(args.content_root, args.item_manifest, args.item_externals)
        final_battle = build_final_battle_frame(
            progression, weapons, definitions, armor_definitions, armors, config, baron,
        )

    if args.markdown:
        args.markdown.parent.mkdir(parents=True, exist_ok=True)
        args.markdown.write_text(
            _markdown_report(
                args.report,
                items,
                progression,
                weapons,
                monsters,
                combat,
                power,
                armors,
                survival,
                final_battle,
                resources,
            ),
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
        if args.report in ("monsters", "all"):
            if args.report == "all":
                print()
            _print_frame("Monster durability", _monster_console_frame(monsters))
        if args.report in ("combat", "all"):
            if args.report == "all":
                print()
            _print_frame(
                "Hits to kill (normal/critical)",
                _combat_console_frame(combat),
            )
        if args.report in ("power", "all"):
            if args.report == "all":
                print()
            _print_frame(
                "Player damage power (expected [normal/critical])",
                _player_power_console_frame(power),
            )
        if args.report in ("survival", "all"):
            if args.report == "all":
                print()
            _print_frame("Placed armor", _armor_console_frame(armors))
            print()
            _print_frame(
                "Enemy hits to kill player",
                _survival_console_frame(survival),
            )
        if args.report in ("resources", "all"):
            if args.report == "all":
                print()
            _print_frame("Arrows and healing by stage and sector", resources)
            print(RESOURCE_REPORT_NOTE)
        if args.report in ("final-battle", "all"):
            _print_frame("Final Baron duel", final_battle)
    if args.csv:
        if args.report == "all":
            raise SystemExit(
                "--csv requires one concrete report"
            )
        selected = {
            "items": items,
            "progression": progression,
            "weapons": weapons,
            "monsters": monsters,
            "combat": combat,
            "power": power,
            "survival": survival,
            "resources": resources,
            "final-battle": final_battle,
        }[args.report]
        args.csv.parent.mkdir(parents=True, exist_ok=True)
        selected.to_csv(args.csv, index=False)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

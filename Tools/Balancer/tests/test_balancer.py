from __future__ import annotations

from pathlib import Path
import sys
import unittest

import pandas as pd


TOOL_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL_ROOT))

from balancer.analysis import (
    build_combat_frame,
    build_item_frame,
    build_monster_frame,
    build_player_power_frame,
    build_progression_frame,
    build_weapon_frame,
)
from balancer.cli import _item_markdown_body, _markdown_table, main
from balancer.config import BalanceConfig
from balancer.config import load_config
from balancer.models import (
    CombatPreset,
    ItemDefinition,
    MonsterDefinition,
    SectorDefinition,
    StageDefinition,
    WeaponDefinition,
    WorldObject,
    ZenWorld,
)
from balancer.zen import parse_zen


def config() -> BalanceConfig:
    return BalanceConfig(
        items={
            "ITFOSTRS": ItemDefinition(
                instance="ITFOSTRS",
                category="herb_s",
                discovery_probability=1.0,
                boosts={
                    "strength": 1,
                    "dexterity": 0,
                    "max_mana": 0,
                    "max_hp": 0,
                },
            ),
            "ITFOMANAS": ItemDefinition(
                instance="ITFOMANAS",
                category="herb_s",
                discovery_probability=0.5,
                boosts={
                    "strength": 0,
                    "dexterity": 0,
                    "max_mana": 2,
                    "max_hp": 0,
                },
            ),
            "SIGNET_RING": ItemDefinition(
                instance="SIGNET_RING",
                category="equipment",
                discovery_probability=1.0,
                boosts={
                    "strength": 3,
                    "dexterity": 0,
                    "max_mana": 0,
                    "max_hp": 0,
                },
            ),
        },
        sectors=(
            SectorDefinition("road", 1, 10, ("ROAD_ANCHOR",)),
            SectorDefinition("camp", 2, 20, ("CAMP_ANCHOR",)),
        ),
        baseline={"strength": 20, "dexterity": 20, "max_mana": 20, "max_hp": 60},
    )


class BalancerTests(unittest.TestCase):
    def setUp(self) -> None:
        self.zen_path = Path(__file__).resolve().parent / "fixtures" / "TEST.ZEN"

    def test_parser_extracts_world_and_container_items(self) -> None:
        world = parse_zen(self.zen_path)

        self.assertEqual(len(world.waypoints), 2)
        self.assertEqual(
            [obj.instance for obj in world.objects],
            ["ITFOSTRS", "SIGNET_RING", "ITFOMANAS", "ITFOMANAS", "ITFOMANAS"],
        )
        self.assertEqual(world.objects[1].source, "container")
        self.assertEqual(world.objects[2].position, (99.0, 0.0, 0.0))

    def test_items_are_assigned_to_nearest_waypoint_and_anchor(self) -> None:
        frame = build_item_frame(parse_zen(self.zen_path), config())

        self.assertIsInstance(frame, pd.DataFrame)
        road = frame[frame["instance"] == "ITFOSTRS"].iloc[0]
        ring = frame[frame["instance"] == "SIGNET_RING"].iloc[0]
        self.assertEqual((road["nearest_wp"], road["sector"]), ("ROAD_ANCHOR", "road"))
        self.assertEqual((ring["nearest_wp"], ring["sector"]), ("CAMP_ANCHOR", "camp"))

    def test_progression_quantiles_are_exact_and_cumulative(self) -> None:
        items = build_item_frame(parse_zen(self.zen_path), config())
        progression = build_progression_frame(items, config())

        road = progression.iloc[0]
        camp = progression.iloc[1]
        self.assertEqual(road["median_strength_entry"], 20)
        self.assertEqual(road["median_strength_exit"], 21)
        self.assertEqual(camp["median_strength_entry"], 21)
        self.assertEqual(camp["median_strength_exit"], 24)
        # Three independent +2 mana finds at p=.5 produce 2/2/4 at q25/q50/q75.
        self.assertEqual(camp["rusher_max_mana_exit_gain"], 2)
        self.assertEqual(camp["median_max_mana_exit_gain"], 2)
        self.assertEqual(camp["explorer_max_mana_exit_gain"], 4)

    def test_sectors_in_one_stage_do_not_imply_an_order(self) -> None:
        base = config()
        grouped = BalanceConfig(
            items=base.items,
            sectors=(
                SectorDefinition(
                    "road", 1, 10, ("ROAD_ANCHOR",), stage="planks"
                ),
                SectorDefinition(
                    "camp", 1, 20, ("CAMP_ANCHOR",), stage="planks"
                ),
            ),
            baseline=base.baseline,
            stages=(StageDefinition("planks", 1, 10),),
        )

        items = build_item_frame(parse_zen(self.zen_path), grouped)
        progression = build_progression_frame(items, grouped)

        self.assertEqual(set(items["stage"]), {"planks"})
        self.assertEqual(len(progression), 1)
        stage = progression.iloc[0]
        self.assertEqual(stage["median_strength_entry"], 20)
        self.assertEqual(stage["median_strength_exit"], 24)
        self.assertEqual(stage["sectors"], "road, camp")

    def test_weapon_requirement_gaps_use_stage_entry_and_exit(self) -> None:
        parsed = parse_zen(self.zen_path)
        world = ZenWorld(
            path=parsed.path,
            objects=parsed.objects
            + (
                WorldObject(
                    "weapon:1", "TEST_SWORD", (5.0, 0.0, 0.0), "world"
                ),
                WorldObject(
                    "weapon:2", "TEST_BOW", (95.0, 0.0, 0.0), "world"
                ),
                WorldObject(
                    "weapon:3", "TEST_MACE", (95.0, 0.0, 0.0), "container"
                ),
            ),
            waypoints=parsed.waypoints,
        )
        definitions = {
            "TEST_SWORD": WeaponDefinition(
                "TEST_SWORD", "Sword", "one_handed_sword", 30, "strength", 23
            ),
            "TEST_BOW": WeaponDefinition(
                "TEST_BOW", "Bow", "bow", 25, "dexterity", 20
            ),
            "TEST_MACE": WeaponDefinition(
                "TEST_MACE", "Mace", "one_handed_axe", 20, "strength", 20
            ),
        }
        progression = build_progression_frame(
            build_item_frame(world, config()), config()
        )

        weapons = build_weapon_frame(world, config(), definitions, progression)
        sword = weapons[weapons["instance"] == "TEST_SWORD"].iloc[0]
        bow = weapons[weapons["instance"] == "TEST_BOW"].iloc[0]
        mace = weapons[weapons["instance"] == "TEST_MACE"].iloc[0]

        self.assertEqual(
            (
                sword["rusher_entry_stat"],
                sword["rusher_entry_gap"],
                sword["rusher_exit_stat"],
                sword["rusher_exit_gap"],
                sword["rusher_stage_status"],
            ),
            (20, 3, 21, 2, "ahead_after_stage"),
        )
        self.assertEqual(
            (
                bow["median_entry_gap"],
                bow["median_exit_gap"],
                bow["median_stage_status"],
            ),
            (0, 0, "available_on_entry"),
        )
        self.assertEqual(
            (
                mace["explorer_entry_gap"],
                mace["explorer_exit_gap"],
                mace["explorer_stage_status"],
            ),
            (-1, -4, "available_on_entry"),
        )
        self.assertEqual(mace["source"], "container")

    def test_missing_anchor_fails_loudly(self) -> None:
        broken = BalanceConfig(
            items=config().items,
            sectors=(SectorDefinition("missing", 1, 10, ("NO_SUCH_WP",)),),
            baseline=config().baseline,
        )
        with self.assertRaisesRegex(ValueError, "NO_SUCH_WP"):
            build_item_frame(parse_zen(self.zen_path), broken)

    def test_combat_hits_apply_resistance_and_critical_weapon_damage(self) -> None:
        monsters = build_monster_frame(
            {
                "HARPIE": MonsterDefinition(
                    "HARPIE",
                    "Гарпия",
                    "MST_Harpie.d",
                    3,
                    85,
                    200,
                    50,
                    30,
                    10,
                    0,
                    0,
                    50,
                )
            }
        )
        combat = build_combat_frame(
            monsters,
            (
                CombatPreset(
                    "late_edge",
                    "edge",
                    strength=40,
                    weapon_damage=55,
                ),
                CombatPreset(
                    "late_bow",
                    "point",
                    strength=0,
                    weapon_damage=68,
                    ranged=True,
                ),
            ),
        )

        edge = combat[combat["preset"] == "late_edge"].iloc[0]
        bow = combat[combat["preset"] == "late_bow"].iloc[0]
        self.assertEqual(
            (
                edge["normal_power"],
                edge["normal_damage"],
                edge["normal_hits"],
                edge["critical_power"],
                edge["critical_damage"],
                edge["critical_hits"],
            ),
            (95, 65, 4, 150, 120, 2),
        )
        self.assertEqual(
            (
                bow["normal_power"],
                bow["normal_hits"],
                bow["critical_power"],
                bow["critical_hits"],
            ),
            (68, 4, 136, 2),
        )

    def test_player_power_uses_best_stat_usable_weapon(self) -> None:
        progression = pd.DataFrame(
            [
                {
                    "chapter": 1,
                    "stage": "road",
                    "stage_order": 10,
                    "median_strength_exit": 24,
                    "median_dexterity_exit": 20,
                    "rusher_strength_exit": 20,
                    "rusher_dexterity_exit": 20,
                    "explorer_strength_exit": 30,
                    "explorer_dexterity_exit": 25,
                }
            ]
        )
        weapons = pd.DataFrame(
            [
                {
                    "instance": "SWORD",
                    "display_name": "Sword",
                    "damage_type": "edge",
                    "damage": 40,
                    "required_value": 24,
                    "stage_order": 10,
                },
                {
                    "instance": "BIG_SWORD",
                    "display_name": "Big Sword",
                    "damage_type": "edge",
                    "damage": 55,
                    "required_value": 30,
                    "stage_order": 10,
                },
            ]
        )

        power = build_player_power_frame(progression, weapons)
        median = power[
            (power["profile"] == "median")
            & (power["damage_type"] == "edge")
        ].iloc[0]
        explorer = power[
            (power["profile"] == "explorer")
            & (power["damage_type"] == "edge")
        ].iloc[0]
        self.assertEqual(
            (
                median["weapon_instance"],
                median["normal_power"],
                median["expected_power"],
            ),
            ("SWORD", 64, 68.0),
        )
        self.assertEqual(
            (
                explorer["weapon_instance"],
                explorer["expected_power"],
                explorer["critical_power"],
            ),
            ("BIG_SWORD", 90.5, 140),
        )


class ReefCoastRegressionTests(unittest.TestCase):
    def _repo_inputs(self) -> tuple[Path, Path, Path, Path]:
        repo_root = TOOL_ROOT.parents[1]
        return (
            repo_root
            / "Gothic"
            / "_work"
            / "data"
            / "Worlds"
            / "TheReef"
            / "REEFCOAST_UC.ZEN",
            TOOL_ROOT / "config" / "reefcoast.toml",
            TOOL_ROOT / "config" / "item_sources.toml",
            TOOL_ROOT / "config" / "item_external_symbols.toml",
        )

    def test_current_permanent_items_obey_registry_and_sector_invariants(self) -> None:
        world_path, config_path, _, _ = self._repo_inputs()
        world = parse_zen(world_path)
        reef_config = load_config(config_path)
        items = build_item_frame(world, reef_config)

        self.assertFalse(items.empty)
        self.assertTrue(items["object_id"].is_unique)
        self.assertLessEqual(len(items), len(world.objects))
        self.assertTrue(
            set(items["instance"]).issubset(set(reef_config.items))
        )
        self.assertTrue(
            set(items["sector"]).issubset(
                {sector.name for sector in reef_config.sectors}
            )
        )
        self.assertEqual(
            [sector.order for sector in reef_config.sectors],
            sorted({sector.order for sector in reef_config.sectors}),
        )

    def test_current_weapon_sources_materialize_live_item_fields(self) -> None:
        from balancer.daedalus_items import load_weapon_definitions

        _, _, manifest_path, externals_path = self._repo_inputs()
        definitions = load_weapon_definitions(manifest_path, externals_path)

        sword = definitions["ITMW_1H_SWORD_LONG_01"]
        bow = definitions["ITRW_BOW_SMALL_05"]
        crossbow = definitions["ITRW_CROSSBOW_BARON"]
        self.assertEqual(sword.required_stat, "strength")
        self.assertEqual(bow.required_stat, "dexterity")
        self.assertEqual(crossbow.required_stat, "dexterity")
        self.assertGreater(sword.damage, 0)
        self.assertGreater(bow.required_value, 0)
        self.assertGreater(crossbow.damage, 0)

    def test_current_world_builds_a_complete_weapon_report(self) -> None:
        from balancer.daedalus_items import load_weapon_definitions

        world_path, config_path, manifest_path, externals_path = self._repo_inputs()
        world = parse_zen(world_path)
        reef_config = load_config(config_path)
        progression = build_progression_frame(
            build_item_frame(world, reef_config), reef_config
        )
        weapons = build_weapon_frame(
            world,
            reef_config,
            load_weapon_definitions(manifest_path, externals_path),
            progression,
        )

        self.assertFalse(weapons.empty)
        self.assertFalse(weapons.isna().any().any())
        self.assertTrue(
            set(weapons["required_stat"]).issubset({"strength", "dexterity"})
        )
        self.assertTrue(
            set(weapons["rusher_stage_status"]).issubset(
                {
                    "available_on_entry",
                    "unlocked_during_stage",
                    "ahead_after_stage",
                }
            )
        )

    def test_startup_monsters_materialize_live_hp_and_resists(self) -> None:
        from balancer.daedalus_monsters import load_monster_definitions

        repo_root = TOOL_ROOT.parents[1]
        content_root = (
            repo_root / "Gothic" / "_work" / "data" / "Scripts" / "Content"
        )
        definitions = load_monster_definitions(
            content_root,
            content_root / "Story" / "Startup.d",
            TOOL_ROOT / "config" / "monster_external_symbols.toml",
        )

        harpie = definitions["HARPIE"]
        black_gobbo = definitions["BLACKGOBBOMACE"]
        self.assertEqual(
            (
                harpie.display_name,
                harpie.spawn_count,
                harpie.hitpoints,
                harpie.protection_blunt,
                harpie.protection_edge,
                harpie.protection_point,
            ),
            ("Гарпия", 3, 200, 50, 30, 10),
        )
        self.assertEqual(
            (
                black_gobbo.spawn_count,
                black_gobbo.strength,
                black_gobbo.hitpoints,
            ),
            (4, 55, 80),
        )
    def test_herb_registry_has_no_large_boosts(self) -> None:
        reef_config = load_config(TOOL_ROOT / "config" / "reefcoast.toml")
        herbs = [
            item for item in reef_config.items.values() if item.category.startswith("herb_")
        ]

        self.assertEqual(len(herbs), 6)
        self.assertLessEqual(max(item.boosts["strength"] for item in herbs), 2)
        self.assertLessEqual(max(item.boosts["dexterity"] for item in herbs), 2)
        self.assertLessEqual(max(item.boosts["max_mana"] for item in herbs), 3)

    def test_markdown_mode_writes_report_instead_of_console(self) -> None:
        from contextlib import redirect_stdout
        from io import StringIO

        repo_root = TOOL_ROOT.parents[1]
        report_path = TOOL_ROOT / "tests" / "tmp-markdown-progression.md"
        try:
            stdout = StringIO()
            with redirect_stdout(stdout):
                result = main(
                    [
                        "progression",
                        "--world",
                        str(
                            repo_root
                            / "Gothic"
                            / "_work"
                            / "data"
                            / "Worlds"
                            / "TheReef"
                            / "REEFCOAST_UC.ZEN"
                        ),
                        "--config",
                        str(TOOL_ROOT / "config" / "reefcoast.toml"),
                        "--md",
                        str(report_path),
                    ]
                )

            self.assertEqual(result, 0)
            self.assertEqual(stdout.getvalue(), "")
            markdown = report_path.read_text(encoding="utf-8")
            self.assertIn("# TheReef balance report", markdown)
            self.assertIn("## Cumulative progression", markdown)
            self.assertNotIn("## Permanent stat items", markdown)
            self.assertIn(
                "| chapter | stage | sectors | available_items |", markdown
            )
        finally:
            report_path.unlink(missing_ok=True)

    def test_item_markdown_groups_items_by_boosted_stat(self) -> None:
        items = pd.DataFrame(
            [
                {
                    "instance": "STR_POTION",
                    "distance_to_wp_m": 1.5,
                    "strength": 3,
                    "dexterity": 0,
                    "max_mana": 0,
                    "max_hp": 0,
                },
                {
                    "instance": "MIXED_POTION",
                    "distance_to_wp_m": 2.5,
                    "strength": 1,
                    "dexterity": 0,
                    "max_mana": 2,
                    "max_hp": 0,
                },
                {
                    "instance": "HP_POTION",
                    "distance_to_wp_m": 3.5,
                    "strength": 0,
                    "dexterity": 0,
                    "max_mana": 0,
                    "max_hp": 5,
                },
            ]
        )

        markdown = _item_markdown_body(items)

        self.assertLess(
            markdown.index("### STR boosts"), markdown.index("### DEX boosts")
        )
        self.assertLess(
            markdown.index("### DEX boosts"), markdown.index("### MANA boosts")
        )
        self.assertLess(
            markdown.index("### MANA boosts"), markdown.index("### HP boosts")
        )
        str_table, remainder = markdown.split("### DEX boosts", maxsplit=1)
        _, mana_and_hp = remainder.split("### MANA boosts", maxsplit=1)
        mana_table, hp_table = mana_and_hp.split("### HP boosts", maxsplit=1)
        self.assertIn("STR_POTION", str_table)
        self.assertIn("MIXED_POTION", str_table)
        self.assertNotIn("HP_POTION", str_table)
        self.assertIn("| instance | strength |", str_table)
        self.assertNotIn("dexterity", str_table)
        self.assertNotIn("max_mana", str_table)
        self.assertNotIn("max_hp", str_table)
        self.assertNotIn("distance_to_wp_m", markdown)
        self.assertIn("_No matching items._", remainder)
        self.assertIn("MIXED_POTION", mana_table)
        self.assertNotIn("STR_POTION", mana_table)
        self.assertIn("| instance | max_mana |", mana_table)
        self.assertNotIn("strength", mana_table)
        self.assertIn("HP_POTION", hp_table)
        self.assertIn("| instance | max_hp |", hp_table)

    def test_weapon_markdown_uses_compact_gap_columns(self) -> None:
        from contextlib import redirect_stdout
        from io import StringIO

        world_path, config_path, manifest_path, externals_path = self._repo_inputs()
        report_path = TOOL_ROOT / "tests" / "tmp-markdown-weapons.md"
        try:
            stdout = StringIO()
            with redirect_stdout(stdout):
                result = main(
                    [
                        "weapons",
                        "--world",
                        str(world_path),
                        "--config",
                        str(config_path),
                        "--item-manifest",
                        str(manifest_path),
                        "--item-externals",
                        str(externals_path),
                        "--md",
                        str(report_path),
                    ]
                )

            self.assertEqual(result, 0)
            self.assertEqual(stdout.getvalue(), "")
            markdown = report_path.read_text(encoding="utf-8")
            self.assertIn("## Placed weapons", markdown)
            self.assertNotIn("## Permanent stat items", markdown)
            self.assertIn("| requirement | rusher | median | explorer |", markdown)
        finally:
            report_path.unlink(missing_ok=True)

    def test_markdown_truncates_coordinates_and_distances_only(self) -> None:
        frame = pd.DataFrame(
            [
                {
                    "x": 19133.2129,
                    "y": -288.831116,
                    "z": 9458.59082,
                    "distance_to_wp_m": 3.7082,
                    "distance_to_anchor_m": 11.461,
                    "discovery_probability": 0.4,
                }
            ]
        )

        markdown = _markdown_table(frame)

        self.assertIn("| 19133 | -288 | 9458 | 3 | 11 | 0.4 |", markdown)
        self.assertNotIn("19133.2129", markdown)


if __name__ == "__main__":
    unittest.main()

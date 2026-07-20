from __future__ import annotations

from pathlib import Path
import sys
import unittest

import pandas as pd


TOOL_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOL_ROOT))

from balancer.analysis import build_item_frame, build_progression_frame
from balancer.cli import _markdown_table, main
from balancer.config import BalanceConfig
from balancer.config import load_config
from balancer.models import ItemDefinition, SectorDefinition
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
        self.assertEqual(road["median_strength"], 21)
        self.assertEqual(camp["median_strength"], 24)
        # Three independent +2 mana finds at p=.5 produce 2/2/4 at q25/q50/q75.
        self.assertEqual(camp["rusher_max_mana_gain"], 2)
        self.assertEqual(camp["median_max_mana_gain"], 2)
        self.assertEqual(camp["explorer_max_mana_gain"], 4)

    def test_missing_anchor_fails_loudly(self) -> None:
        broken = BalanceConfig(
            items=config().items,
            sectors=(SectorDefinition("missing", 1, 10, ("NO_SUCH_WP",)),),
            baseline=config().baseline,
        )
        with self.assertRaisesRegex(ValueError, "NO_SUCH_WP"):
            build_item_frame(parse_zen(self.zen_path), broken)


class ReefCoastRegressionTests(unittest.TestCase):
    def test_current_permanent_item_inventory_and_sector_order(self) -> None:
        repo_root = TOOL_ROOT.parents[1]
        world = parse_zen(
            repo_root
            / "Gothic"
            / "_work"
            / "data"
            / "Worlds"
            / "TheReef"
            / "REEFCOAST_UC.ZEN"
        )
        reef_config = load_config(TOOL_ROOT / "config" / "reefcoast.toml")
        items = build_item_frame(world, reef_config)

        self.assertEqual(
            items["instance"].value_counts().to_dict(),
            {
                "ITFOMANAS": 5,
                "ITFOSTRS": 4,
                "ITFO_POTION_MANA_PERMA_02": 2,
                "ITFODEXM": 1,
                "ITFOMANAM": 1,
                "ITFOSTRM": 1,
                "ITFO_POTION_HEALTH_PERMA_01": 1,
                "SIGNET_RING": 1,
            },
        )
        self.assertEqual(
            [sector.name for sector in reef_config.sectors],
            ["road", "cape", "forest", "detour", "camp", "hermit", "fort"],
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
            self.assertIn("| chapter | sector | available_items |", markdown)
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

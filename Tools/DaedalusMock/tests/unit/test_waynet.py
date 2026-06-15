import json
from pathlib import Path

import pytest

from daedalus_mock.parser import parse_document
from daedalus_mock.source_loader import load_manifest
from daedalus_mock.waynet import (
    MissingWaypointError,
    Waynet,
    WaynetFormatError,
    audit_missing_waypoints,
)


def _write_waynet(path: Path, data: object) -> Path:
    path.write_text(json.dumps(data), encoding="utf-8")
    return path


def _write_zen(path: Path, waynet: str) -> Path:
    path.write_text(
        "\n".join(
            (
                "ZenGin Archive",
                "ver 1",
                "zCArchiverGeneric",
                "ASCII",
                "saveGame 0",
                "date 14.6.2026 12:00:00",
                "user test",
                "END",
                "objects 8",
                "END",
                "[WayNet % 0 0]",
                "    [% zCWayNet 0 1]",
                waynet,
                "    []",
                "[]",
            )
        ),
        encoding="cp1251",
    )
    return path


def test_load_zen_resolves_waypoint_objects_and_edges(tmp_path: Path) -> None:
    path = _write_zen(
        tmp_path / "TESTWORLD_UC.ZEN",
        """
        numWaypoints=int:1
        [waypoint0 zCWaypoint 0 10]
            wpName=string:START
            position=vec3:1 2 3
        []
        numWays=int:2
        [wayl0 § 0 10]
        [wayr0 zCWaypoint 0 11]
            wpName=string:MIDDLE
            position=vec3:4.5 5 6
        []
        [wayl1 § 0 11]
        [wayr1 zCWaypoint 0 12]
            wpName=string:END
            position=vec3:-1 0 8
        []
        """.strip(),
    )

    waynet = Waynet.load_zen(path)

    assert len(waynet) == 3
    assert waynet.position("start") == (1.0, 2.0, 3.0)
    assert waynet.position("MIDDLE") == (4.5, 5.0, 6.0)
    assert waynet.edges == (("START", "MIDDLE"), ("MIDDLE", "END"))


def test_load_zen_reads_script_trigger_after_nested_objects(
    tmp_path: Path,
) -> None:
    path = _write_zen(
        tmp_path / "TESTWORLD_UC.ZEN",
        """
        numWaypoints=int:1
        [waypoint0 zCWaypoint 0 10]
            wpName=string:START
            position=vec3:1 2 3
        []
        numWays=int:0
        [% oCTriggerScript:zCTrigger:zCVob 24577 20]
            bbox3DWS=rawFloat:0 1 2 10 11 12
            vobName=string:TRIGGER_TEST
            [visual % 0 0]
            []
            [ai % 0 0]
            []
            filterFlags=raw:30
            numCanBeActivated=int:2
            scriptFunc=string:TRIGGER_TEST_FUNC
        []
        """.strip(),
    )

    waynet = Waynet.load_zen(path)

    assert len(waynet.triggers) == 1
    trigger = waynet.triggers[0]
    assert trigger.name == "TRIGGER_TEST"
    assert trigger.minimum == (0.0, 1.0, 2.0)
    assert trigger.maximum == (10.0, 11.0, 12.0)
    assert trigger.script_function == "TRIGGER_TEST_FUNC"
    assert trigger.react_to_pc
    assert trigger.react_to_npc
    assert trigger.max_activations == 2


def test_load_zen_rejects_undefined_waypoint_reference(tmp_path: Path) -> None:
    path = _write_zen(
        tmp_path / "BROKEN_UC.ZEN",
        """
        numWaypoints=int:1
        [waypoint0 zCWaypoint 0 10]
            wpName=string:START
            position=vec3:1 2 3
        []
        numWays=int:1
        [wayl0 § 0 10]
        [wayr0 § 0 99]
        """.strip(),
    )

    with pytest.raises(
        WaynetFormatError, match="undefined waypoint object 99"
    ):
        Waynet.load_zen(path)


def test_load_zen_rejects_malformed_waypoint_position(tmp_path: Path) -> None:
    path = _write_zen(
        tmp_path / "BROKEN_UC.ZEN",
        """
        numWaypoints=int:1
        [waypoint0 zCWaypoint 0 10]
            wpName=string:START
            position=vec3:1 2
        []
        numWays=int:0
        """.strip(),
    )

    with pytest.raises(WaynetFormatError, match="invalid name or position"):
        Waynet.load_zen(path)


def test_loads_case_insensitive_waypoints_and_calculates_distance(
    tmp_path: Path,
) -> None:
    path = _write_waynet(
        tmp_path / "waynet.json",
        {
            "waypoints": {
                "Start": {"position": [0, 0, 0]},
                "END": {"position": [3, 4, 0]},
            },
            "edges": [["start", "end"]],
        },
    )

    waynet = Waynet.load(path)

    assert waynet["START"].name == "Start"
    assert waynet.position("end") == (3.0, 4.0, 0.0)
    assert waynet.distance("start", "END") == 5.0
    assert waynet.edges == (("Start", "END"),)


def test_missing_waypoint_raises_clear_error(tmp_path: Path) -> None:
    waynet = Waynet.load(
        _write_waynet(
            tmp_path / "waynet.json",
            {"waypoints": {"Known": {"position": [0, 0, 0]}}, "edges": []},
        )
    )

    with pytest.raises(MissingWaypointError, match="MISSING"):
        waynet.position("MISSING")


@pytest.mark.parametrize(
    "data",
    [
        {
            "waypoints": {
                "Same": {"position": [0, 0, 0]},
                "same": {"position": [1, 0, 0]},
            },
            "edges": [],
        },
        {
            "waypoints": {"Known": {"position": [0, 0]}},
            "edges": [],
        },
        {
            "waypoints": {"Known": {"position": [0, 0, 0]}},
            "edges": [["Known", "Missing"]],
        },
    ],
)
def test_rejects_invalid_waynet_json(tmp_path: Path, data: object) -> None:
    path = _write_waynet(tmp_path / "invalid.json", data)

    with pytest.raises(WaynetFormatError):
        Waynet.load(path)


def test_loads_current_uncompiled_world_waynets() -> None:
    repo_dir = Path(__file__).parents[4]
    world_dir = repo_dir / "Gothic" / "_work" / "data" / "Worlds" / "TheReef"

    intro = Waynet.load_zen(world_dir / "REEFINTRO_UC.ZEN")
    coast = Waynet.load_zen(world_dir / "REEFCOAST_UC.ZEN")

    assert len(intro) == 38
    assert len(intro.edges) == 41
    assert len(coast) == 380
    assert len(coast.edges) == 271
    assert "ROAD_ROCKSLIDE_BARON" in coast
    assert coast.position("FP_ROAM_HUNT_MOLERAT1") == (
        -12467.5762,
        3704.8877,
        5319.81055,
    )


def test_live_waynets_report_missing_literal_locations_in_mvp_manifest() -> None:
    project_dir = Path(__file__).parents[2]
    world_dir = (
        Path(__file__).parents[4]
        / "Gothic"
        / "_work"
        / "data"
        / "Worlds"
        / "TheReef"
    )
    corpus = load_manifest(project_dir / "config" / "thereef_mvp.toml")
    modules = [parse_document(document) for document in corpus.documents]
    waynets = (
        Waynet.load_zen(world_dir / "REEFINTRO_UC.ZEN"),
        Waynet.load_zen(world_dir / "REEFCOAST_UC.ZEN"),
    )

    assert audit_missing_waypoints(modules, waynets) == (
        "BRIDGE_WAIT_BARON",
        "DETOUR_CAMP_BARON",
        "DETOUR_CAMP_RIGGER",
        "DETOUR_SHIP_OBSERVE_RIGGER",
        "LOCATION_19_01",
    )

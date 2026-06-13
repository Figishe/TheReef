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


def test_generated_world_fixtures_match_current_zen_baseline() -> None:
    project_dir = Path(__file__).parents[2]

    intro = Waynet.load(project_dir / "fixtures" / "reefintro_waynet.json")
    coast = Waynet.load(project_dir / "fixtures" / "reefcoast_waynet.json")

    assert len(intro) == 38
    assert len(coast) == 226


def test_fixtures_cover_all_literal_waypoints_in_mvp_manifest() -> None:
    project_dir = Path(__file__).parents[2]
    corpus = load_manifest(project_dir / "config" / "thereef_mvp.toml")
    modules = [parse_document(document) for document in corpus.documents]
    waynets = (
        Waynet.load(project_dir / "fixtures" / "reefintro_waynet.json"),
        Waynet.load(project_dir / "fixtures" / "reefcoast_waynet.json"),
    )

    assert audit_missing_waypoints(modules, waynets) == (
        "BRIDGE_WAIT_BARON",
        "DETOUR_CAMP_BARON",
        "DETOUR_CAMP_RIGGER",
        "DETOUR_SHIP_OBSERVE_RIGGER",
        "LOCATION_19_01",
    )

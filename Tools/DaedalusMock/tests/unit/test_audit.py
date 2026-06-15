from pathlib import Path

from daedalus_mock.audit import audit_project
from daedalus_mock.builtins import TIER_A_BUILTINS, TIER_B_RECORDED_NOOPS


PROJECT_DIR = Path(__file__).parents[2]
FIXTURE_DIR = Path(__file__).parents[1] / "fixtures"


def test_audit_reports_mvp_coverage_fallbacks_and_waypoints() -> None:
    report = audit_project(PROJECT_DIR / "config" / "thereef_mvp.toml")

    assert report.ok
    assert report.parse_failures == ()
    assert report.link_failure is None
    assert report.unresolved_symbols == ()
    assert report.missing_waypoints == (
        "BRIDGE_WAIT_BARON",
        "DETOUR_CAMP_BARON",
        "DETOUR_CAMP_RIGGER",
        "DETOUR_SHIP_OBSERVE_RIGGER",
        "LOCATION_19_01",
    )
    assert report.tier_a_registered == len(TIER_A_BUILTINS)
    assert report.tier_b_registered == len(TIER_B_RECORDED_NOOPS)
    assert report.missing_required_builtins == ()
    assert any(call.symbol == "MEM_InitAll" for call in report.fallback_calls)
    assert not any(
        call.symbol.casefold().startswith("ta_")
        for call in report.fallback_calls
    )

    rendered = report.render()
    assert "parse failures: 0" in rendered
    assert "missing waypoints: 5" in rendered
    assert "Tier A builtin coverage:" in rendered
    assert "fallback calls:" in rendered
    assert "MEM_InitAll" in rendered


def test_audit_returns_parse_failures_without_crashing() -> None:
    report = audit_project(FIXTURE_DIR / "audit_bad" / "manifest.toml")

    assert not report.ok
    assert len(report.parse_failures) == 1
    assert "bad.d" in report.parse_failures[0]
    assert report.link_failure is None
    assert "parse failures: 1" in report.render()

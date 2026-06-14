from pathlib import Path

from daedalus_mock.cli import main


PROJECT_DIR = Path(__file__).parents[2]
FIXTURE_DIR = Path(__file__).parents[1] / "fixtures"


def test_audit_command_prints_report_and_returns_success(capsys) -> None:
    result = main(
        [
            "audit",
            "--config",
            str(PROJECT_DIR / "config" / "thereef_mvp.toml"),
        ]
    )

    captured = capsys.readouterr()
    assert result == 0
    assert "DaedalusMock audit" in captured.out
    assert "missing waypoints: 5" in captured.out


def test_run_command_executes_python_scenario(capsys) -> None:
    result = main(
        [
            "run",
            str(FIXTURE_DIR / "scenario" / "example_scenario.py"),
            "--world",
            "REEFCOAST",
        ]
    )

    captured = capsys.readouterr()
    assert result == 0
    assert captured.out.strip() == "PC_Hero:1"

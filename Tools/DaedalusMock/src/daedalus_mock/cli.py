from __future__ import annotations

import argparse
from pathlib import Path
import runpy
import sys
import warnings

from daedalus_mock.audit import audit_project
from daedalus_mock.builtins import UnimplementedBuiltinWarning
from daedalus_mock.scenario import TheReefGame


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="daedalus-mock")
    commands = parser.add_subparsers(dest="command", required=True)

    audit = commands.add_parser("audit", help="audit a Daedalus source manifest")
    audit.add_argument("--config", required=True, type=Path)
    audit.add_argument("--external-symbols", type=Path)
    audit.add_argument("--waynet", action="append", default=[], type=Path)

    run = commands.add_parser("run", help="run a Python scenario file")
    run.add_argument("scenario", type=Path)
    run.add_argument("--world", default="REEFCOAST")
    return parser


def main(argv: list[str] | None = None) -> int:
    arguments = build_parser().parse_args(argv)
    if arguments.command == "audit":
        report = audit_project(
            arguments.config,
            external_symbols=arguments.external_symbols,
            waynets=arguments.waynet or None,
        )
        print(report.render())
        return 0 if report.ok else 1
    if arguments.command == "run":
        return _run_scenario(arguments.scenario, arguments.world)
    raise AssertionError(f"unknown command {arguments.command!r}")


def _run_scenario(path: Path, world: str) -> int:
    try:
        namespace = runpy.run_path(str(path.resolve(strict=True)))
        scenario = namespace.get("run")
        if not callable(scenario):
            raise ValueError(f"{path} must define callable run(game)")
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
            game = TheReefGame.new_game(world)
        result = scenario(game)
    except Exception as error:
        print(f"scenario failed: {error}", file=sys.stderr)
        return 1
    if result is not None:
        print(result)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

from __future__ import annotations

from dataclasses import dataclass, fields, is_dataclass
import json
from math import dist
from pathlib import Path
from typing import Iterable, Iterator

from daedalus_mock import ast


class WaynetFormatError(ValueError):
    pass


class MissingWaypointError(KeyError):
    pass


@dataclass(frozen=True, slots=True)
class Waypoint:
    name: str
    position: tuple[float, float, float]

    @property
    def key(self) -> str:
        return self.name.casefold()


class Waynet:
    def __init__(
        self,
        waypoints: Iterable[Waypoint],
        edges: Iterable[tuple[str, str]] = (),
    ) -> None:
        self._waypoints: dict[str, Waypoint] = {}
        for waypoint in waypoints:
            if waypoint.key in self._waypoints:
                raise WaynetFormatError(
                    f"duplicate waypoint {waypoint.name!r}"
                )
            self._waypoints[waypoint.key] = waypoint

        canonical_edges: list[tuple[str, str]] = []
        for left, right in edges:
            canonical_edges.append(
                (self[left].name, self[right].name)
            )
        self.edges = tuple(canonical_edges)

    @classmethod
    def load(cls, path: Path | str) -> Waynet:
        source = Path(path)
        try:
            data = json.loads(source.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as error:
            raise WaynetFormatError(
                f"cannot load waynet {source}: {error}"
            ) from error
        if not isinstance(data, dict):
            raise WaynetFormatError("waynet root must be an object")

        raw_waypoints = data.get("waypoints")
        raw_edges = data.get("edges", [])
        if not isinstance(raw_waypoints, dict):
            raise WaynetFormatError("waypoints must be an object")
        if not isinstance(raw_edges, list):
            raise WaynetFormatError("edges must be an array")

        waypoints: list[Waypoint] = []
        seen: set[str] = set()
        for name, raw_waypoint in raw_waypoints.items():
            if not isinstance(name, str) or not name:
                raise WaynetFormatError("waypoint names must be non-empty strings")
            key = name.casefold()
            if key in seen:
                raise WaynetFormatError(f"duplicate waypoint {name!r}")
            seen.add(key)
            if not isinstance(raw_waypoint, dict):
                raise WaynetFormatError(f"waypoint {name!r} must be an object")
            position = raw_waypoint.get("position")
            if (
                not isinstance(position, list)
                or len(position) != 3
                or not all(
                    isinstance(value, (int, float)) and not isinstance(value, bool)
                    for value in position
                )
            ):
                raise WaynetFormatError(
                    f"waypoint {name!r} position must contain three numbers"
                )
            waypoints.append(
                Waypoint(name, tuple(float(value) for value in position))
            )

        edges: list[tuple[str, str]] = []
        for raw_edge in raw_edges:
            if (
                not isinstance(raw_edge, list)
                or len(raw_edge) != 2
                or not all(isinstance(value, str) for value in raw_edge)
            ):
                raise WaynetFormatError("each edge must contain two waypoint names")
            edges.append((raw_edge[0], raw_edge[1]))
        try:
            return cls(waypoints, edges)
        except MissingWaypointError as error:
            raise WaynetFormatError(
                f"edge references missing waypoint {error.args[0]!r}"
            ) from error

    def __getitem__(self, name: str) -> Waypoint:
        try:
            return self._waypoints[name.casefold()]
        except KeyError as error:
            raise MissingWaypointError(name) from error

    def __contains__(self, name: object) -> bool:
        return (
            isinstance(name, str)
            and name.casefold() in self._waypoints
        )

    def __iter__(self) -> Iterator[Waypoint]:
        return iter(self._waypoints.values())

    def __len__(self) -> int:
        return len(self._waypoints)

    def position(self, name: str) -> tuple[float, float, float]:
        return self[name].position

    def distance(self, left: str, right: str) -> float:
        return dist(self.position(left), self.position(right))


_WAYPOINT_ARGUMENTS = {
    "ai_gotowp": 1,
    "ai_teleport": 1,
    "getwaypointptrbyname": 0,
    "npc_getdisttowp": 1,
    "wld_insertnpc": 1,
}


def audit_missing_waypoints(
    modules: Iterable[ast.Module],
    waynets: Iterable[Waynet],
) -> tuple[str, ...]:
    available = {
        waypoint.key
        for waynet in waynets
        for waypoint in waynet
    }
    referenced: dict[str, str] = {}
    for module in modules:
        for node in _walk(module):
            if isinstance(node, ast.Call):
                name = _call_name(node)
                index = _waypoint_argument_index(name, len(node.arguments))
                if index is None:
                    continue
                value = node.arguments[index]
                if isinstance(value, ast.Literal) and isinstance(value.value, str):
                    referenced.setdefault(value.value.casefold(), value.value)
            elif isinstance(node, ast.Assignment):
                if (
                    isinstance(node.target, ast.Name)
                    and node.target.value.casefold() in {"wp", "spawnpoint"}
                    and isinstance(node.value, ast.Literal)
                    and isinstance(node.value.value, str)
                ):
                    referenced.setdefault(node.value.value.casefold(), node.value.value)
    return tuple(
        sorted(
            (
                original
                for key, original in referenced.items()
                if key not in available
            ),
            key=str.casefold,
        )
    )


def _call_name(call: ast.Call) -> str | None:
    if isinstance(call.function, ast.Name):
        return call.function.value
    return None


def _waypoint_argument_index(
    function_name: str | None, argument_count: int
) -> int | None:
    if function_name is None:
        return None
    key = function_name.casefold()
    if key.startswith("ta_") and argument_count:
        return argument_count - 1
    index = _WAYPOINT_ARGUMENTS.get(key)
    if index is None or index >= argument_count:
        return None
    return index


def _walk(value: object) -> Iterator[object]:
    yield value
    if isinstance(value, tuple):
        for item in value:
            yield from _walk(item)
    elif is_dataclass(value):
        for field in fields(value):
            yield from _walk(getattr(value, field.name))

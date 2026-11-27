from __future__ import annotations

from dataclasses import dataclass, fields, is_dataclass
from functools import lru_cache
import json
from math import dist
from pathlib import Path
import re
from typing import Iterable, Iterator

from daedalus_mock import ast
from daedalus_mock.zen_archive import read_zen_text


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


@dataclass(frozen=True, slots=True)
class ScriptTrigger:
    name: str
    minimum: tuple[float, float, float]
    maximum: tuple[float, float, float]
    script_function: str
    react_to_pc: bool
    react_to_npc: bool
    max_activations: int

    @property
    def key(self) -> str:
        return self.name.casefold()

    def contains(self, position: tuple[float, float, float]) -> bool:
        return all(
            low <= value <= high
            for value, low, high in zip(
                position, self.minimum, self.maximum, strict=True
            )
        )


class Waynet:
    def __init__(
        self,
        waypoints: Iterable[Waypoint],
        edges: Iterable[tuple[str, str]] = (),
        triggers: Iterable[ScriptTrigger] = (),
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
        self.triggers = tuple(triggers)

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

    @classmethod
    def load_zen(cls, path: Path | str) -> Waynet:
        source = Path(path)
        try:
            text = read_zen_text(source)
        except (OSError, ValueError) as error:
            raise WaynetFormatError(
                f"cannot load waynet {source}: {error}"
            ) from error

        waypoints, edges, triggers = cls._parse_zen(source, text)
        return cls(waypoints, edges, triggers)

    @staticmethod
    @lru_cache(maxsize=8)
    def _parse_zen(
        source: Path, text: str,
    ) -> tuple[tuple[Waypoint, ...], tuple[tuple[str, str], ...], tuple[ScriptTrigger, ...]]:
        lines = text.splitlines()
        header = "\n".join(lines[:12]).casefold()
        if (
            "zengin archive" not in header
            or "zcarchivergeneric" not in header
            or "\nascii\n" not in f"\n{header}\n"
        ):
            raise WaynetFormatError(
                f"{source} is not a supported ASCII ZenGin archive"
            )

        try:
            waynet_start = next(
                index
                for index, line in enumerate(lines)
                if line.strip().casefold().startswith("[waynet ")
            )
        except StopIteration as error:
            raise WaynetFormatError(f"{source} has no WayNet section") from error

        objects: dict[int, Waypoint] = {}
        endpoints: dict[int, dict[str, int]] = {}
        for index in range(waynet_start + 1, len(lines)):
            match = _ZEN_WAYPOINT_HEADER.fullmatch(lines[index].strip())
            if match is None:
                continue
            kind, edge_index, class_name, object_id = match.groups()
            object_key = int(object_id)
            if kind.casefold() in {"wayl", "wayr"}:
                endpoints.setdefault(int(edge_index), {})[
                    kind[-1].casefold()
                ] = object_key
            if class_name.casefold() != "zcwaypoint":
                continue

            values = _zen_object_fields(lines, index)
            objects[object_key] = _zen_waypoint(source, object_key, values)

        if not objects:
            raise WaynetFormatError(f"{source} WayNet contains no waypoints")

        edges: list[tuple[str, str]] = []
        for edge_index, sides in sorted(endpoints.items()):
            if set(sides) != {"l", "r"}:
                raise WaynetFormatError(f"incomplete WayNet edge {edge_index}")
            missing = [
                object_id
                for object_id in (sides["l"], sides["r"])
                if object_id not in objects
            ]
            if missing:
                raise WaynetFormatError(
                    f"WayNet edge {edge_index} references undefined "
                    f"waypoint object {missing[0]}"
                )
            edges.append(
                (objects[sides["l"]].name, objects[sides["r"]].name)
            )

        freepoints: list[Waypoint] = []
        for index, line in enumerate(lines):
            if _ZEN_VOB_SPOT_HEADER.fullmatch(line.strip()) is None:
                continue
            values = _zen_object_fields(lines, index)
            name = values.get("vobname", "")
            if not name:
                continue
            freepoints.append(
                _zen_positioned_name(
                    source,
                    f"freepoint {name!r}",
                    name,
                    values.get("trafoostowspos", ""),
                )
            )

        triggers: list[ScriptTrigger] = []
        for index, line in enumerate(lines):
            if _ZEN_TRIGGER_SCRIPT_HEADER.fullmatch(line.strip()) is None:
                continue
            values = _zen_object_fields(lines, index)
            triggers.append(_zen_script_trigger(source, values))
        return tuple((*objects.values(), *freepoints)), tuple(edges), tuple(triggers)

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


_ZEN_WAYPOINT_HEADER = re.compile(
    r"\[(waypoint|wayl|wayr)(\d+)\s+(\S+)\s+\d+\s+(\d+)\]",
    re.IGNORECASE,
)
_ZEN_VOB_SPOT_HEADER = re.compile(
    r"\[[^\]]*\bzcVobSpot(?::\S+)?\s+\d+\s+\d+\]",
    re.IGNORECASE,
)
_ZEN_TRIGGER_SCRIPT_HEADER = re.compile(
    r"\[[^\]]*\boCTriggerScript(?::\S+)*\s+\d+\s+\d+\]",
    re.IGNORECASE,
)
_ZEN_FIELD = re.compile(r"([^=]+)=[^:]+:(.*)")


def _zen_object_fields(lines: list[str], index: int) -> dict[str, str]:
    values: dict[str, str] = {}
    depth = 1
    for body_line in lines[index + 1 :]:
        stripped = body_line.strip()
        if stripped == "[]":
            depth -= 1
            if depth == 0:
                break
            continue
        if stripped.startswith("[") and stripped.endswith("]"):
            depth += 1
            continue
        if depth != 1:
            continue
        field = _ZEN_FIELD.fullmatch(stripped)
        if field is not None:
            values[field.group(1).casefold()] = field.group(2)
    return values


def _zen_waypoint(
    source: Path, object_id: int, values: dict[str, str]
) -> Waypoint:
    return _zen_positioned_name(
        source,
        f"waypoint object {object_id}",
        values.get("wpname", ""),
        values.get("position", ""),
    )


def _zen_positioned_name(
    source: Path, label: str, name: str, raw_position: str
) -> Waypoint:
    try:
        position = tuple(float(value) for value in raw_position.split())
    except ValueError as error:
        raise WaynetFormatError(
            f"{source} {label} has invalid position"
        ) from error
    if not name or len(position) != 3:
        raise WaynetFormatError(
            f"{source} {label} has invalid name or position"
        )
    return Waypoint(name, position)


def _zen_script_trigger(
    source: Path, values: dict[str, str]
) -> ScriptTrigger:
    name = values.get("vobname", "")
    script_function = values.get("scriptfunc", "")
    try:
        bbox = tuple(
            float(value) for value in values.get("bbox3dws", "").split()
        )
        filter_flags = int(values.get("filterflags", ""), 16)
        max_activations = int(values.get("numcanbeactivated", ""))
    except ValueError as error:
        raise WaynetFormatError(
            f"{source} trigger {name!r} has malformed fields"
        ) from error
    if not name or not script_function or len(bbox) != 6:
        raise WaynetFormatError(
            f"{source} trigger {name!r} has invalid name, bbox, or script"
        )
    return ScriptTrigger(
        name,
        bbox[:3],
        bbox[3:],
        script_function,
        bool(filter_flags & 0x10),
        bool(filter_flags & 0x20),
        max_activations,
    )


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
    # Only syntax nodes can contain calls/assignments. Do not traverse source
    # positions, paths, names and scalar metadata, or recurse through generators.
    pending = [value]
    while pending:
        node = pending.pop()
        if isinstance(node, tuple):
            pending.extend(reversed(node))
        elif is_dataclass(node) and not isinstance(node, ast.SourceSpan):
            yield node
            pending.extend(
                getattr(node, name) for name in reversed(_child_fields(type(node)))
            )


@lru_cache(maxsize=None)
def _child_fields(node_type: type) -> tuple[str, ...]:
    return tuple(field.name for field in fields(node_type) if field.name != "span")

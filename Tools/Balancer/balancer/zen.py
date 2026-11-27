from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
import re

from daedalus_mock.zen_archive import read_zen_text

from .models import Waypoint, WorldObject, ZenWorld


_OPEN_BLOCK = re.compile(r"^\s*\[(?!\])(?P<header>.+)\]\s*$")
_CLOSE_BLOCK = re.compile(r"^\s*\[\]\s*$")
_FIELD = re.compile(r"^\s*(?P<name>[^=\s]+)=(?P<type>[^:]+):(?P<value>.*)$")


@dataclass
class _Frame:
    header: str
    fields: dict[str, str] = field(default_factory=dict)


def _position(raw: str, *, context: str) -> tuple[float, float, float]:
    values = raw.split()
    if len(values) != 3:
        raise ValueError(f"Invalid vec3 for {context}: {raw!r}")
    return tuple(float(value) for value in values)  # type: ignore[return-value]


def _object_id(header: str, fallback: int) -> str:
    tokens = header.split()
    if tokens and tokens[-1].isdigit():
        return tokens[-1]
    return str(fallback)


def _container_entries(raw: str) -> list[str]:
    result: list[str] = []
    for token in raw.split(","):
        token = token.strip()
        if not token:
            continue
        parts = token.rsplit(":", 1)
        if len(parts) == 2 and parts[1].strip().isdigit():
            instance = parts[0].strip()
            quantity = int(parts[1])
        else:
            instance = token
            quantity = 1
        result.extend([instance.upper()] * quantity)
    return result


def _consume_frame(
    frame: _Frame,
    objects: list[WorldObject],
    waypoints: list[Waypoint],
    freepoints: list[Waypoint],
    ordinal: int,
) -> None:
    header_upper = frame.header.upper()
    fields = frame.fields
    if "ZCWAYPOINT" in header_upper:
        name = fields.get("wpname", "").strip().upper()
        raw_position = fields.get("position")
        if name and raw_position:
            waypoints.append(
                Waypoint(name=name, position=_position(raw_position, context=name))
            )
        return

    raw_position = fields.get("trafoostowspos")
    if not raw_position:
        return
    position = _position(raw_position, context=frame.header)
    if "ZCVOBSPOT" in header_upper:
        name = fields.get("vobname", "").upper()
        if name:
            freepoints.append(Waypoint(name, position))
        return
    object_id = _object_id(frame.header, ordinal)

    if "OCITEM" in header_upper:
        instance = fields.get("iteminstance", "").strip().upper()
        if instance:
            objects.append(
                WorldObject(
                    object_id=object_id,
                    instance=instance,
                    position=position,
                    source="world",
                )
            )
        return

    if "OCMOBCONTAINER" in header_upper:
        for content_index, instance in enumerate(
            _container_entries(fields.get("contains", "")), start=1
        ):
            objects.append(
                WorldObject(
                    object_id=f"{object_id}:{content_index}",
                    instance=instance,
                    position=position,
                    source="container",
                )
            )


def parse_zen(path: str | Path) -> ZenWorld:
    zen_path = Path(path)
    # ASCII field names and numeric values are valid in both cp1251 and UTF-8 ZENs.
    text = read_zen_text(zen_path)
    stack: list[_Frame] = []
    objects: list[WorldObject] = []
    waypoints: list[Waypoint] = []
    freepoints: list[Waypoint] = []
    ordinal = 0

    for line_number, line in enumerate(text.splitlines(), start=1):
        if _CLOSE_BLOCK.match(line):
            if not stack:
                raise ValueError(f"Unexpected [] at {zen_path}:{line_number}")
            frame = stack.pop()
            ordinal += 1
            _consume_frame(frame, objects, waypoints, freepoints, ordinal)
            continue

        opened = _OPEN_BLOCK.match(line)
        if opened:
            stack.append(_Frame(opened.group("header")))
            continue

        field_match = _FIELD.match(line)
        if field_match and stack:
            stack[-1].fields[field_match.group("name").lower()] = field_match.group(
                "value"
            ).strip()

    if stack:
        raise ValueError(f"Unclosed ZEN block in {zen_path}: {stack[-1].header}")

    return ZenWorld(
        path=zen_path,
        objects=tuple(objects),
        waypoints=tuple(waypoints),
        freepoints=tuple(freepoints),
    )


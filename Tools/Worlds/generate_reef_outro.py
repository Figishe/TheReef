#!/usr/bin/env python3
"""Generate the uncompiled outro world from the coast's ASCII ZenGin archive."""

from __future__ import annotations

import argparse
from collections import Counter
from dataclasses import dataclass, field
import math
import os
from pathlib import Path
import re
import sys
import tempfile


WORLD_DIR = Path(__file__).resolve().parents[2] / "Gothic/_work/data/Worlds/TheReef"
OUTRO_CAMERA_RADIUS_M = 30.0
PRESERVED_VOB_NAMES = {b"FOG_DEFAULT", b"FARPLANE_DEFAULT"}
STORM_SOUND_NAMES = {b"OW_WINDMEDIUM", b"OW_WINDHEAVY", b"RF_COASTHEAVY"}
OUTRO_FLAG_VISIBILITY = {b"KARAKA_FLAGS_WIND": b"0", b"KARAKA_FLAGS_STILL": b"1"}
OPEN = re.compile(rb"^([ \t]*)\[([^ \t]+) ([^ \t]+) (\d+) (\d+)\][ \t]*(\r?\n)?$")
CLOSE = re.compile(rb"^[ \t]*\[\][ \t]*(?:\r?\n)?$")
FIELD = re.compile(rb"^([ \t]*)([^=\s]+)=([^:]+):(.*?)(\r?\n)?$")
REFERENCE = b"\xa7"


@dataclass
class Block:
    opening: bytes
    closing: bytes = b""
    entries: list[bytes | Block] = field(default_factory=list)

    @property
    def header(self) -> tuple[bytes, bytes, bytes, int]:
        match = OPEN.fullmatch(self.opening)
        assert match is not None
        return match[2], match[3], match[4], int(match[5])

    def value(self, name: bytes) -> bytes:
        matches = [m[4].strip() for entry in self.entries if isinstance(entry, bytes)
                   and (m := FIELD.fullmatch(entry)) and m[2] == name]
        if len(matches) != 1:
            raise ValueError(f"expected one {name!r} field in {self.header!r}")
        return matches[0]

    def set_value(self, name: bytes, value: bytes) -> None:
        self.value(name)
        for index, entry in enumerate(self.entries):
            if isinstance(entry, bytes) and (m := FIELD.fullmatch(entry)) and m[2] == name:
                self.entries[index] = m[1] + m[2] + b"=" + m[3] + b":" + value + (m[5] or b"")
                return

    def children(self) -> list[Block]:
        return [entry for entry in self.entries if isinstance(entry, Block)]


def walk(block: Block):
    yield block
    for child in block.children():
        yield from walk(child)


def parse(data: bytes) -> tuple[list[bytes | Block], dict[int, Block]]:
    lines = data.splitlines(keepends=True)
    if len(lines) < 5 or lines[0].strip() != b"ZenGin Archive" or lines[3].strip() != b"ASCII":
        raise ValueError("only uncompiled ASCII ZenGin archives are supported")
    if lines[4].strip() != b"saveGame 0":
        raise ValueError("savegame archives are not supported")
    entries: list[bytes | Block] = []
    stack: list[Block] = []
    definitions: dict[int, Block] = {}
    references: set[int] = set()
    for line_number, line in enumerate(lines, 1):
        if CLOSE.fullmatch(line):
            if not stack:
                raise ValueError(f"unmatched closing block at line {line_number}")
            stack.pop().closing = line
        elif OPEN.fullmatch(line):
            block = Block(line)
            (stack[-1].entries if stack else entries).append(block)
            stack.append(block)
            _, cls, _, object_id = block.header
            if cls == REFERENCE:
                references.add(object_id)
            elif cls != b"%":
                if object_id in definitions:
                    raise ValueError(f"duplicate object definition {object_id}")
                definitions[object_id] = block
        else:
            (stack[-1].entries if stack else entries).append(line)
    if stack:
        raise ValueError("unclosed archive block")
    for entry in entries:
        if isinstance(entry, Block):
            for block in walk(entry):
                if block.header[1] == REFERENCE and block.entries:
                    raise ValueError("reference block unexpectedly has contents")
    missing = references - definitions.keys()
    if missing:
        raise ValueError(f"undefined archive references: {sorted(missing)}")
    counts = [int(m[1]) for entry in entries if isinstance(entry, bytes)
              and (m := re.fullmatch(rb"objects (\d+)[ \t]*(?:\r?\n)?", entry))]
    if counts != [len(definitions)] or set(definitions) != set(range(len(definitions))):
        raise ValueError("archive object count/IDs do not match its definitions")
    return entries, definitions


def numbers(block: Block, name: bytes, count: int) -> tuple[float, ...]:
    values = tuple(float(token) for token in block.value(name).split())
    if len(values) != count or not all(math.isfinite(value) for value in values):
        raise ValueError(f"invalid {name!r} in object {block.header[3]}")
    return values


@dataclass
class Vob:
    block: Block
    children: list[Vob]


def read_tree(tree: Block, definitions: dict[int, Block]) -> list[Vob]:
    entries = iter(entry for entry in tree.entries
                   if isinstance(entry, Block) or entry.strip())
    ordinal = 0

    def count() -> int:
        nonlocal ordinal
        entry = next(entries)
        if not isinstance(entry, bytes):
            raise ValueError("expected VobTree child count")
        m = FIELD.fullmatch(entry)
        if not m or m[2] != f"childs{ordinal}".encode() or m[3] != b"int":
            raise ValueError(f"invalid VobTree child counter {entry!r}")
        ordinal += 1
        result = int(m[4])
        if result < 0:
            raise ValueError("negative VobTree child count")
        return result

    def nodes(amount: int) -> list[Vob]:
        result = []
        for _ in range(amount):
            block = next(entries)
            if not isinstance(block, Block) or block.header[1] == b"%":
                raise ValueError("expected VOB object in VobTree")
            resolved = definitions[block.header[3]]
            if b"zCVob" not in resolved.header[1].split(b":"):
                raise ValueError("VobTree contains a non-VOB object")
            result.append(Vob(block, nodes(count())))
        return result

    try:
        result = nodes(count())
    except StopIteration as error:
        raise ValueError("truncated VobTree") from error
    if next(entries, None) is not None:
        raise ValueError("trailing VobTree entries")
    return result


def write_tree(tree: Block, roots: list[Vob], newline: bytes) -> None:
    indent = OPEN.fullmatch(tree.opening)[1] + b"\t"
    entries: list[bytes | Block] = []
    ordinal = 0

    def append_count(amount: int) -> None:
        nonlocal ordinal
        entries.append(indent + f"childs{ordinal}=int:{amount}".encode() + newline)
        ordinal += 1

    def append_nodes(nodes: list[Vob]) -> None:
        for node in nodes:
            entries.append(node.block)
            append_count(len(node.children))
            append_nodes(node.children)

    append_count(len(roots))
    append_nodes(roots)
    tree.entries = entries


def named(blocks: list[Block], field_name: bytes, name: bytes) -> Block:
    matches = [block for block in blocks if block.value(field_name).upper() == name.upper()]
    if len(matches) != 1:
        raise ValueError(f"expected exactly one {name.decode('ascii')}, found {len(matches)}")
    return matches[0]


def storm_removal_reason(block: Block) -> str | None:
    if b"zCVobSound" in block.header[1].split(b":"):
        name = block.value(b"sndName").upper()
        if name in STORM_SOUND_NAMES:
            return name.decode("ascii")
    visual = block.value(b"visual").upper()
    if visual.startswith(b"COAST_WAVE_"):
        return "COAST_WAVE_*"
    if visual.startswith(b"WAVE_FOAM_IMPACT_") and visual.endswith(b".PFX"):
        return "WAVE_FOAM_IMPACT_*.pfx"
    return None


def is_service(block: Block) -> bool:
    classes = block.header[1].split(b":")
    # Item instances supply their visuals at runtime; serialized visual/showVisual
    # are empty/false even for physical items. Mobs are physical interactables too.
    if classes[0] == b"oCItem" or b"oCMOB" in classes:
        return False
    # Physical props, items and mobs survive according to their size. Visible
    # movers may also be geometry; invisible trigger/mover controllers are service.
    physical = classes[0] in (b"zCVob", b"zCVobAnimate", b"zCMover")
    visual = block.value(b"visual").upper()
    return not physical or not visual or visual.endswith(b".PFX") or block.value(b"showVisual") == b"0"


def rewrite_waynet(waynet: Block, definitions: dict[int, Block], keep: set[int], newline: bytes) -> tuple[int, int]:
    children = waynet.children()
    isolated_count = int(waynet.value(b"numWaypoints"))
    ways_count = int(waynet.value(b"numWays"))
    if len(children) != isolated_count + 2 * ways_count:
        raise ValueError("WayNet counts do not match its waypoint/edge objects")
    for index, child in enumerate(children[:isolated_count]):
        if child.header[0] != f"waypoint{index}".encode():
            raise ValueError("unexpected WayNet waypoint order")
    edges = []
    for index in range(ways_count):
        left, right = children[isolated_count + index * 2:isolated_count + index * 2 + 2]
        if (left.header[0], right.header[0]) != (f"wayl{index}".encode(), f"wayr{index}".encode()):
            raise ValueError("unexpected WayNet edge order")
        if left.header[3] in keep and right.header[3] in keep:
            edges.append((left.header[3], right.header[3]))
    waypoint_ids = {child.header[3] for child in children}
    if not keep <= waypoint_ids:
        raise ValueError("waypoint definition is outside WayNet")
    for object_id in waypoint_ids:
        if definitions[object_id].header[1] != b"zCWaypoint":
            raise ValueError("non-waypoint object in WayNet")
    indent = OPEN.fullmatch(waynet.opening)[1] + b"\t"
    version_lines = [entry for entry in waynet.entries if isinstance(entry, bytes)
                     and (m := FIELD.fullmatch(entry)) and m[2] == b"waynetVersion"]
    if len(version_lines) != 1 or waynet.value(b"waynetVersion") != b"1":
        raise ValueError("only WayNet version 1 is supported")

    def reference(tag: bytes, object_id: int) -> Block:
        return Block(indent + b"[" + tag + b" " + REFERENCE + b" 0 " + str(object_id).encode() + b"]" + newline,
                     indent + b"[]" + newline)

    entries: list[bytes | Block] = version_lines + [indent + f"numWaypoints=int:{len(keep)}".encode() + newline]
    # Emit every kept WP before edges, including ones disconnected by clipping.
    entries.extend(reference(f"waypoint{index}".encode(), object_id)
                   for index, object_id in enumerate(sorted(keep)))
    entries.append(indent + f"numWays=int:{len(edges)}".encode() + newline)
    for index, (left, right) in enumerate(edges):
        entries.extend((reference(f"wayl{index}".encode(), left), reference(f"wayr{index}".encode(), right)))
    waynet.entries = entries
    return len(waypoint_ids), len(edges)


def serialize(entries: list[bytes | Block], definitions: dict[int, Block]) -> tuple[bytes, int]:
    ids: dict[int, int] = {}

    def render(block: Block) -> bytes:
        tag, cls, version, object_id = block.header
        if cls == b"%":
            return block.opening + b"".join(render(entry) if isinstance(entry, Block) else entry
                                          for entry in block.entries) + block.closing
        match = OPEN.fullmatch(block.opening)
        if object_id in ids:
            if block.entries:
                # A definition may be encountered after it was promoted at a
                # surviving reference. Its contents have already been emitted.
                if cls == REFERENCE:
                    raise ValueError("reference block unexpectedly has contents")
            header = match[1] + b"[" + tag + b" " + REFERENCE + b" 0 " + str(ids[object_id]).encode() + b"]" + (match[6] or b"")
            return header + block.closing
        original = definitions[object_id]
        ids[object_id] = len(ids)
        header = match[1] + b"[" + tag + b" " + original.header[1] + b" " + original.header[2] + b" " + str(ids[object_id]).encode() + b"]" + (match[6] or b"")
        return header + b"".join(render(entry) if isinstance(entry, Block) else entry
                                 for entry in original.entries) + block.closing

    result = b"".join(render(entry) if isinstance(entry, Block) else entry for entry in entries)
    result, count = re.subn(rb"(?m)^objects \d+[ \t]*", b"objects " + str(len(ids)).encode(), result)
    if count != 1:
        raise ValueError("expected one archive object count")
    return result, len(ids)


def generate(data: bytes, radius_m: float, min_size_m: float, mesh: bytes) -> tuple[bytes, dict]:
    entries, definitions = parse(data)
    worlds = [entry for entry in entries if isinstance(entry, Block) and entry.header[1] == b"oCWorld:zCWorld"]
    if len(worlds) != 1:
        raise ValueError("expected one oCWorld")
    world = worlds[0]
    sections = {child.header[0]: child for child in world.children()}
    if set(sections) != {b"VobTree", b"WayNet", b"EndMarker"}:
        raise ValueError("expected uncompiled VobTree, WayNet and EndMarker sections only")
    newline = b"\r\n" if b"\r\n" in data else b"\n"
    tree = sections[b"VobTree"]
    roots = read_tree(tree, definitions)
    vobs = [block for block in definitions.values() if b"zCVob" in block.header[1].split(b":")]
    for block in vobs:
        if (visibility := OUTRO_FLAG_VISIBILITY.get(block.value(b"vobName").upper())) is not None:
            block.set_value(b"showVisual", visibility)
    waypoints = [block for block in definitions.values() if block.header[1] == b"zCWaypoint"]
    winch = named(vobs, b"vobName", b"SHIP_WINCH")
    fog = named(vobs, b"vobName", b"FOG_SHIP")
    if b"zCZoneZFog" not in fog.header[1].split(b":"):
        raise ValueError("FOG_SHIP is not a fog zone")
    levels = [block for block in vobs if block.header[1].split(b":")[0] == b"zCVobLevelCompo"]
    if len(levels) != 1:
        raise ValueError("expected one level mesh VOB")
    level = levels[0]
    center = numbers(winch, b"trafoOSToWSPos", 3)
    camera_center = numbers(named(vobs, b"vobName", b"CAM_FINAL_OUTRO"), b"trafoOSToWSPos", 3)
    a = numbers(named(waypoints, b"wpName", b"DETOUR_CLIFF_11"), b"position", 3)
    b = numbers(named(waypoints, b"wpName", b"ROAD_PATH_OBA_24"), b"position", 3)
    dx, dz = b[0] - a[0], b[2] - a[2]
    length = math.hypot(dx, dz)
    if length == 0:
        raise ValueError("clipping waypoints coincide in XZ")

    def side(position: tuple[float, ...]) -> float:
        return (dx * (position[2] - a[2]) - dz * (position[0] - a[0])) / length

    ship_side = side(center)
    if abs(ship_side) < 1e-6:
        raise ValueError("SHIP_WINCH is on the clipping plane")

    def beyond_plane(position: tuple[float, ...]) -> bool:
        return side(position) * (1 if ship_side > 0 else -1) < -1e-6

    def distant(position: tuple[float, ...]) -> bool:
        return (math.hypot(position[0] - center[0], position[2] - center[2]) > radius_m * 100
                and math.hypot(position[0] - camera_center[0], position[2] - camera_center[2])
                > OUTRO_CAMERA_RADIUS_M * 100)

    removed: dict[int, str] = {}
    for block in vobs:
        object_id = block.header[3]
        if block is level or block.value(b"vobName").upper() in PRESERVED_VOB_NAMES:
            continue
        position = numbers(block, b"trafoOSToWSPos", 3)
        if block is fog:
            removed[object_id] = "FOG_SHIP"
        elif (reason := storm_removal_reason(block)) is not None:
            removed[object_id] = reason
        elif beyond_plane(position):
            removed[object_id] = "plane"
        elif distant(position):
            if is_service(block):
                removed[object_id] = "distant_service"
            else:
                bounds = numbers(block, b"bbox3DWS", 6)
                sizes = [bounds[axis + 3] - bounds[axis] for axis in range(3)]
                if min(sizes) < 0:
                    raise ValueError(f"inverted bbox in VOB {object_id}")
                if max(sizes) < min_size_m * 100:
                    removed[object_id] = "distant_small"

    # Camera keys are also shared VOBs. Keep the two ordered key lists consistent
    # with the filtered VobTree; keys belonging to removed cameras must disappear.
    for camera in vobs:
        if camera.header[1].split(b":")[0] != b"zCCSCamera":
            continue
        pos_count, target_count = int(camera.value(b"numPos")), int(camera.value(b"numTargets"))
        keys = [child for child in camera.children()
                if definitions.get(child.header[3], child).header[1].split(b":")[0] == b"zCCamTrj_KeyFrame"
                and child.header[1] != b"%"]
        if len(keys) != pos_count + target_count:
            raise ValueError("camera key counts do not match its objects")
        if camera.header[3] in removed:
            for key in keys:
                removed.setdefault(key.header[3], "removed_camera_key")
        else:
            camera.set_value(b"numPos", str(sum(key.header[3] not in removed for key in keys[:pos_count])).encode())
            camera.set_value(b"numTargets", str(sum(key.header[3] not in removed for key in keys[pos_count:])).encode())
            camera.entries = [entry for entry in camera.entries
                              if not isinstance(entry, Block) or entry not in keys or entry.header[3] not in removed]

    def prune(nodes: list[Vob]) -> list[Vob]:
        result = []
        for node in nodes:
            children = prune(node.children)
            if node.block.header[3] in removed:
                result.extend(children)
            else:
                result.append(Vob(node.block, children))
        return result

    write_tree(tree, prune(roots), newline)
    level.set_value(b"visual", mesh)
    kept_wp = {block.header[3] for block in waypoints
               if not distant(numbers(block, b"position", 3)) and not beyond_plane(numbers(block, b"position", 3))}
    waynet_children = sections[b"WayNet"].children()
    if len(waynet_children) != 1 or waynet_children[0].header[1] != b"zCWayNet":
        raise ValueError("expected one zCWayNet")
    old_wp, edges = rewrite_waynet(waynet_children[0], definitions, kept_wp, newline)
    result, object_count = serialize(entries, definitions)
    # Validate the complete archive before writing, including promoted references.
    checked_entries, checked_definitions = parse(result)
    checked_world = next(entry for entry in checked_entries if isinstance(entry, Block))
    checked_tree = next(child for child in checked_world.children() if child.header[0] == b"VobTree")
    read_tree(checked_tree, checked_definitions)
    checked_waynet = next(block for block in checked_definitions.values() if block.header[1] == b"zCWayNet")
    checked_wp = {block.header[3] for block in checked_definitions.values() if block.header[1] == b"zCWaypoint"}
    rewrite_waynet(checked_waynet, checked_definitions, checked_wp, newline)
    for block in checked_definitions.values():
        if (b"zCVob" in block.header[1].split(b":")
                and block.header[1].split(b":")[0] != b"zCVobLevelCompo"
                and block.value(b"vobName").upper() not in PRESERVED_VOB_NAMES):
            position = numbers(block, b"trafoOSToWSPos", 3)
            if storm_removal_reason(block) or beyond_plane(position) or (is_service(block) and distant(position)):
                raise ValueError(f"excluded VOB survived generation: {block.header[3]}")
    if any(block.value(b"vobName").upper() == b"FOG_SHIP" for block in checked_definitions.values()
           if b"zCVob" in block.header[1].split(b":")):
        raise ValueError("FOG_SHIP survived generation")
    return result, {"vobs_before": len(vobs), "vobs_removed": len(removed),
                    "reasons": dict(Counter(removed.values())), "wp_before": old_wp,
                    "wp_after": len(kept_wp), "edges_after": edges, "objects_after": object_count}


def positive(value: str) -> float:
    result = float(value)
    if not math.isfinite(result) or result <= 0:
        raise argparse.ArgumentTypeError("must be a finite positive number")
    return result


def nonnegative(value: str) -> float:
    result = float(value)
    if not math.isfinite(result) or result < 0:
        raise argparse.ArgumentTypeError("must be a finite nonnegative number")
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=WORLD_DIR / "REEFCOAST_UC.ZEN")
    parser.add_argument("--output", type=Path, default=WORLD_DIR / "REEFOUTRO_UC.ZEN")
    parser.add_argument("--mesh", default="ReefOutro.3ds", help="level mesh filename")
    parser.add_argument("--radius-m", type=positive, default=100.0, help="XZ radius around SHIP_WINCH")
    parser.add_argument("--min-size-m", type=nonnegative, default=5.5, help="minimum longest bbox side outside radius (default: 5.5; 0 disables size pruning)")
    parser.add_argument("--dry-run", action="store_true", help="generate and validate in memory without writing")
    args = parser.parse_args()
    try:
        if args.source.resolve() == args.output.resolve():
            raise ValueError("source and output must be different files")
        mesh = args.mesh.encode("ascii")
        if not re.fullmatch(rb"[A-Za-z0-9_.-]+\.3[dD][sS]", mesh):
            raise ValueError("mesh must be an ASCII .3ds filename without a directory")
        result, report = generate(args.source.read_bytes(), args.radius_m, args.min_size_m, mesh)
        if not args.dry_run:
            args.output.parent.mkdir(parents=True, exist_ok=True)
            with tempfile.NamedTemporaryFile(dir=args.output.parent, prefix=args.output.name + ".", suffix=".tmp", delete=False) as file:
                temporary = Path(file.name)
                try:
                    file.write(result)
                except BaseException:
                    file.close()
                    temporary.unlink(missing_ok=True)
                    raise
            try:
                os.replace(temporary, args.output)
            finally:
                temporary.unlink(missing_ok=True)
        print(f"{'Would write' if args.dry_run else 'Wrote'} {args.output} ({len(result):,} bytes), mesh={args.mesh}")
        print(f"VOBs: {report['vobs_before']} -> {report['vobs_before'] - report['vobs_removed']}; removed={report['reasons']}")
        print(f"Waypoints: {report['wp_before']} -> {report['wp_after']}; edges={report['edges_after']}; archive objects={report['objects_after']}")
    except (OSError, ValueError, RecursionError) as error:
        print(f"error: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

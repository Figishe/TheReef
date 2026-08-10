#!/usr/bin/env python3
"""Rebuild an MRM's stored bounds from every vertex in its position list."""

from __future__ import annotations

import argparse
import math
import os
from pathlib import Path
import struct
import sys


MESH_CHUNK = 0xB100
SUPPORTED_VERSIONS = {0x0305, 0x0805, 0x0905}
GOTHIC_2_VERSION = 0x0905
SUBMESH_SECTION_COUNT = 10


class MRMError(ValueError):
    pass


def _unpack_from(fmt: str, data: bytes | bytearray, offset: int) -> tuple:
    size = struct.calcsize(fmt)
    if offset < 0 or offset + size > len(data):
        raise MRMError(f"unexpected end of file at 0x{offset:X}")
    return struct.unpack_from(fmt, data, offset)


def _read_line(data: bytes | bytearray, offset: int) -> tuple[bytes, int]:
    end = data.find(b"\n", offset)
    if end < 0:
        raise MRMError("unterminated ZenGin archive header")
    return bytes(data[offset:end]).rstrip(b"\r"), end + 1


def _skip_material_archive_header(data: bytes | bytearray, offset: int) -> int:
    expected = (b"ZenGin Archive", b"ver 1", None, b"BINARY", None)
    for wanted in expected:
        line, offset = _read_line(data, offset)
        if wanted is not None and line != wanted:
            raise MRMError(
                f"unexpected ZenGin archive header line {line!r}; expected {wanted!r}"
            )

    while True:
        line, offset = _read_line(data, offset)
        if line == b"END":
            break

    objects, offset = _read_line(data, offset)
    if not objects.startswith(b"objects "):
        raise MRMError(f"unexpected object-count line {objects!r}")
    end, offset = _read_line(data, offset)
    if end != b"END":
        raise MRMError(f"unexpected binary archive terminator {end!r}")
    if offset < len(data) and data[offset] == 0x0A:
        offset += 1
    return offset


def _skip_materials(data: bytes | bytearray, offset: int, count: int) -> int:
    offset = _skip_material_archive_header(data, offset)
    for _ in range(count):
        name_end = data.find(b"\0", offset)
        if name_end < 0:
            raise MRMError("unterminated material name")
        offset = name_end + 1
        (object_size,) = _unpack_from("<I", data, offset)
        if object_size < 4 or offset + object_size > len(data):
            raise MRMError(f"invalid material object size {object_size} at 0x{offset:X}")
        offset += object_size
    return offset


def _locate_bounds(data: bytes | bytearray) -> tuple[int, int, int, int]:
    chunk, chunk_size = _unpack_from("<HI", data, 0)
    if chunk != MESH_CHUNK:
        raise MRMError(f"first chunk is 0x{chunk:04X}, expected MRM mesh chunk 0xB100")
    chunk_end = 6 + chunk_size
    if chunk_end > len(data):
        raise MRMError("mesh chunk extends past end of file")

    version, content_size = _unpack_from("<HI", data, 6)
    if version not in SUPPORTED_VERSIONS:
        raise MRMError(f"unsupported MRM version 0x{version:04X}")

    content_offset = 12
    metadata_offset = content_offset + content_size
    (submesh_count,) = _unpack_from("<B", data, metadata_offset)
    metadata_offset += 1
    position_offset, position_count, _normal_offset, _normal_count = _unpack_from(
        "<IIII", data, metadata_offset
    )
    material_archive_offset = metadata_offset + 16 + submesh_count * SUBMESH_SECTION_COUNT * 8
    bounds_offset = _skip_materials(data, material_archive_offset, submesh_count)
    if version == GOTHIC_2_VERSION:
        bounds_offset += 1

    obb_offset = bounds_offset + struct.calcsize("<6f")
    if obb_offset + struct.calcsize("<15fH") > chunk_end:
        raise MRMError("stored AABB/OBB extends past the mesh chunk")
    return content_offset + position_offset, position_count, bounds_offset, obb_offset


def _vertex_bounds(data: bytes | bytearray, offset: int, count: int) -> tuple[float, ...]:
    if count == 0:
        raise MRMError("MRM has no positions")
    vertices = [_unpack_from("<3f", data, offset + index * 12) for index in range(count)]
    if not all(math.isfinite(value) for vertex in vertices for value in vertex):
        raise MRMError("position list contains NaN or infinity")
    minimum = tuple(min(vertex[axis] for vertex in vertices) for axis in range(3))
    maximum = tuple(max(vertex[axis] for vertex in vertices) for axis in range(3))
    return minimum + maximum


def _format_bounds(bounds: tuple[float, ...]) -> str:
    return "min=({:.3f}, {:.3f}, {:.3f}) max=({:.3f}, {:.3f}, {:.3f})".format(*bounds)


def patch_file(path: Path, dry_run: bool) -> bool:
    data = bytearray(path.read_bytes())
    positions_offset, position_count, bbox_offset, obb_offset = _locate_bounds(data)
    bounds = _vertex_bounds(data, positions_offset, position_count)
    old_bounds = _unpack_from("<6f", data, bbox_offset)

    minimum = bounds[:3]
    maximum = bounds[3:]
    center = tuple((low + high) * 0.5 for low, high in zip(minimum, maximum))
    half_width = tuple((high - low) * 0.5 for low, high in zip(minimum, maximum))
    root_obb = center + (1.0, 0.0, 0.0) + (0.0, 1.0, 0.0) + (0.0, 0.0, 1.0) + half_width

    new_bbox = struct.pack("<6f", *bounds)
    new_obb = struct.pack("<15f", *root_obb)
    changed = data[bbox_offset : bbox_offset + len(new_bbox)] != new_bbox
    changed |= data[obb_offset : obb_offset + len(new_obb)] != new_obb

    if changed and not dry_run:
        data[bbox_offset : bbox_offset + len(new_bbox)] = new_bbox
        # Keep the existing child count and child tree so the binary layout and
        # the detailed collision hierarchy remain valid. Only the root OBB is
        # replaced with the all-vertex axis-aligned box.
        data[obb_offset : obb_offset + len(new_obb)] = new_obb
        temporary = path.with_name(path.name + ".bounds.tmp")
        temporary.write_bytes(data)
        os.replace(temporary, path)

    action = "would patch" if dry_run and changed else "patched" if changed else "unchanged"
    print(f"{path}: {action}; vertices={position_count}; {_format_bounds(bounds)}")
    if changed:
        print(f"  stored before: {_format_bounds(old_bounds)}")
    return changed


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Patch MRM AABB and root OBB from all positions, ignoring materials."
    )
    parser.add_argument("files", nargs="+", type=Path, help="MRM file(s) to patch in place")
    parser.add_argument("--dry-run", action="store_true", help="inspect without writing")
    args = parser.parse_args()

    failed = False
    for path in args.files:
        try:
            patch_file(path, args.dry_run)
        except (OSError, MRMError) as error:
            failed = True
            print(f"{path}: error: {error}", file=sys.stderr)
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())

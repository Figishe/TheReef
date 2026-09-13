#!/usr/bin/env python3
"""Create a stable snapshot of a live zSpy log without requiring PowerShell."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
from datetime import datetime, timezone
from pathlib import Path
import sys


WINDOWS_DEFAULT = Path(
    r"C:\Program Files (x86)\Steam\steamapps\common\Gothic\system\zSPYdefault.log"
)
MACOS_DEFAULT = Path("/Volumes/Gothic/system/zspy.log")


def repository_root() -> Path:
    return Path(__file__).resolve().parents[4]


def default_source() -> Path:
    return WINDOWS_DEFAULT if sys.platform == "win32" else MACOS_DEFAULT


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Copy the initial byte range of a live zSpy log and report its identity."
    )
    parser.add_argument("--source-path", type=Path, default=default_source())
    parser.add_argument(
        "--destination-directory",
        type=Path,
        default=repository_root() / "tmp" / "zspy-crashes",
    )
    return parser.parse_args()


def iso_utc(timestamp: float) -> str:
    return datetime.fromtimestamp(timestamp, timezone.utc).isoformat().replace("+00:00", "Z")


def main() -> int:
    args = parse_args()
    source = args.source_path.expanduser().resolve(strict=True)
    if not source.is_file():
        raise IsADirectoryError(f"zSpy log source is not a regular file: {source}")

    destination_root = args.destination_directory.expanduser().resolve()
    destination_root.mkdir(parents=True, exist_ok=True)

    captured_at = datetime.now(timezone.utc)
    timestamp = captured_at.strftime("%Y-%m-%d_%H-%M-%S-%f")[:-3]
    destination = destination_root / f"zSPYdefault_{timestamp}.log"

    digest = hashlib.sha256()
    with source.open("rb") as input_stream:
        source_stat = os.fstat(input_stream.fileno())
        captured_bytes = source_stat.st_size
        remaining = captured_bytes

        with destination.open("xb") as output_stream:
            while remaining:
                chunk = input_stream.read(min(65536, remaining))
                if not chunk:
                    destination.unlink(missing_ok=True)
                    raise OSError("The zSpy log became shorter while it was being copied.")
                output_stream.write(chunk)
                digest.update(chunk)
                remaining -= len(chunk)

    result = {
        "SourcePath": str(source),
        "SourceLastWriteTimeUtc": iso_utc(source_stat.st_mtime),
        "CapturedAtUtc": captured_at.isoformat().replace("+00:00", "Z"),
        "CapturedBytes": captured_bytes,
        "SnapshotPath": str(destination),
        "SnapshotSha256": digest.hexdigest().upper(),
    }
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

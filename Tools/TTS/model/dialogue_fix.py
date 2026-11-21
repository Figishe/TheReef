from collections import defaultdict
from pathlib import Path
from typing import Iterable, Protocol
import unicodedata
import uuid


class UnsafeFixError(RuntimeError):
    pass


class _StaleApproval(Protocol):
    source_path: str
    source_line: int
    vo_name: str


class _Rename(Protocol):
    old_vo_name: str
    new_vo_name: str


def _table_delimiters(raw: str) -> list[int]:
    positions: list[int] = []
    escaped = False
    for index, char in enumerate(raw):
        if escaped:
            escaped = False
        elif char == "\\":
            escaped = True
        elif char == "|":
            positions.append(index)
    return positions


def _table_cells(raw: str) -> tuple[list[int], list[str]]:
    positions = _table_delimiters(raw)
    if (
        len(positions) != 4
        or raw[: positions[0]].strip()
        or raw[positions[-1] + 1 :].strip()
    ):
        raise UnsafeFixError("dialogue row must contain exactly three table cells")
    return positions, [
        raw[positions[index] + 1 : positions[index + 1]] for index in range(3)
    ]


def replace_table_vo_cell(raw: str, value: str) -> str:
    return replace_table_cell(raw, 2, value)


def replace_table_cell(raw: str, index: int, value: str) -> str:
    positions, cells = _table_cells(raw)
    cell = cells[index]
    leading_length = len(cell) - len(cell.lstrip())
    trailing_length = len(cell) - len(cell.rstrip())
    leading = cell[:leading_length]
    trailing = cell[len(cell) - trailing_length :] if trailing_length else ""
    return raw[: positions[index] + 1] + leading + value + trailing + raw[positions[index + 1] :]


def _inside_root(root: Path, candidate: Path) -> bool:
    try:
        candidate.relative_to(root)
    except ValueError:
        return False
    return True


def clear_stale_approvals(
    dialogue_root: str | Path, stale_approvals: Iterable[_StaleApproval]
) -> None:
    root = Path(dialogue_root).resolve()
    requests = list(stale_approvals)
    prepared: dict[Path, list[str]] = {}
    grouped: dict[Path, list[_StaleApproval]] = defaultdict(list)
    seen: set[tuple[str, int]] = set()

    for request in requests:
        if not isinstance(request.source_line, int) or isinstance(request.source_line, bool):
            raise UnsafeFixError("source line must be a positive integer")
        if request.source_line < 1:
            raise UnsafeFixError("source line must be a positive integer")
        source = (root / request.source_path).resolve()
        if not _inside_root(root, source):
            raise UnsafeFixError(f"dialogue path escapes dialogue root: {request.source_path}")
        key = (str(source).casefold(), request.source_line)
        if key in seen:
            raise UnsafeFixError(
                f"duplicate dialogue target: {request.source_path}:{request.source_line}"
            )
        seen.add(key)
        grouped[source].append(request)

    for source, source_requests in grouped.items():
        if not source.is_file():
            raise UnsafeFixError(f"dialogue file does not exist: {source}")
        try:
            lines = source.read_bytes().decode("utf-8").splitlines(keepends=True)
        except UnicodeDecodeError as error:
            raise UnsafeFixError(f"dialogue file is not valid UTF-8: {source}") from error
        for request in source_requests:
            if request.source_line > len(lines):
                raise UnsafeFixError(
                    f"dialogue line does not exist: {request.source_path}:{request.source_line}"
                )
            raw = lines[request.source_line - 1]
            _, cells = _table_cells(raw)
            if not cells[2].strip():
                raise UnsafeFixError(
                    f"dialogue VO is empty: {request.source_path}:{request.source_line}"
                )
            lines[request.source_line - 1] = replace_table_vo_cell(raw, "")
        prepared[source] = lines

    for source, lines in prepared.items():
        source.write_bytes("".join(lines).encode("utf-8"))


def _safe_stem(stem: object) -> bool:
    if not isinstance(stem, str) or not stem or "." in stem or stem.endswith(" "):
        return False
    if any(char in '<>:"/\\|?*' or unicodedata.category(char) == "Cc" for char in stem):
        return False
    normalized = stem.upper()
    return normalized not in {
        "CON",
        "PRN",
        "AUX",
        "NUL",
        *(f"COM{number}" for number in range(1, 10)),
        *(f"LPT{number}" for number in range(1, 10)),
        *(f"COM{number}" for number in "¹²³"),
        *(f"LPT{number}" for number in "¹²³"),
    }


def _unused_temp(root: Path, reserved: set[str], label: str) -> Path:
    while True:
        path = root / f".dialogue-fix-{label}-{uuid.uuid4().hex}.tmp"
        key = path.name.casefold()
        if key not in reserved and not path.exists():
            reserved.add(key)
            return path


def _rollback_first_phase(moved: list[tuple[Path, Path]]) -> list[OSError]:
    errors: list[OSError] = []
    for source, temp in reversed(moved):
        try:
            temp.rename(source)
        except OSError as error:
            errors.append(error)
    return errors


def _rollback_second_phase(
    items: list[tuple[Path, Path, Path]], completed: int, root: Path, reserved: set[str]
) -> list[OSError]:
    errors: list[OSError] = []
    staged: list[tuple[Path, Path]] = []
    for index, (source, temp, target) in enumerate(items):
        current = target if index < completed else temp
        rollback_temp = _unused_temp(root, reserved, "rollback")
        try:
            current.rename(rollback_temp)
            staged.append((source, rollback_temp))
        except OSError as error:
            errors.append(error)
    for source, rollback_temp in staged:
        try:
            rollback_temp.rename(source)
        except OSError as error:
            errors.append(error)
    return errors


def apply_wav_renames(speech_dir: str | Path, renames: Iterable[_Rename]) -> None:
    root = Path(speech_dir).resolve()
    requests = list(renames)
    if not root.is_dir():
        raise UnsafeFixError(f"speech directory does not exist: {root}")

    entries: dict[str, Path] = {}
    for entry in root.iterdir():
        key = entry.name.casefold()
        if key in entries:
            raise UnsafeFixError(f"case-insensitive filesystem collision: {entry.name}")
        entries[key] = entry

    source_keys: set[str] = set()
    target_keys: set[str] = set()
    paths: list[tuple[Path, Path]] = []
    for request in requests:
        old = request.old_vo_name
        new = request.new_vo_name
        if not _safe_stem(old) or not _safe_stem(new):
            raise UnsafeFixError(f"unsafe WAV rename stem: {old!r} -> {new!r}")
        old_key = old.casefold()
        new_key = new.casefold()
        if old_key == new_key:
            raise UnsafeFixError(f"case-insensitive no-op WAV rename: {old} -> {new}")
        if old_key in source_keys:
            raise UnsafeFixError(f"duplicate WAV rename source: {old}")
        if new_key in target_keys:
            raise UnsafeFixError(f"duplicate WAV rename target: {new}")
        source_keys.add(old_key)
        target_keys.add(new_key)
        paths.append((root / f"{old}.wav", root / f"{new}.wav"))

    for request, (source, target) in zip(requests, paths, strict=True):
        existing_source = entries.get(source.name.casefold())
        if (
            existing_source is None
            or existing_source.name != source.name
            or not existing_source.is_file()
        ):
            raise UnsafeFixError(f"WAV rename source does not exist exactly: {source.name}")
        existing_target = entries.get(target.name.casefold())
        if existing_target is not None and request.new_vo_name.casefold() not in source_keys:
            raise UnsafeFixError(f"WAV rename target already exists: {existing_target.name}")

    reserved = set(entries)
    items: list[tuple[Path, Path, Path]] = []
    for source, target in paths:
        items.append((source, _unused_temp(root, reserved, "move"), target))

    moved: list[tuple[Path, Path]] = []
    try:
        for source, temp, _ in items:
            source.rename(temp)
            moved.append((source, temp))
    except OSError as error:
        rollback_errors = _rollback_first_phase(moved)
        suffix = f"; rollback errors: {len(rollback_errors)}" if rollback_errors else ""
        raise UnsafeFixError(f"WAV rename first phase failed{suffix}") from error

    completed = 0
    try:
        for _, temp, target in items:
            temp.rename(target)
            completed += 1
    except OSError as error:
        rollback_errors = _rollback_second_phase(items, completed, root, reserved)
        suffix = f"; rollback errors: {len(rollback_errors)}" if rollback_errors else ""
        raise UnsafeFixError(f"WAV rename second phase failed{suffix}") from error

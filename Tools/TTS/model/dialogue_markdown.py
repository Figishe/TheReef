from dataclasses import dataclass, field
from pathlib import Path
import re

from model.dialogue_schema import parse_actor_token, validate_uid


TABLE_HEADER = ["Кто", "Реплика", "VO"]
_SEPARATOR_RE = re.compile(r"^:?-{3,}:?$")
_EMPHASIZED_LINE_RE = re.compile(r"^(?:\*|_).+(?:\*|_)$")


class DialogueFormatError(ValueError):
    pass


@dataclass(frozen=True)
class DialogueRow:
    actor_token: str
    line: str
    approved_vo: str | None
    line_number: int


@dataclass
class DialogueSection:
    uid: str
    line_number: int
    rows: list[DialogueRow] = field(default_factory=list)
    has_table: bool = False


@dataclass
class ParsedDialogue:
    uid: str
    line_number: int
    sections: list[DialogueSection] = field(default_factory=list)


@dataclass(frozen=True)
class ParsedDialogueFile:
    source: Path
    dialogues: list[ParsedDialogue]


def _error(path: Path, line_number: int, message: str) -> DialogueFormatError:
    return DialogueFormatError(f"{path.name}:{line_number}: {message}")


def split_table_row(raw: str) -> list[str]:
    text = raw.strip()
    if not text.startswith("|") or not text.endswith("|"):
        return []

    cells: list[str] = []
    current: list[str] = []
    escaped = False
    for char in text[1:-1]:
        if escaped:
            current.append(char)
            escaped = False
        elif char == "\\":
            escaped = True
        elif char == "|":
            cells.append("".join(current).strip())
            current = []
        else:
            current.append(char)
    if escaped:
        current.append("\\")
    cells.append("".join(current).strip())
    return cells


def _is_stage_direction_row(actor: str, line: str, approved: str) -> bool:
    return not actor and not approved and bool(_EMPHASIZED_LINE_RE.fullmatch(line.strip()))


def _normalize_header_cells(cells: list[str]) -> list[str]:
    if len(cells) == 3:
        return cells
    if len(cells) > 3 and all(not cell for cell in cells[3:]):
        return cells[:3]
    return cells


def _normalize_separator_cells(cells: list[str]) -> list[str]:
    if len(cells) == 3:
        return cells
    if len(cells) > 3 and all(_SEPARATOR_RE.fullmatch(cell) for cell in cells[3:]):
        return cells[:3]
    return cells


def _normalize_dialogue_row_cells(cells: list[str]) -> list[str]:
    if len(cells) == 3:
        return cells
    if len(cells) > 3 and all(not cell for cell in cells[3:]):
        return cells[:3]
    return cells


def parse_dialogue_file(path: str | Path) -> ParsedDialogueFile:
    source = Path(path)
    lines = source.read_text(encoding="utf-8").splitlines()
    dialogues: list[ParsedDialogue] = []
    current_dialogue: ParsedDialogue | None = None
    current_section: DialogueSection | None = None
    fence_char: str | None = None
    fence_length = 0
    index = 0

    while index < len(lines):
        raw = lines[index]
        line_number = index + 1
        stripped = raw.lstrip()

        if fence_char is not None:
            if re.fullmatch(re.escape(fence_char) + "{" + str(fence_length) + ",}\\s*", stripped):
                fence_char = None
                fence_length = 0
            index += 1
            continue

        fence_match = re.match(r"(`{3,}|~{3,})", stripped)
        if fence_match:
            fence_char = fence_match.group(1)[0]
            fence_length = len(fence_match.group(1))
            index += 1
            continue

        if raw.startswith("# "):
            uid_text = raw[2:].strip()
            try:
                uid = validate_uid(uid_text)
            except ValueError as exc:
                raise _error(source, line_number, str(exc)) from exc
            current_dialogue = ParsedDialogue(uid=uid, line_number=line_number)
            dialogues.append(current_dialogue)
            current_section = None
            index += 1
            continue

        if raw.startswith("## "):
            if current_dialogue is None:
                raise _error(source, line_number, "section before dialogue")
            uid_text = raw[3:].strip()
            try:
                uid = validate_uid(uid_text)
            except ValueError as exc:
                raise _error(source, line_number, str(exc)) from exc
            if uid == "main":
                raise _error(source, line_number, "explicit main section is not allowed")
            if any(section.uid == uid for section in current_dialogue.sections):
                raise _error(source, line_number, f"duplicate section UID: {uid}")
            current_section = DialogueSection(uid=uid, line_number=line_number)
            current_dialogue.sections.append(current_section)
            index += 1
            continue

        if raw.strip().startswith("|"):
            if current_dialogue is None:
                raise _error(source, line_number, "table before dialogue")
            if current_section is None:
                current_section = DialogueSection(uid="main", line_number=line_number)
                current_dialogue.sections.append(current_section)
            if current_section.has_table:
                raise _error(source, line_number, "multiple tables in one section")
            if _normalize_header_cells(split_table_row(raw)) != TABLE_HEADER:
                raise _error(source, line_number, "expected table header: Кто | Реплика | VO")
            if index + 1 >= len(lines):
                raise _error(source, line_number, "missing table separator")
            separator = _normalize_separator_cells(split_table_row(lines[index + 1]))
            if len(separator) != 3 or not all(_SEPARATOR_RE.fullmatch(cell) for cell in separator):
                raise _error(source, index + 2, "invalid table separator")

            current_section.has_table = True
            index += 2
            while index < len(lines) and lines[index].strip().startswith("|"):
                row_line_number = index + 1
                cells = _normalize_dialogue_row_cells(split_table_row(lines[index]))
                if len(cells) != 3:
                    raise _error(source, row_line_number, "dialogue row must have three cells")
                actor, line, approved = cells
                if not actor and not line and not approved:
                    index += 1
                    continue
                if _is_stage_direction_row(actor, line, approved):
                    index += 1
                    continue
                if actor and not line and not approved:
                    index += 1
                    continue
                if not actor or not line:
                    raise _error(source, row_line_number, "dialogue row requires speaker and line")
                try:
                    parse_actor_token(actor)
                except ValueError as exc:
                    raise _error(source, row_line_number, str(exc)) from exc
                current_section.rows.append(
                    DialogueRow(
                        actor_token=actor,
                        line=line.replace("<br>", "\n"),
                        approved_vo=approved or None,
                        line_number=row_line_number,
                    )
                )
                index += 1
            continue

        index += 1

    if not dialogues:
        raise _error(source, 1, "file contains no dialogues")
    for dialogue in dialogues:
        if not dialogue.sections:
            raise _error(source, dialogue.line_number, f"dialogue has no sections: {dialogue.uid}")
        for section in dialogue.sections:
            if not section.has_table:
                raise _error(source, section.line_number, f"section has no dialogue table: {section.uid}")

    return ParsedDialogueFile(source=source, dialogues=dialogues)

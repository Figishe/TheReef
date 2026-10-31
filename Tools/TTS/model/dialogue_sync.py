from collections import Counter, defaultdict
from dataclasses import dataclass
from difflib import SequenceMatcher
from enum import StrEnum
from typing import Any

import pandas as pd


class Severity(StrEnum):
    INFO = "info"
    WARNING = "warning"
    ERROR = "error"


@dataclass(frozen=True)
class Finding:
    severity: Severity
    code: str
    message: str
    source_path: str | None = None
    source_line: int | None = None
    vo_name: str | None = None
    old_vo_name: str | None = None
    new_vo_name: str | None = None


@dataclass(frozen=True)
class Rename:
    old_vo_name: str
    new_vo_name: str
    source_path: str
    source_line: int


@dataclass(frozen=True)
class StaleApproval:
    source_path: str
    source_line: int
    vo_name: str


@dataclass(frozen=True)
class DialogueChanges:
    renames: tuple[Rename, ...]
    stale_approvals: tuple[StaleApproval, ...]
    findings: tuple[Finding, ...]


VoiceKey = tuple[Any, Any, Any, Any]
DisplayKey = tuple[Any, Any, Any]
REQUIRED_COLUMNS = (
    "section",
    "speaker",
    "mood",
    "line",
    "line_tts",
    "vo_name",
    "approved_vo",
    "source_path",
    "source_line",
)


def is_video_section(name: str) -> bool:
    return "_VIDEO_" in f"_{name.upper()}_"


def exclude_video_sections(df: pd.DataFrame) -> pd.DataFrame:
    names = df["section"] if "section" in df.columns else df["vo_name"]
    return df.loc[~names.astype(str).map(is_video_section)]


def _voice_key(row: dict[str, Any]) -> VoiceKey:
    return row["speaker"], row["mood"], row["line"], row["line_tts"]


def _display_key(row: dict[str, Any]) -> DisplayKey:
    return row["speaker"], row["mood"], row["line"]


def _has_approval(value: Any) -> bool:
    if value is None or value is pd.NA:
        return False
    try:
        if pd.isna(value):
            return False
    except (TypeError, ValueError):
        pass
    return bool(str(value).strip())


def _location(row: dict[str, Any]) -> tuple[str, int]:
    return str(row["source_path"]), int(row["source_line"])


def _validate_frame(frame: pd.DataFrame, frame_name: str) -> None:
    missing = [column for column in REQUIRED_COLUMNS if column not in frame.columns]
    if missing:
        raise ValueError(f"{frame_name} is missing required column(s): {', '.join(missing)}")
    for column in REQUIRED_COLUMNS:
        if column != "approved_vo" and frame[column].isna().any():
            raise ValueError(f"{frame_name} contains null values in required column: {column}")


def _unique_pairs(
    old_rows: list[dict[str, Any]],
    new_rows: list[dict[str, Any]],
    old_indexes: set[int],
    new_indexes: set[int],
    key,
) -> list[tuple[int, int]]:
    old_by_key: dict[Any, list[int]] = defaultdict(list)
    new_by_key: dict[Any, list[int]] = defaultdict(list)
    for index in old_indexes:
        old_by_key[key(old_rows[index])].append(index)
    for index in new_indexes:
        new_by_key[key(new_rows[index])].append(index)
    return [
        (old_by_key[value][0], new_by_key[value][0])
        for value in old_by_key.keys() & new_by_key.keys()
        if len(old_by_key[value]) == len(new_by_key[value]) == 1
    ]


def compare_dialogues(baseline_df: pd.DataFrame, current_df: pd.DataFrame) -> DialogueChanges:
    _validate_frame(baseline_df, "baseline_df")
    _validate_frame(current_df, "current_df")
    baseline_df = exclude_video_sections(baseline_df)
    current_df = exclude_video_sections(current_df)
    renames: list[Rename] = []
    stale_approvals: list[StaleApproval] = []
    findings: list[Finding] = []

    baseline_sections = {
        section: group.to_dict("records") for section, group in baseline_df.groupby("section", sort=False)
    }
    current_sections = {
        section: group.to_dict("records") for section, group in current_df.groupby("section", sort=False)
    }

    for section in sorted(baseline_sections.keys() | current_sections.keys(), key=str):
        section_rename_start = len(renames)
        section_stale_start = len(stale_approvals)
        section_finding_start = len(findings)
        old_rows = baseline_sections.get(section, [])
        new_rows = current_sections.get(section, [])
        old_keys = [_voice_key(row) for row in old_rows]
        new_keys = [_voice_key(row) for row in new_rows]
        old_counts = Counter(old_keys)
        new_counts = Counter(new_keys)
        matched_old: set[int] = set()
        matched_new: set[int] = set()
        equivalent_pairs: list[tuple[int, int]] = []
        changed_pairs: list[tuple[int, int]] = []
        ambiguous_rows: list[dict[str, Any]] = []

        matcher = SequenceMatcher(a=old_keys, b=new_keys, autojunk=False)
        for block in matcher.get_matching_blocks():
            for offset in range(block.size):
                old_index = block.a + offset
                new_index = block.b + offset
                matched_old.add(old_index)
                matched_new.add(new_index)
                equivalent_pairs.append((old_index, new_index))

        unmatched_old = set(range(len(old_rows))) - matched_old
        unmatched_new = set(range(len(new_rows))) - matched_new
        for old_index, new_index in _unique_pairs(
            old_rows, new_rows, unmatched_old, unmatched_new, _voice_key
        ):
            unmatched_old.remove(old_index)
            unmatched_new.remove(new_index)
            equivalent_pairs.append((old_index, new_index))

        for old_index, new_index in _unique_pairs(
            old_rows, new_rows, unmatched_old, unmatched_new, _display_key
        ):
            unmatched_old.remove(old_index)
            unmatched_new.remove(new_index)
            changed_pairs.append((old_index, new_index))

        if len(unmatched_old) == len(unmatched_new) == 1:
            changed_pairs.append((unmatched_old.pop(), unmatched_new.pop()))
        elif unmatched_old and unmatched_new:
            ambiguous_rows.extend(new_rows[index] for index in unmatched_new)

        for old_index, new_index in equivalent_pairs:
            old_row = old_rows[old_index]
            new_row = new_rows[new_index]
            old_vo_name = str(old_row["vo_name"])
            new_vo_name = str(new_row["vo_name"])
            if old_vo_name == new_vo_name:
                continue
            key = _voice_key(new_row)
            if old_counts[key] != 1 or new_counts[key] != 1:
                ambiguous_rows.append(new_row)
                continue
            source_path, source_line = _location(new_row)
            renames.append(Rename(old_vo_name, new_vo_name, source_path, source_line))
            findings.append(
                Finding(
                    Severity.INFO,
                    "WAV_RENAME_AVAILABLE",
                    f"Existing WAV can be renamed from {old_vo_name} to {new_vo_name}.",
                    source_path=source_path,
                    source_line=source_line,
                    vo_name=new_vo_name,
                    old_vo_name=old_vo_name,
                    new_vo_name=new_vo_name,
                )
            )

        for _, new_index in changed_pairs:
            new_row = new_rows[new_index]
            if not _has_approval(new_row.get("approved_vo")):
                continue
            source_path, source_line = _location(new_row)
            vo_name = str(new_row["vo_name"])
            stale_approvals.append(StaleApproval(source_path, source_line, vo_name))
            findings.append(
                Finding(
                    Severity.ERROR,
                    "STALE_VO_APPROVAL",
                    "Voice approval is stale because the dialogue voice content changed.",
                    source_path=source_path,
                    source_line=source_line,
                    vo_name=vo_name,
                )
            )

        if ambiguous_rows:
            del renames[section_rename_start:]
            del stale_approvals[section_stale_start:]
            del findings[section_finding_start:]
            source_row = min(ambiguous_rows, key=_location)
            source_path, source_line = _location(source_row)
            findings.append(
                Finding(
                    Severity.WARNING,
                    "AMBIGUOUS_DIALOGUE_CHANGE",
                    "Dialogue changes are ambiguous; no automatic rename or approval fix is safe.",
                    source_path=source_path,
                    source_line=source_line,
                    vo_name=str(source_row["vo_name"]),
                )
            )

    renames.sort(key=lambda item: (item.source_path, item.source_line, item.old_vo_name, item.new_vo_name))
    stale_approvals.sort(key=lambda item: (item.source_path, item.source_line, item.vo_name))
    findings.sort(
        key=lambda item: (
            item.source_path or "",
            item.source_line if item.source_line is not None else -1,
            item.code,
            item.vo_name or "",
        )
    )
    return DialogueChanges(tuple(renames), tuple(stale_approvals), tuple(findings))

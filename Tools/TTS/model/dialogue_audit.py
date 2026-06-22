import re
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Iterable

import pandas as pd

from model.daedalus_generator import normalize_output_comment
from model.dialogue_sync import Finding, Severity


OUTPUT_RE = re.compile(
    r"^[ \t]*AI_Output\s*\(\s*(?P<speaker>[A-Za-z_]\w*)\s*,\s*[^,]+,\s*"
    r'"(?P<vo_name>DIA_[^"]+)"\s*\)\s*;\s*//(?P<comment>[^\r\n]*)',
    re.IGNORECASE | re.MULTILINE,
)
BLOCK_COMMENT_RE = re.compile(r"/\*.*?\*/", re.DOTALL)
REQUIRED_COLUMNS = (
    "vo_name",
    "speaker",
    "line",
    "approved_vo",
    "source_path",
    "source_line",
)


@dataclass(frozen=True)
class _ScriptOutput:
    speaker: str
    vo_name: str
    comment: str
    source_path: str
    source_line: int


def _row_location(row: dict[str, Any]) -> tuple[str, int]:
    return str(row["source_path"]), int(row["source_line"])


def _validate_frame(df: pd.DataFrame) -> None:
    missing = [column for column in REQUIRED_COLUMNS if column not in df.columns]
    if missing:
        raise ValueError(f"df is missing required column(s): {', '.join(missing)}")
    for column in REQUIRED_COLUMNS:
        if column != "approved_vo" and df[column].isna().any():
            raise ValueError(f"df contains null values in required column: {column}")


def _finding_for_row(row: dict[str, Any], severity: Severity, code: str, message: str) -> Finding:
    source_path, source_line = _row_location(row)
    return Finding(
        severity,
        code,
        message,
        source_path=source_path,
        source_line=source_line,
        vo_name=str(row["vo_name"]),
    )


def _finding_sort_key(finding: Finding) -> tuple[str, int, str, str]:
    return (
        finding.source_path or "",
        finding.source_line or -1,
        finding.code,
        finding.vo_name or "",
    )


def _script_paths(script_roots: Iterable[str | Path]) -> list[Path]:
    paths: set[Path] = set()
    for root_value in script_roots:
        root = Path(root_value)
        if root.is_file() and root.suffix.lower() == ".d":
            paths.add(root)
        elif root.is_dir():
            paths.update(path for path in root.rglob("*") if path.is_file() and path.suffix.lower() == ".d")
    return sorted(paths, key=lambda path: (str(path).casefold(), str(path)))


def _strip_block_comments(text: str) -> str:
    return BLOCK_COMMENT_RE.sub(
        lambda match: re.sub(r"[^\r\n]", " ", match.group()),
        text,
    )


def _index_script_outputs(script_roots: Iterable[str | Path]) -> dict[str, list[_ScriptOutput]]:
    outputs: dict[str, list[_ScriptOutput]] = defaultdict(list)
    for path in _script_paths(script_roots):
        text = path.read_text(encoding="cp1251")
        code = _strip_block_comments(text)
        for match in OUTPUT_RE.finditer(code):
            output = _ScriptOutput(
                speaker=match.group("speaker"),
                vo_name=match.group("vo_name"),
                comment=match.group("comment").strip(),
                source_path=str(path),
                source_line=text.count("\n", 0, match.start()) + 1,
            )
            outputs[output.vo_name.casefold()].append(output)
    return outputs


def audit_scripts(df: pd.DataFrame, script_roots: Iterable[str | Path]) -> tuple[Finding, ...]:
    _validate_frame(df)
    indexed = _index_script_outputs(script_roots)
    expected_names = {str(vo_name).casefold() for vo_name in df["vo_name"]}
    findings: list[Finding] = []

    for key in sorted(indexed):
        occurrences = indexed[key]
        if len(occurrences) < 2:
            continue
        first = occurrences[0]
        sites = "; ".join(
            f"{occurrence.source_path}:{occurrence.source_line}"
            for occurrence in occurrences
        )
        findings.append(
            Finding(
                Severity.ERROR,
                "DUPLICATE_SCRIPT_OUTPUT",
                f"Dialogue output {first.vo_name} occurs at multiple script sites: {sites}.",
                source_path=first.source_path,
                source_line=first.source_line,
                vo_name=first.vo_name,
            )
        )

    for row in df.to_dict("records"):
        vo_name = str(row["vo_name"])
        occurrences = indexed.get(vo_name.casefold(), [])
        if not occurrences:
            findings.append(
                _finding_for_row(
                    row,
                    Severity.ERROR,
                    "MISSING_SCRIPT_OUTPUT",
                    f"Dialogue output {vo_name} is missing from the scripts.",
                )
            )
            continue
        if len(occurrences) > 1:
            continue

        occurrence = occurrences[0]
        dialogue_path, dialogue_line = _row_location(row)
        dialogue_location = f"{dialogue_path}:{dialogue_line}"
        expected_comment = normalize_output_comment(str(row["line"])).strip()
        actual_comment = normalize_output_comment(occurrence.comment).strip()
        if actual_comment != expected_comment:
            findings.append(
                Finding(
                    Severity.ERROR,
                    "SCRIPT_TEXT_MISMATCH",
                    f"Script comment for {vo_name}: expected {expected_comment!r}, "
                    f"actual {actual_comment!r}; dialogue source {dialogue_location}.",
                    source_path=occurrence.source_path,
                    source_line=occurrence.source_line,
                    vo_name=vo_name,
                )
            )
        expects_hero = str(row["speaker"]).casefold() == "hero"
        script_uses_hero = occurrence.speaker.casefold() in {"hero", "other"}
        if expects_hero != script_uses_hero:
            expected_speaker = "hero" if expects_hero else f"non-hero ({row['speaker']})"
            findings.append(
                Finding(
                    Severity.ERROR,
                    "SCRIPT_SPEAKER_MISMATCH",
                    f"First speaker argument for {vo_name}: expected {expected_speaker}, "
                    f"actual {occurrence.speaker}; dialogue source {dialogue_location}.",
                    source_path=occurrence.source_path,
                    source_line=occurrence.source_line,
                    vo_name=vo_name,
                )
            )

    for key in sorted(indexed):
        if key in expected_names:
            continue
        occurrence = indexed[key][0]
        findings.append(
            Finding(
                Severity.WARNING,
                "UNEXPECTED_SCRIPT_OUTPUT",
                f"Script output {occurrence.vo_name} has no dialogue row.",
                source_path=occurrence.source_path,
                source_line=occurrence.source_line,
                vo_name=occurrence.vo_name,
            )
        )
    return tuple(sorted(findings, key=_finding_sort_key))


def _has_approval(value: Any) -> bool:
    if value is None or value is pd.NA:
        return False
    try:
        if pd.isna(value):
            return False
    except (TypeError, ValueError):
        pass
    return bool(str(value).strip())


def audit_wavs(df: pd.DataFrame, speech_dir: str | Path) -> tuple[Finding, ...]:
    _validate_frame(df)
    speech_path = Path(speech_dir)
    if not speech_path.is_dir():
        return (
            Finding(
                Severity.ERROR,
                "SPEECH_DIRECTORY_MISSING",
                f"Speech directory does not exist: {speech_path}",
                source_path=str(speech_path),
            ),
        )

    wav_paths = sorted(
        (
            path
            for path in speech_path.rglob("*")
            if path.is_file() and path.suffix.casefold() == ".wav"
        ),
        key=lambda path: (path.name.casefold(), path.name),
    )
    wavs: dict[str, Path] = {}
    for path in wav_paths:
        wavs.setdefault(path.stem.casefold(), path)
    expected_names = {str(vo_name).casefold() for vo_name in df["vo_name"]}
    findings: list[Finding] = []
    for row in df.to_dict("records"):
        vo_name = str(row["vo_name"])
        present = vo_name.casefold() in wavs
        approved = _has_approval(row.get("approved_vo"))
        if approved and not present:
            findings.append(
                _finding_for_row(
                    row,
                    Severity.ERROR,
                    "MISSING_APPROVED_WAV",
                    f"Approved dialogue {vo_name} has no WAV file.",
                )
            )
        elif not approved and not present:
            findings.append(
                _finding_for_row(
                    row,
                    Severity.WARNING,
                    "MISSING_UNAPPROVED_WAV",
                    f"Unapproved dialogue {vo_name} has no WAV file.",
                )
            )
        elif not approved:
            findings.append(
                _finding_for_row(
                    row,
                    Severity.INFO,
                    "UNAPPROVED_WAV_PRESENT",
                    f"Unapproved dialogue {vo_name} already has a WAV file.",
                )
            )

    for key in sorted(wavs):
        if key in expected_names:
            continue
        path = wavs[key]
        findings.append(
            Finding(
                Severity.WARNING,
                "UNEXPECTED_WAV",
                f"WAV file {path.name} has no dialogue row.",
                source_path=str(path),
                vo_name=path.stem,
            )
        )
    return tuple(sorted(findings, key=_finding_sort_key))

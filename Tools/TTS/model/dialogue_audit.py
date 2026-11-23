import re
from collections import defaultdict
from collections.abc import Mapping
from dataclasses import dataclass, replace
from pathlib import Path
from typing import Any, Iterable

import pandas as pd

from model.dialogue_model import normalize_output_comment
from model.dialogue_sync import Finding, Severity, exclude_video_sections, is_video_section


OUTPUT_RE = re.compile(
    r"^[ \t]*AI_Output\s*\(\s*(?P<speaker>[A-Za-z_]\w*)\s*,\s*[^,]+,\s*"
    r'"(?P<vo_name>DIA_[^"]+)"\s*\)\s*;\s*//(?P<comment>[^\r\n]*)',
    re.IGNORECASE | re.MULTILINE,
)
DEFAULT_SCRIPT_ENCODING = "cp1251"
SVM_OUTPUT_RE = re.compile(
    r'^[ \t]*[A-Za-z_]\w*\s*=\s*"(?P<vo_name>DIA_[^"]+)"\s*;\s*'
    r'//(?P<comment>[^\r\n]*)',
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
    speaker: str | None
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


def _message_detail(label: str, value: str) -> str:
    lines = value.splitlines() or [""]
    if len(lines) == 1:
        return f"{label}: {lines[0]}"
    return f"{label}:\n" + "\n".join(f"  {line}" for line in lines)


def _script_location_detail(
    occurrences: list[_ScriptOutput],
    repository_root: Path | None,
) -> str | None:
    if not occurrences:
        return None
    occurrence = occurrences[0]
    script_path = Path(occurrence.source_path)
    if repository_root is not None:
        try:
            script_path = script_path.resolve().relative_to(repository_root)
        except ValueError:
            pass
    return f"Script: {script_path.as_posix()}:{occurrence.source_line}"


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


def _index_script_outputs(
    script_roots: Iterable[str | Path], script_encoding: str
) -> dict[str, list[_ScriptOutput]]:
    outputs: dict[str, list[_ScriptOutput]] = defaultdict(list)
    for path in _script_paths(script_roots):
        text = path.read_text(encoding=script_encoding)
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
        if path.name.casefold() == "svm.d":
            for match in SVM_OUTPUT_RE.finditer(code):
                output = _ScriptOutput(
                    speaker=None,
                    vo_name=match.group("vo_name"),
                    comment=match.group("comment").strip(),
                    source_path=str(path),
                    source_line=text.count("\n", 0, match.start()) + 1,
                )
                outputs[output.vo_name.casefold()].append(output)
    return outputs


def add_script_location_details(
    findings: Iterable[Finding],
    script_roots: Iterable[str | Path],
    repository_root: str | Path,
    *,
    script_encoding: str = DEFAULT_SCRIPT_ENCODING,
) -> tuple[Finding, ...]:
    indexed = _index_script_outputs(script_roots, script_encoding)
    root = Path(repository_root).resolve()
    enriched: list[Finding] = []
    for finding in findings:
        source_path = Path(finding.source_path) if finding.source_path else None
        if (
            "\nScript: " in finding.message
            or (source_path is not None and source_path.suffix.casefold() == ".d")
        ):
            enriched.append(finding)
            continue

        vo_name = finding.vo_name or finding.new_vo_name or finding.old_vo_name
        occurrences = indexed.get(vo_name.casefold(), []) if vo_name else []
        script_detail = _script_location_detail(occurrences, root)
        if script_detail is None:
            enriched.append(finding)
            continue
        enriched.append(replace(finding, message=f"{finding.message}\n{script_detail}"))
    return tuple(enriched)


def add_wav_location_details(
    findings: Iterable[Finding],
    speech_dir: str | Path,
) -> tuple[Finding, ...]:
    speech_path = Path(speech_dir)
    wavs: dict[str, Path] = {}
    if speech_path.is_dir():
        wav_paths = sorted(
            (
                path
                for path in speech_path.rglob("*")
                if path.is_file() and path.suffix.casefold() == ".wav"
            ),
            key=lambda path: (path.name.casefold(), path.name),
        )
        for path in wav_paths:
            wavs.setdefault(path.stem.casefold(), path)

    enriched: list[Finding] = []
    for finding in findings:
        source_path = Path(finding.source_path) if finding.source_path else None
        if (
            "\nWAV: " in finding.message
            or (source_path is not None and source_path.suffix.casefold() == ".wav")
        ):
            enriched.append(finding)
            continue

        wav_path = None
        candidates = (finding.vo_name, finding.new_vo_name, finding.old_vo_name)
        for vo_name in candidates:
            if vo_name and vo_name.casefold() in wavs:
                wav_path = wavs[vo_name.casefold()]
                break
        if wav_path is None:
            enriched.append(finding)
            continue

        wav_detail = f"WAV: {wav_path.absolute().as_uri()}"
        enriched.append(replace(finding, message=f"{finding.message}\n{wav_detail}"))
    return tuple(enriched)


def audit_scripts(
    df: pd.DataFrame,
    script_roots: Iterable[str | Path],
    *,
    script_encoding: str = DEFAULT_SCRIPT_ENCODING,
    hero_voice_proxies: Mapping[tuple[str, str], Path] | None = None,
) -> tuple[Finding, ...]:
    _validate_frame(df)
    df = exclude_video_sections(df)
    indexed = _index_script_outputs(script_roots, script_encoding)
    expected_names = {str(vo_name).casefold() for vo_name in df["vo_name"]}
    findings: list[Finding] = []

    for row in df.to_dict("records"):
        vo_name = str(row["vo_name"])
        occurrences = indexed.get(vo_name.casefold(), [])
        if not occurrences:
            findings.append(
                _finding_for_row(
                    row,
                    Severity.WARNING,
                    "MISSING_SCRIPT_OUTPUT",
                    _message_detail("dialogue text", str(row["line"])),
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
                    "Script comment does not match the dialogue.\n"
                    + _message_detail("expected", expected_comment)
                    + "\n"
                    + _message_detail("actual  ", actual_comment)
                    + f"\ndialogue source: {dialogue_location}",
                    source_path=occurrence.source_path,
                    source_line=occurrence.source_line,
                    vo_name=vo_name,
                )
            )
        expects_hero = str(row["speaker"]).casefold() == "hero"
        # SVM assignments have no speaker argument; the owning NPC selects them.
        script_speaker = occurrence.speaker.casefold() if occurrence.speaker is not None else None
        script_uses_hero = script_speaker in {"hero", "other"} if script_speaker is not None else None
        if script_uses_hero is not None and expects_hero != script_uses_hero:
            if script_speaker == "hero" and hero_voice_proxies:
                proxy_script = hero_voice_proxies.get((dialogue_path, row.get("section")))
                if proxy_script == Path(occurrence.source_path).resolve():
                    continue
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
        if key in expected_names or is_video_section(key):
            continue
        occurrence = indexed[key][0]
        findings.append(
            Finding(
                Severity.WARNING,
                "UNEXPECTED_SCRIPT_OUTPUT",
                "Script output has no dialogue row.",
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


def audit_wavs(
    df: pd.DataFrame,
    speech_dir: str | Path,
    *,
    script_roots: Iterable[str | Path] = (),
    repository_root: str | Path | None = None,
    script_encoding: str = DEFAULT_SCRIPT_ENCODING,
) -> tuple[Finding, ...]:
    _validate_frame(df)
    df = exclude_video_sections(df)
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
    script_outputs = _index_script_outputs(script_roots, script_encoding)
    root_path = Path(repository_root).resolve() if repository_root is not None else None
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
                    f"Approved dialogue has no WAV file: {row['line']}",
                )
            )
        elif not approved and not present:
            message = "Unapproved dialogue has no WAV file."
            script_detail = _script_location_detail(
                script_outputs.get(vo_name.casefold(), []), root_path
            )
            if script_detail:
                message += f"\n{script_detail}"
            findings.append(
                _finding_for_row(
                    row,
                    Severity.WARNING,
                    "MISSING_UNAPPROVED_WAV",
                    message,
                )
            )
        elif not approved:
            wav_path = wavs[vo_name.casefold()].absolute()
            message = (
                "Unapproved dialogue already has a WAV file."
                f"\nWAV: {Path(wav_path).as_uri()}"
            )
            script_detail = _script_location_detail(
                script_outputs.get(vo_name.casefold(), []), root_path
            )
            if script_detail:
                message += f"\n{script_detail}"
            findings.append(
                _finding_for_row(
                    row,
                    Severity.INFO,
                    "UNAPPROVED_WAV_PRESENT",
                    message,
                )
            )

    for key in sorted(wavs):
        if key in expected_names or is_video_section(key):
            continue
        path = wavs[key]
        findings.append(
            Finding(
                Severity.WARNING,
                "UNEXPECTED_WAV",
                "WAV file has no dialogue row.",
                source_path=str(path),
                vo_name=path.stem,
            )
        )
    return tuple(sorted(findings, key=_finding_sort_key))

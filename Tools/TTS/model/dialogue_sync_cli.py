import argparse
import codecs
from collections.abc import Sequence
import csv
from io import StringIO
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import tomllib
from typing import TextIO
from uuid import uuid4

from apply_ou import apply_translations, parse_translations
from model.dialogue_audit import (
    DEFAULT_SCRIPT_ENCODING,
    add_script_location_details,
    add_wav_location_details,
    audit_scripts,
    audit_wavs,
)
from model.dialogue_fix import UnsafeFixError, apply_wav_renames, clear_stale_approvals
from model.dialogue_model import DialogueModel
from model.dialogue_sync import DialogueChanges, Finding, Severity, compare_dialogues


SEVERITY_RANK = {
    Severity.ERROR: 0,
    Severity.WARNING: 1,
    Severity.INFO: 2,
}
FINDING_CODES = (
    "AMBIGUOUS_DIALOGUE_CHANGE",
    "BASELINE_UNAVAILABLE",
    "MISSING_APPROVED_WAV",
    "MISSING_SCRIPT_OUTPUT",
    "MISSING_UNAPPROVED_WAV",
    "SCRIPT_SPEAKER_MISMATCH",
    "SCRIPT_TEXT_MISMATCH",
    "SPEECH_DIRECTORY_MISSING",
    "STALE_VO_APPROVAL",
    "UNAPPROVED_WAV_PRESENT",
    "UNEXPECTED_SCRIPT_OUTPUT",
    "UNEXPECTED_WAV",
    "UNSAFE_FIX",
    "WAV_RENAME_AVAILABLE",
)
CSV_FIELDS = (
    "severity",
    "code",
    "source_path",
    "source_line",
    "vo_name",
    "old_vo_name",
    "new_vo_name",
    "message",
)


def _git(vault_root: Path, *args: str) -> subprocess.CompletedProcess[bytes]:
    return subprocess.run(
        ["git", *args],
        cwd=vault_root,
        check=True,
        capture_output=True,
    )


def _safe_git_path(raw: str) -> PurePosixPath:
    path = PurePosixPath(raw)
    if path.is_absolute() or ".." in path.parts:
        raise ValueError(f"unsafe path in Git tree: {raw}")
    return path


def load_model_from_git(vault_root: str | Path, ref: str) -> DialogueModel:
    vault = Path(vault_root)
    listing = _git(
        vault,
        "ls-tree",
        "-r",
        "--name-only",
        ref,
        "--",
        "Story/Dialogues",
    ).stdout.decode("utf-8")
    dialogue_paths = [line for line in listing.splitlines() if line.endswith(".md")]
    snapshot_paths = [*dialogue_paths, "Story/Dialogue TTS corrections.md"]

    snapshot_root = vault.parent / f".dialogue-sync-{uuid4().hex}"
    snapshot_root.mkdir()
    try:
        for raw_path in snapshot_paths:
            relative = _safe_git_path(raw_path)
            destination = snapshot_root.joinpath(*relative.parts)
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_bytes(_git(vault, "show", f"{ref}:{raw_path}").stdout)
        return DialogueModel.from_directory(
            snapshot_root / "Story" / "Dialogues",
            tts_corrections_path=snapshot_root / "Story" / "Dialogue TTS corrections.md",
        )
    finally:
        shutil.rmtree(snapshot_root, ignore_errors=True)


def _repository_root() -> Path:
    return Path(__file__).resolve().parents[3]


def _current_model(repository_root: Path) -> DialogueModel:
    if repository_root == _repository_root():
        return DialogueModel.from_repository()
    vault = repository_root / "Obsidian"
    return DialogueModel.from_directory(
        vault / "Story" / "Dialogues",
        tts_corrections_path=vault / "Story" / "Dialogue TTS corrections.md",
    )


def _resolve_path(repository_root: Path, value: Path | None, default: Path) -> Path:
    path = default if value is None else value
    return path if path.is_absolute() else repository_root / path


def _finding_key(finding: Finding) -> tuple[int, str, int, str, str]:
    return (
        SEVERITY_RANK[finding.severity],
        finding.source_path or "",
        finding.source_line if finding.source_line is not None else -1,
        finding.code,
        finding.vo_name or finding.new_vo_name or finding.old_vo_name or "",
    )


def _display_path(source_path: str, repository_root: Path) -> str:
    path = Path(source_path)
    if not path.is_absolute():
        dialogue_path = repository_root / "Obsidian" / "Story" / "Dialogues" / path
        if dialogue_path.exists():
            return dialogue_path.relative_to(repository_root).as_posix()
        if (repository_root / path).exists():
            return path.as_posix()
        return source_path

    try:
        return path.relative_to(repository_root).as_posix()
    except ValueError:
        return source_path


def _print_finding(
    finding: Finding,
    repository_root: Path,
    stream: TextIO,
) -> None:
    location = ""
    if finding.source_path:
        location = f" {_display_path(finding.source_path, repository_root)}"
        if finding.source_line is not None:
            location += f":{finding.source_line}"
    print(f"{finding.severity.value.upper()} {finding.code}{location}", file=stream)
    if finding.vo_name:
        print(f"  OU: {finding.vo_name}", file=stream)
    message_lines = finding.message.splitlines() or [""]
    for line in message_lines:
        print(f"  {line}", file=stream)
    print(file=stream)


def _print_fix_plan(changes: DialogueChanges, stream: TextIO) -> None:
    for stale in changes.stale_approvals:
        print(
            f"CLEAR_VO {stale.source_path}:{stale.source_line} [{stale.vo_name}]",
            file=stream,
        )
    for rename in changes.renames:
        print(f"RENAME_WAV {rename.old_vo_name} -> {rename.new_vo_name}", file=stream)


def _write_csv(
    output_path: Path,
    findings: Sequence[Finding],
    repository_root: Path,
) -> None:
    with output_path.open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=CSV_FIELDS)
        writer.writeheader()
        for finding in findings:
            writer.writerow(
                {
                    "severity": finding.severity.value,
                    "code": finding.code,
                    "source_path": (
                        _display_path(finding.source_path, repository_root)
                        if finding.source_path
                        else ""
                    ),
                    "source_line": finding.source_line if finding.source_line is not None else "",
                    "vo_name": finding.vo_name or "",
                    "old_vo_name": finding.old_vo_name or "",
                    "new_vo_name": finding.new_vo_name or "",
                    "message": finding.message,
                }
            )


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Audit Markdown dialogue voice synchronization")
    subparsers = parser.add_subparsers(dest="command", required=True)
    for name in ("audit", "fix"):
        command = subparsers.add_parser(name)
        command.add_argument("--base", default="HEAD")
        command.add_argument("--speech-dir", type=Path)
        command.add_argument("--scripts-root", type=Path)
        command.add_argument(
            "--script-encoding",
            default=DEFAULT_SCRIPT_ENCODING,
            help=f"Daedalus script encoding (default: {DEFAULT_SCRIPT_ENCODING})",
        )
        command.add_argument(
            "--output",
            type=Path,
            help="also write the filtered findings to a file",
        )
        command.add_argument(
            "--output-format",
            choices=("text", "csv"),
            default="text",
            help="output file format (default: text)",
        )
        command.add_argument(
            "--error-type",
            action="append",
            type=str.upper,
            choices=FINDING_CODES,
            metavar="CODE",
            help="show only this finding code; repeat to select multiple codes",
        )
        if name == "fix":
            command.add_argument("--apply", action="store_true")
        else:
            command.add_argument(
                "--fix-subtitles",
                action="store_true",
                help="synchronize AI_Output comments from Markdown before auditing",
            )
    return parser


def _load_hero_voice_proxies(root: Path) -> dict[tuple[str, str], Path]:
    config_path = root / "Tools" / "TTS" / "audit_suppressions.toml"
    if not config_path.is_file():
        return {}
    with config_path.open("rb") as config_file:
        config = tomllib.load(config_file)
    return {
        (rule["dialogue"], section): (root / rule["script"]).resolve()
        for rule in config["hero_voice_proxies"]
        for section in rule["sections"]
    }


def main(
    argv: Sequence[str] | None = None,
    *,
    repository_root: str | Path | None = None,
) -> int:
    parser = _parser()
    args = parser.parse_args(argv)
    if args.output_format != "text" and args.output is None:
        parser.error("--output-format requires --output")
    try:
        script_encoding = codecs.lookup(args.script_encoding).name
    except LookupError:
        parser.error(f"unknown script encoding: {args.script_encoding}")
    root = Path(repository_root).resolve() if repository_root else _repository_root()
    try:
        hero_voice_proxies = _load_hero_voice_proxies(root)
    except (OSError, ValueError, KeyError, TypeError) as error:
        parser.error(f"invalid audit_suppressions.toml: {error}")
    vault = root / "Obsidian"
    dialogue_root = vault / "Story" / "Dialogues"
    speech_dir = _resolve_path(
        root,
        args.speech_dir,
        Path("Gothic/_work/data/Sounds/SPEECH_THEREEF"),
    )
    scripts_root = _resolve_path(
        root,
        args.scripts_root,
        Path("Gothic/_work/data/Scripts/Content/Story"),
    )
    output_path = _resolve_path(root, args.output, Path()) if args.output else None

    current = _current_model(root)
    if args.command == "audit" and args.fix_subtitles:
        try:
            translations = parse_translations(current.export_ou_text(), source=str(dialogue_root))
            apply_translations(
                translations, scripts_root, script_encoding, script_encoding, dry_run=False
            )
        except (OSError, ValueError) as error:
            parser.exit(1, f"Error: {error}\n")

    findings: list[Finding] = []
    changes = DialogueChanges((), (), ())
    try:
        baseline = load_model_from_git(vault, args.base)
    except (OSError, subprocess.CalledProcessError, UnicodeError, ValueError) as error:
        findings.append(
            Finding(
                Severity.WARNING,
                "BASELINE_UNAVAILABLE",
                f"could not load Obsidian Git ref {args.base!r}: {error}",
            )
        )
    else:
        changes = compare_dialogues(baseline.df, current.df)
        findings.extend(changes.findings)

    findings.extend(
        audit_scripts(
            current.df,
            [scripts_root],
            script_encoding=script_encoding,
            hero_voice_proxies=hero_voice_proxies,
        )
    )
    findings.extend(
        audit_wavs(
            current.df,
            speech_dir,
            script_roots=[scripts_root],
            repository_root=root,
            script_encoding=script_encoding,
        )
    )

    report = StringIO()
    if args.command == "fix":
        _print_fix_plan(changes, report)
        if args.apply:
            try:
                clear_stale_approvals(dialogue_root, changes.stale_approvals)
                apply_wav_renames(speech_dir, changes.renames)
            except UnsafeFixError as error:
                findings.append(Finding(Severity.ERROR, "UNSAFE_FIX", str(error)))
            else:
                print(
                    f"APPLIED clear_vo={len(changes.stale_approvals)} "
                    f"rename_wav={len(changes.renames)}",
                    file=report,
                )
        else:
            print("DRY_RUN use --apply to modify Markdown and WAV files", file=report)

    findings = list(
        add_script_location_details(findings, [scripts_root], root, script_encoding=script_encoding)
    )
    findings = list(add_wav_location_details(findings, speech_dir))
    ordered = sorted(findings, key=_finding_key)
    selected_types = {value.upper() for value in args.error_type or ()}
    displayed = [
        finding
        for finding in ordered
        if not selected_types or finding.code.upper() in selected_types
    ]
    for finding in displayed:
        _print_finding(finding, root, report)

    counts = {severity: 0 for severity in Severity}
    for finding in displayed:
        counts[finding.severity] += 1
    print(
        f"SUMMARY errors={counts[Severity.ERROR]} "
        f"warnings={counts[Severity.WARNING]} infos={counts[Severity.INFO]}",
        file=report,
    )
    report_text = report.getvalue()
    print(report_text, end="")
    if output_path is not None:
        if args.output_format == "csv":
            _write_csv(output_path, displayed, root)
        else:
            output_path.write_text(report_text, encoding="utf-8")
    return 1 if counts[Severity.ERROR] else 0


if __name__ == "__main__":
    raise SystemExit(main())

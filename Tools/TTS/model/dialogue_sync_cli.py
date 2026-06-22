import argparse
from collections.abc import Sequence
from pathlib import Path, PurePosixPath
import shutil
import subprocess
from uuid import uuid4

from model.dialogue_audit import audit_scripts, audit_wavs
from model.dialogue_fix import UnsafeFixError, apply_wav_renames, clear_stale_approvals
from model.dialogue_model import DialogueModel
from model.dialogue_sync import DialogueChanges, Finding, Severity, compare_dialogues


SEVERITY_RANK = {
    Severity.ERROR: 0,
    Severity.WARNING: 1,
    Severity.INFO: 2,
}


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


def _ancestor_named(path: Path, *names: str) -> Path:
    expected = {name.casefold() for name in names}
    for candidate in (path, *path.parents):
        if candidate.name.casefold() in expected:
            return candidate
    return path


def _display_path(
    source_path: str,
    repository_root: Path,
    scripts_root: Path,
    speech_dir: Path,
) -> str:
    path = Path(source_path)
    if not path.is_absolute():
        return source_path

    display_roots = (
        _ancestor_named(scripts_root, "Scripts"),
        _ancestor_named(speech_dir, "Sound", "Sounds"),
        repository_root,
    )
    for display_root in display_roots:
        try:
            return path.relative_to(display_root).as_posix()
        except ValueError:
            continue
    return source_path


def _print_finding(
    finding: Finding,
    repository_root: Path,
    scripts_root: Path,
    speech_dir: Path,
) -> None:
    location = ""
    if finding.source_path:
        location = f" {_display_path(finding.source_path, repository_root, scripts_root, speech_dir)}"
        if finding.source_line is not None:
            location += f":{finding.source_line}"
    voice = f" [{finding.vo_name}]" if finding.vo_name else ""
    print(f"{finding.severity.value.upper()} {finding.code}{location}{voice}: {finding.message}")


def _print_fix_plan(changes: DialogueChanges) -> None:
    for stale in changes.stale_approvals:
        print(f"CLEAR_VO {stale.source_path}:{stale.source_line} [{stale.vo_name}]")
    for rename in changes.renames:
        print(f"RENAME_WAV {rename.old_vo_name} -> {rename.new_vo_name}")


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Audit Markdown dialogue voice synchronization")
    subparsers = parser.add_subparsers(dest="command", required=True)
    for name in ("audit", "fix"):
        command = subparsers.add_parser(name)
        command.add_argument("--base", default="HEAD")
        command.add_argument("--speech-dir", type=Path)
        command.add_argument("--scripts-root", type=Path)
        if name == "fix":
            command.add_argument("--apply", action="store_true")
    return parser


def main(
    argv: Sequence[str] | None = None,
    *,
    repository_root: str | Path | None = None,
) -> int:
    args = _parser().parse_args(argv)
    root = Path(repository_root).resolve() if repository_root else _repository_root()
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

    current = _current_model(root)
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

    findings.extend(audit_scripts(current.df, [scripts_root]))
    findings.extend(audit_wavs(current.df, speech_dir))

    if args.command == "fix":
        _print_fix_plan(changes)
        if args.apply:
            try:
                clear_stale_approvals(dialogue_root, changes.stale_approvals)
                apply_wav_renames(speech_dir, changes.renames)
            except UnsafeFixError as error:
                findings.append(Finding(Severity.ERROR, "UNSAFE_FIX", str(error)))
            else:
                print(
                    f"APPLIED clear_vo={len(changes.stale_approvals)} "
                    f"rename_wav={len(changes.renames)}"
                )
        else:
            print("DRY_RUN use --apply to modify Markdown and WAV files")

    ordered = sorted(findings, key=_finding_key)
    for finding in ordered:
        _print_finding(finding, root, scripts_root, speech_dir)

    counts = {severity: 0 for severity in Severity}
    for finding in ordered:
        counts[finding.severity] += 1
    print(
        f"SUMMARY errors={counts[Severity.ERROR]} "
        f"warnings={counts[Severity.WARNING]} infos={counts[Severity.INFO]}"
    )
    return 1 if counts[Severity.ERROR] else 0


if __name__ == "__main__":
    raise SystemExit(main())

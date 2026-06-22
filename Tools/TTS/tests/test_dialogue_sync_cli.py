from pathlib import Path
import shutil
import subprocess
import sys
from uuid import uuid4

import pytest

from model.dialogue_model import DialogueModel
from model.dialogue_sync_cli import load_model_from_git, main


RUNTIME_ROOT = Path(__file__).parent / ".runtime-dialogue-sync-cli"
TTS_ROOT = Path(__file__).parents[1]
REPOSITORY_ROOT = TTS_ROOT.parents[1]


@pytest.fixture
def repository():
    root = RUNTIME_ROOT / uuid4().hex
    vault = root / "Obsidian"
    (vault / "Story" / "Dialogues").mkdir(parents=True)
    (root / "Gothic" / "_work" / "data" / "Scripts" / "Content" / "Story").mkdir(
        parents=True
    )
    (root / "Gothic" / "_work" / "data" / "Sounds" / "SPEECH_THEREEF").mkdir(
        parents=True
    )
    _write_corrections(vault)
    _git(vault, "init")
    _git(vault, "config", "user.email", "tests@example.invalid")
    _git(vault, "config", "user.name", "Dialogue Tests")
    try:
        yield root
    finally:
        shutil.rmtree(root, ignore_errors=True)
        try:
            RUNTIME_ROOT.rmdir()
        except OSError:
            pass


def _git(vault: Path, *args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["git", *args],
        cwd=vault,
        check=True,
        capture_output=True,
        text=True,
        encoding="utf-8",
    )


def _write_corrections(vault: Path) -> None:
    (vault / "Story" / "Dialogue TTS corrections.md").write_text(
        "# TTS corrections\n\n| Текст | Произношение |\n| --- | --- |\n",
        encoding="utf-8",
    )


def _write_dialogue(vault: Path, rows: list[tuple[str, str, str]]) -> Path:
    path = vault / "Story" / "Dialogues" / "test.md"
    table_rows = "\n".join(f"| {speaker} | {line} | {approval} |" for speaker, line, approval in rows)
    path.write_text(
        "# test\n\n| Кто | Реплика | VO |\n| --- | --- | --- |\n" + table_rows + "\n",
        encoding="utf-8",
    )
    return path


def _commit_vault(vault: Path) -> None:
    _git(vault, "add", "Story")
    _git(vault, "commit", "-m", "baseline")


def _load_current(root: Path) -> DialogueModel:
    vault = root / "Obsidian"
    return DialogueModel.from_directory(
        vault / "Story" / "Dialogues",
        tts_corrections_path=vault / "Story" / "Dialogue TTS corrections.md",
    )


def _write_matching_script(root: Path) -> None:
    lines = []
    for row in _load_current(root).df.to_dict("records"):
        speaker = "hero" if row[DialogueModel.CHARACTER] == "HERO" else "self"
        listener = "self" if speaker == "hero" else "hero"
        lines.append(
            f'AI_Output({speaker}, {listener}, "{row[DialogueModel.VO_NAME]}"); '
            f'//{row[DialogueModel.LINE]}'
        )
    script = root / "Gothic" / "_work" / "data" / "Scripts" / "Content" / "Story" / "test.d"
    script.write_text("\n".join(lines) + "\n", encoding="cp1251")


def _speech_dir(root: Path) -> Path:
    return root / "Gothic" / "_work" / "data" / "Sounds" / "SPEECH_THEREEF"


def test_load_model_from_git_reads_committed_baseline(repository):
    vault = repository / "Obsidian"
    _write_dialogue(vault, [("Ба", "Старая реплика.", "✓")])
    _commit_vault(vault)
    _write_dialogue(vault, [("Ба", "Новая реплика.", "✓")])

    baseline = load_model_from_git(vault, "HEAD")

    assert baseline.df.iloc[0][DialogueModel.LINE] == "Старая реплика."


def test_repository_entrypoint_can_load_cli_package_from_repository_root():
    result = subprocess.run(
        [sys.executable, str(TTS_ROOT / "dialogue_sync.py"), "--help"],
        cwd=REPOSITORY_ROOT,
        capture_output=True,
        text=True,
        encoding="utf-8",
    )

    assert result.returncode == 0, result.stderr
    assert "{audit,fix}" in result.stdout


def test_audit_returns_one_when_current_state_has_errors(repository, capsys):
    vault = repository / "Obsidian"
    _write_dialogue(vault, [("Ба", "Одобренная реплика.", "✓")])
    _commit_vault(vault)
    _write_matching_script(repository)

    result = main(["audit"], repository_root=repository)

    assert result == 1
    assert "MISSING_APPROVED_WAV" in capsys.readouterr().out


def test_audit_returns_zero_for_warnings_only(repository, capsys):
    vault = repository / "Obsidian"
    _write_dialogue(vault, [("Ба", "Неозвученная реплика.", "")])
    _commit_vault(vault)
    _write_matching_script(repository)

    result = main(["audit"], repository_root=repository)

    assert result == 0
    output = capsys.readouterr().out
    assert "MISSING_UNAPPROVED_WAV" in output
    assert "errors=0" in output


def test_fix_dry_run_changes_nothing_and_apply_clears_vo_and_renames_wav(
    repository, capsys
):
    vault = repository / "Obsidian"
    dialogue = vault / "Story" / "Dialogues" / "test.md"
    dialogue.write_text(
        "# stable\n\n"
        "| Кто | Реплика | VO |\n| --- | --- | --- |\n"
        "| Ба | Стабильная реплика. | ✓ |\n\n"
        "# changed\n\n"
        "| Кто | Реплика | VO |\n| --- | --- | --- |\n"
        "| Ба | Старая изменяемая реплика. | ✓ |\n",
        encoding="utf-8",
    )
    _commit_vault(vault)
    dialogue.write_text(
        "# stable\n\n"
        "| Кто | Реплика | VO |\n| --- | --- | --- |\n"
        "| Ба | Вставленная реплика. |  |\n"
        "| Ба | Стабильная реплика. | ✓ |\n\n"
        "# changed\n\n"
        "| Кто | Реплика | VO |\n| --- | --- | --- |\n"
        "| Ба | Новая изменяемая реплика. | ✓ |\n",
        encoding="utf-8",
    )
    _write_matching_script(repository)
    old_wav = _speech_dir(repository) / "DIA_BARON_STABLE_00_10.wav"
    old_wav.write_bytes(b"stable")
    before_markdown = dialogue.read_bytes()

    dry_result = main(["fix"], repository_root=repository)

    assert dry_result == 1
    assert dialogue.read_bytes() == before_markdown
    assert old_wav.read_bytes() == b"stable"
    dry_output = capsys.readouterr().out
    assert "CLEAR_VO" in dry_output
    assert "RENAME_WAV DIA_BARON_STABLE_00_10 -> DIA_BARON_STABLE_01_10" in dry_output

    apply_result = main(["fix", "--apply"], repository_root=repository)

    assert apply_result == 1
    assert "| Ба | Новая изменяемая реплика. |  |" in dialogue.read_text(encoding="utf-8")
    assert not old_wav.exists()
    assert (_speech_dir(repository) / "DIA_BARON_STABLE_01_10.wav").read_bytes() == b"stable"


def test_invalid_base_reports_warning_and_keeps_current_state_exit_code(
    repository, capsys
):
    vault = repository / "Obsidian"
    _write_dialogue(vault, [("Ба", "Неозвученная реплика.", "")])
    _commit_vault(vault)
    _write_matching_script(repository)

    result = main(["audit", "--base", "missing-ref"], repository_root=repository)

    assert result == 0
    output = capsys.readouterr().out
    assert "BASELINE_UNAVAILABLE" in output
    assert "MISSING_UNAPPROVED_WAV" in output

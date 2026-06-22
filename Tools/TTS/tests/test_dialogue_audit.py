import shutil
from pathlib import Path
from uuid import uuid4

import pandas as pd
import pytest

from model.dialogue_audit import audit_scripts, audit_wavs
from model.dialogue_sync import Severity


RUNTIME_ROOT = Path(__file__).parent / ".runtime-dialogue-audit"


@pytest.fixture
def runtime_directory():
    path = RUNTIME_ROOT / uuid4().hex
    path.mkdir(parents=True)
    try:
        yield path
    finally:
        shutil.rmtree(path, ignore_errors=True)
        try:
            RUNTIME_ROOT.rmdir()
        except OSError:
            pass


def dialogue_frame(*rows):
    return pd.DataFrame(rows)


def row(vo_name, speaker, line, approved_vo="yes", source_line=1):
    return {
        "vo_name": vo_name,
        "speaker": speaker,
        "line": line,
        "approved_vo": approved_vo,
        "source_path": "dialogues/example.md",
        "source_line": source_line,
    }


def test_audit_scripts_reports_every_script_problem_and_unexpected_output(runtime_directory):
    scripts = runtime_directory / "scripts"
    nested = scripts / "nested"
    nested.mkdir(parents=True)
    (scripts / "dialogue.d").write_text(
        """
        AI_Output(hero, self, \"DIA_HERO_OK\"); //Ещё — шаг…
        AI_Output(self, hero, \"DIA_NPC_DUP\"); //Один
        AI_Output(self, hero, \"DIA_NPC_DUP\"); //Один
        AI_Output(self, hero, \"DIA_NPC_TEXT\"); //Другой текст
        AI_Output(hero, self, \"DIA_NPC_SPEAKER\"); //Реплика
        AI_Output(self, hero, \"DIA_HERO_SPEAKER\"); //Ответ
        """,
        encoding="cp1251",
    )
    (nested / "extra.D").write_text(
        """
        ai_output(
            self,
            hero,
            \"dia_unexpected\"
        ); //Лишняя реплика
        """,
        encoding="cp1251",
    )
    frame = dialogue_frame(
        row("DIA_MISSING", "BARON", "Нет в скрипте", source_line=10),
        row("DIA_NPC_DUP", "BARON", "Один", source_line=20),
        row("DIA_NPC_TEXT", "BARON", "Ожидался этот текст", source_line=30),
        row("DIA_NPC_SPEAKER", "BARON", "Реплика", source_line=40),
        row("DIA_HERO_SPEAKER", "HERO", "Ответ", source_line=50),
        row("DIA_HERO_OK", "HERO", "Ещё — шаг…", source_line=60),
    )

    findings = audit_scripts(frame, [scripts])

    assert [(finding.code, finding.severity, finding.vo_name) for finding in findings] == [
        ("UNEXPECTED_SCRIPT_OUTPUT", Severity.WARNING, "dia_unexpected"),
        ("MISSING_SCRIPT_OUTPUT", Severity.ERROR, "DIA_MISSING"),
        ("DUPLICATE_SCRIPT_OUTPUT", Severity.ERROR, "DIA_NPC_DUP"),
        ("SCRIPT_TEXT_MISMATCH", Severity.ERROR, "DIA_NPC_TEXT"),
        ("SCRIPT_SPEAKER_MISMATCH", Severity.ERROR, "DIA_NPC_SPEAKER"),
        ("SCRIPT_SPEAKER_MISMATCH", Severity.ERROR, "DIA_HERO_SPEAKER"),
    ]
    assert findings[1].source_path is not None
    assert findings[1].source_line is not None


def test_audit_scripts_matches_names_case_insensitively(runtime_directory):
    script = runtime_directory / "dialogue.d"
    script.write_text(
        'AI_Output(self, hero, "dia_npc_case"); //Текст\n',
        encoding="cp1251",
    )

    assert audit_scripts(dialogue_frame(row("DIA_NPC_CASE", "BARON", "Текст")), [script]) == ()


def test_audit_scripts_findings_do_not_depend_on_dataframe_order(runtime_directory):
    rows = [
        row("DIA_LATER", "BARON", "Позже", source_line=20),
        row("DIA_EARLIER", "BARON", "Раньше", source_line=10),
    ]

    forward = audit_scripts(dialogue_frame(*rows), [runtime_directory])
    reversed_rows = audit_scripts(dialogue_frame(*reversed(rows)), [runtime_directory])

    assert forward == reversed_rows


def test_audit_wavs_reports_missing_directory_once(runtime_directory):
    frame = dialogue_frame(
        row("DIA_APPROVED", "HERO", "Да", approved_vo="yes"),
        row("DIA_UNAPPROVED", "BARON", "Нет", approved_vo=""),
    )

    findings = audit_wavs(frame, runtime_directory / "missing")

    assert [(finding.code, finding.severity) for finding in findings] == [
        ("SPEECH_DIRECTORY_MISSING", Severity.ERROR)
    ]


def test_audit_wavs_reports_approval_and_inventory_states(runtime_directory):
    speech = runtime_directory / "speech"
    speech.mkdir()
    (speech / "dia_approved_present.WAV").write_bytes(b"fake")
    (speech / "DIA_UNAPPROVED_PRESENT.wav").write_bytes(b"fake")
    (speech / "DIA_UNKNOWN.wav").write_bytes(b"fake")
    nested = speech / "nested"
    nested.mkdir()
    (nested / "DIA_APPROVED_MISSING.wav").write_bytes(b"ignored")
    frame = dialogue_frame(
        row("DIA_APPROVED_PRESENT", "HERO", "Да", approved_vo="yes", source_line=10),
        row("DIA_APPROVED_MISSING", "HERO", "Нет", approved_vo="yes", source_line=20),
        row("DIA_UNAPPROVED_MISSING", "BARON", "Нет", approved_vo="", source_line=30),
        row("DIA_UNAPPROVED_PRESENT", "BARON", "Есть", approved_vo=pd.NA, source_line=40),
    )

    findings = audit_wavs(frame, speech)

    assert [(finding.code, finding.severity, finding.vo_name) for finding in findings] == [
        ("UNEXPECTED_WAV", Severity.WARNING, "DIA_UNKNOWN"),
        ("MISSING_APPROVED_WAV", Severity.ERROR, "DIA_APPROVED_MISSING"),
        ("MISSING_UNAPPROVED_WAV", Severity.WARNING, "DIA_UNAPPROVED_MISSING"),
        ("UNAPPROVED_WAV_PRESENT", Severity.INFO, "DIA_UNAPPROVED_PRESENT"),
    ]


def test_audit_wav_findings_do_not_depend_on_dataframe_order(runtime_directory):
    speech = runtime_directory / "speech"
    speech.mkdir()
    rows = [
        row("DIA_LATER", "BARON", "Позже", approved_vo="", source_line=20),
        row("DIA_EARLIER", "HERO", "Раньше", approved_vo="yes", source_line=10),
    ]

    forward = audit_wavs(dialogue_frame(*rows), speech)
    reversed_rows = audit_wavs(dialogue_frame(*reversed(rows)), speech)

    assert forward == reversed_rows

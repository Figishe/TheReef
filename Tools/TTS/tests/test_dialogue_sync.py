import pandas as pd

from model.dialogue_sync import Severity, compare_dialogues


def dialogue_df(rows):
    return pd.DataFrame(
        rows,
        columns=[
            "section",
            "speaker",
            "mood",
            "line",
            "line_tts",
            "vo_name",
            "approved_vo",
            "source_path",
            "source_line",
        ],
    )


def row(line, ordinal, *, speaker="HERO", mood="neutral", tts=None, approved=pd.NA, source_line=None):
    return (
        "intro",
        speaker,
        mood,
        line,
        line if tts is None else tts,
        f"DIA_INTRO_{ordinal:02d}",
        approved,
        "intro.md",
        ordinal + 10 if source_line is None else source_line,
    )


def test_middle_insertion_offers_renames_for_shifted_unchanged_lines():
    baseline = dialogue_df([row("A", 0), row("B", 1), row("C", 2)])
    current = dialogue_df([row("A", 0), row("X", 1), row("B", 2), row("C", 3)])

    changes = compare_dialogues(baseline, current)

    assert [(item.old_vo_name, item.new_vo_name) for item in changes.renames] == [
        ("DIA_INTRO_01", "DIA_INTRO_02"),
        ("DIA_INTRO_02", "DIA_INTRO_03"),
    ]
    assert [finding.code for finding in changes.findings] == [
        "WAV_RENAME_AVAILABLE",
        "WAV_RENAME_AVAILABLE",
    ]


def test_changed_text_invalidates_current_approval():
    baseline = dialogue_df([row("Before", 0)])
    current = dialogue_df([row("After", 0, approved="3", source_line=42)])

    changes = compare_dialogues(baseline, current)

    assert [(item.source_path, item.source_line, item.vo_name) for item in changes.stale_approvals] == [
        ("intro.md", 42, "DIA_INTRO_00")
    ]
    assert [(finding.severity, finding.code) for finding in changes.findings] == [
        (Severity.ERROR, "STALE_VO_APPROVAL")
    ]


def test_changed_speaker_invalidates_current_approval():
    baseline = dialogue_df([row("Same", 0, speaker="HERO")])
    current = dialogue_df([row("Same", 0, speaker="RIGGER", approved="✓")])

    changes = compare_dialogues(baseline, current)

    assert len(changes.stale_approvals) == 1
    assert changes.findings[0].code == "STALE_VO_APPROVAL"


def test_changed_mood_invalidates_current_approval():
    baseline = dialogue_df([row("Same", 0, mood="neutral")])
    current = dialogue_df([row("Same", 0, mood="rage", approved="✓")])

    changes = compare_dialogues(baseline, current)

    assert len(changes.stale_approvals) == 1


def test_changed_effective_tts_invalidates_approval_even_when_display_text_is_same():
    baseline = dialogue_df([row("Same", 0, tts="old pronunciation")])
    current = dialogue_df([row("Same", 0, tts="new pronunciation", approved="✓")])

    changes = compare_dialogues(baseline, current)

    assert len(changes.stale_approvals) == 1
    assert changes.renames == ()


def test_unique_reorder_maps_each_unchanged_voice_to_its_new_ordinal():
    baseline = dialogue_df([row("A", 0), row("B", 1), row("C", 2)])
    current = dialogue_df([row("A", 0), row("C", 1), row("B", 2)])

    changes = compare_dialogues(baseline, current)

    assert [(item.old_vo_name, item.new_vo_name) for item in changes.renames] == [
        ("DIA_INTRO_02", "DIA_INTRO_01"),
        ("DIA_INTRO_01", "DIA_INTRO_02"),
    ]
    assert not changes.stale_approvals


def test_duplicate_reorder_is_ambiguous_and_only_offers_safe_unique_rename():
    baseline = dialogue_df([row("A", 0), row("B", 1), row("A", 2)])
    current = dialogue_df([row("A", 0, approved="✓"), row("A", 1), row("B", 2)])

    changes = compare_dialogues(baseline, current)

    assert [(item.old_vo_name, item.new_vo_name) for item in changes.renames] == [
        ("DIA_INTRO_01", "DIA_INTRO_02")
    ]
    assert changes.stale_approvals == ()
    assert [(finding.severity, finding.code) for finding in changes.findings] == [
        (Severity.WARNING, "AMBIGUOUS_DIALOGUE_CHANGE"),
        (Severity.INFO, "WAV_RENAME_AVAILABLE"),
    ]

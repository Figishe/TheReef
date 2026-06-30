from pathlib import Path

import pytest

from model.dialogue_markdown import DialogueFormatError, parse_dialogue_file


FIXTURE = Path(__file__).parent / "fixtures" / "dialogues" / "quest_a" / "arrival.md"
BAD_FIXTURES = Path(__file__).parent / "fixtures" / "dialogues" / "invalid"


def test_parses_multiple_dialogues_and_ordered_sections():
    parsed = parse_dialogue_file(FIXTURE)

    assert [dialogue.uid for dialogue in parsed.dialogues] == ["camp_reached", "hunt_start"]
    assert [section.uid for section in parsed.dialogues[0].sections] == ["main", "stay_here"]
    assert [row.line for row in parsed.dialogues[0].sections[0].rows] == [
        "Мы добрались до лагеря.",
        "И что теперь?",
    ]


def test_table_directly_under_h1_becomes_main():
    parsed = parse_dialogue_file(FIXTURE)

    assert parsed.dialogues[0].sections[0].uid == "main"


def test_dialogue_may_start_with_named_section_and_have_no_main():
    parsed = parse_dialogue_file(FIXTURE.parent.parent / "named_only.md")

    assert [section.uid for section in parsed.dialogues[0].sections] == ["after_storm"]


def test_ignores_non_structural_markdown_anywhere():
    parsed = parse_dialogue_file(FIXTURE.parent.parent / "comments.md")

    assert [dialogue.uid for dialogue in parsed.dialogues] == ["commented", "next_dialogue"]
    assert [section.uid for section in parsed.dialogues[0].sections] == ["main", "extra"]
    assert [section.uid for section in parsed.dialogues[1].sections] == ["named"]


def test_preserves_vo_and_unescapes_pipe():
    parsed = parse_dialogue_file(FIXTURE)
    main_rows = parsed.dialogues[0].sections[0].rows
    stay_row = parsed.dialogues[0].sections[1].rows[0]

    assert [row.approved_vo for row in main_rows] == ["✓", "3"]
    assert stay_row.line == "Стой | здесь."
    assert stay_row.approved_vo is None


def test_converts_table_break_to_runtime_newline():
    parsed = parse_dialogue_file(FIXTURE.parent.parent / "multiline.md")
    assert parsed.dialogues[0].sections[0].rows[0].line == "Ты — это я.\nИли я — это ты."


def test_ignores_stage_directions_with_empty_actor_cell():
    parsed = parse_dialogue_file(FIXTURE.parent.parent / "stage_direction.md")

    assert [row.line for row in parsed.dialogues[0].sections[0].rows] == [
        "Скажи.",
        "Скажу.",
    ]


def test_ignores_empty_placeholder_rows():
    parsed = parse_dialogue_file(FIXTURE.parent.parent / "placeholder_rows.md")

    assert [row.line for row in parsed.dialogues[0].sections[0].rows] == [
        "Скажи.",
        "Скажу.",
    ]


def test_allows_repeated_h1_uids_within_one_file_for_model_level_disambiguation():
    parsed = parse_dialogue_file(FIXTURE.parent.parent / "repeated_h1.md")

    assert [dialogue.uid for dialogue in parsed.dialogues] == ["repeated", "repeated"]


def test_rejects_table_before_dialogue():
    with pytest.raises(DialogueFormatError, match="table before dialogue"):
        parse_dialogue_file(BAD_FIXTURES / "table_before_section.md")


def test_rejects_explicit_main_heading():
    with pytest.raises(DialogueFormatError, match="explicit main section is not allowed"):
        parse_dialogue_file(BAD_FIXTURES / "explicit_main.md")


def test_rejects_duplicate_section_within_dialogue():
    with pytest.raises(DialogueFormatError, match="duplicate section UID"):
        parse_dialogue_file(BAD_FIXTURES / "duplicate_section.md")


def test_rejects_malformed_header():
    with pytest.raises(DialogueFormatError, match="expected table header"):
        parse_dialogue_file(BAD_FIXTURES / "malformed_header.md")


def test_rejects_row_with_line_and_no_speaker():
    with pytest.raises(DialogueFormatError, match="speaker and line"):
        parse_dialogue_file(BAD_FIXTURES / "missing_speaker.md")

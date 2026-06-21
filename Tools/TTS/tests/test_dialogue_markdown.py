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


def test_reports_duplicate_h1_with_path_and_line():
    with pytest.raises(DialogueFormatError, match=r"duplicate_h1\.md:3: duplicate dialogue UID"):
        parse_dialogue_file(BAD_FIXTURES / "duplicate_h1.md")


def test_rejects_rows_before_section():
    with pytest.raises(DialogueFormatError, match="table before section"):
        parse_dialogue_file(BAD_FIXTURES / "table_before_section.md")


def test_rejects_duplicate_section_within_dialogue():
    with pytest.raises(DialogueFormatError, match="duplicate section UID"):
        parse_dialogue_file(BAD_FIXTURES / "duplicate_section.md")


def test_rejects_malformed_header():
    with pytest.raises(DialogueFormatError, match="expected table header"):
        parse_dialogue_file(BAD_FIXTURES / "malformed_header.md")


def test_rejects_partially_filled_row():
    with pytest.raises(DialogueFormatError, match="speaker and line"):
        parse_dialogue_file(BAD_FIXTURES / "partial_row.md")

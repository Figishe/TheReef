from pathlib import Path

import pytest

from model.tts_corrections import (
    TtsCorrectionsFormatError,
    apply_tts_corrections,
    load_tts_corrections,
)


FIXTURES = Path(__file__).parent / "fixtures"


def test_loads_global_dictionary():
    corrections = load_tts_corrections(FIXTURES / "tts_corrections.md")
    assert corrections == {"лагеря": "лАгеря", "до лагеря": "до лАгеря"}


def test_applies_longest_phrase_first_and_ignores_case():
    corrections = {"травы": "ТРАвы", "целебные травы": "целебные ТРАвы"}
    assert apply_tts_corrections(
        "Когда принесешь ЦЕЛЕБНЫЕ ТРАВЫ — поговорим.", corrections
    ) == "Когда принесешь целебные ТРАвы — поговорим."


def test_rejects_duplicate_source_case_insensitively():
    with pytest.raises(TtsCorrectionsFormatError, match="duplicate correction source"):
        load_tts_corrections(FIXTURES / "tts_corrections_duplicate.md")


def test_accepts_standard_markdown_separator_and_comments_around_table():
    assert load_tts_corrections(FIXTURES / "tts_corrections_comments.md") == {"лагеря": "лАгеря"}

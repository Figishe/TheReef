from pathlib import Path

import pandas as pd
import pytest

from model.dialogue_model import DialogueModel
from model.dialogue_markdown import DialogueFormatError


FIXTURES = Path(__file__).parent / "fixtures"


def test_loads_recursive_dialogues_into_legacy_dataframe_contract():
    model = DialogueModel.from_directory(
        FIXTURES / "dialogues" / "quest_a",
        tts_corrections_path=FIXTURES / "tts_corrections.md",
    )

    assert model.df["section"].tolist() == [
        "camp_reached",
        "camp_reached",
        "camp_reached_stay_here",
        "hunt_start",
    ]
    assert model.df["speaker"].tolist() == ["BARON", "HERO", "RIGGER", "BARON"]
    assert model.df["mood"].tolist() == ["neutral", "question", "rage", "neutral"]
    assert model.df["npc"].tolist() == ["BARON", "BARON", "RIGGER", "BARON"]
    assert model.df["line_id"].tolist() == [0, 1, 0, 0]
    assert model.df["vo_name"].tolist()[:2] == [
        "DIA_BARON_CAMP_REACHED_00_10",
        "DIA_BARON_CAMP_REACHED_01_15",
    ]
    assert model.df["line_tts"].iloc[0] == "Мы добрались до лАгеря."
    assert model.df["line"].iloc[0] == "Мы добрались до лагеря."
    assert model.df["approved_vo"].iloc[:2].tolist() == ["✓", "3"]
    assert pd.isna(model.df["approved_vo"].iloc[2])


def test_retains_markdown_source_provenance():
    model = DialogueModel.from_directory(
        FIXTURES / "dialogues" / "quest_a",
        tts_corrections_path=FIXTURES / "tts_corrections.md",
    )

    assert model.df[DialogueModel.SOURCE_PATH].iloc[0] == "arrival.md"
    assert model.df[DialogueModel.SOURCE_LINE].iloc[0] == 5


def test_hero_only_subsection_inherits_dialogue_npc():
    model = DialogueModel.from_directory(
        FIXTURES / "dialogues" / "hero_subsection",
        tts_corrections_path=FIXTURES / "tts_corrections.md",
    )
    humble = model.df[model.df[DialogueModel.SECTION] == "barn_armor_status_humble"]

    assert humble[DialogueModel.NPC].tolist() == ["RIGGER"]
    assert humble[DialogueModel.VO_NAME].tolist() == [
        "DIA_RIGGER_BARN_ARMOR_STATUS_HUMBLE_00_15"
    ]


def test_retains_nested_posix_path_and_each_row_line_number():
    model = DialogueModel.from_directory(
        FIXTURES / "dialogues" / "provenance",
        tts_corrections_path=FIXTURES / "tts_corrections.md",
    )

    assert model.df[DialogueModel.SOURCE_PATH].tolist() == [
        "nested/hunt.md",
        "nested/hunt.md",
    ]
    assert model.df[DialogueModel.SOURCE_LINE].tolist() == [5, 11]


def test_rejects_duplicate_dialogue_uid_across_files():
    with pytest.raises(DialogueFormatError, match="duplicate dialogue UID"):
        DialogueModel.from_directory(
            FIXTURES / "dialogues" / "duplicate",
            tts_corrections_path=FIXTURES / "tts_corrections.md",
        )


def test_allows_duplicate_dialogue_uid_for_different_computed_npc():
    model = DialogueModel.from_directory(
        FIXTURES / "dialogues" / "duplicate_same_uid_different_npc",
        tts_corrections_path=FIXTURES / "tts_corrections.md",
    )

    about_foliant = model.df[model.df[DialogueModel.SECTION] == "about_foliant"]

    assert about_foliant[DialogueModel.NPC].tolist() == ["BARON", "BARON", "RIGGER", "RIGGER"]
    assert about_foliant[DialogueModel.VO_NAME].tolist() == [
        "DIA_BARON_ABOUT_FOLIANT_00_10",
        "DIA_BARON_ABOUT_FOLIANT_01_15",
        "DIA_RIGGER_ABOUT_FOLIANT_00_05",
        "DIA_RIGGER_ABOUT_FOLIANT_01_15",
    ]


def test_loads_canonical_repository_dialogues_without_cwd_paths():
    model = DialogueModel.from_repository()

    assert "camp_reached" in model.df[DialogueModel.SECTION].values
    assert len(model.df) > 0

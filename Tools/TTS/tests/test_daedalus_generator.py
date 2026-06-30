from pathlib import Path

from model.daedalus_generator import generate, normalize_output_comment
from model.dialogue_model import DialogueModel


FIXTURES = Path(__file__).parent / "fixtures"


def test_generates_existing_output_ids_from_markdown_model():
    model = DialogueModel.from_directory(
        FIXTURES / "dialogues" / "quest_a",
        tts_corrections_path=FIXTURES / "tts_corrections.md",
    )

    output = "\n".join(generate(model.df))

    assert "instance DIA_Baron_CampReached (C_INFO)" in output
    assert 'AI_Output(self, other, "DIA_BARON_CAMP_REACHED_00_10"); //Мы добрались до лагеря.' in output
    assert 'AI_Output(hero, self, "DIA_BARON_CAMP_REACHED_01_15"); //И что теперь?' in output


def test_uses_hero_first_line_as_info_description_only_for_hero_first_sections():
    model = DialogueModel.from_directory(
        FIXTURES / "dialogues" / "hero_subsection",
        tts_corrections_path=FIXTURES / "tts_corrections.md",
    )

    output = "\n".join(generate(model.df))
    before_hero_subsection, hero_subsection = output.split(
        "instance DIA_Rigger_BarnArmorStatusHumble (C_INFO)",
        maxsplit=1,
    )

    assert "instance DIA_Rigger_BarnArmorStatus (C_INFO)" in output
    assert 'description = "Better than nothing."; ' not in before_hero_subsection
    assert "instance DIA_Rigger_BarnArmorStatusHumble (C_INFO)" in output
    assert '\tdescription = "Better than nothing."; ' in hero_subsection


def test_daedalus_generator_imports_markdown_dialogue_model():
    source = (Path(__file__).parents[1] / "model" / "daedalus_generator.py").read_text(encoding="utf-8")
    assert "sheet_model" not in source


def test_normalizes_output_comment_for_daedalus():
    assert normalize_output_comment("Ещё — шаг…") == "Еще - шаг..."

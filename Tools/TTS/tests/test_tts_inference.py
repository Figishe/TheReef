from pathlib import Path

from model.dialogue_model import DialogueModel
from model.tts_inference import TtsInference


FIXTURES = Path(__file__).parent / "fixtures"


class RecordingInference(TtsInference):
    def __init__(self):
        self.generated = None

    def generate(self, df):
        self.generated = df.copy()
        return []


def test_section_filter_uses_all_markdown_branches_and_skips_approved():
    model = DialogueModel.from_directory(
        FIXTURES / "dialogues" / "quest_a",
        tts_corrections_path=FIXTURES / "tts_corrections.md",
    )
    inference = RecordingInference()

    inference.generate_sections(model.df, "camp_reached", skip_approved=True)

    assert inference.generated["section"].tolist() == ["camp_reached_stay_here"]


def test_tts_inference_imports_markdown_dialogue_model():
    source = (Path(__file__).parents[1] / "model" / "tts_inference.py").read_text(encoding="utf-8")
    assert "sheet_model" not in source

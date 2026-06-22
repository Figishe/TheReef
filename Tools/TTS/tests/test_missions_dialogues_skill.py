from pathlib import Path


SKILL = (
    Path(__file__).parents[3]
    / ".agents"
    / "skills"
    / "missions-and-dialogues"
    / "SKILL.md"
)


def test_skill_documents_voice_sync_workflow():
    text = SKILL.read_text(encoding="utf-8")
    required = [
        "Tools\\TTS\\dialogue_sync.py audit",
        "dialogue_sync_cli audit",
        "dialogue_sync_cli fix",
        "clear `VO`",
        "rename map",
        "ambiguous",
        "Do not delete WAV",
    ]

    assert all(fragment in text for fragment in required)

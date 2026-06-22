from collections import Counter
from pathlib import Path

import pandas as pd

from model.dialogue_markdown import DialogueFormatError, parse_dialogue_file
from model.dialogue_schema import (
    APPROVED_VO,
    CHARACTER,
    LINE,
    LINE_ID,
    LINE_TTS,
    MOOD,
    NPC,
    SECTION,
    SOURCE_LINE,
    SOURCE_PATH,
    VO_NAME,
    VOICE_IDS,
    compose_section_id,
    parse_actor_token,
)
from model.tts_corrections import apply_tts_corrections, load_tts_corrections


class DialogueModel:
    LINE = LINE
    LINE_TTS = LINE_TTS
    CHARACTER = CHARACTER
    SECTION = SECTION
    LINE_ID = LINE_ID
    NPC = NPC
    VO_NAME = VO_NAME
    APPROVED_VO = APPROVED_VO
    MOOD = MOOD
    SOURCE_PATH = SOURCE_PATH
    SOURCE_LINE = SOURCE_LINE
    voice_map = VOICE_IDS

    def __init__(self, df: pd.DataFrame):
        self.df = df

    @classmethod
    def from_repository(cls) -> "DialogueModel":
        repo_root = Path(__file__).resolve().parents[3]
        return cls.from_directory(
            repo_root / "Obsidian" / "Story" / "Dialogues",
            tts_corrections_path=repo_root / "Obsidian" / "Story" / "Dialogue TTS corrections.md",
        )

    @classmethod
    def from_directory(
        cls,
        root: str | Path,
        *,
        tts_corrections_path: str | Path,
    ) -> "DialogueModel":
        source_root = Path(root)
        dialogue_column = "_dialogue_uid"
        corrections = load_tts_corrections(tts_corrections_path)
        records: list[dict[str, object]] = []
        dialogue_sources: dict[str, Path] = {}
        section_sources: dict[str, Path] = {}

        paths = sorted(source_root.rglob("*.md"), key=lambda path: path.relative_to(source_root).as_posix())
        for path in paths:
            parsed = parse_dialogue_file(path)
            source_path = path.relative_to(source_root).as_posix()
            for dialogue in parsed.dialogues:
                if dialogue.uid in dialogue_sources:
                    previous = dialogue_sources[dialogue.uid]
                    raise DialogueFormatError(
                        f"{path.name}:{dialogue.line_number}: duplicate dialogue UID: "
                        f"{dialogue.uid} (already in {previous})"
                    )
                dialogue_sources[dialogue.uid] = path
                for section in dialogue.sections:
                    section_id = compose_section_id(dialogue.uid, section.uid)
                    if section_id in section_sources:
                        previous = section_sources[section_id]
                        raise DialogueFormatError(
                            f"{path.name}:{section.line_number}: duplicate section ID: "
                            f"{section_id} (already in {previous})"
                        )
                    section_sources[section_id] = path
                    for row in section.rows:
                        speaker, mood = parse_actor_token(row.actor_token)
                        records.append(
                            {
                                CHARACTER: speaker,
                                MOOD: mood,
                                LINE: row.line,
                                LINE_TTS: apply_tts_corrections(row.line, corrections),
                                dialogue_column: dialogue.uid,
                                SECTION: section_id,
                                APPROVED_VO: row.approved_vo if row.approved_vo is not None else pd.NA,
                                SOURCE_PATH: source_path,
                                SOURCE_LINE: row.line_number,
                            }
                        )

        df = pd.DataFrame.from_records(
            records,
            columns=[
                CHARACTER,
                MOOD,
                LINE,
                LINE_TTS,
                dialogue_column,
                SECTION,
                APPROVED_VO,
                SOURCE_PATH,
                SOURCE_LINE,
            ],
        )
        if df.empty:
            raise DialogueFormatError(f"{source_root}: no dialogue rows found")

        section_npc = df.groupby(SECTION, sort=False)[CHARACTER].transform(
            cls._get_section_speaker
        )
        dialogue_npc = df.groupby(dialogue_column, sort=False)[CHARACTER].transform(
            cls._get_section_speaker
        )
        df[NPC] = section_npc.where(section_npc != "HERO", dialogue_npc)
        df.drop(columns=[dialogue_column], inplace=True)
        df[LINE_ID] = df.groupby([NPC, SECTION], sort=False).cumcount()
        df["voice_id"] = df[CHARACTER].map(VOICE_IDS).fillna(0).astype(int)
        df[VO_NAME] = df.apply(
            lambda row: (
                f"DIA_{row[NPC]}_{row[SECTION].upper()}_"
                f"{row[LINE_ID]:02d}_{row['voice_id']:02d}"
            ),
            axis=1,
        )
        return cls(df)

    @staticmethod
    def _get_section_speaker(characters: pd.Series) -> str:
        counts = Counter(characters)
        counts.pop("HERO", None)
        if counts:
            return counts.most_common(1)[0][0]
        return "HERO"

from collections import Counter
from pathlib import Path
import re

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


def normalize_output_comment(text: str) -> str:
    return text.replace("\n", " ").replace("ё", "е").replace("—", "-").replace("…", "...")


def filter_dialogue_sections(
    df: pd.DataFrame,
    section_re: str,
    *,
    skip_approved: bool = True,
    min_approved_score: float | None = None,
) -> pd.DataFrame:
    if min_approved_score is not None:
        approvals = df[APPROVED_VO]
        missing_approval = approvals.isna() | approvals.astype("string").str.strip().eq("")
        score_text = approvals.astype("string").str.extract(
            r"^\s*(\d+(?:[.,]\d+)?)",
            expand=False,
        )
        approval_scores = pd.to_numeric(
            score_text.str.replace(",", "."),
            errors="coerce",
        )
        df = df[missing_approval | approval_scores.lt(min_approved_score)]
    elif skip_approved:
        df = df[df[APPROVED_VO].isna()]

    return df[df[SECTION].str.contains(section_re)].copy()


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

    def export_ou_text(self) -> str:
        """Return one OU and script comment per line, separated by the first comma."""
        return "".join(
            f"{ou},{normalize_output_comment(line)}\n"
            for ou, line in self.df[[VO_NAME, LINE]].itertuples(index=False, name=None)
        )

    def filter_sections(
        self,
        section_re: str,
        *,
        skip_approved: bool = True,
        min_approved_score: float | None = None,
    ) -> pd.DataFrame:
        return filter_dialogue_sections(
            self.df,
            section_re,
            skip_approved=skip_approved,
            min_approved_score=min_approved_score,
        )

    @classmethod
    def from_repository(cls, section_re: str | None = None) -> "DialogueModel":
        repo_root = Path(__file__).resolve().parents[3]
        return cls.from_directory(
            repo_root / "Obsidian" / "Story" / "Dialogues",
            tts_corrections_path=repo_root / "Obsidian" / "Story" / "Dialogue TTS corrections.md",
            section_re=section_re,
        )

    @classmethod
    def from_directory(
        cls,
        root: str | Path,
        *,
        tts_corrections_path: str | Path,
        section_re: str | None = None,
    ) -> "DialogueModel":
        source_root = Path(root)
        corrections = load_tts_corrections(tts_corrections_path)
        records: list[dict[str, object]] = []
        dialogue_sources: dict[tuple[str, str], Path] = {}
        section_sources: dict[tuple[str, str], Path] = {}

        paths = sorted(source_root.rglob("*.md"), key=lambda path: path.relative_to(source_root).as_posix())
        for path in paths:
            parsed = parse_dialogue_file(path)
            source_path = path.relative_to(source_root).as_posix()
            for dialogue in parsed.dialogues:
                sections = [
                    section
                    for section in dialogue.sections
                    if section_re is None
                    or re.search(section_re, compose_section_id(dialogue.uid, section.uid))
                ]
                if not sections:
                    continue

                dialogue_speaker = cls._get_section_speaker(
                    pd.Series(
                        parse_actor_token(row.actor_token)[0]
                        for section in dialogue.sections
                        for row in section.rows
                    )
                )
                dialogue_key = (dialogue_speaker, dialogue.uid)
                if dialogue_key in dialogue_sources:
                    previous = dialogue_sources[dialogue_key]
                    raise DialogueFormatError(
                        f"{path.name}:{dialogue.line_number}: duplicate dialogue UID: "
                        f"{dialogue.uid} for NPC {dialogue_speaker} (already in {previous})"
                    )
                dialogue_sources[dialogue_key] = path
                for section in sections:
                    section_id = compose_section_id(dialogue.uid, section.uid)
                    section_speaker = cls._get_section_speaker(
                        pd.Series(parse_actor_token(row.actor_token)[0] for row in section.rows)
                    )
                    effective_section_speaker = (
                        dialogue_speaker if section_speaker == "HERO" else section_speaker
                    )
                    section_key = (effective_section_speaker, section_id)
                    if section_key in section_sources:
                        previous = section_sources[section_key]
                        raise DialogueFormatError(
                            f"{path.name}:{section.line_number}: duplicate section ID: "
                            f"{section_id} for NPC {effective_section_speaker} (already in {previous})"
                        )
                    section_sources[section_key] = path
                    for row in section.rows:
                        speaker, mood = parse_actor_token(row.actor_token)
                        records.append(
                            {
                                CHARACTER: speaker,
                                MOOD: mood,
                                LINE: row.line,
                                LINE_TTS: apply_tts_corrections(row.line, corrections),
                                SECTION: section_id,
                                NPC: effective_section_speaker,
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
                SECTION,
                NPC,
                APPROVED_VO,
                SOURCE_PATH,
                SOURCE_LINE,
            ],
        )
        if df.empty:
            raise DialogueFormatError(f"{source_root}: no dialogue rows found")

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

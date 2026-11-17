import re


LINE = "line"
LINE_TTS = "line_tts"
CHARACTER = "speaker"
SECTION = "section"
LINE_ID = "line_id"
NPC = "npc"
VO_NAME = "vo_name"
APPROVED_VO = "approved_vo"
MOOD = "mood"
SOURCE_PATH = "source_path"
SOURCE_LINE = "source_line"

SPEAKER_ALIASES = {
    "Я": "HERO",
    "Ба": "BARON",
    "Ка": "RIGGER",
    "От": "HERMIT",
    "Ст": "GUARD",
    "Кр": "MOLERAT",
    "Мр": "SHADOWBEAST",
    "Бр1": "VAGRANT1",
    "Бр2": "VAGRANT2",
    "Ди": "DIEGO",
    "Ле": "LESTER",
    # Legacy aliases kept for existing dialogue sources.
    "Б": "BARON",
    "К": "RIGGER",
    "О": "HERMIT",
    "С": "GUARD",
}

MOOD_ALIASES = {
    "": "neutral",
    ".": "neutral",
    "?": "question",
    "!": "rage",
    ";": "sarcasm",
}

VOICE_IDS = {
    "HERMIT": 4,
    "BARON": 10,
    "HERO": 15,
    "RIGGER": 5,
    "GUARD": 6,
    "MOLERAT": 15,
    "SHADOWBEAST": 0,
    "VAGRANT1": 7,
    "VAGRANT2": 12,
    "DIEGO": 11,
    "LESTER": 5,
}

NPC_INSTANCES = {
    "DIEGO": "PC_Thief",
    "LESTER": "PC_Psionic",
}

_UID_RE = re.compile(r"^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$")
_SECTION_UID_RE = re.compile(r"^[a-z0-9]+(?:_[a-z0-9]+)*$")


def validate_uid(uid: str) -> str:
    value = uid.strip()
    if not _UID_RE.fullmatch(value):
        raise ValueError(f"UID must use lowercase ASCII snake_case: {uid!r}")
    return value


def validate_section_uid(uid: str) -> str:
    value = uid.strip()
    if not _SECTION_UID_RE.fullmatch(value):
        raise ValueError(f"Section UID must use lowercase ASCII snake_case: {uid!r}")
    return value


def compose_section_id(dialogue_uid: str, section_uid: str) -> str:
    dialogue = validate_uid(dialogue_uid)
    section = validate_section_uid(section_uid)
    if section == "main":
        return dialogue
    return f"{dialogue}_{section}"


def parse_actor_token(token: str) -> tuple[str, str]:
    value = token.strip()
    speaker_tokens = {speaker_id: speaker_id for speaker_id in VOICE_IDS}
    speaker_tokens.update(SPEAKER_ALIASES)
    for alias in sorted(speaker_tokens, key=len, reverse=True):
        if not value.startswith(alias):
            continue
        mood_alias = value[len(alias):]
        if mood_alias in MOOD_ALIASES:
            return speaker_tokens[alias], MOOD_ALIASES[mood_alias]
    raise ValueError(f"Invalid actor token: {token!r}")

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

SPEAKER_ALIASES = {
    "Я": "HERO",
    "Б": "BARON",
    "К": "RIGGER",
    "О": "HERMIT",
    "С": "GUARD",
    "Кр": "MOLERAT",
    "Мр": "SHADOWBEAST",
}

MOOD_ALIASES = {
    ".": "neutral",
    "?": "question",
    "!": "rage",
    "s": "sarcasm",
}

VOICE_IDS = {
    "HERMIT": 4,
    "BARON": 10,
    "HERO": 15,
    "RIGGER": 5,
    "GUARD": 6,
    "MOLERAT": 15,
    "SHADOWBEAST": 0,
}

_UID_RE = re.compile(r"^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$")


def validate_uid(uid: str) -> str:
    value = uid.strip()
    if not _UID_RE.fullmatch(value):
        raise ValueError(f"UID must use lowercase ASCII snake_case: {uid!r}")
    return value


def compose_section_id(dialogue_uid: str, section_uid: str) -> str:
    dialogue = validate_uid(dialogue_uid)
    section = validate_uid(section_uid)
    if section == "main":
        return dialogue
    return f"{dialogue}_{section}"


def parse_actor_token(token: str) -> tuple[str, str]:
    value = token.strip()
    for alias in sorted(SPEAKER_ALIASES, key=len, reverse=True):
        if not value.startswith(alias):
            continue
        mood_alias = value[len(alias):]
        if mood_alias in MOOD_ALIASES:
            return SPEAKER_ALIASES[alias], MOOD_ALIASES[mood_alias]
    raise ValueError(f"Invalid actor token: {token!r}")

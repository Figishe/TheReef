from pathlib import Path
import re

from model.dialogue_markdown import split_table_row


class TtsCorrectionsFormatError(ValueError):
    pass


_SEPARATOR_RE = re.compile(r"^:?-{3,}:?$")


def _error(path: Path, line_number: int, message: str) -> TtsCorrectionsFormatError:
    return TtsCorrectionsFormatError(f"{path.name}:{line_number}: {message}")


def load_tts_corrections(path: str | Path) -> dict[str, str]:
    source = Path(path)
    lines = source.read_text(encoding="utf-8").splitlines()
    if not lines or lines[0].strip() != "# TTS corrections":
        raise _error(source, 1, "expected '# TTS corrections'")

    header_index = next(
        (index for index, line in enumerate(lines) if split_table_row(line) == ["Текст", "Произношение"]),
        None,
    )
    if header_index is None:
        raise _error(source, 1, "expected correction table header")
    if header_index + 1 >= len(lines):
        raise _error(source, header_index + 1, "missing correction table separator")

    separator = split_table_row(lines[header_index + 1])
    if len(separator) != 2 or not all(_SEPARATOR_RE.fullmatch(cell) for cell in separator):
        raise _error(source, header_index + 2, "invalid correction table separator")

    corrections: dict[str, str] = {}
    normalized_sources: set[str] = set()
    for index in range(header_index + 2, len(lines)):
        raw = lines[index]
        if not raw.strip():
            continue
        if not raw.strip().startswith("|"):
            break
        cells = split_table_row(raw)
        if len(cells) != 2:
            raise _error(source, index + 1, "correction row must have two cells")
        original, pronunciation = cells
        if not original and not pronunciation:
            continue
        if not original or not pronunciation:
            raise _error(source, index + 1, "correction row requires text and pronunciation")
        normalized = original.casefold()
        if normalized in normalized_sources:
            raise _error(source, index + 1, f"duplicate correction source: {original}")
        normalized_sources.add(normalized)
        corrections[original] = pronunciation
    return corrections


def apply_tts_corrections(text: str, corrections: dict[str, str]) -> str:
    result = text
    for original, pronunciation in sorted(corrections.items(), key=lambda pair: len(pair[0]), reverse=True):
        result = re.sub(re.escape(original), lambda _: pronunciation, result, flags=re.IGNORECASE)
    return result

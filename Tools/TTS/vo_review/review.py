"""File and dialogue operations shared by the VO Review controls."""

import base64
import json
from pathlib import Path
import re

import pandas as pd

from model import dialogue_schema as schema
from model.dialogue_fix import replace_table_cell, replace_table_vo_cell
from model.dialogue_markdown import split_table_row
from model.dialogue_model import DialogueModel
from model.file_utils import get_versioned_file
from model.vo_wav import atomic_write, inspect_wav, with_metadata


VERSION = re.compile(r"_v(\d+)$", re.IGNORECASE)


def canonical_stem(path: Path) -> str:
    return VERSION.sub("", path.stem)


def sort_key(path: Path) -> tuple[str, int]:
    version = VERSION.search(path.stem)
    return canonical_stem(path).casefold(), int(version[1]) if version else 1


def approval(row) -> str:
    value = row[schema.APPROVED_VO] if row else None
    return "" if pd.isna(value) else str(value)


def approval_score(row) -> float | None:
    match = re.match(r"\s*(\d+(?:[.,]\d+)?)", approval(row))
    return float(match[1].replace(",", ".")) if match else None


def candidate_score(metadata: dict) -> int | None:
    value = metadata.get("rating")
    return value if type(value) is int and 1 <= value <= 5 else None


def read_existing(path: Path) -> bytes | None:
    try:
        return path.read_bytes()
    except FileNotFoundError:
        return None


def encode(data: bytes | None) -> str | None:
    return base64.b64encode(data).decode("ascii") if data is not None else None


class Review:
    def __init__(self, staging: Path, final: Path, story: Path):
        self.staging = staging.resolve()
        self.final = final.resolve()
        self.story = story.resolve()
        self.dialogues = self.story / "Dialogues"
        self.corrections = self.story / "Dialogue TTS corrections.md"
        self.journal = self.staging / ".vo-review-pending.json"
        self.rows = {}
        self.frame = None
        self.final_index = {}
        self.staging_index: dict[str, set[Path]] = {}
        self.audio_cache = {}

    def reload_dialogues(self):
        self.frame = DialogueModel.from_directory(
            self.dialogues, tts_corrections_path=self.corrections
        ).df
        self.rows = {
            row[schema.VO_NAME].casefold(): row for row in self.frame.to_dict("records")
        }

    def reload_final(self):
        index = {}
        if not self.final.is_dir():
            raise ValueError(f"Approved folder is unavailable ({self.final})")
        for path in sorted(self.final.rglob("*.wav"), key=lambda item: str(item).casefold()):
            if path.is_file():
                index.setdefault(path.stem.casefold(), []).append(path)
        self.final_index = index

    def reload_staging(self):
        self.staging_index.clear()
        self.index_staging(self.staging.rglob("*.wav"))

    def index_staging(self, paths):
        for path in paths:
            self.staging_index.setdefault(canonical_stem(path).casefold(), set()).add(path)

    def audio(self, path: Path):
        stat = path.stat()
        stamp = stat.st_mtime_ns, stat.st_size
        cached = self.audio_cache.get(path)
        if cached is None or cached[0] != stamp:
            cached = (stamp, inspect_wav(path.read_bytes()))
            self.audio_cache[path] = cached
        return cached[1]

    def target(self, folder: Path, name: str) -> Path:
        matches = self.final_index.get(name.casefold(), [])
        return next((path for path in matches if path.parent == folder), folder / f"{name}.wav")

    def staging_match(self, name: str, folder: Path) -> Path | None:
        key = name.casefold()
        row = self.rows.get(key)
        expected = self.staging / row[schema.NPC] / row[schema.SECTION] if row else None
        candidates = sorted(
            self.staging_index.get(key, ()),
            key=lambda path: (
                path.parent != folder, path.parent != expected,
                str(path.parent).casefold(), sort_key(path)[1], path.name.casefold(),
            ),
        )
        return next((path for path in candidates if path.is_file()), None)

    def rate(self, path: Path, score: int):
        data = path.read_bytes()
        _, _, metadata = inspect_wav(data)
        atomic_write(path, with_metadata(data, {**metadata, "rating": score}))
        self.audio_cache.pop(path, None)

    def rate_final(self, path: Path, score: int):
        row = self.current_row(path.stem)
        data = path.read_bytes()
        _, _, metadata = inspect_wav(data)
        updated = with_metadata(data, {**metadata, "rating": score})
        self.commit([(path, data, updated), self.markdown_change(row, str(score))])

    def recover(self):
        if not self.journal.exists():
            return
        changes = json.loads(self.journal.read_bytes())
        pending = []
        for item in changes:
            path = Path(item["path"])
            current = encode(read_existing(path))
            if current == item["after"]:
                continue
            if current != item["before"]:
                raise ValueError(f"Cannot resume the pending operation because the file changed externally ({path})")
            pending.append((path, item))
        for path, item in pending:
            if encode(read_existing(path)) != item["before"]:
                raise ValueError(f"The file changed during the operation ({path})")
            if item["after"] is None:
                path.unlink()
            else:
                atomic_write(path, base64.b64decode(item["after"]))
            self.audio_cache.pop(path, None)
        self.journal.unlink()

    def commit(self, changes):
        self.recover()
        payload = [
            {"path": str(path), "before": encode(before), "after": encode(after)}
            for path, before, after in changes
        ]
        for path, before, _ in changes:
            if read_existing(path) != before:
                raise ValueError(f"The file changed during the operation ({path})")
        atomic_write(self.journal, json.dumps(payload).encode("utf-8"))
        self.recover()

    def current_row(self, name: str):
        previous = self.rows.get(name.casefold())
        self.recover()
        self.reload_dialogues()
        current = self.rows.get(name.casefold())
        identity = (schema.LINE, schema.CHARACTER, schema.MOOD, schema.SOURCE_PATH)
        if not current:
            raise ValueError("No matching line in DialogueModel")
        if previous and any(previous[key] != current[key] for key in identity):
            raise ValueError("The line changed in Obsidian. Check the take and refresh the list.")
        return current

    def markdown_change(self, row, score: str, subtitle: str | None = None):
        path = self.dialogues / row[schema.SOURCE_PATH]
        before = path.read_bytes()
        lines = before.decode("utf-8").splitlines(keepends=True)
        position = int(row[schema.SOURCE_LINE]) - 1
        if position >= len(lines):
            raise ValueError("The Markdown row moved")
        cells = split_table_row(lines[position])
        if (
            len(cells) != 3
            or cells[1].replace("<br>", "\n") != row[schema.LINE]
            or cells[2] != approval(row)
            or schema.parse_actor_token(cells[0]) != (row[schema.CHARACTER], row[schema.MOOD])
        ):
            raise ValueError("The Markdown row changed during the operation")
        updated = replace_table_vo_cell(lines[position], score)
        if subtitle is not None:
            if not subtitle.strip() or len(subtitle.splitlines()) != 1:
                raise ValueError("The subtitle must be a single non-empty line")
            escaped = subtitle.replace("\\", "\\\\").replace("|", "\\|")
            updated = replace_table_cell(updated, 1, escaped)
        lines[position] = updated
        return path, before, "".join(lines).encode("utf-8")

    def approve(self, source: Path, folder: Path):
        row = self.current_row(canonical_stem(source))
        data = source.read_bytes()
        _, _, metadata = inspect_wav(data)
        score = candidate_score(metadata)
        if score is None:
            raise ValueError("Rate the take from 1 to 5 before approving it")
        name = row[schema.VO_NAME]
        if metadata.get("vo_name", name).casefold() != name.casefold():
            raise ValueError("The take's VO name does not match DialogueModel")
        original = metadata.get("original_subtitle", metadata.get("subtitle"))
        subtitle = metadata.get("subtitle") if "original_subtitle" in metadata else None
        if original is not None and row[schema.LINE] not in (original, subtitle):
            raise ValueError("The dialogue line changed after this take was generated")
        self.reload_final()
        target = self.target(folder, name)
        before = read_existing(target)
        final_score = approval_score(row) if before is not None else None
        if final_score is not None and score < final_score:
            raise ValueError(f"The take scored {score} and the approved take scored {final_score:g}")
        self.commit([(target, before, data), self.markdown_change(row, str(score), subtitle)])
        return target

    def remove_final(self, path: Path, *, return_to_staging: bool):
        row = self.current_row(path.stem)
        data = path.read_bytes()
        changes = []
        if return_to_staging:
            _, fingerprint, metadata = inspect_wav(data)
            folder = self.staging / row[schema.NPC] / row[schema.SECTION]
            folder.mkdir(parents=True, exist_ok=True)
            name = row[schema.VO_NAME]
            existing = next(
                (
                    candidate for candidate in sorted(folder.glob("*.wav"), key=sort_key)
                    if canonical_stem(candidate).casefold() == name.casefold()
                    and self.audio(candidate)[1] == fingerprint
                    and self.audio(candidate)[2].get("tts_spoken_text") == metadata.get("tts_spoken_text")
                ),
                None,
            )
            destination = existing or Path(get_versioned_file(str(folder / f"{name}.wav")))
            score = approval_score(row)
            if score is not None and score.is_integer() and 1 <= score <= 5:
                data_with_rating = with_metadata(data, {**metadata, "rating": int(score)})
            else:
                data_with_rating = data
            changes.append((destination, read_existing(destination), data_with_rating))
        self.commit([*changes, (path, data, None), self.markdown_change(row, "")])
        return destination if return_to_staging else None

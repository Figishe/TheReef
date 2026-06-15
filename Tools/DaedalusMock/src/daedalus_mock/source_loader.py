from __future__ import annotations

from dataclasses import dataclass
from fnmatch import fnmatchcase
from pathlib import Path
import tomllib


class SourceLoadError(ValueError):
    """Raised when a Daedalus source manifest or include cannot be loaded."""


@dataclass(frozen=True, slots=True)
class SourceLocation:
    path: Path
    line: int
    column: int


@dataclass(frozen=True, slots=True)
class SourceDocument:
    path: Path
    relative_path: Path
    text: str

    def location_at(self, offset: int) -> SourceLocation:
        if not 0 <= offset <= len(self.text):
            raise ValueError(f"source offset {offset} is outside {self.relative_path}")

        line = self.text.count("\n", 0, offset) + 1
        previous_newline = self.text.rfind("\n", 0, offset)
        column = offset + 1 if previous_newline < 0 else offset - previous_newline
        return SourceLocation(path=self.relative_path, line=line, column=column)


@dataclass(frozen=True, slots=True)
class SourceCorpus:
    root: Path
    documents: tuple[SourceDocument, ...]


class SourceLoader:
    def __init__(self, root: Path | str, *, encoding: str = "cp1251") -> None:
        self.root = Path(root).resolve(strict=True)
        self.encoding = encoding

    def load_entries(self, entries: list[str] | tuple[str, ...]) -> tuple[SourceDocument, ...]:
        documents: list[SourceDocument] = []
        seen_sources: set[str] = set()
        active_src_files: set[str] = set()

        for entry in entries:
            self._load_entry(
                entry,
                base=self.root,
                documents=documents,
                seen_sources=seen_sources,
                active_src_files=active_src_files,
            )

        return tuple(documents)

    def _load_entry(
        self,
        entry: str,
        *,
        base: Path,
        documents: list[SourceDocument],
        seen_sources: set[str],
        active_src_files: set[str],
    ) -> None:
        matches = self._expand_case_insensitive(base, entry)
        if not matches:
            raise FileNotFoundError(f"source entry {entry!r} did not match under {base}")

        for path in matches:
            if path.suffix.casefold() == ".src":
                self._load_src(
                    path,
                    documents=documents,
                    seen_sources=seen_sources,
                    active_src_files=active_src_files,
                )
                continue

            key = str(path).casefold()
            if key in seen_sources:
                continue
            seen_sources.add(key)
            documents.append(
                SourceDocument(
                    path=path,
                    relative_path=self._relative_path(path),
                    text=path.read_bytes().decode(self.encoding),
                )
            )

    def _load_src(
        self,
        path: Path,
        *,
        documents: list[SourceDocument],
        seen_sources: set[str],
        active_src_files: set[str],
    ) -> None:
        key = str(path).casefold()
        if key in active_src_files:
            raise SourceLoadError(f"recursive .src include detected at {self._relative_path(path)}")

        active_src_files.add(key)
        try:
            for raw_line in path.read_bytes().decode(self.encoding).splitlines():
                entry = raw_line.split("//", 1)[0].strip()
                if not entry:
                    continue
                self._load_entry(
                    entry,
                    base=path.parent,
                    documents=documents,
                    seen_sources=seen_sources,
                    active_src_files=active_src_files,
                )
        finally:
            active_src_files.remove(key)

    def _expand_case_insensitive(self, base: Path, entry: str) -> list[Path]:
        normalized = entry.replace("\\", "/")
        entry_path = Path(normalized)
        if entry_path.is_absolute():
            current_paths = [Path(entry_path.anchor)]
            parts = entry_path.parts[1:]
        else:
            current_paths = [base]
            parts = entry_path.parts

        for index, part in enumerate(parts):
            if part in ("", "."):
                continue
            if part == "..":
                current_paths = [path.parent for path in current_paths]
                continue

            is_last = index == len(parts) - 1
            next_paths: list[Path] = []
            for current in current_paths:
                if not current.is_dir():
                    continue
                candidates = [
                    child
                    for child in current.iterdir()
                    if fnmatchcase(child.name.casefold(), part.casefold())
                ]
                if is_last:
                    candidates = [child for child in candidates if child.is_file()]
                else:
                    candidates = [child for child in candidates if child.is_dir()]
                next_paths.extend(candidates)
            current_paths = next_paths

        unique_paths = {str(path).casefold(): path.resolve() for path in current_paths}
        return sorted(
            unique_paths.values(),
            key=lambda path: self._relative_sort_key(path),
        )

    def _relative_path(self, path: Path) -> Path:
        try:
            return path.relative_to(self.root)
        except ValueError as error:
            raise SourceLoadError(f"source path escapes root {self.root}: {path}") from error

    def _relative_sort_key(self, path: Path) -> str:
        return self._relative_path(path).as_posix().casefold()


def load_manifest(path: Path | str) -> SourceCorpus:
    manifest_path = Path(path).resolve(strict=True)
    data = tomllib.loads(manifest_path.read_text(encoding="utf-8"))

    try:
        sources = data["sources"]
        root_value = sources["root"]
        entries_value = sources["entries"]
    except KeyError as error:
        raise SourceLoadError(f"missing manifest field: {error.args[0]}") from error

    if not isinstance(root_value, str):
        raise SourceLoadError("sources.root must be a string")
    if not isinstance(entries_value, list) or not all(
        isinstance(entry, str) for entry in entries_value
    ):
        raise SourceLoadError("sources.entries must be an array of strings")

    encoding = sources.get("encoding", "cp1251")
    if not isinstance(encoding, str):
        raise SourceLoadError("sources.encoding must be a string")

    root = (manifest_path.parent / root_value).resolve(strict=True)
    loader = SourceLoader(root, encoding=encoding)
    return SourceCorpus(root=root, documents=loader.load_entries(entries_value))

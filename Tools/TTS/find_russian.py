import argparse
from collections.abc import Iterator
from pathlib import Path
import re
import sys


SCRIPT_SUFFIXES = {".d", ".src"}
RUSSIAN_LETTER = re.compile(r"[А-Яа-яЁё]")
RUSSIAN_WORD = re.compile(r"\b[А-Яа-яЁё]{2,}\b")
POLISH_DIACRITICS = frozenset("ąćęłńóśźżĄĆĘŁŃÓŚŹŻ")


def script_paths(root: Path) -> list[Path]:
    if root.is_file() and root.suffix.lower() in SCRIPT_SUFFIXES:
        return [root]
    if root.is_dir():
        return sorted(
            path for path in root.rglob("*")
            if path.suffix.lower() in SCRIPT_SUFFIXES and path.is_file()
        )
    raise ValueError(f"expected a .d file, .src file, or script directory: {root}")


def russian_lines(data: bytes) -> Iterator[tuple[int, str, str]]:
    try:
        utf8 = data.decode("utf-8-sig")
    except UnicodeDecodeError:
        pass
    else:
        for number, line in enumerate(utf8.splitlines(), 1):
            if RUSSIAN_LETTER.search(line):
                yield number, "UTF-8", line.strip()
        return

    # A merge can leave CP1251 and CP1250 in the same file or even the same line.
    for number, line in enumerate(data.splitlines(), 1):
        polish = line.decode("cp1250", errors="replace")
        russian = line.decode("cp1251", errors="replace")
        fragments = [
            match for match in RUSSIAN_WORD.finditer(russian)
            if not POLISH_DIACRITICS.issuperset(polish[match.start():match.end()])
        ]
        if fragments:
            preview = polish
            for fragment in reversed(fragments):
                preview = preview[:fragment.start()] + fragment[0] + preview[fragment.end():]
            yield number, "possible CP1251", preview.strip()


def main() -> int:
    parser = argparse.ArgumentParser(description="Find Russian text in Polish Daedalus scripts")
    parser.add_argument(
        "path", nargs="?", type=Path, default=Path("Gothic/_work/data/Scripts"),
        help="script file or directory (default: Gothic/_work/data/Scripts under the current directory)",
    )
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding="utf-8")

    count = 0
    try:
        paths = script_paths(args.path)
        for path in paths:
            for number, evidence, preview in russian_lines(path.read_bytes()):
                print(f"{path}:{number}: [{evidence}] {preview}")
                count += 1
    except (OSError, ValueError) as error:
        parser.exit(2, f"Error: {error}\n")
    print(f"Scanned {len(paths)} files; found {count} candidate lines.")
    return 1 if count else 0


if __name__ == "__main__":
    raise SystemExit(main())

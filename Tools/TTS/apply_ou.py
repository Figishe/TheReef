import argparse
import codecs
import os
from pathlib import Path
import re
import shutil
import sys
from tempfile import NamedTemporaryFile


DEFAULT_SCRIPTS_ROOT = (
    Path(__file__).resolve().parents[2] / "Gothic/_work/data/Scripts/Content/Story"
)
OU_ID = r"DIA_[A-Za-z0-9_]+"
# Consume comments and string literals so an example call inside one is never edited.
SCRIPT_TOKENS = re.compile(
    r"//[^\r\n]*|/\*[\s\S]*?(?:\*/|\Z)|"
    r'\bAI_Output\s*\(\s*[A-Za-z_]\w*\s*,\s*[A-Za-z_]\w*\s*,\s*'
    rf'"(?P<ou>{OU_ID})"\s*\)\s*;[ \t]*//[ \t]*(?P<subtitle>[^\r\n]*)|'
    r'"(?:\\[^\r\n]|[^"\\\r\n])*"',
    re.IGNORECASE,
)


def load_translations(path: Path) -> dict[str, str]:
    return parse_translations(path.read_text(encoding="utf-8-sig"), source=str(path))


def parse_translations(text: str, *, source: str) -> dict[str, str]:
    translations: dict[str, str] = {}
    for number, row in enumerate(text.splitlines(), 1):
        ou, separator, subtitle = row.partition(",")
        if not separator or not re.fullmatch(OU_ID, ou, re.IGNORECASE) or not subtitle.strip():
            raise ValueError(f"{source}:{number}: expected OU,subtitle")
        key = ou.upper()
        if key in translations:
            raise ValueError(f"{source}:{number}: duplicate OU {ou}")
        translations[key] = subtitle
    return translations


def script_paths(root: Path) -> list[Path]:
    if root.is_file() and root.suffix.lower() == ".d":
        return [root]
    if root.is_dir():
        return sorted(path for path in root.rglob("*.d") if path.is_file())
    raise ValueError(f"expected a .d file or script directory: {root}")


def replace_subtitles(
    script: str, translations: dict[str, str], matched: set[str],
) -> tuple[str, int]:
    changed = 0

    def replace(match: re.Match[str]) -> str:
        nonlocal changed
        if match["ou"] is None:
            return match[0]

        key = match["ou"].upper()
        if key not in translations:
            return match[0]
        matched.add(key)
        subtitle = translations[key]
        if subtitle == match["subtitle"]:
            return match[0]

        changed += 1
        prefix_length = match.start("subtitle") - match.start()
        return match[0][:prefix_length] + subtitle

    return SCRIPT_TOKENS.sub(replace, script), changed


def write_script(path: Path, before: bytes, after: bytes) -> None:
    with NamedTemporaryFile(dir=path.parent, prefix=f".{path.name}.", delete=False) as stream:
        temporary = Path(stream.name)
    try:
        temporary.write_bytes(after)
        shutil.copymode(path, temporary)
        if path.read_bytes() != before:
            raise ValueError(f"script changed during the update: {path}")
        os.replace(temporary, path)
    finally:
        temporary.unlink(missing_ok=True)


def apply_translations(
    translations: dict[str, str],
    root: Path,
    source_encoding: str,
    target_encoding: str,
    *,
    dry_run: bool,
) -> None:
    source_encoding = codecs.lookup(source_encoding).name
    target_encoding = codecs.lookup(target_encoding).name
    matched: set[str] = set()
    edits: list[tuple[Path, bytes, bytes, int]] = []
    encoding_errors: list[str] = []
    for path in script_paths(root):
        before = path.read_bytes()
        # Byte I/O preserves the original newline sequences during transcoding.
        try:
            script = before.decode(source_encoding)
        except UnicodeDecodeError as error:
            encoding_errors.append(f"{path}: {error}")
            continue

        file_matches: set[str] = set()
        updated, count = replace_subtitles(script, translations, file_matches)
        matched.update(file_matches)
        if not file_matches or (not count and source_encoding == target_encoding):
            continue

        try:
            after = updated.encode(target_encoding)
        except UnicodeEncodeError as error:
            line = updated.count("\n", 0, error.start) + 1
            encoding_errors.append(f"{path}:{line}: {error}")
            continue
        if after != before:
            edits.append((path, before, after, count))

    unmatched = sorted(translations.keys() - matched)
    for ou in unmatched:
        print(f"UNMATCHED {ou}")
    if encoding_errors:
        raise ValueError("Encoding failed before writing scripts:\n" + "\n".join(encoding_errors))

    for path, before, after, count in edits:
        if not dry_run:
            write_script(path, before, after)
        action = "WOULD_UPDATE" if dry_run else "UPDATED"
        print(f"{action} {path} ({count} subtitles)")

    print(f"SUMMARY files={len(edits)} matched={len(matched)} unmatched={len(unmatched)}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Apply exported subtitles to Daedalus AI_Output comments")
    parser.add_argument("translations", type=Path, help="UTF-8 mapping produced by export_ou.py")
    parser.add_argument(
        "--scripts-root", type=Path, default=DEFAULT_SCRIPTS_ROOT,
        help=".d file or script directory (default: the repository's Content/Story)",
    )
    parser.add_argument("--source-encoding", default="cp1251", help="input encoding (default: cp1251)")
    parser.add_argument("--target-encoding", default="cp1250", help="output encoding (default: cp1250)")
    parser.add_argument("--dry-run", action="store_true", help="report changes without writing files")
    args = parser.parse_args()

    sys.stdout.reconfigure(encoding="utf-8")
    try:
        translations = load_translations(args.translations)
        apply_translations(
            translations, args.scripts_root, args.source_encoding, args.target_encoding,
            dry_run=args.dry_run,
        )
    except (LookupError, OSError, ValueError) as error:
        parser.exit(1, f"Error: {error}\n")


if __name__ == "__main__":
    main()

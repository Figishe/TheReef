import argparse
from pathlib import Path
import sys

from model.dialogue_model import DialogueModel


def main() -> None:
    parser = argparse.ArgumentParser(description="Export OU and subtitle pairs from dialogue Markdown")
    parser.add_argument("--section-re", help="only export sections matching this regular expression")
    parser.add_argument("--output", type=Path, help="write to a UTF-8 file instead of stdout")
    args = parser.parse_args()

    model = DialogueModel.from_repository(section_re=args.section_re)
    ou_text = model.export_ou_text()
    if args.output is None:
        sys.stdout.reconfigure(encoding="utf-8")
        print(ou_text, end="")
    else:
        args.output.write_text(ou_text, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()

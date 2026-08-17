from __future__ import annotations

import argparse
from collections.abc import Sequence
from pathlib import Path
import sys

from model.audio_postprocessing import SilenceTrimConfig, trim_wav_file


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Detect speech onset and crop leading silence from WAV files",
    )
    parser.add_argument(
        "paths",
        nargs="+",
        type=Path,
        help="WAV files or directories (directories are scanned recursively)",
    )
    parser.add_argument(
        "--apply",
        action="store_true",
        help="atomically replace files; without this flag only report candidates",
    )
    parser.add_argument(
        "--mode",
        choices=("sample", "rms"),
        default="sample",
        help="sample trims near-zero PCM16-scale prefixes; rms detects sustained energy",
    )
    parser.add_argument(
        "--sample-threshold",
        type=int,
        default=4,
        help="PCM16-scale near-zero threshold for --mode sample",
    )
    parser.add_argument("--threshold-dbfs", type=float, default=-45.0)
    parser.add_argument("--window-ms", type=float, default=10.0)
    parser.add_argument("--min-speech-ms", type=float, default=20.0)
    parser.add_argument("--keep-ms", type=float, default=20.0)
    parser.add_argument("--min-trim-ms", type=float, default=10.0)
    parser.add_argument(
        "--top",
        type=int,
        default=0,
        help="print N largest trims after the summary",
    )
    parser.add_argument(
        "--verbose",
        action="store_true",
        help="print a result for every WAV instead of only errors and the summary",
    )
    return parser


def _collect_wavs(paths: Sequence[Path]) -> tuple[list[Path], list[str]]:
    wavs: set[Path] = set()
    errors: list[str] = []
    for path in paths:
        candidate = path.resolve()
        if not candidate.exists():
            errors.append(f"path does not exist: {path}")
        elif candidate.is_file():
            if candidate.suffix.casefold() == ".wav":
                wavs.add(candidate)
            else:
                errors.append(f"not a WAV file: {path}")
        elif candidate.is_dir():
            wavs.update(
                child
                for child in candidate.rglob("*")
                if child.is_file() and child.suffix.casefold() == ".wav"
            )
        else:
            errors.append(f"unsupported path: {path}")
    return sorted(wavs, key=lambda path: str(path).casefold()), errors


def main(argv: Sequence[str] | None = None) -> int:
    args = _parser().parse_args(argv)
    try:
        config = SilenceTrimConfig(
            mode=args.mode,
            sample_threshold=args.sample_threshold,
            threshold_dbfs=args.threshold_dbfs,
            window_ms=args.window_ms,
            min_speech_ms=args.min_speech_ms,
            keep_ms=args.keep_ms,
            min_trim_ms=args.min_trim_ms,
        )
    except ValueError as error:
        print(f"ERROR invalid configuration: {error}", file=sys.stderr)
        return 2

    wavs, discovery_errors = _collect_wavs(args.paths)
    for error in discovery_errors:
        print(f"ERROR {error}", file=sys.stderr)

    candidates = 0
    no_speech = 0
    removed_ms = 0.0
    processing_errors = 0
    results: list[tuple[Path, float, float | None]] = []
    for wav_path in wavs:
        try:
            result = trim_wav_file(wav_path, config=config, apply=args.apply)
        except (OSError, RuntimeError, ValueError) as error:
            processing_errors += 1
            print(f"ERROR {wav_path}: {error}", file=sys.stderr)
            continue

        if result.changed:
            candidates += 1
            removed_ms += result.removed_ms
            results.append((wav_path, result.removed_ms, result.speech_start_ms))

        if not result.speech_found:
            no_speech += 1

        if args.verbose:
            if result.changed:
                action = "TRIMMED" if args.apply else "WOULD_TRIM"
                print(
                    f"{action} {wav_path} removed_ms={result.removed_ms:.1f} "
                    f"speech_start_ms={result.speech_start_ms:.1f}"
                )
            elif result.speech_found:
                print(f"UNCHANGED {wav_path}")
            else:
                print(f"NO_SPEECH {wav_path}")

    errors = len(discovery_errors) + processing_errors
    action = "trimmed" if args.apply else "would_trim"
    print(
        f"SUMMARY files={len(wavs)} {action}={candidates} "
        f"unchanged={len(wavs) - candidates - processing_errors} "
        f"no_speech={no_speech} errors={errors} removed_ms={removed_ms:.1f}"
    )
    if not args.apply:
        print("DRY_RUN use --apply to replace the listed WAV files")
    if args.top > 0:
        for index, (wav_path, wav_removed_ms, wav_speech_start_ms) in enumerate(
            sorted(results, key=lambda item: item[1], reverse=True)[: args.top],
            start=1,
        ):
            speech_start = (
                "n/a"
                if wav_speech_start_ms is None
                else f"{wav_speech_start_ms:.1f}"
            )
            print(
                f"TOP {index} {wav_path} removed_ms={wav_removed_ms:.1f} "
                f"speech_start_ms={speech_start}"
            )
    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())

# TheReef TTS tools

## Overview

This directory contains the dialogue voice-over pipeline. It reads the canonical
Markdown dialogue tables from `Obsidian/Story/Dialogues`, applies global
pronunciation substitutions from `Obsidian/Story/Dialogue TTS corrections.md`,
derives deterministic `DIA_...` output names, and supports:

- Qwen TTS generation (`notebooks/generate_tts.ipynb`);
- Daedalus `AI_Output` generation (`notebooks/generate_d.ipynb`);
- WAV-to-BIK conversion (`notebooks/generate_bik.ipynb`);
- dialogue/script/WAV synchronization audits (`dialogue_sync.py`);
- leading-silence inspection and correction (`trim_leading_silence.py`).

Install the Python dependencies from `requirements.txt` into `Tools/TTS/.venv`
before using the notebooks or command-line tools. The examples below assume the
repository root as the working directory.

Trailer speakers: `Ди` / `DIEGO` uses `PC_Thief` (voice 11), and
`Ле` / `LESTER` uses `PC_Psionic` (voice 5). Both support the usual mood
suffixes. For TTS, supply each character's reference audio and its UTF-8
transcript in `samples/DIEGO/neutral.WAV` + `neutral.txt` and
`samples/LESTER/neutral.WAV` + `neutral.txt`. Optional mood references use
`question`, `rage`, or `sarcasm` in place of `neutral`.

## Exporting subtitles for localization

Translate the `Реплика` cells in the dialogue Markdown in the language worktree.
Keep the dialogue and section IDs, speaker tokens, and row order so the model
generates the same OU IDs. Then run this from that worktree's repository root:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\export_ou.py --section-re '^hero_story_start$' --output ou-translations.txt
```

Omit `--section-re` to export every section. The export uses UTF-8 and has one
`OU,text` pair per line with no header. Split each line at the first comma
(`split(",", 1)`), so commas in subtitles stay intact. The text uses the same
comment normalization as the Daedalus generator, including converting Markdown
`<br>` line breaks to spaces.

The same export is available in `notebooks/generate_d.ipynb` and through
`DialogueModel.export_ou_text()`. Apply it to the Daedalus scripts in the
language worktree:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\apply_ou.py ou-translations.txt --scripts-root 'Gothic/_work/data/Scripts/Content/Story/Dialogues/TRIA_Friends.d'
```

`apply_ou.py` replaces the trailing `AI_Output` comments by OU ID and reports
unmatched IDs. The default is CP1251 input and CP1250 output. Each file with a
matching OU is encoded as a whole. If any file fails to decode or encode,
the command reports the errors before writing scripts. Translate any remaining
Russian strings or comments in the affected files before converting them.

`--scripts-root` accepts a single `.d` file or a directory and defaults to
`Gothic/_work/data/Scripts/Content/Story`. For a worktree with mixed encodings,
run separately on files with the same known input encoding. Use
`--source-encoding cp1250` for files already converted to CP1250. Use
`--dry-run` to preview changes and encoding errors.

### Finding remaining Russian text

From the Polish worktree root, scan all `.d` and `.src` files:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\find_russian.py
```

Pass a file or directory to narrow the scan or point it at another worktree.
The scan prints `path:line` and text for review, including comments and string
literals. It checks for Russian letters in UTF-8 and likely CP1251 words in
legacy files, including mixed CP1250 and CP1251 lines. The legacy check looks
for runs of at least two letters and skips runs that also read as valid Polish
letters. Ambiguous bytes and single-letter CP1251 words can go undetected.
The exit code is `1` when it finds candidates and `2` on an input error.

## Dialogue and voice audit

Run the read-only audit after editing dialogue Markdown, Daedalus dialogue
scripts, or existing voice files:

macOS:

```bash
Tools/TTS/.venv/bin/python Tools/TTS/dialogue_sync.py audit
```

Windows:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\dialogue_sync.py audit
```

The VS Code task **TTS Audit and Fix** runs `audit --fix-subtitles` for Russian
scripts (CP1251). It updates matching `AI_Output` comments from the current
Markdown, then prints the full audit in the task terminal using the configured Gothic
`SPEECH_THEREEF` directory. On the command line, set
`--script-encoding cp1250` for Polish scripts.

The audit builds the current dialogue model and checks three layers:

- **Git baseline (default `HEAD`)**: reports stale non-empty VO approvals when
  spoken content or pronunciation changes, and suggests safe WAV renames when
  unchanged lines receive new generated output names after reordering;
- **Daedalus scripts**: checks missing and unexpected `AI_Output` calls, the
  speaker (`hero`/`other` versus NPC), and the subtitle comment against the
  Markdown line;
- **WAV inventory**: checks missing approved and unapproved recordings,
  unapproved recordings that already exist, and WAV files with no dialogue row.

Errors make the command exit with code 1; warnings and informational findings
do not. If the Git baseline cannot be read, that comparison is skipped with a
warning while the script and WAV audits still run.

Sections marked with the underscore-delimited `video` token (for example,
`level2_ascent_ropes_video`) are excluded from all audit and automatic-fix
comparisons: their voice is baked into a cinematic. The check is case-insensitive.
Script outputs and WAV names containing `_VIDEO_` are also ignored. Generation
still includes these sections when explicitly selected.

Audit options:

- `--base <ref>` compares against another commit, branch, or tag instead of
  `HEAD`; use the pre-edit ref when `HEAD` already contains the dialogue change;
- `--scripts-root <path>` scans another `.d` file or directory recursively;
- `--script-encoding <name>` sets the Daedalus encoding (default `cp1251`, use `cp1250` for Polish);
- `--speech-dir <path>` scans another speech directory recursively;
- `--output <path>` also saves the filtered findings to a file;
- `--output-format text|csv` selects a human-readable text report (the default)
  or a CSV table;
- `--error-type <code>` shows only findings with that code, case-insensitively;
  repeat the option to include several codes (for example,
  `--error-type MISSING_APPROVED_WAV --error-type UNEXPECTED_WAV`).

When `--error-type` is used, `SUMMARY` and the exit code describe only the
selected findings. The report is still printed to the console when `--output`
is used. CSV output has one finding per row, uses UTF-8 with BOM for convenient
opening in spreadsheet applications, and contains the columns `severity`,
`code`, `source_path`, `source_line`, `vo_name`, `old_vo_name`, `new_vo_name`,
and `message`. Existing output files are replaced.

Relative override paths are resolved from the repository root. For a linked
Gothic installation, for example:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\dialogue_sync.py audit --base HEAD^ --speech-dir $(Join-Path (& Tools/Setup/resolve_gothic_root.ps1) '_work/data/Sound/SPEECH_THEREEF')
```

To save only selected problem types as CSV:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\dialogue_sync.py audit --speech-dir $(Join-Path (& Tools/Setup/resolve_gothic_root.ps1) '_work/data/Sound/SPEECH_THEREEF') --error-type MISSING_APPROVED_WAV --output audit.csv --output-format csv
```

`fix` runs the same audit and prints the safe repair plan without modifying
files:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\dialogue_sync.py fix
```

After reviewing that plan, add `--apply` to clear stale approval cells in the
Markdown tables and rename WAV files whose generated names changed. It does not
rewrite Daedalus scripts or create missing audio. `--base`, `--scripts-root`, and
`--speech-dir` work with `fix` as well.

## Leading-silence correction

`TtsInference` trims leading silence from newly generated WAV files by default.
By default it uses a conservative near-zero PCM sample detector: the prefix is
treated as silence while every frame stays within `+-4` on a signed PCM16 scale.
It retains 20 ms of pre-roll so that the first consonant is not clipped.
Trailing audio is not changed.

To inspect existing WAV files without changing them:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\trim_leading_silence.py Tools\TTS\vo
```

To atomically replace every matching WAV under the specified directory:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\trim_leading_silence.py Tools\TTS\vo --apply
```

Files can be passed individually or as multiple paths. Directory scans are
recursive. Use `--verbose` for per-file results, `--top 20` for the largest
prefixes, and `--help` for detection parameters such as `--sample-threshold`,
`--mode rms`, `--threshold-dbfs`, and `--keep-ms`.

The default `--sample-threshold 4` is approximately `-78.3 dBFS` peak on PCM16
audio. The older sustained-energy detector is still available:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\trim_leading_silence.py Tools\TTS\vo --mode rms --threshold-dbfs -45
```

New audio produced by `TtsInference` is automatically trimmed with the
sustained-energy detector at `-70 dBFS`, using a 10 ms analysis window,
20 ms minimum sustained signal, and 20 ms of preserved pre-roll. Pass an
explicit `SilenceTrimConfig` to override these generation defaults.

Automatic trimming can be disabled for an experiment with:

```python
inference = TtsInference(model, path_to_samples, out_path, trim_silence=False)
```

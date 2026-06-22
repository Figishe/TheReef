# Dialogue Voice Sync Audit Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a Git-aware audit/fix CLI that detects stale dialogue voice approvals, checks Markdown against Daedalus and final WAV files, and safely renames unchanged WAVs when ordinal OutputUnit IDs shift.

**Architecture:** Preserve the current Markdown schema and ordinal OutputUnit IDs. Add source provenance to `DialogueModel`, compare the working Obsidian dialogue model with a model loaded from an Obsidian Git ref, inspect `.d` and WAV files independently, and expose conservative fixes only for unambiguous stale approvals and rename mappings. Keep comparison, current-state auditing, mutation, and CLI/Git loading in focused modules.

**Tech Stack:** Python 3.12, pandas, pytest, `difflib.SequenceMatcher`, Git CLI, UTF-8 Markdown, Win-1251 Daedalus scripts, WAV filesystem operations.

---

## File Map

- Modify `Tools/TTS/model/dialogue_schema.py` — define source provenance columns.
- Modify `Tools/TTS/model/dialogue_model.py` — retain source-relative path and Markdown line number in every row.
- Modify `Tools/TTS/tests/test_dialogue_model.py` — lock the provenance contract.
- Create `Tools/TTS/model/dialogue_sync.py` — structured findings, baseline/current row comparison, stale approval detection, and rename-map generation.
- Create `Tools/TTS/tests/test_dialogue_sync.py` — cover insertion, edits, reordering, TTS correction changes, and ambiguity.
- Create `Tools/TTS/model/dialogue_audit.py` — index Daedalus outputs and inspect current script/WAV state.
- Create `Tools/TTS/tests/test_dialogue_audit.py` — cover script and WAV severity rules.
- Create `Tools/TTS/model/dialogue_fix.py` — clear stale `VO` cells and execute collision-safe WAV renames.
- Create `Tools/TTS/tests/test_dialogue_fix.py` — cover precise Markdown edits, rename chains, and atomic preflight failures.
- Create `Tools/TTS/model/dialogue_sync_cli.py` — load an Obsidian Git baseline, compose reports, and implement `audit`/`fix`.
- Create `Tools/TTS/tests/test_dialogue_sync_cli.py` — cover Git baseline loading, exit codes, dry run, and apply mode.
- Modify `.agents/skills/missions-and-dialogues/SKILL.md` — document the voice-sync workflow and manual ambiguity handling.
- Create `Tools/TTS/tests/test_missions_dialogues_skill.py` — lock the new operational guidance.

### Task 1: Preserve Markdown Source Provenance In `DialogueModel`

**Files:**
- Modify: `Tools/TTS/model/dialogue_schema.py`
- Modify: `Tools/TTS/model/dialogue_model.py`
- Modify: `Tools/TTS/tests/test_dialogue_model.py`

- [ ] **Step 1: Write the failing provenance test**

Append:

```python
def test_records_source_path_and_markdown_line_number():
    model = DialogueModel.from_directory(
        FIXTURES / "dialogues" / "quest_a",
        tts_corrections_path=FIXTURES / "tts_corrections.md",
    )

    first = model.df.iloc[0]
    assert first[DialogueModel.SOURCE_PATH] == "arrival.md"
    assert first[DialogueModel.SOURCE_LINE] == 5
```

- [ ] **Step 2: Run RED**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_model.py::test_records_source_path_and_markdown_line_number -q -p no:cacheprovider
```

Expected: fail because `DialogueModel.SOURCE_PATH` does not exist.

- [ ] **Step 3: Add schema constants**

Add to `dialogue_schema.py`:

```python
SOURCE_PATH = "source_path"
SOURCE_LINE = "source_line"
```

Import and expose them in `DialogueModel`:

```python
SOURCE_PATH = SOURCE_PATH
SOURCE_LINE = SOURCE_LINE
```

- [ ] **Step 4: Populate provenance**

Inside `from_directory()`, compute the source path once per file:

```python
relative_source = path.relative_to(source_root).as_posix()
```

Add these values to each record:

```python
SOURCE_PATH: relative_source,
SOURCE_LINE: row.line_number,
```

Include both fields in the explicit DataFrame column list.

- [ ] **Step 5: Run GREEN and the model consumers**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_model.py Tools\TTS\tests\test_daedalus_generator.py Tools\TTS\tests\test_tts_inference.py -q -p no:cacheprovider
```

Expected: all selected tests pass with unchanged section and OutputUnit names.

- [ ] **Step 6: Commit**

```powershell
git add Tools/TTS/model/dialogue_schema.py Tools/TTS/model/dialogue_model.py Tools/TTS/tests/test_dialogue_model.py
git commit -m "refactor: retain dialogue source provenance"
```

### Task 2: Compare Baseline And Working Dialogue Models

**Files:**
- Create: `Tools/TTS/model/dialogue_sync.py`
- Create: `Tools/TTS/tests/test_dialogue_sync.py`

- [ ] **Step 1: Write RED tests for insertions and stale approvals**

Build small DataFrames with the real `DialogueModel` column names. Assert this public contract:

```python
changes = compare_dialogues(baseline.df, current.df)

assert [(item.old_vo_name, item.new_vo_name) for item in changes.renames] == [
    ("DIA_BARON_TEST_01_15", "DIA_BARON_TEST_02_15"),
]
assert [item.source_line for item in changes.stale_approvals] == [5]
```

Add one test per behavior with these exact assertions:

- `test_middle_insert_maps_unchanged_following_rows`: the unchanged second baseline row maps from ordinal `01` to current ordinal `02`.
- `test_changed_text_with_preserved_vo_is_stale`: one 1-to-1 text replacement with non-empty current approval yields exactly one `STALE_VO_APPROVAL` error at the current source line.
- `test_changed_speaker_or_mood_is_stale`: parameterize speaker and mood changes; each case yields one stale approval and no rename.
- `test_changed_effective_tts_text_is_stale`: equal speaker/mood/source text with different `line_tts` yields one stale approval.
- `test_unique_reorder_produces_rename_map`: three unique voice keys reordered as `A,C,B` yield the two expected old-to-new ordinal mappings.
- `test_duplicate_reorder_is_ambiguous`: moving either of two identical voice keys yields `AMBIGUOUS_DIALOGUE_CHANGE` and an empty rename list.

- [ ] **Step 2: Run RED**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_sync.py -q -p no:cacheprovider
```

Expected: collection fails because `model.dialogue_sync` does not exist.

- [ ] **Step 3: Define immutable result types**

Create:

```python
from dataclasses import dataclass, field
from enum import StrEnum


class Severity(StrEnum):
    INFO = "info"
    WARNING = "warning"
    ERROR = "error"


@dataclass(frozen=True)
class Finding:
    severity: Severity
    code: str
    message: str
    source_path: str | None = None
    source_line: int | None = None
    vo_name: str | None = None
    old_vo_name: str | None = None
    new_vo_name: str | None = None


@dataclass(frozen=True)
class Rename:
    old_vo_name: str
    new_vo_name: str
    source_path: str
    source_line: int


@dataclass(frozen=True)
class StaleApproval:
    source_path: str
    source_line: int
    vo_name: str


@dataclass
class DialogueChanges:
    renames: list[Rename] = field(default_factory=list)
    stale_approvals: list[StaleApproval] = field(default_factory=list)
    findings: list[Finding] = field(default_factory=list)
```

- [ ] **Step 4: Implement conservative section matching**

Convert each row to a private value object. Define:

```python
def _voice_key(row):
    return (row.speaker, row.mood, row.line, row.line_tts)


def _display_key(row):
    return (row.speaker, row.mood, row.line)
```

For every section present in either model:

1. Run `SequenceMatcher(autojunk=False)` over `_voice_key` sequences to retain order-aware exact matches.
2. Match remaining rows by a `_voice_key` only when it occurs exactly once on both unmatched sides; classify these as unique moves.
3. Match remaining rows by `_display_key` only when it occurs exactly once on both sides; this detects correction-only `line_tts` changes.
4. For a remaining `replace` opcode containing exactly one old and one new row, classify it as a changed row.
5. Emit `AMBIGUOUS_DIALOGUE_CHANGE` for every larger unmatched replace/reorder group. Do not produce a rename or stale-approval fix for it.

For every voice-equivalent match whose OutputUnit changed, append `Rename`. Before appending, reject a key duplicated anywhere in the section and emit ambiguity instead. For every confidently changed current row whose `approved_vo` is non-empty, append `StaleApproval` and an error finding with code `STALE_VO_APPROVAL`.

Sort all results by `(source_path, source_line, code)` for deterministic output.

- [ ] **Step 5: Run GREEN**

Run the Task 2 test command. Expected: all comparison tests pass.

- [ ] **Step 6: Commit**

```powershell
git add Tools/TTS/model/dialogue_sync.py Tools/TTS/tests/test_dialogue_sync.py
git commit -m "feat: compare dialogue voice revisions"
```

### Task 3: Audit Daedalus Outputs And Final WAVs

**Files:**
- Create: `Tools/TTS/model/dialogue_audit.py`
- Create: `Tools/TTS/tests/test_dialogue_audit.py`

- [ ] **Step 1: Write failing script-audit tests**

Create temporary cp1251 `.d` files and assert:

```python
findings = audit_scripts(model.df, [script_root])
assert [finding.code for finding in findings] == ["MISSING_SCRIPT_OUTPUT"]
```

Add focused cases for `DUPLICATE_SCRIPT_OUTPUT`, `SCRIPT_TEXT_MISMATCH`, speaker-direction mismatch, and unexpected `DIA_*` output warnings.

- [ ] **Step 2: Write failing WAV severity tests**

Create an empty temporary speech directory and assert:

```python
findings = audit_wavs(model.df, speech_dir)
assert [(f.code, f.severity) for f in findings] == [
    ("MISSING_APPROVED_WAV", Severity.ERROR),
    ("MISSING_UNAPPROVED_WAV", Severity.WARNING),
]
```

Add cases for `UNAPPROVED_WAV_PRESENT` and `UNEXPECTED_WAV`.

- [ ] **Step 3: Run RED**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_audit.py -q -p no:cacheprovider
```

Expected: collection fails because `model.dialogue_audit` does not exist.

- [ ] **Step 4: Implement the Daedalus index**

Use a compiled, case-insensitive multiline expression equivalent to:

```python
AI_OUTPUT_RE = re.compile(
    r'^\s*AI_Output\(\s*(?P<speaker>[^,]+),\s*[^,]+,\s*"(?P<name>DIA_[^"]+)"\s*\);\s*//(?P<text>.*)$',
    re.IGNORECASE | re.MULTILINE,
)
```

Read every `*.d` recursively as `cp1251`. Normalize the expected comment with one shared helper moved from `daedalus_generator.py`:

```python
def normalize_output_comment(text: str) -> str:
    return text.replace("ё", "е").replace("—", "-").replace("…", "...")
```

Update the generator to call that helper so generation and auditing cannot drift. For direction checking, require first argument `hero` for HERO rows and require it not to be `hero` for non-HERO rows. Emit a dedicated `SCRIPT_SPEAKER_MISMATCH` error.

- [ ] **Step 5: Implement WAV auditing**

Index only direct `*.wav` children of the speech directory, case-insensitively by stem. A missing directory produces one `SPEECH_DIRECTORY_MISSING` error rather than one missing-file finding per dialogue row. Apply the approved/unapproved severity matrix from the design and warn for stems absent from the current model.

- [ ] **Step 6: Run GREEN and generator regression tests**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_audit.py Tools\TTS\tests\test_daedalus_generator.py -q -p no:cacheprovider
```

Expected: all selected tests pass.

- [ ] **Step 7: Commit**

```powershell
git add Tools/TTS/model/dialogue_audit.py Tools/TTS/model/daedalus_generator.py Tools/TTS/tests/test_dialogue_audit.py Tools/TTS/tests/test_daedalus_generator.py
git commit -m "feat: audit dialogue scripts and speech files"
```

### Task 4: Apply Safe Markdown And WAV Fixes

**Files:**
- Create: `Tools/TTS/model/dialogue_fix.py`
- Create: `Tools/TTS/tests/test_dialogue_fix.py`

- [ ] **Step 1: Write RED tests for clearing approvals**

Copy a Markdown fixture to `tmp_path`, construct one `StaleApproval`, call `clear_stale_approvals()`, and assert the exact file text differs only in the third cell of the targeted source line. Add a second approved row to prove it remains unchanged.

- [ ] **Step 2: Write RED tests for rename safety**

Test a chain with distinct byte payloads:

```python
(speech / "DIA_TEST_01.wav").write_bytes(b"one")
(speech / "DIA_TEST_02.wav").write_bytes(b"two")
apply_wav_renames(speech, [
    Rename("DIA_TEST_01", "DIA_TEST_02", "x.md", 4),
    Rename("DIA_TEST_02", "DIA_TEST_03", "x.md", 5),
])
assert (speech / "DIA_TEST_02.wav").read_bytes() == b"one"
assert (speech / "DIA_TEST_03.wav").read_bytes() == b"two"
```

Add tests proving a missing source, external target collision, duplicate source/target, or path separator in a name raises `UnsafeFixError` before any file changes.

- [ ] **Step 3: Run RED**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_fix.py -q -p no:cacheprovider
```

Expected: collection fails because `model.dialogue_fix` does not exist.

- [ ] **Step 4: Implement exact Markdown cell clearing**

For each file, group stale approvals by 1-based line number and read UTF-8 with preserved line endings. Add `replace_table_vo_cell(raw: str, value: str) -> str`, scanning the row character by character with the same escaped-pipe rules as `split_table_row()`. Record the three unescaped separator positions and replace only the bytes between the second separator and the closing pipe while retaining that cell's surrounding spaces. For example:

```python
assert replace_table_vo_cell("| Ба | Текст | ✓ |\r\n", "") == "| Ба | Текст |  |\r\n"
```

Before writing, verify the target row still parses into three cells and has a non-empty `VO`; otherwise raise `UnsafeFixError`. Preflight every requested line in a file, apply replacements to an in-memory line list, and write the file only after the complete file passes preflight. This preserves the speaker cell, escaped dialogue text, spacing, and line endings byte-for-byte.

- [ ] **Step 5: Implement two-phase WAV renames**

Preflight the complete mapping, including case-insensitive Windows collisions. Allocate temporary names in the same directory using `.<old-stem>.dialogue-sync-<uuid>.tmp`. Rename every source to its temporary path, then every temporary path to its final `.wav` path. If the second phase fails, roll back remaining temporary files and already-created targets to their original paths, then raise `UnsafeFixError`.

- [ ] **Step 6: Run GREEN**

Run the Task 4 command. Expected: all fix tests pass and all payloads survive rename chains.

- [ ] **Step 7: Commit**

```powershell
git add Tools/TTS/model/dialogue_fix.py Tools/TTS/tests/test_dialogue_fix.py
git commit -m "feat: apply safe dialogue voice fixes"
```

### Task 5: Add Git Baseline Loading And The Audit/Fix CLI

**Files:**
- Create: `Tools/TTS/model/dialogue_sync_cli.py`
- Create: `Tools/TTS/tests/test_dialogue_sync_cli.py`

- [ ] **Step 1: Write failing Git-loader and CLI tests**

Create a temporary Git repository containing `Story/Dialogues/test.md` and `Story/Dialogue TTS corrections.md`, commit the baseline, edit the dialogue, and assert:

```python
baseline = load_model_from_git(vault_root, "HEAD")
assert baseline.df.iloc[0][DialogueModel.LINE] == "Старая реплика."
```

Test `main(args)` directly for:

- audit with errors returns `1`;
- warnings-only audit returns `0`;
- `fix` without `--apply` changes nothing and prints the plan;
- `fix --apply` clears approvals and renames WAVs;
- invalid `--base` emits `BASELINE_UNAVAILABLE`, continues current-state checks, and returns according to the remaining errors.

- [ ] **Step 2: Run RED**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_sync_cli.py -q -p no:cacheprovider
```

Expected: collection fails because `model.dialogue_sync_cli` does not exist.

- [ ] **Step 3: Implement Obsidian Git snapshot loading**

Run Git with `cwd=vault_root`, not the parent repository, because `Obsidian` is a submodule. Use:

```python
subprocess.run(
    ["git", "ls-tree", "-r", "--name-only", ref, "--", "Story/Dialogues"],
    cwd=vault_root,
    check=True,
    capture_output=True,
    text=True,
    encoding="utf-8",
)
```

Materialize each listed Markdown blob plus `Story/Dialogue TTS corrections.md` into a `TemporaryDirectory` using `git show <ref>:<path>`, then call `DialogueModel.from_directory()` on that snapshot. Never check out or mutate the submodule to read the baseline.

- [ ] **Step 4: Implement CLI arguments**

Expose:

```text
python -m model.dialogue_sync_cli audit [--base HEAD] [--speech-dir PATH] [--scripts-root PATH]
python -m model.dialogue_sync_cli fix   [--base HEAD] [--speech-dir PATH] [--scripts-root PATH] [--apply]
```

Defaults from the parent repository root:

```text
vault:        Obsidian
speech-dir:   Gothic/_work/data/Sounds/SPEECH_THEREEF
scripts-root: Gothic/_work/data/Scripts/Content/Story
```

Always load the current model with `DialogueModel.from_repository()`. Compose findings from comparison, script audit, and WAV audit. Sort by severity rank, source path, source line, code, and OutputUnit name. Print one summary line with error/warning/info counts. `fix` performs only stale approval clearing and safe renames; `--apply` is mandatory for mutation.

- [ ] **Step 5: Run GREEN**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_sync_cli.py -q -p no:cacheprovider
```

Expected: all CLI tests pass.

- [ ] **Step 6: Run a repository audit without applying fixes**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m model.dialogue_sync_cli audit
```

Expected in the current checkout: the command reports `SPEECH_DIRECTORY_MISSING` because the Google Drive speech directory is not mounted in this workspace snapshot; it must not change any file. Record all other findings for review rather than altering dialogue or scripts during implementation.

- [ ] **Step 7: Commit**

```powershell
git add Tools/TTS/model/dialogue_sync_cli.py Tools/TTS/tests/test_dialogue_sync_cli.py
git commit -m "feat: add dialogue voice sync CLI"
```

### Task 6: Update And Test `missions-and-dialogues`

**Files:**
- Modify: `.agents/skills/missions-and-dialogues/SKILL.md`
- Create: `Tools/TTS/tests/test_missions_dialogues_skill.py`

- [ ] **Step 1: Write a failing skill-contract test**

Create:

```python
from pathlib import Path


SKILL = Path(__file__).parents[3] / ".agents" / "skills" / "missions-and-dialogues" / "SKILL.md"


def test_skill_documents_voice_sync_workflow():
    text = SKILL.read_text(encoding="utf-8")
    required = [
        "dialogue_sync_cli audit",
        "dialogue_sync_cli fix",
        "clear `VO`",
        "rename map",
        "ambiguous",
        "Do not delete WAV",
    ]
    assert all(fragment in text for fragment in required)
```

- [ ] **Step 2: Run RED**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_missions_dialogues_skill.py -q -p no:cacheprovider
```

Expected: fail because the current skill does not mention the sync CLI.

- [ ] **Step 3: Add concise workflow instructions**

After the dialogue-revision bullets, add a subsection containing these rules in imperative form:

```markdown
## If revising already voiced dialogue

- keep the three-column Markdown table and existing ordinal OutputUnit naming scheme; do not add per-line IDs
- clear `VO` when the displayed text, speaker, mood, or effective TTS text changes
- before committing the Obsidian edit, run `Tools\TTS\.venv\Scripts\python.exe -m model.dialogue_sync_cli audit`; use `--base <ref>` if the pre-edit version is not `HEAD`
- review the rename map for unchanged rows shifted by insertion or reordering, then dry-run `Tools\TTS\.venv\Scripts\python.exe -m model.dialogue_sync_cli fix` and use the same command with `--apply` only after the mapping is correct
- treat ambiguous duplicate/reorder findings as manual work; do not guess mappings and do not delete WAV files
- update the Daedalus script, rerun the audit, and generate TTS only for rows whose `VO` is empty
- keep voice sync, TTS generation, story integration tests, and OutputUnit/GMBT generation independent; do not run GMBT unless explicitly requested
```

Use `--speech-dir` in the documented command when the Google Drive folder is mounted at a non-default location.

- [ ] **Step 4: Run GREEN and validate the skill folder**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_missions_dialogues_skill.py -q -p no:cacheprovider
Tools\DaedalusMock\.venv\Scripts\python.exe C:\Users\efimplotnikov\.codex\skills\.system\skill-creator\scripts\quick_validate.py .agents\skills\missions-and-dialogues
```

Expected: the contract test passes and validation reports a valid skill.

- [ ] **Step 5: Commit**

```powershell
git add .agents/skills/missions-and-dialogues/SKILL.md Tools/TTS/tests/test_missions_dialogues_skill.py
git commit -m "docs: add dialogue voice sync workflow"
```

### Task 7: Full Verification And Handoff

**Files:**
- All implementation and test files above.

- [ ] **Step 1: Run the complete TTS suite**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests -q -p no:cacheprovider
```

Expected: all tests pass without warnings from the new audit modules.

- [ ] **Step 2: Run story integration tests independently**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\integration -q -p no:cacheprovider
```

Expected: all integration tests pass. Do not run GMBT or OutputUnits.

- [ ] **Step 3: Run static checks and dry-run audit**

```powershell
git diff --check
Tools\TTS\.venv\Scripts\python.exe -m model.dialogue_sync_cli audit
git status --short
```

Expected: `git diff --check` is clean; audit is read-only and reports the actual current external speech-directory state; unrelated mesh, Maya, and mission-script changes remain untouched.

- [ ] **Step 4: Review the final diff**

Verify that:

- no dialogue Markdown was reformatted except rows intentionally changed by a tested `fix --apply` invocation;
- no `.d` file was rewritten by the audit;
- no WAV was deleted;
- `.agents/skills/missions-and-dialogues/SKILL.md` keeps the existing GMBT safety and exact story-test gate;
- TTS generation and story tests remain independent workflow steps.

- [ ] **Step 5: Commit any final integration-only adjustments**

Stage only files named in this plan and commit:

```powershell
git commit -m "feat: audit dialogue voice synchronization"
```

Do not stage or alter unrelated existing worktree changes.

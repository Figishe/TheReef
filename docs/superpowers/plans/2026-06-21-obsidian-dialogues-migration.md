# Obsidian Dialogue Source Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace `Dialogues/The Reef Dialogues.xlsx` with Git-friendly Markdown dialogue files under the Obsidian vault while preserving TTS generation, Daedalus placeholder generation, existing section names, and existing OutputUnit identifiers.

**Architecture:** Each Markdown file may contain any number of dialogues identified by level-1 headings; every dialogue owns the ordered level-2 sections below it until the next level-1 heading. Files are organizational containers aligned with existing `MIS_*.d` ownership, while headings alone define identifiers. A recursive loader converts every dialogue below `Obsidian/Story/Dialogues/` into the normalized pandas DataFrame contract currently consumed by TTS and Daedalus generators. Migration remains reversible until a parity test proves that all 378 current rows and 107 active sections produce identical normalized fields and VO names.

**Tech Stack:** UTF-8 Markdown, Python 3.12, pandas, pytest, Obsidian Templates, existing Qwen TTS and Daedalus generators.

---

## Locked Format Decisions

- Canonical root: `Obsidian/Story/Dialogues/`; loaders scan `**/*.md` recursively.
- A note filename and its directory path have no semantic effect.
- Any number of `# dialogue_uid` headings is allowed per file, including one.
- Each H1 starts a new dialogue scope; its sections end at the next H1 or end of file.
- A table directly within an H1 dialogue scope creates the optional implicit `main` section; when present, it is always first.
- Each `## section_uid` starts one continuous, ordered additional section within the current dialogue; `## main` is invalid.
- `dialogue_uid` and `section_uid` use lowercase ASCII snake case.
- Full section ID is `dialogue_uid` for implicit main; otherwise it is `dialogue_uid + "_" + section_uid`.
- Only H1, H2, and dialogue tables are semantic; arbitrary Markdown outside tables is ignored as commentary.
- Each dialogue section has the exact columns `Кто`, `Реплика`, and `VO`.
- Empty template rows are ignored.
- Speaker and optional mood share the first cell: `Ба`, `Я?`, `Ка!`, `От;`.
- Recommended speaker aliases: `Я=HERO`, `Ба=BARON`, `Ка=RIGGER`, `От=HERMIT`, `Ст=GUARD`, `Кр=MOLERAT`, `Мр=SHADOWBEAST`.
- Legacy aliases `Б`, `К`, `О`, and `С` remain supported.
- Canonical speaker IDs without the `NPC_` prefix are accepted directly and provide a language-independent localization fallback.
- Mood aliases: empty or `.=neutral`, `?=question`, `!=rage`, `;=sarcasm`.
- An empty `VO` cell means unapproved. Any non-empty string, including `✓` or a numeric score, is preserved as approved status.
- Dialogue notes never contain pronunciation markup or correction sections.
- One global `Obsidian/Story/Dialogue TTS corrections.md` file contains the `Текст` and `Произношение` columns used by every dialogue. Corrections are literal, case-insensitive, and applied longest source phrase first.
- During XLSX migration, every non-empty `line_tts` becomes an exact full-line entry in the global correction file. The current workbook has 23 overrides, 23 unique source lines, and no conflicting overrides.
- Existing section IDs and derived `DIA_*` VO names must not change during migration.
- Migrated file boundaries mirror current ownership in `Gothic/_work/data/Scripts/Content/Story/Missions/MIS_*.d`: for example, dialogues implemented in `MIS_Hunt.d` are collected in `Obsidian/Story/Dialogues/Missions/MIS_Hunt.md`.
- A section reused by multiple mission files has one canonical definition under `Obsidian/Story/Dialogues/Shared.md`; it is never duplicated merely to mirror repeated `AI_Output` usage.

## Target File Map

**Create in the parent repository:**

- `Tools/TTS/model/dialogue_schema.py` — normalized columns, aliases, UID validation, and VO-name derivation.
- `Tools/TTS/model/dialogue_markdown.py` — strict parser for Markdown files containing one or more H1 dialogue blocks.
- `Tools/TTS/model/tts_corrections.py` — strict parser and longest-first application for the global pronunciation dictionary.
- `Tools/TTS/model/dialogue_model.py` — recursive tree loader exposing the existing `.df` consumer contract.
- `Tools/TTS/migration/dialogue_ownership.toml` — transitional explicit mapping from each dialogue UID to its target mission-aligned Markdown file.
- `Tools/TTS/tests/fixtures/dialogues/quest_a/arrival.md` — representative valid nested fixture.
- `Tools/TTS/tests/test_dialogue_markdown.py` — parser and validation tests.
- `Tools/TTS/tests/test_tts_corrections.py` — global correction parsing and replacement tests.
- `Tools/TTS/tests/test_dialogue_model.py` — recursive loading and normalized DataFrame tests.
- `Tools/TTS/scripts/migrate_xlsx_dialogues.py` — temporary/reusable XLSX-to-Markdown migration command.
- `Tools/TTS/tests/test_xlsx_markdown_parity.py` — transitional full-corpus parity gate, removed with XLSX support.
- `Tools/TTS/tests/test_daedalus_generator.py` — generator regression tests using Markdown fixtures.
- `Tools/TTS/tests/test_tts_inference.py` — selection tests that do not load the TTS model.

**Modify in the parent repository:**

- `Tools/TTS/model/daedalus_generator.py` — consume `DialogueModel` constants instead of `SheetModel`.
- `Tools/TTS/model/tts_inference.py` — consume `DialogueModel` constants and preserve selection behavior.
- `Tools/TTS/notebooks/generate_tts.ipynb` — recursively load the canonical Obsidian directory.
- `Tools/TTS/notebooks/generate_d.ipynb` — recursively load the canonical Obsidian directory.
- `Tools/TTS/notebooks/generate_tts_realtime.ipynb` — remove stale `SheetModel` import.
- `Tools/TTS/requirements.txt` — remove `openpyxl` after parity passes; add `pytest` if absent.
- `Dialogues/DialoguesTableFormat.md` — replace the obsolete XLSX workflow with a short migration pointer, then remove it together with the old directory if nothing else uses it.
- `.agents/skills/missions-and-dialogues/SKILL.md` — teach agents to author Markdown dialogue sources as well as generate TTS and Daedalus code.

**Create in the `Obsidian` nested repository:**

- `Obsidian/Templates/Диалог.md` — empty dialogue template with an implicit main table and ten blank dialogue rows.
- `Obsidian/Tech/Формат диалогов.md` — concise authoring reference with aliases and examples.
- `Obsidian/Story/Dialogue TTS corrections.md` — one project-wide pronunciation dictionary, initially populated from all legacy `line_tts` values.
- `Obsidian/Story/Dialogues/Missions/MIS_Arrival.md`
- `Obsidian/Story/Dialogues/Missions/MIS_DestroyedBridge.md`
- `Obsidian/Story/Dialogues/Missions/MIS_Detour.md`
- `Obsidian/Story/Dialogues/Missions/MIS_Headache.md`
- `Obsidian/Story/Dialogues/Missions/MIS_Hunt.md`
- `Obsidian/Story/Dialogues/Missions/MIS_Intro.md`
- `Obsidian/Story/Dialogues/Missions/MIS_RiggersGreed.md`
- The seven files above mirror current mission scripts and contain multiple H1 dialogues where appropriate; add further `MIS_*.md` files when a corresponding mission script owns dialogue.
- `Obsidian/Story/Dialogues/Shared.md` — canonical home for sections intentionally reused by multiple mission scripts.

**Remove only after parity and consumer verification:**

- `Tools/TTS/model/sheet_model.py`
- `Tools/TTS/tests/test_xlsx_markdown_parity.py`
- `Dialogues/The Reef Dialogues.xlsx`

---

### Task 1: Add the Obsidian authoring template, format reference, and global TTS dictionary

**Files:**
- Create: `Obsidian/Templates/Диалог.md`
- Create: `Obsidian/Tech/Формат диалогов.md`
- Create: `Obsidian/Story/Dialogue TTS corrections.md`

- [ ] **Step 1: Create the template with the exact editable skeleton**

```markdown
# dialogue_uid

| Кто | Реплика | VO |
| --- | --- | --- |
|  |  |  |
|  |  |  |
|  |  |  |
|  |  |  |
|  |  |  |
|  |  |  |
|  |  |  |
|  |  |  |
|  |  |  |
|  |  |  |
```

- [ ] **Step 2: Document the locked syntax in the vault**

Document the recommended and legacy speaker aliases, canonical speaker IDs, optional mood suffix, implicit `main`, section ordering, commentary semantics, `VO` semantics, the global correction file, and that authors may paste another complete `# dialogue_uid` block into the same mission note. Include these two examples:

```markdown
| Ба | Нам нужно осмотреть лагерь. | ✓ |
| Я? | Прямо сейчас? | 3 |
```

```text
# camp_reached + direct table -> camp_reached
# camp_reached + ## stay_here -> camp_reached_stay_here
```

- [ ] **Step 3: Create the global correction table**

```markdown
# TTS corrections

| Текст | Произношение |
| --- | --- |
|  |  |
```

This file is global rather than dialogue-local: a correction added for one occurrence must affect matching text in every dialogue.

- [ ] **Step 4: Verify the template and dictionary skeleton mechanically**

Run:

```powershell
$template = Get-Content -LiteralPath 'Obsidian\Templates\Диалог.md'
$corrections = Get-Content -LiteralPath 'Obsidian\Story\Dialogue TTS corrections.md'
($template | Where-Object { $_ -eq '|  |  |  |' }).Count
($template | Where-Object { $_ -eq '## TTS corrections' }).Count
($corrections | Where-Object { $_ -eq '|  |  |' }).Count
```

Expected: counts `10`, `0`, and `1`.

- [ ] **Step 5: Commit the vault changes in the nested repository**

```powershell
git -C Obsidian add 'Templates/Диалог.md' 'Tech/Формат диалогов.md' 'Story/Dialogue TTS corrections.md'
git -C Obsidian commit -m "docs: add dialogue authoring format"
```

---

### Task 2: Define and test the normalized dialogue schema

**Files:**
- Create: `Tools/TTS/model/dialogue_schema.py`
- Create: `Tools/TTS/tests/test_dialogue_model.py`
- Modify: `Tools/TTS/requirements.txt`

- [ ] **Step 1: Add pytest to the tooling environment declaration**

Add `pytest` to `Tools/TTS/requirements.txt`. Do not remove `openpyxl` yet because the parity phase still reads XLSX.

- [ ] **Step 2: Write failing schema tests**

Cover these exact behaviors:

```python
def test_main_section_uses_dialogue_uid_without_suffix():
    assert compose_section_id("camp_reached", "main") == "camp_reached"


def test_nested_section_appends_suffix():
    assert compose_section_id("camp_reached", "stay_here") == "camp_reached_stay_here"


def test_compact_speaker_and_mood_token():
    assert parse_actor_token("К!") == ("RIGGER", "rage")


def test_longest_speaker_alias_wins():
    assert parse_actor_token("Кр.") == ("MOLERAT", "neutral")
```

Also test rejection of uppercase/non-snake UIDs, unknown speaker aliases, `NPC_`-prefixed IDs, and unknown mood symbols.

- [ ] **Step 3: Run the tests and confirm RED**

Run:

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_model.py -q
```

Expected: collection fails because `model.dialogue_schema` does not exist.

- [ ] **Step 4: Implement the minimal schema module**

Define the existing consumer columns (`line`, `line_tts`, `speaker`, `section`, `line_id`, `npc`, `vo_name`, `approved_vo`, `mood`), the locked alias dictionaries, `compose_section_id()`, `parse_actor_token()`, and `validate_uid()`.

Keep VO derivation identical to the old model:

```python
vo_name = f"DIA_{npc}_{section.upper()}_{line_id:02d}_{voice_id:02d}"
```

Retain the current voice IDs: `HERMIT=4`, `BARON=10`, `HERO=15`, `RIGGER=5`, `GUARD=6`, `MOLERAT=15`, `SHADOWBEAST=0`.

- [ ] **Step 5: Run the schema tests and confirm GREEN**

Run the same pytest command. Expected: all schema tests pass.

- [ ] **Step 6: Commit the schema boundary**

```powershell
git add Tools/TTS/model/dialogue_schema.py Tools/TTS/tests/test_dialogue_model.py Tools/TTS/requirements.txt
git commit -m "test: define markdown dialogue schema"
```

---

### Task 3: Parse strict Markdown dialogue files

**Files:**
- Create: `Tools/TTS/model/dialogue_markdown.py`
- Create: `Tools/TTS/tests/test_dialogue_markdown.py`
- Create: `Tools/TTS/tests/fixtures/dialogues/quest_a/arrival.md`

- [ ] **Step 1: Add a representative fixture**

The fixture must contain two H1 dialogues in one file. The first contains `# camp_reached`, a direct implicit-main table, `## stay_here`, blank template rows, and all three dialogue columns before the second H1. It must not contain TTS corrections; pronunciation data has a separate global parser.

- [ ] **Step 2: Write failing parser tests**

Test that the parser:

- returns ordered rows for `camp_reached` followed by `camp_reached_stay_here`;
- continues with a second H1 dialogue from the same file and resets section scope;
- ignores completely blank dialogue rows;
- preserves a numeric/string VO score without coercing it;
- accepts escaped `\|` inside a replica and returns a literal pipe;
- rejects content before the first H1, dialogue rows before an H2, duplicate H1 UIDs in one file, duplicate H2 UIDs within one dialogue, malformed table headers, and partially filled rows;
- reports errors with the source path and Markdown line number.

- [ ] **Step 3: Run the tests and confirm RED**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_markdown.py -q
```

Expected: failure because `parse_dialogue_file()` is missing.

- [ ] **Step 4: Implement a focused parser**

Use `pathlib.Path.read_text(encoding="utf-8")`. Parse only H1/H2 headings and pipe-table rows needed by this format; do not introduce a general Markdown AST dependency. Split cells on unescaped pipes and unescape `\|`. Return a `ParsedDialogueFile` containing an ordered list of `ParsedDialogue` values; each dialogue contains `uid`, ordered section rows, and source path/line metadata.

- [ ] **Step 5: Run parser tests and confirm GREEN**

Run the same pytest command. Expected: all parser tests pass.

- [ ] **Step 6: Commit the Markdown parser**

```powershell
git add Tools/TTS/model/dialogue_markdown.py Tools/TTS/tests/test_dialogue_markdown.py Tools/TTS/tests/fixtures/dialogues/quest_a/arrival.md
git commit -m "feat: parse obsidian dialogue notes"
```

---

### Task 4: Load the full dialogue tree and apply the global TTS dictionary

**Files:**
- Create: `Tools/TTS/model/tts_corrections.py`
- Create: `Tools/TTS/model/dialogue_model.py`
- Create: `Tools/TTS/tests/test_tts_corrections.py`
- Modify: `Tools/TTS/tests/test_dialogue_model.py`

- [ ] **Step 1: Write failing recursive-loader tests**

Test that `DialogueModel.from_directory(root, tts_corrections_path=corrections_path)`:

- discovers Markdown files below nested quest folders;
- flattens every H1 dialogue from each file, not merely the first H1;
- produces identical data regardless of note filenames;
- rejects duplicate dialogue UIDs and duplicate composed section IDs across files;
- preserves normalized path order, H1 order, H2 order, and row order deterministically;
- derives `npc` with the existing rule: most common non-HERO speaker per section, falling back to HERO;
- assigns zero-based `line_id` within `(npc, section)`;
- derives existing `vo_name` values;
- stores empty VO as `pd.NA` and non-empty VO verbatim.

- [ ] **Step 2: Write failing global correction tests**

Create a temporary standalone Markdown dictionary with the exact `# TTS corrections` heading and `Текст`/`Произношение` table. Test rejection of malformed headers, blank half-rows, and duplicate source phrases. Use overlapping replacements and prove longest-first behavior:

```python
corrections = {
    "травы": "ТРАвы",
    "целебные травы": "целебные ТРАвы",
}
assert apply_tts_corrections(
    "Когда принесешь целебные травы — поговорим.", corrections
) == "Когда принесешь целебные ТРАвы — поговорим."
```

Also verify case-insensitive matching and that `line` remains unchanged while `line_tts` receives the corrected form.

- [ ] **Step 3: Run tests and confirm RED**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_model.py Tools\TTS\tests\test_tts_corrections.py -q
```

Expected: failure because `DialogueModel`, `load_tts_corrections()`, and correction application are missing.

- [ ] **Step 4: Implement the global dictionary and recursive model**

Implement `load_tts_corrections(path)` and `apply_tts_corrections(text, corrections)` in the focused module. Make `DialogueModel.from_directory(root, tts_corrections_path=...)` load the dictionary once and apply it to every row across every file. Expose `.df` with the same columns consumed by `TtsInference` and `daedalus_generator`. Sort discovered paths by normalized relative path for deterministic loading, then preserve H1/H2/row order inside each file. Do not use filenames to derive IDs; filenames express mission ownership for authors only.

- [ ] **Step 5: Run all dialogue-model tests and confirm GREEN**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_model.py Tools\TTS\tests\test_dialogue_markdown.py Tools\TTS\tests\test_tts_corrections.py -q
```

Expected: all tests pass.

- [ ] **Step 6: Commit the tree loader**

```powershell
git add Tools/TTS/model/dialogue_model.py Tools/TTS/model/tts_corrections.py Tools/TTS/tests/test_dialogue_model.py Tools/TTS/tests/test_tts_corrections.py
git commit -m "feat: load recursive dialogue markdown tree"
```

---

### Task 5: Migrate XLSX data with an exact parity gate

**Files:**
- Create: `Tools/TTS/scripts/migrate_xlsx_dialogues.py`
- Create: `Tools/TTS/migration/dialogue_ownership.toml`
- Create: `Tools/TTS/tests/test_xlsx_markdown_parity.py`
- Create: `Obsidian/Story/Dialogues/Missions/MIS_*.md`
- Create: `Obsidian/Story/Dialogues/Shared.md`
- Modify: `Obsidian/Story/Dialogue TTS corrections.md`

- [ ] **Step 1: Write a failing full-corpus parity test**

Load the XLSX through the old `SheetModel` and the not-yet-created Markdown tree through `DialogueModel`, passing `Obsidian/Story/Dialogue TTS corrections.md` explicitly. Compare ordered records for:

```python
PARITY_COLUMNS = [
    "speaker", "mood", "line", "line_tts", "section",
    "line_id", "npc", "vo_name", "approved_vo",
]
```

Normalize only pandas missing values before comparison. Assert the `SheetModel` baseline counts `378` rows and `107` active unique sections so accidental filtering cannot produce two equally incomplete datasets. The raw XLSX column contains 109 non-empty section labels, but two do not survive the existing required `speaker`/`line`/`section` filter and are not generator inputs.

- [ ] **Step 2: Run parity and confirm RED**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_xlsx_markdown_parity.py -q
```

Expected: failure because the canonical Markdown corpus is still absent.

- [ ] **Step 3: Implement the migration command**

The command must:

- read `Dialogues/The Reef Dialogues.xlsx` with the old model;
- infer a dialogue family when an existing section is an exact prefix of sibling sections (`camp_reached` plus `camp_reached_*`);
- write the exact base section as a table directly under its H1 and sibling suffixes as their H2 UIDs;
- treat an isolated legacy section as `# <legacy_section>` followed by its direct implicit-main table;
- scan every `Gothic/_work/data/Scripts/Content/Story/Missions/MIS_*.d` as Win-1251 and associate generated VO names with the mission files that currently contain them;
- generate `Tools/TTS/migration/dialogue_ownership.toml` with one target Markdown path per dialogue UID;
- assign dialogues found in exactly one mission script to `Missions/<script basename>.md`;
- assign dialogues whose VO names occur in multiple mission scripts to `Shared.md`, unless the explicit manifest gives them one authoritative mission owner;
- leave no zero-owner dialogue unresolved: the implementer must inspect its matching quest note and existing script context, assign it explicitly in the manifest, and rerun validation;
- write all dialogues targeting the same Markdown path into that one file as consecutive H1 blocks, ordered by their first appearance in the corresponding `MIS_*.d`; append not-yet-implemented dialogues after implemented ones in workbook order;
- inspect all 23 populated legacy `line_tts` cells and collect the 21 semantic pronunciation changes into `Obsidian/Story/Dialogue TTS corrections.md`; discard the two values that differ from `line` only by trailing whitespace;
- preserve every VO approval value;
- refuse to overwrite a non-empty destination directory unless `--force` is supplied;
- reject a manifest with a missing dialogue UID, an unknown dialogue UID, duplicate ownership, or a target path outside `Obsidian/Story/Dialogues/`;
- round-trip its own output through `DialogueModel` and exit non-zero on any parity difference.

The current ownership scan is an explicit migration baseline: 84 of 107 active sections have at least one VO name in a current `MIS_*.d`; 23 active sections have no mission-script occurrence yet. `ask_baron_status` and `ask_rigger_status` are reused in multiple mission files and therefore require explicit shared/owner treatment instead of first-match assignment.

The ownership manifest uses this explicit shape:

```toml
[dialogues.camp_reached]
target = "Missions/MIS_Detour.md"

[dialogues.ask_baron_status]
target = "Shared.md"
```

Run it with an explicit source and destination:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools\TTS\scripts\migrate_xlsx_dialogues.py --source "Dialogues\The Reef Dialogues.xlsx" --destination "Obsidian\Story\Dialogues" --corrections "Obsidian\Story\Dialogue TTS corrections.md"
```

- [ ] **Step 4: Run the parity test and inspect any semantic grouping issues**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_xlsx_markdown_parity.py -q
```

Expected: `1 passed`, with 378 rows and 107 active sections compared.

- [ ] **Step 5: Review mission-symmetric file composition**

Compare each generated `Obsidian/Story/Dialogues/Missions/MIS_*.md` with its corresponding `Gothic/_work/data/Scripts/Content/Story/Missions/MIS_*.d`. Confirm that every implemented dialogue is in the matching mission note, shared snippets exist once in `Shared.md`, all 23 not-yet-implemented sections have explicit reviewed ownership, and no dialogue note contains pronunciation markup. Confirm separately that 21 semantic TTS corrections were retained and two whitespace-only legacy `line_tts` values were intentionally normalized away. Moving H1 blocks between files must not change parsed identifiers; rerun parity after every grouping batch.

- [ ] **Step 6: Commit the migrated vault corpus**

```powershell
git -C Obsidian add Story/Dialogues
git -C Obsidian commit -m "content: migrate dialogues from xlsx"
```

- [ ] **Step 7: Commit the migration tooling and parent gitlink**

```powershell
git add Tools/TTS/scripts/migrate_xlsx_dialogues.py Tools/TTS/migration/dialogue_ownership.toml Tools/TTS/tests/test_xlsx_markdown_parity.py Obsidian
git commit -m "feat: migrate dialogue source to obsidian"
```

---

### Task 6: Switch Daedalus and TTS consumers to `DialogueModel`

**Files:**
- Create: `Tools/TTS/tests/test_daedalus_generator.py`
- Create: `Tools/TTS/tests/test_tts_inference.py`
- Modify: `Tools/TTS/model/daedalus_generator.py`
- Modify: `Tools/TTS/model/tts_inference.py`

- [ ] **Step 1: Add a failing Daedalus generator regression test**

Load the Markdown fixture and assert generated output contains the exact instance name, `AI_Output` arguments, unchanged VO name, and normalized trailing Russian comment. Include a HERO and non-HERO exchange.

- [ ] **Step 2: Add failing lightweight TTS selection tests**

Instantiate `TtsInference` without loading Qwen and test DataFrame-only behavior by overriding `generate()` in a recording subclass. Verify `generate_sections(..., "camp_reached")` selects both `camp_reached` and `camp_reached_stay_here`, and `skip_approved=True` excludes any non-empty VO status.

- [ ] **Step 3: Run tests and confirm RED**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_daedalus_generator.py Tools\TTS\tests\test_tts_inference.py -q
```

Expected: failure while production modules still import `SheetModel`.

- [ ] **Step 4: Replace `SheetModel` imports and constants**

Import the shared constants from `dialogue_schema` or `DialogueModel`. Do not rewrite generation behavior. Keep section regex filtering, OutputUnit naming, `self/other/hero` selection, approval filtering, and output directory layout unchanged.

- [ ] **Step 5: Run consumer tests and parity**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests -q
```

Expected: all parser, model, parity, TTS-selection, and Daedalus-generator tests pass.

- [ ] **Step 6: Commit consumer migration**

```powershell
git add Tools/TTS/model/daedalus_generator.py Tools/TTS/model/tts_inference.py Tools/TTS/tests/test_daedalus_generator.py Tools/TTS/tests/test_tts_inference.py
git commit -m "refactor: generate dialogue assets from markdown"
```

---

### Task 7: Update notebooks and remove hardcoded workbook paths

**Files:**
- Modify: `Tools/TTS/notebooks/generate_tts.ipynb`
- Modify: `Tools/TTS/notebooks/generate_d.ipynb`
- Modify: `Tools/TTS/notebooks/generate_tts_realtime.ipynb`

- [ ] **Step 1: Add a shared repository-relative loader cell**

Use paths derived from the notebook working directory, not a user Downloads folder:

```python
from pathlib import Path
from model.dialogue_model import DialogueModel

repo_root = Path.cwd().resolve().parents[2]
dialogues = DialogueModel.from_directory(
    repo_root / "Obsidian" / "Story" / "Dialogues",
    tts_corrections_path=repo_root / "Obsidian" / "Story" / "Dialogue TTS corrections.md",
)
```

If notebook execution uses `Tools/TTS` rather than `Tools/TTS/notebooks` as cwd, adjust the calculation once and verify it by asserting `(repo_root / "Obsidian" / "Story" / "Dialogues").is_dir()`.

- [ ] **Step 2: Replace every `SheetModel(...xlsx...)` cell**

Pass `dialogues.df` to existing TTS and Daedalus functions. Keep section regex examples but update them to current Markdown section IDs.

- [ ] **Step 3: Execute the lightweight notebook cells**

Run imports, path construction, dialogue loading, row count, section filtering, and `.d` text generation. Do not load the Qwen model or generate audio during this verification.

Expected: the notebook sees 378 migrated rows, 107 active sections, and no XLSX path.

- [ ] **Step 4: Confirm no stale workbook references remain**

```powershell
rg -n "SheetModel|The Reef Dialogues\.xlsx|Downloads/The Reef Dialogues" Tools/TTS/notebooks
```

Expected: no matches.

- [ ] **Step 5: Commit notebook migration**

```powershell
git add Tools/TTS/notebooks/generate_tts.ipynb Tools/TTS/notebooks/generate_d.ipynb Tools/TTS/notebooks/generate_tts_realtime.ipynb
git commit -m "refactor: load dialogue notebooks from obsidian"
```

---

### Task 8: Teach `missions-and-dialogues` to author dialogue source

**Files:**
- Modify: `.agents/skills/missions-and-dialogues/SKILL.md`

- [ ] **Step 1: Record a baseline skill scenario before editing**

Use a fresh isolated agent/session only if the user authorizes agent delegation. Give it this prompt with the current skill available:

```text
Add a new optional Baron conversation for the destroyed bridge quest. Write the source dialogue first; do not edit Daedalus yet.
```

The expected baseline failure is that the current skill directs the agent to `Dialogues/*.xlsx`, which it cannot author reliably as Git text and which no longer matches the approved format.

- [ ] **Step 2: Rewrite the skill trigger description**

Make the description start with `Use when...` and cover both authoring/revising source dialogue notes and implementing those dialogues in Daedalus. Do not summarize the full workflow in frontmatter.

- [ ] **Step 3: Replace the XLSX source-of-truth rule**

State that `Obsidian/Story/Dialogues/` is canonical, filenames are non-semantic, a file may contain multiple H1 dialogues, H1/H2 compose section IDs, `main` maps to the bare dialogue UID, and agents must recursively search the entire tree before adding or renaming identifiers. Mission-note boundaries should mirror the corresponding `MIS_*.d` ownership, with genuinely reused dialogue in `Shared.md`.

- [ ] **Step 4: Add the dialogue-authoring workflow**

Require the agent to:

1. Read the relevant quest note under `Obsidian/Story/Quests/` and matching mission/dialogue scripts.
2. Search all canonical dialogue notes for related dialogue and section UIDs.
3. Create a mission note from `Obsidian/Templates/Диалог.md`, add another H1 block to the existing matching `MIS_*.md`, or edit an existing dialogue block.
4. Write natural Russian dialogue in ordered table rows using the documented actor/mood aliases.
5. Preserve existing H1/H2 IDs unless an explicit rename is requested.
6. Never add pronunciation markup to a dialogue note; add a reusable entry to `Obsidian/Story/Dialogue TTS corrections.md` when pronunciation differs.
7. Run the Markdown validation/test command before generating TTS or `.d` placeholders.
8. Point out note/script disagreements rather than silently choosing one.

- [ ] **Step 5: Update generation and encoding guidance**

Replace every XLSX mention with `DialogueModel`/Markdown wording. Keep Win-1251 `.d` safety, protected `AI_Output` trailing comments, integration tests, and the prohibition on automatic GMBT/OutputUnits unless explicitly requested by the user.

- [ ] **Step 6: Run the same skill scenario after editing**

Expected behavior: the agent locates the quest note, searches the Markdown tree, proposes or writes a valid Obsidian dialogue table, validates it, and stops before Daedalus implementation because the prompt requested source dialogue only.

- [ ] **Step 7: Review the skill for loopholes and stale references**

```powershell
rg -n "xlsx|spreadsheet|The Reef Dialogues" .agents/skills/missions-and-dialogues/SKILL.md
```

Expected: no stale source-of-truth references. Any historical migration note must explicitly say XLSX is retired.

- [ ] **Step 8: Commit the skill update**

```powershell
git add .agents/skills/missions-and-dialogues/SKILL.md
git commit -m "docs: teach agents to author obsidian dialogues"
```

---

### Task 9: Retire XLSX and its compatibility layer

**Files:**
- Remove: `Dialogues/The Reef Dialogues.xlsx`
- Remove: `Tools/TTS/model/sheet_model.py`
- Remove: `Tools/TTS/tests/test_xlsx_markdown_parity.py`
- Modify/remove: `Dialogues/DialoguesTableFormat.md`
- Modify: `Tools/TTS/requirements.txt`

- [ ] **Step 1: Run the final parity gate before deletion**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_xlsx_markdown_parity.py -q
```

Expected: `1 passed`, comparing 378 rows and 107 active sections with identical parity fields.

- [ ] **Step 2: Archive a human-readable migration summary in the vault format note**

Record the migration date, old baseline counts, canonical root, and validation command in `Obsidian/Tech/Формат диалогов.md`. Do not copy dialogue text into the summary.

- [ ] **Step 3: Remove XLSX-only files and dependency**

Delete the workbook, `sheet_model.py`, and transitional parity test. Remove `openpyxl` from `Tools/TTS/requirements.txt`. Remove `Dialogues/DialoguesTableFormat.md`; remove the now-empty `Dialogues/` directory naturally through Git.

- [ ] **Step 4: Verify the repository has no XLSX consumer references**

```powershell
rg -n "SheetModel|The Reef Dialogues\.xlsx|read_excel|openpyxl" Tools .agents Dialogues README.md
```

Expected: no matches outside historical plan documentation.

- [ ] **Step 5: Run the complete tooling suite**

```powershell
Tools\TTS\.venv\Scripts\python.exe -m pytest Tools\TTS\tests -q
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\integration -q
```

Expected: both suites pass. Do not run GMBT or OutputUnits as part of this migration.

- [ ] **Step 6: Perform a non-audio smoke test**

From the updated notebooks or an equivalent short command:

- recursively load all Markdown dialogues;
- filter `camp_reached` and confirm base plus branch sections are selected;
- generate `.d` placeholder text;
- confirm generated `AI_Output` identifiers match existing names.

- [ ] **Step 7: Commit vault documentation and parent cleanup**

```powershell
git -C Obsidian add 'Tech/Формат диалогов.md'
git -C Obsidian commit -m "docs: finalize markdown dialogue source"
git add Obsidian Dialogues Tools/TTS
git commit -m "refactor: retire xlsx dialogue source"
```

---

## Completion Criteria

- Dialogue authors can create a valid note on iOS from a template containing an implicit main table and ten empty dialogue rows, without pronunciation markup.
- One global `Obsidian/Story/Dialogue TTS corrections.md` dictionary applies pronunciation fixes consistently across every dialogue.
- Moving or renaming a dialogue note does not alter parsed identifiers.
- The loader recursively reads all mission folders under `Obsidian/Story/Dialogues/` and every H1 dialogue in each file.
- H1/H2 composition and the `main` exception preserve all existing section identifiers.
- Migrated note composition mirrors existing `MIS_*.d` ownership, while multiply reused sections remain canonical in `Shared.md`.
- All 378 migrated rows, 107 active sections, 21 semantic pronunciation corrections, and 319 VO approvals survive the parity phase; the other two populated legacy `line_tts` cells were trailing-whitespace-only no-ops.
- TTS and `.d` generation no longer import `SheetModel` or read XLSX.
- `missions-and-dialogues` supports source dialogue authoring and retains existing Daedalus/Win-1251 safety rules.
- No agent runs GMBT or OutputUnits during the migration.

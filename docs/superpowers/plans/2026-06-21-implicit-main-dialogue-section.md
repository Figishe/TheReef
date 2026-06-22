# Implicit Main Dialogue Section Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the first dialogue table under an H1 implicitly represent `main`, reject explicit `## main`, and reserve H2 headings for additional named sections.

**Architecture:** Keep `DialogueSection(uid="main")` and `compose_section_id()` unchanged so generated section and VO IDs remain stable. Change only the Markdown parser boundary: a table encountered directly in dialogue scope creates a synthetic first `main` section, while every H2 must be a non-`main` named section. H1, H2, and dialogue tables are the only semantic constructs; all other Markdown is ignored without changing parser state. Migrate headings mechanically without changing table rows.

**Tech Stack:** Python 3.12, pytest, UTF-8 Markdown, Obsidian Templates, Git submodule workflow.

---

## File Map

- Modify `Tools/TTS/model/dialogue_markdown.py` — synthesize implicit main and reject explicit main.
- Modify `Tools/TTS/tests/test_dialogue_markdown.py` — cover implicit main, named-only dialogue, and explicit-main rejection.
- Modify fixtures under `Tools/TTS/tests/fixtures/dialogues/` — use the new syntax and retain invalid cases.
- Modify `Obsidian/Story/Dialogues/**/*.md` — remove all 83 `## main` headings only.
- Modify `Obsidian/Templates/Диалог.md` — place the blank main table directly below H1.
- Modify `Obsidian/Tech/Формат диалогов.md` — document implicit main and strict H2 semantics.
- Modify `.agents/skills/missions-and-dialogues/SKILL.md` — teach source authors the same rule.
- Modify `docs/superpowers/plans/2026-06-21-obsidian-dialogues-migration.md` — align the original migration record with the final grammar.

### Task 1: Lock The Parser Contract With Failing Tests

**Files:**
- Modify: `Tools/TTS/tests/test_dialogue_markdown.py`
- Modify: `Tools/TTS/tests/fixtures/dialogues/quest_a/arrival.md`
- Modify: `Tools/TTS/tests/fixtures/dialogues/multiline.md`
- Modify: `Tools/TTS/tests/fixtures/dialogues/invalid/table_before_section.md`
- Modify: `Tools/TTS/tests/fixtures/dialogues/invalid/duplicate_section.md`
- Create: `Tools/TTS/tests/fixtures/dialogues/named_only.md`
- Create: `Tools/TTS/tests/fixtures/dialogues/comments.md`
- Create: `Tools/TTS/tests/fixtures/dialogues/invalid/explicit_main.md`

- [ ] **Step 1: Remove explicit main from valid fixtures**

Use this structure for the beginning of `arrival.md`:

```markdown
# camp_reached

| Кто | Реплика | VO |
| --- | --- | --- |
| Б. | Мы добрались до лагеря. | ✓ |
| Я? | И что теперь? | 3 |

## stay_here
```

Apply the same H1-followed-by-table form to `hunt_start` and `multiline.md`.

- [ ] **Step 2: Add a valid named-only fixture**

```markdown
# ambient_warning

## after_storm

| Кто | Реплика | VO |
| --- | --- | --- |
| Ка! | Берегись камней! |  |
```

- [ ] **Step 3: Convert invalid fixtures to the new failure boundaries**

`table_before_section.md` must start with a table before any H1, so it still tests `table before dialogue`. `explicit_main.md` must contain an H1 followed by `## main` and a valid table. `duplicate_section.md` must duplicate a non-main H2 such as `## repeat`.

- [ ] **Step 4: Add a commentary fixture**

Create `comments.md` with a paragraph and list before the first H1, prose between H1 and its implicit table, a blockquote after that table, prose around a named H2 table, and an H3 note between dialogues. Keep one table per section.

- [ ] **Step 5: Add parser assertions**

Add tests equivalent to:

```python
def test_table_directly_under_h1_becomes_main():
    parsed = parse_dialogue_file(FIXTURE)
    assert parsed.dialogues[0].sections[0].uid == "main"


def test_dialogue_may_start_with_named_section_and_have_no_main():
    parsed = parse_dialogue_file(FIXTURE.parent.parent / "named_only.md")
    assert [section.uid for section in parsed.dialogues[0].sections] == ["after_storm"]


def test_rejects_explicit_main_heading():
    with pytest.raises(DialogueFormatError, match="explicit main section is not allowed"):
        parse_dialogue_file(BAD_FIXTURES / "explicit_main.md")


def test_ignores_non_structural_markdown_anywhere():
    parsed = parse_dialogue_file(FIXTURE.parent.parent / "comments.md")
    assert [dialogue.uid for dialogue in parsed.dialogues] == ["commented", "next_dialogue"]
    assert [section.uid for section in parsed.dialogues[0].sections] == ["main", "extra"]
```

Rename the old rows-before-section test to assert `table before dialogue` for the revised fixture. Keep the ordered `main`, `stay_here` assertion to prove implicit main remains first.

- [ ] **Step 6: Run RED**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_markdown.py -q -p no:cacheprovider
```

Expected: implicit-main fixtures fail with `table before section`, explicit `## main` is still accepted, and commentary before the first H1 is rejected.

### Task 2: Implement Implicit Main In The Parser

**Files:**
- Modify: `Tools/TTS/model/dialogue_markdown.py`
- Test: `Tools/TTS/tests/test_dialogue_markdown.py`

- [ ] **Step 1: Reject literal main H2**

Immediately after validating an H2 UID, add:

```python
if uid == "main":
    raise _error(source, line_number, "explicit main section is not allowed")
```

- [ ] **Step 2: Synthesize main at the table boundary**

Replace the table precondition with:

```python
if current_dialogue is None:
    raise _error(source, line_number, "table before dialogue")
if current_section is None:
    current_section = DialogueSection(uid="main", line_number=line_number)
    current_dialogue.sections.append(current_section)
```

The existing `has_table` check continues to reject a second table without an intervening named H2.

- [ ] **Step 3: Ignore non-structural Markdown**

Remove this legacy rejection:

```python
if raw.strip() and current_dialogue is None:
    raise _error(source, line_number, "content before first dialogue")
```

The loop's existing final `index += 1` then ignores any line that is not a structural H1/H2 or a pipe-table row, regardless of its location.

- [ ] **Step 4: Run GREEN**

Run the Task 1 command. Expected: every parser test passes.

- [ ] **Step 5: Run model tests**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests\test_dialogue_model.py Tools\TTS\tests\test_daedalus_generator.py Tools\TTS\tests\test_tts_inference.py -q -p no:cacheprovider
```

Expected: fixture-backed consumers preserve their section and VO IDs.

### Task 3: Migrate The Vault And Template

**Files:**
- Modify: `Obsidian/Story/Dialogues/**/*.md`
- Modify: `Obsidian/Templates/Диалог.md`
- Modify: `Obsidian/Tech/Формат диалогов.md`

- [ ] **Step 1: Remove explicit main headings mechanically**

For each dialogue Markdown file, replace the exact sequence `# <uid>`, blank line, `## main`, blank line, table header with H1, one blank line, and the unchanged table header. Do not alter named H2 headings or any table rows.

- [ ] **Step 2: Simplify the template**

The template must begin:

```markdown
# dialogue_uid

| Кто | Реплика | VO |
| --- | --- | --- |
```

Keep exactly ten blank rows.

- [ ] **Step 3: Update the authoring reference**

Document these exact mappings:

```text
# camp_reached + direct table  -> camp_reached
# camp_reached + ## stay_here -> camp_reached_stay_here
```

State that `## main` is invalid, main is optional but always first, and all H2 headings are named additional sections. Also state that arbitrary Markdown comments may appear anywhere outside a table, while each section accepts one contiguous dialogue table.

- [ ] **Step 4: Verify migration invariants**

```powershell
rg -n '^## main$' Obsidian/Story/Dialogues Obsidian/Templates/Диалог.md
```

Expected: no matches.

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -c "from model.dialogue_model import DialogueModel; m=DialogueModel.from_repository(); print(len(m.df), m.df.section.nunique())"
```

Expected: `378 107`.

### Task 4: Update Agent Instructions And Migration Documentation

**Files:**
- Modify: `.agents/skills/missions-and-dialogues/SKILL.md`
- Modify: `docs/superpowers/plans/2026-06-21-obsidian-dialogues-migration.md`

- [ ] **Step 1: Update the skill authoring rule**

Replace the instruction to always write `## main` with:

```markdown
- place the main dialogue table directly below `# dialogue_uid`; it generates the bare `dialogue_uid`
- use `## section_uid` only for additional named sections; `## main` is invalid
- main is optional, but when present it is always the first section
```

- [ ] **Step 2: Align the original migration plan**

Replace template and grammar examples that require `## main`. Preserve historical XLSX parity details; change only the final Markdown syntax contract.

- [ ] **Step 3: Verify stale syntax is absent**

```powershell
rg -n 'always include `## main`|# .*\+ ## main|explicit.*## main' .agents/skills/missions-and-dialogues/SKILL.md Obsidian/Tech/Формат диалогов.md docs/superpowers/plans/2026-06-21-obsidian-dialogues-migration.md
```

Expected: no text instructs authors to write explicit main; the only remaining `## main` references state that it is invalid or describe the retired format historically.

### Task 5: Verify, Commit, And Update Both PRs

**Files:**
- All files above.

- [ ] **Step 1: Run full TTS tests**

```powershell
$env:PYTHONPATH=((Resolve-Path 'Tools\TTS').Path + ';' + (Resolve-Path 'Tools\TTS\.venv\Lib\site-packages').Path)
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\TTS\tests -q -p no:cacheprovider
```

Expected: all tests pass.

- [ ] **Step 2: Run story integration tests**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\integration -q -p no:cacheprovider
```

Expected: all tests pass. Do not run GMBT or OutputUnits.

- [ ] **Step 3: Commit and push the vault first**

```powershell
git -C Obsidian add Story/Dialogues Templates/Диалог.md Tech/Формат диалогов.md
git -C Obsidian commit -m "refactor: make main dialogue sections implicit"
git -C Obsidian push https://github.com/Figishe/TheReefObsidianVault.git feat/obsidian-dialogues
```

- [ ] **Step 4: Commit and push the parent repository**

Stage only parser, tests, docs, skill, plan, spec, and the updated Obsidian gitlink. Leave unrelated Maya, mesh, and mission-script changes unstaged.

```powershell
git commit -m "refactor: make main dialogue sections implicit"
git push origin feat/obsidian-dialogues
```

- [ ] **Step 5: Comment on the parent PR**

Report the strict grammar change, migrated heading count, preserved `378 / 107` corpus counts, and final test results on `Figishe/TheReef#1`.

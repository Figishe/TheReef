# Dialogue Voice Sync Audit Design

## Goal

Add a small, change-aware audit/fix module to `Tools/TTS` that keeps Markdown dialogue sources, generated Daedalus `AI_Output` calls, approved-voice marks, and final WAV filenames synchronized without changing the existing ordinal OutputUnit naming scheme or adding technical IDs to dialogue tables.

## Constraints

- Keep OutputUnit names in the existing `DIA_<NPC>_<SECTION>_<ordinal>_<voice>` format.
- Keep the three-column Markdown format `Кто | Реплика | VO` unchanged.
- Treat this as an edge-case maintenance tool, not a new persistent identity system.
- Use Git as the normal source of the pre-edit dialogue state. Default the comparison base to `HEAD` and allow an explicit ref.
- Keep the final speech directory outside Git. Accept its path explicitly and provide the expected TheReef path as the CLI default.
- Never delete WAV files automatically.
- Do not run GMBT or rebuild OutputUnits.

## User Workflow

1. Edit dialogue Markdown while leaving the previous version available at the selected Git ref.
2. Run the audit before committing the dialogue edit.
3. Review stale approvals, script mismatches, missing WAVs, and the proposed WAV rename map.
4. Run the explicit fix command.
5. Review the resulting Markdown and WAV renames.
6. Update the Daedalus dialogue script from the current model.
7. Run the audit again.
8. Generate TTS only for rows whose `VO` cell is empty, review the WAVs manually, and approve them in Markdown.

If the edit is already committed, pass the previous commit or branch with `--base`. If no usable baseline exists, the audit still performs current-state script/WAV checks but cannot reliably infer stale approvals or renames.

## Module Boundaries

### Dialogue change comparison

Create a focused module under `Tools/TTS/model/` that compares a baseline `DialogueModel` with the working-tree model section by section.

Each comparison row contains:

- source Markdown path and line number;
- section, speaker, mood, source text, and effective TTS text;
- old and new OutputUnit names where applicable;
- classification: unchanged, inserted, removed, changed, moved, or ambiguous;
- whether a non-empty `VO` mark became stale;
- whether a WAV rename is safe.

Use order-aware matching for ordinary insert/delete/replace edits and exact row-content matching for uniquely identifiable moved rows. Row content includes speaker, mood, source text, and effective TTS text. Do not guess when duplicate content or a compound reorder permits more than one mapping. Report those rows as ambiguous with manual instructions.

A row is voice-equivalent only when speaker, mood, source text, and effective TTS text are unchanged. This intentionally invalidates approval when a global TTS correction changes the spoken text even if the displayed dialogue text is unchanged.

### Daedalus inspection

Scan the configured story `.d` roots for `AI_Output` calls and their trailing comments. Build an index by OutputUnit name.

For every current dialogue row:

- missing `AI_Output` is an error;
- duplicate OutputUnit occurrences are an error;
- mismatched speaker direction or normalized trailing comment is an error;
- an unexpected indexed dialogue OutputUnit is a warning because hand-authored outputs may exist outside the Markdown workflow.

Use the same text normalization as `daedalus_generator.py` when comparing comments. The audit must not rewrite Daedalus scripts.

### WAV inspection

Treat the final speech directory as a flat collection of `<OutputUnit>.wav` files.

For every current row:

- missing WAV with an empty `VO` cell is a warning;
- missing WAV with a non-empty `VO` cell is an error;
- present WAV with an empty `VO` cell is informational because the take may still await review;
- present WAV with a non-empty `VO` cell is synchronized.

Unknown WAVs are warnings only. They are never deleted automatically.

### Reporting

Expose a CLI with `audit` and `fix` subcommands. Both produce a deterministic, human-readable report grouped into:

1. stale approvals;
2. proposed WAV renames;
3. Markdown-to-Daedalus errors;
4. missing or unexpected WAVs;
5. ambiguous cases requiring manual work.

Exit successfully when there are no errors. Return a non-zero exit code when any error exists. Warnings alone do not fail the command.

### Safe fixes

The `fix` command performs only changes already computed by the audit comparison:

- clear `VO` cells for confidently matched changed rows;
- rename WAVs for confidently matched voice-equivalent rows whose OutputUnit name changed.

Apply Markdown edits by recorded source line number while preserving the existing table text and formatting outside the `VO` cell. Perform WAV renames through temporary names so chains such as `01 -> 02` and `02 -> 03` cannot overwrite one another. Abort the entire WAV rename phase before changing files if any target collision, missing source, duplicate mapping, or path escape is detected.

Do not fix ambiguous rows, Daedalus mismatches, missing WAVs, unexpected WAVs, or removed rows. Print explicit manual actions for them.

Support a dry run; `fix` should show its planned changes before requiring the explicit apply flag. Re-run the audit after applying fixes.

## Error Model

Use structured findings internally with severity, code, message, source path, line number, OutputUnit name, and optional old/new names. Stable finding codes make tests precise and allow future machine-readable output without committing to it now.

Minimum finding codes:

- `STALE_VO_APPROVAL`
- `WAV_RENAME_AVAILABLE`
- `AMBIGUOUS_DIALOGUE_CHANGE`
- `MISSING_SCRIPT_OUTPUT`
- `DUPLICATE_SCRIPT_OUTPUT`
- `SCRIPT_TEXT_MISMATCH`
- `MISSING_APPROVED_WAV`
- `MISSING_UNAPPROVED_WAV`
- `UNAPPROVED_WAV_PRESENT`
- `UNEXPECTED_WAV`

## Testing Strategy

Use TDD in `Tools/TTS/tests/` with isolated Markdown, script, baseline, and WAV fixtures. Do not require the real Google Drive directory.

Cover at minimum:

- inserting a row in the middle produces rename mappings for unchanged following rows;
- editing text, speaker, mood, or effective TTS text makes an unchanged approval stale;
- `fix` clears only stale approvals;
- unique reordering produces safe renames;
- duplicate/reordered content becomes ambiguous and is not changed;
- WAV rename chains use temporary names and preserve every file;
- a collision or missing source aborts before any rename;
- missing unapproved WAV is a warning;
- missing approved WAV is an error and makes the CLI fail;
- script absence, duplication, and comment mismatch are errors;
- unexpected script outputs and WAVs are warnings;
- no Git baseline degrades to current-state checks with an explanatory warning;
- repository dialogue loading and all existing `Tools/TTS` tests remain green.

## Skill Update

Extend `.agents/skills/missions-and-dialogues/SKILL.md` with concise voice-sync guidance:

- preserve the existing three-column Markdown format and ordinal OutputUnit names;
- clear `VO` whenever source text, speaker, mood, or effective TTS text changes;
- run the change-aware audit before committing edits to already voiced dialogue;
- review and apply the rename map for unchanged WAVs shifted by insertions or reordering;
- treat ambiguous mappings as manual work and never guess or delete WAVs;
- run the current-state audit after updating Daedalus scripts;
- keep TTS generation, story integration tests, and OutputUnit/GMBT generation as independent steps;
- do not run GMBT by default.

Detailed CLI syntax should live with the implemented tool or a compact skill reference once the interface exists; the main skill should retain only the operational rules.

## Non-goals

- Stable per-line IDs in Markdown.
- A new OutputUnit naming convention.
- Git tracking of WAV files.
- Automatic dialogue-script generation or rewriting.
- Automatic TTS generation.
- Automatic deletion of orphaned audio.
- Perfect inference for arbitrary duplicate-heavy rewrites.

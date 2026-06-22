# Implicit Main Dialogue Section Design

## Goal

Remove repetitive `## main` headings from dialogue Markdown while preserving generated section IDs and deterministic section order.

## Syntax

- `# dialogue_uid` starts a dialogue.
- A dialogue table placed directly under H1 belongs to the implicit `main` section and generates the bare `dialogue_uid` section ID.
- `## section_uid` starts an explicit named section and generates `dialogue_uid_section_uid`.
- The implicit main section, when present, is always first.
- A dialogue may omit main by placing an explicit named H2 immediately after H1.
- `## main` is invalid in every position; the parser does not retain a legacy compatibility path.
- Existing ordering rules remain unchanged: file order, H1 order, section order, and row order are deterministic.
- Only H1, H2, and dialogue tables are semantic. Any other Markdown text is ignored before the first dialogue, between dialogues, and before or after a section table.
- Each section still accepts exactly one dialogue table. Commentary cannot interrupt the contiguous rows of a Markdown table.
- A dialogue table outside an H1 dialogue remains invalid.

## Parser State

After an H1, the parser is in `dialogue_start` state. A table in this state creates a synthetic `DialogueSection(uid="main")`. A named H2 instead creates the first named section and permanently closes the possibility of main for that dialogue.

Each named H2 accepts exactly one following table. After that table, only another named H2 or the next H1 may introduce more dialogue data. A second table without an intervening H2 remains invalid. The literal H2 UID `main` is rejected before section creation.

Lines that are not H1, H2, or table rows do not change parser state. This includes paragraphs, lists, blockquotes, code fences, and H3-or-deeper headings. H1 and H2 always retain structural meaning and therefore must contain valid UIDs.

## Migration

- Remove every explicit `## main` heading from `Obsidian/Story/Dialogues/**/*.md`.
- Remove `## main` from `Obsidian/Templates/Диалог.md`.
- Preserve every table row and named H2 verbatim.
- Do not change any H1/H2-derived IDs, VO names, approval values, speaker/mood tokens, or TTS corrections.

## Documentation And Agent Workflow

Update `Obsidian/Tech/Формат диалогов.md`, the implementation plan, and `.agents/skills/missions-and-dialogues/SKILL.md` so new dialogue blocks place their main table directly below H1. Explicit H2 headings are reserved for named additional sections.

## Validation

Tests must prove:

- an H1 followed by a table produces `main` and therefore the bare dialogue UID;
- an H1 followed by a named H2 represents a dialogue without main;
- implicit main followed by named sections preserves order;
- explicit `## main` is rejected;
- a second table without an intervening named H2 is rejected;
- arbitrary Markdown before the first H1 and around section tables is ignored without changing section order;
- a dialogue table before the first H1 is rejected;
- the migrated repository still loads 378 rows and 107 section IDs;
- TTS and story integration suites remain green.

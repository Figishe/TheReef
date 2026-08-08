---
name: writing-dialogues
description: Write or revise TheReef dialogue lines in Obsidian while preserving established character voices. Use whenever Codex is asked to invent, rewrite, extend, polish, or approve dialogue, banter, monologues, barks, or player reply options, including dialogue needed for a new or changed quest. Requires character-note and existing-dialogue research before drafting, and explicit user approval before writing proposed lines into files or passing them to scripting or TTS workflows.
---

Treat Markdown under `Obsidian/Story/Dialogues/` as the source of truth for dialogue text, order, speakers, moods, and approval state. Read `Obsidian/Tech/Формат диалогов.md` completely before editing dialogue sources.

## Research before writing any line

Do not draft even a provisional line until completing this pass:

1. Read the relevant quest, story, and scene notes, plus the full existing dialogue tree that owns or surrounds the scene.
2. For every named speaker, find and read the character note under `Obsidian/Story/Characters/`. If none exists, say so.
3. Search `Obsidian/Story/Dialogues/` for that speaker and read enough complete existing scenes to establish their voice. Read full scenes, not isolated search-result lines. Prefer several scenes from different emotional contexts when available.
4. Read nearby dialogue for the hero or other recurring interlocutors so their side of the exchange also remains consistent.
5. Form an internal voice profile from evidence: sentence length and rhythm, vocabulary, directness, recurring constructions or verbal tics, reasoning pattern, attitude to the interlocutor, emotional range, and things the character habitually leaves unsaid. Do not infer a speech gimmick from biography alone.

If the source corpus is too small or contradictory, report that limitation before proposing text. Point out story, character-note, existing-dialogue, and script mismatches instead of silently choosing a version.

## Drafting rules

- Match demonstrated speech patterns rather than generic quest-writing conventions.
- Preserve subtext and the character's usual degree of directness. Do not make an indirect character state objectives, rewards, or gratitude plainly just because the quest needs clarity; use journal or scripting support where appropriate.
- Keep the player's lines consistent with nearby scenes and avoid making the hero explain facts both speakers already know.
- Preserve existing lines verbatim unless the user explicitly asks to rewrite them.
- Do not invent new lines merely to smooth transitions when an existing line can carry the transition.
- Separate dialogue quality from quest mechanics. Conditions, rewards, journal entries, and state changes belong to `scripting-missions-and-dialogues` after the spoken text is approved.
- Never put TTS pronunciation markup in dialogue lines. TTS-only replacements belong in `Obsidian/Story/Dialogue TTS corrections.md`.

## Mandatory approval gate

Before writing any agent-authored or agent-revised dialogue line into a file, generating a Daedalus placeholder from it, or generating TTS:

1. Present the complete proposed dialogue as plain, unformatted text, not a code block.
2. Start with exactly `Вот полный вывод предлагаемого диалога:`.
3. Use book-style alternating lines beginning with `—` for two speakers. Use play-script format with speaker names for three or more speakers.
4. Include all surrounding existing lines needed to judge rhythm and transitions; distinguish unchanged existing lines from proposed changes in a short note before the plain dialogue when necessary.
5. End with exactly `Нужен аппрув или фидбэк / правки.`.
6. Stop and wait for explicit user approval or requested edits.

Approval applies only to the exact lines shown. If later work requires changing, adding, or removing a spoken line, present the revised complete dialogue and obtain approval again. Never treat approval of the quest concept, mechanics, or an earlier draft as approval of changed dialogue wording.

## After approval

- Write the approved wording to the Markdown file matching the mission grouping; for example, dialogue owned by `MIS_Hunt.d` belongs in `Obsidian/Story/Dialogues/Missions/MIS_Hunt.md`.
- Preserve existing H1/H2 UIDs. `# dialogue_uid` starts a dialogue; the table directly below it is its main section. Use `## section_uid` only for additional named sections; never use `## main`.
- Write rows as `| Кто | Реплика | VO |` using speaker and mood codes from the format note.
- Use `Obsidian/Templates/Диалог.md` for new blocks. Put a block in `Shared.md` only when more than one mission genuinely shares it.
- Clear `VO` whenever displayed text, speaker, mood, or effective TTS text changes. Do not add per-line IDs or disturb the ordinal OutputUnit naming scheme.
- Hand approved source dialogue to `scripting-missions-and-dialogues` for Daedalus scripting, conditions, quest state, voice synchronization, TTS, or tests.

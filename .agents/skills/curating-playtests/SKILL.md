---
name: curating-playtests
description: Collect live TheReef playtest observations with receipt timestamps and curate them into concise Russian Obsidian reports. Use when the user starts recording playtest problems, asks Codex to stay silent while notes arrive, finishes a playtest, requests a structured report with deduplicated bugs, feedback, timings or priorities, mentions an OBS recording and needs YouTube timecodes, or requests an optional Obsidian submodule commit and push.
---

# Curating Playtests

## Capture the live playtest

- Treat the conversation as the temporary source log.
- When the user asks to only record findings, do not investigate, edit files, classify, propose fixes, or start a report until the user explicitly ends the playtest or asks for action.
- Record the local system receipt timestamp in `HH:mm:ss` for every user message containing a problem, bug, or feedback. Prefer exposed message metadata; otherwise read the system clock immediately when the message arrives. Do not substitute a time typed by the user unless they explicitly identify it as the observation time.
- Acknowledge each entry briefly as `Зафиксировал. [HH:mm:ss]`. Add only the minimum needed when the user clarifies which earlier entry is being amended.
- Keep the timestamp attached to the complete source message before splitting or merging findings; it is evidence for later OBS timecodes.
- Preserve concrete wording, locations, dialogue lines, identifiers, timings, uncertainty, and proposed remedies.
- Treat follow-up messages as amendments when they narrow the same problem. Do not retain both the vague and clarified versions as separate findings.
- Do not promote guesses such as `вероятно`, `возможно`, `мб`, or `походу` into confirmed causes.

## Curate the final report

Create `Obsidian/Playtests/` if needed. Unless the user specifies another title, name the note:

`YYYY-MM-DD — <scope>.md`

Use this top-level structure:

```markdown
# Плейтест <scope> — YYYY-MM-DD

## Очевидные баги

## Фидбэк

## Общие комментарии
```

Apply these rules:

- Write in Russian and preserve the user's compact, informal style. Clean up only spelling, punctuation, and structure needed for readability.
- Deduplicate aggressively, but do not collapse distinct symptoms just because they may share one cause.
- Keep exact dialogue quotes, waypoint names, class names, locations, and mixed Russian/English terminology.
- Put reproducible malfunctions and clearly broken behavior under `Очевидные баги`.
- Group bugs by practical categories such as `Квесты и диалоги`, `Интерактивные объекты`, `Боевая система и существа`, `Визуал и мир`, and `Предметы`. Include only categories that have entries.
- Put balance, encounter composition, placement, pacing, level design, content requests, and research questions under `Фидбэк`; group these when it helps scanning.
- Put elapsed-time checkpoints, route coverage, and broad run-level observations under `Общие комментарии`.
- Do not write raw clock timestamps if not asked for it directly. То что баг пойман в 9:21 вечера - никак не поможет потом его фиксить. Поможет скорее относительное время, такое же как в youtube timecodes секции.
- Prefix every new bullet under `Очевидные баги` with the Obsidian type tag `#🐞` (red ladybug).
- Prefix every new actionable task under `Фидбэк` with the Obsidian type tag `#☑️`. Keep `#☑️` exclusively for task-type entries; do not use it for bugs.
- Do not add either type tag to timing or run-level bullets in `Общие комментарии`. Preserve an existing type or status marker when updating an older report instead of resetting it.
- Keep the user's suspected cause or possible fix on the same bullet as its symptom.
- Avoid adding solutions, diagnoses, or priorities that are not supported by the playtest log.

## Generate OBS timecodes when requested

Generate a final `## Timecodes` section only when the user says the playtest was recorded in OBS. Format each line for direct insertion into a YouTube description as `<H:MM:SS|M:SS> <short finding>`.

1. Inspect MP4 files in the user's `Videos` folder. Select the recording whose creation-to-end interval overlaps the playtest; compute its end as filesystem creation time plus media duration from `ffprobe`. Cross-check the result against the file's last-write time and the declared playtest end. If several files form a recording split, account for every segment; ask only when the correct recording remains ambiguous.
2. Treat MP4 creation time as video `0:00`. Calculate and include the synchronization point between video start and playtest start. Prefer an explicit playtest start time supplied by the user; otherwise use the receipt timestamp of the start message.
3. Use the system receipt timestamp captured for each source message. If timestamps were not captured live, recover them from the current Codex session JSONL under `.codex/sessions/YYYY/MM/DD/`, matching the active thread id and user message text.
4. Estimate the event time as `message receipt - video start - reporting delay`. Use a 15-second delay for messages up to 100 characters, 30 seconds for 101–250 characters, and 45 seconds for longer messages. Count the complete original message, including all findings, before curation. Clamp negative results to `0:00`.
5. Give findings from the same source message the same timecode unless the user supplied distinct times. For a later amendment to the same incident, retain the original incident's timecode unless the amendment clearly reports a new occurrence.
6. Include `0:00 Начало записи OBS`, the synchronized playtest start, curated finding timecodes, the declared playtest end, and the computed recording end. State in `Общие комментарии` which MP4 was used, its duration, the synchronization offset, and that finding timecodes are heuristic estimates.

## Assign priorities

Prefix only high-priority findings:

- `⛔️blocker` — progression cannot continue, a hard/soft lock occurs, the game crashes, or important state/data is lost.
- `⚠️crit` — a major quest/dialogue flow is broken, an essential actor or enemy is unusable, or the issue severely damages the playtest while a workaround may exist.
- No prefix — ordinary bugs and feedback.

Place the type tag after an explicit priority marker, for example `- ⚠️crit #🐞 ...`; otherwise use `- #🐞 ...` for a bug or `- #☑️ ...` for a task.

Preserve any priority stated explicitly by the user. When the evidence does not establish blocker versus critical, prefer `⚠️crit` or leave the item unmarked rather than exaggerating severity.

## Review before writing

Verify that:

- every recorded observation appears once or is intentionally merged into a clarified entry;
- bugs, feedback, and run-level comments are separated;
- timings retain their associated progress milestones;
- every new bug has exactly one `#🐞` tag and no `#☑️` tag;
- every new actionable feedback task has exactly one `#☑️` tag and no `#🐞` tag;
- each captured source message retains a receipt timestamp, and any requested OBS timecode lies inside the selected recording;
- uncertainty remains visible;
- no diagnosis was invented;
- Markdown headings and priority markers match the requested format.

## Commit and push Obsidian when requested

Treat `Obsidian` as a separate Git repository:

1. Inspect `git -C Obsidian status --short --branch` before staging.
2. Stage only the new or updated playtest report. Do not bundle unrelated Obsidian changes.
3. Run `git -C Obsidian diff --cached --check`.
4. Commit with an explicit Codex identity and a subject beginning with `[codex]`.
5. Before pushing, fetch and inspect divergence. If the configured SSH remote rejects authentication, use the repository's HTTPS URL without rewriting the remote.
6. If remote `main` advanced, rebase only after checking that the incoming changes do not create an unsafe overlap. Never force-push.
7. Push and refresh `origin/main` to confirm the branch is synchronized.
8. Report that the parent TheReef repository now has a modified `Obsidian` submodule pointer. Do not commit that pointer unless the user asks.

Do not run dialogue validation, TTS, GMBT, or game builds for a report-only change.

## When prompted to fix reported bugs (without clarifying which ones)

Your goal is not to fix all the bugs by all costs. You are responsible of fixing what's easy to fix by an Agent. Routine stuff. Simple fixes.

These categories are NOT easy to fix:
- any game design issues
- zen: ugly vob placement / stuffization (human re-check needed anyway)
- textures: colors, style, redesign
- sounds: bad sounding, incorrect voice acting, mismatched voiceovers (if not a scripting issue) 

These categories are mostly OK to fix:
- Toolset issues (build packaging configs, etc)
- Balancing issues (with progression skill only)
- Scripting issues (Daedalus bugs)

Any non-technical art issues are not subjects to fix automatically. Better reply as out-of-scope for AI.
Rule of thumb: if a fix would take more time to validate and re-check than to impement it - leave it for a meatbag!
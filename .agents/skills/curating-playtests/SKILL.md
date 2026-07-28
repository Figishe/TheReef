---
name: curating-playtests
description: Collect live TheReef playtest observations and curate them into concise Russian Obsidian reports. Use when the user starts recording playtest problems, asks Codex to stay silent while notes arrive, finishes a playtest, or requests a structured report with deduplicated bugs, feedback, timings, priorities, and an optional Obsidian submodule commit and push.
---

# Curating Playtests

## Capture the live playtest

- Treat the conversation as the temporary source log.
- When the user asks to only record findings, do not investigate, edit files, classify, propose fixes, or start a report until the user explicitly ends the playtest or asks for action.
- Acknowledge each entry briefly, normally with `Зафиксировал.` Add only the minimum needed when the user clarifies which earlier entry is being amended.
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
- Keep the user's suspected cause or possible fix on the same bullet as its symptom.
- Avoid adding solutions, diagnoses, or priorities that are not supported by the playtest log.

## Assign priorities

Prefix only high-priority findings:

- `⛔️blocker` — progression cannot continue, a hard/soft lock occurs, the game crashes, or important state/data is lost.
- `⚠️crit` — a major quest/dialogue flow is broken, an essential actor or enemy is unusable, or the issue severely damages the playtest while a workaround may exist.
- No prefix — ordinary bugs and feedback.

Preserve any priority stated explicitly by the user. When the evidence does not establish blocker versus critical, prefer `⚠️crit` or leave the item unmarked rather than exaggerating severity.

## Review before writing

Verify that:

- every recorded observation appears once or is intentionally merged into a clarified entry;
- bugs, feedback, and run-level comments are separated;
- timings retain their associated progress milestones;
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

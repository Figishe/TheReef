---
name: scripting-missions-and-dialogues
description: Implement TheReef missions and approved dialogue sources in Gothic Daedalus, including C_INFO scripting, conditions, quest state, rewards, journals, AI sequencing, LeGo trialogues, OutputUnit synchronization, TTS generation, and integration validation. Use for technical mission or dialogue implementation after spoken lines are approved. Do not use this skill to author or rewrite dialogue wording; use writing-dialogues first whenever new or changed spoken lines are required.
---

This skill owns technical implementation. `writing-dialogues` owns all creative dialogue wording and its approval gate.

Do not invent, rewrite, shorten, or smooth spoken lines. Treat approved Markdown under `Obsidian/Story/Dialogues/` as the source of truth for text, order, speaker, mood, and approval state. If implementation needs any new or changed line, stop that part of the work, invoke `writing-dialogues`, present the complete revision, and wait for explicit user approval before continuing.

Read the relevant quest note, approved dialogue source, matching `MIS_*.d`, and surrounding mission flow before editing. Point out source/script mismatches instead of silently choosing one version.

Use `Tools/TTS/.venv/Scripts/python.exe` for TTS project scripts and notebooks. Do not use `py`, system Python, or a base interpreter for them. If that interpreter reports `No Python at ...` under sandboxing, rerun the same venv command with elevation.

## Dialogue source and voice synchronization

- Read `Obsidian/Tech/Формат диалогов.md` before mapping approved Markdown to scripts.
- Preserve H1/H2 UIDs and the existing ordinal OutputUnit naming scheme.
- For revised voiced dialogue, run `Tools\TTS\.venv\Scripts\python.exe Tools\TTS\dialogue_sync.py audit --speech-dir $(Join-Path (& Tools/Setup/resolve_gothic_root.ps1) '_work/data/Sound/SPEECH_THEREEF')`; use `--base <ref>` when the pre-edit version is not `HEAD`.
- Review rename mappings for unchanged rows shifted by insertions or reordering. Dry-run the corresponding `dialogue_sync.py fix` command before adding `--apply`.
- Treat ambiguous duplicates or reorderings as manual work. Never guess mappings or delete WAV files.
- Rerun the audit after updating Daedalus and generate TTS only for rows whose `VO` is empty.
- Keep voice sync, TTS generation, story integration tests, and OutputUnit/GMBT generation independent.

## Daedalus mission and dialogue scripting

- Obtain `.d` placeholders from `Tools/TTS/notebooks/generate_d.ipynb` when appropriate.
- Do not modify generated OutputUnit names or trailing comments on `AI_Output` calls; OutputUnit generation depends on them.
- Place mission work under `Gothic/_work/data/Scripts/Content/Story/Missions/` and optional side talks under `.../Story/Dialogues/` following nearby ownership patterns.
- Represent selectable dialogue with `instance ... (C_INFO)` plus separate matching condition and information functions.
- Treat `C_INFO` knowledge as the single source of truth for whether a real standalone dialogue was heard. Gate dependencies on that dialogue with `Npc_KnowsInfo(hero, ANOTHER_DIA_INST)`; do not mirror its `told` state in mission booleans such as `*Done`, `*Told`, `*Met`, or `*Started`.
- A one-shot `C_INFO` with `permanent = false` already disables itself after playback; never add a redundant boolean for that purpose.
- `Info_AddChoice` callbacks are not `C_INFO`: `Npc_KnowsInfo` cannot track them. A selected choice disappears from the current in-memory choice list, so no per-choice flags are needed while that list is built once and used in one uninterrupted dialogue session. If a permanent menu is cleared and rebuilt on re-entry, persist completed choice callbacks with ordinary booleans, counters, or arrays as appropriate.
- Never create hidden or otherwise fake `C_INFO` instances solely to store choice state, and never mutate `oCInfo.told` through Ikarus during normal gameplay. Direct `told` mutation is reserved for debug/checkpoint tooling.
- Use `permanent` only to control repeatability. Use `important` only for automatic approach dialogue.
- Keep condition checks separate from side effects and dialogue execution.
- Model quest activation, completion, rewards, journals, inventory transfer, and debug reset/finish paths explicitly and consistently with nearby missions.
- Ensure new scripts are reachable through `Reef.src` or an included wildcard.

## Trialogues and AI sequencing

- For complex three-person scenes, read `lego-trialoge.md` completely and use the LeGo trialogue API.
- Keep `Npc_ExchangeRoutine` for a dialogue participant after `AI_StopProcessInfos` in the info function (see Cargo fix `b995007`). For deferred transitions that also clear AI queues or replace states, use the Intro/Detour pattern. Register a LeGo frame callback after queuing `AI_StopProcessInfos`, then wait for `InfoManager_HasFinished()`, for the dialogue owner to leave `ZS_Talk`, and for the hero's `AIV_INVINCIBLE` and `AIV_IMPORTANT` to clear. Remove the callback before running the transition. An `AI_Function` queued after `AI_StopProcessInfos` alone does not guarantee that the `ZS_Talk` cleanup has run. Let the dialogue state clear its own flags.
- Plan participant orientation in semantic focus beats, not per line. Prefer head-only `AI_LookAtNpc` for visible targets and reserve blocking `AI_TurnToNpc` for staging, targets outside the viewing cone, and deliberate sustained confrontation. Do not use Gothic 1 `AI_Quicklook`; its required animation is missing and the shipped scripts treat it as non-functional.
- Keep a look target across adjacent lines with the same addressee. Retarget or queue `AI_StopLookAt` only when the focus beat ends; do not make participants oscillate on every speaker change.
- Treat `TRIA_Next(npc)` as a deferred physical data swap, not reference rebinding: it queues `_TRIA_CopyNpc` on the hero, keeps the original `self` object as the dialogue proxy, and temporarily exchanges participant data with that slot.
- Treat `self`, named NPC references, and values returned by `Hlp_GetNpc` as references to stable engine objects with their own EventManagers and AI queues, not handles that follow a logical character through a trialogue swap. `TRIA_Next(owner)` restores the ordinary reference map only after its queued swap has executed; it does not retarget commands already placed in other queues.
- `TRIA_Start()` clears and initializes every explicitly invited physical NPC, then places it in `ZS_TRIA` until the `InfoManager` finishes. The original `C_INFO` owner remains the live `self` proxy and is not initialized this way. An `AI_*` command queued on an invited named NPC after `TRIA_Start()` sits behind its long-running `ZS_TRIA`; during the active dialogue, queue participant actions on the synchronized `self` proxy instead. `TRIA_Next(npc)` does not leave or stop `ZS_TRIA`: it swaps selected presentation and transform data into `self`, while the invited object's EventManager, AI queue, and state stay with its physical slot.
- In an active trialogue, never pass named participants such as `Rigger` or `Baron` to `AI_Output`; after `TRIA_Next(npc)`, output through `self` / `other`.
- For `AI_LookAtNpc`, `AI_StopLookAt`, and `AI_TurnToNpc`, reason about the physical actor and target when the queued command will execute. After `TRIA_Next(Rigger)` with Baron as the original `C_INFO` owner, active Rigger is `self`, while the displaced Baron occupies the physical `Rigger` slot; Rigger-to-Baron is therefore `AI_TurnToNpc(self, Rigger)`. Prefer staging before swaps when it avoids this mapping, but never assume named NPC references and `self` are interchangeable.
- Text order alone does not order different NPC queues. If an arbitrary `AI_*` command must run on the active proxy only after `TRIA_Next(npc)`, synchronize after the switch (`TRIA_Next(npc); TRIA_Wait(); AI_*(self, ...)`) or stage the named NPC before the swap. Read the physical-slot and queue ledger in `lego-trialoge.md` before relying on this pattern.
- Treat `TRIA_Finish()` participant restoration as asynchronous. Queue post-trialogue combat or movement through the appropriate AI queue.
- One or two `AI_Output` calls outside `C_INFO` are acceptable only for short world feedback such as trigger reactions; do not use that as the normal dialogue path.
- Mission scripting may require named waypoints or trigger zones. Use `UPPER_SNAKE_CASE` and tell the user when corresponding ZEN changes remain necessary.

## Win-1251 safety

- Preserve Win-1251 encoding in `.d` files containing Russian text.
- Do not write Cyrillic through PowerShell heredocs or inline commands.
- Prefer `apply_patch` for ASCII-only edits. For Russian text, use `Tools/TTS/.venv/Scripts/python.exe` with `encoding='cp1251'`, sourcing text from approved UTF-8 Markdown or Unicode escapes rather than literal Cyrillic in the shell command.
- After every write, check touched `.d` files for `????`, `\r\r\n`, and unintended changes to `AI_Output` trailing comments. Normalize doubled line endings bytewise to `\r\n` if necessary.

## Validation

- Add or update persistent `Tools/DaedalusMock/tests/integration` coverage only for meaningful behavior, flow, or regression risk. Do not add or expand tests without the user's explicit approval, following the repository test policy.
- Remove temporary symbol-or-path existence scaffolding before finalizing.
- Mission and dialogue script changes require `Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\integration -q`.
- Do not run GMBT, `build-OU`, or `scripts/build-ou.bat` by default. Ask the user to generate OutputUnits manually if needed. If the user explicitly requests GMBT, verify the selected installation’s `Scripts` path is a junction to the intended worktree both before and after the run.

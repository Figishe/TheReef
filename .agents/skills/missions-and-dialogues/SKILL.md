---
name: missions-and-dialogues
description: >
  Authoring and revising Obsidian dialogue sources, and implementing Gothic missions and Daedalus dialogue scripts from those sources or a natural-language description
---

Use Markdown under `Obsidian/Story/Dialogues/` as the source of truth for dialogue text, order, speaker, mood, and approved-voice status. Read `Obsidian/Tech/Формат диалогов.md` before editing dialogue sources. TTS-only corrections live in the single global file `Obsidian/Story/Dialogue TTS corrections.md`.

Use the project Python environment from `Tools/TTS/.venv` when running Python scripts or notebooks. Do not bypass it with `py`, system `python`, or direct base-interpreter calls. If `Tools/TTS/.venv/Scripts/python.exe` reports `No Python at ...` under sandboxing, rerun that same venv command with elevation.

Follow step-by-step:

# If prompted to write or revise dialogue source:
- read the relevant quest note, matching `MIS_*.d`, and the full existing dialogue tree before writing
- point out story/script/source mismatches instead of silently choosing one version
- before writing any agent-authored dialogue text into files, present the complete proposed dialogue as plain, unformatted text, not a code block: start with `Вот полный вывод предлагаемого диалога:`, use book-style alternating lines with `—` for two speakers, use play-script format with speaker names for three or more speakers, end with `Нужен аппрув или фидбэк / правки.`, and wait for explicit approval or requested edits
- normally add dialogue to the Markdown file matching the mission script grouping; for example, dialogue owned by `MIS_Hunt.d` belongs in `Missions/MIS_Hunt.md`
- a file may contain any number of dialogue blocks; `# dialogue_uid` starts a dialogue and `## section_uid` starts an ordered section
- place the main dialogue table directly below `# dialogue_uid`; it generates the bare `dialogue_uid`
- use `## section_uid` only for additional named sections; `## main` is invalid
- main is optional, but when present it is always the first section
- arbitrary Markdown outside dialogue tables is treated as commentary and may appear anywhere; each section has one contiguous dialogue table
- file names and paths never contribute to generated IDs; preserve existing H1/H2 UIDs when revising text
- write rows as `| Кто | Реплика | VO |` and use the compact speaker/mood codes from the format note
- use `Obsidian/Templates/Диалог.md` for a new block and remove unused blank rows when it is ready
- put a reusable block in `Shared.md` only when it is genuinely shared by more than one mission
- never put TTS-only pronunciation markup in a dialogue line; add the replacement to the global corrections file
- validate the full recursive tree with the `Tools/TTS` tests before reporting the edit complete

## If revising already voiced dialogue

- keep the three-column Markdown table and existing ordinal OutputUnit naming scheme; do not add per-line IDs
- clear `VO` when the displayed text, speaker, mood, or effective TTS text changes
- before committing the Obsidian edit, run `Tools\TTS\.venv\Scripts\python.exe Tools\TTS\dialogue_sync.py audit --speech-dir "C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\data\SOUND\SPEECH_THEREEF"`; use `--base <ref>` if the pre-edit version is not `HEAD`. The wrapper invokes `dialogue_sync_cli audit` internally
- review the rename map for unchanged rows shifted by insertion or reordering, then dry-run `Tools\TTS\.venv\Scripts\python.exe Tools\TTS\dialogue_sync.py fix --speech-dir "C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\data\SOUND\SPEECH_THEREEF"` and use the same command with `--apply` only after the mapping is correct; the wrapper invokes `dialogue_sync_cli fix` internally
- treat ambiguous duplicate/reorder findings as manual work; do not guess mappings. Do not delete WAV files
- use `--speech-dir` when the Google Drive speech folder is mounted at a non-default location
- update the Daedalus script, rerun the audit, and generate TTS only for rows whose `VO` is empty
- keep voice sync, TTS generation, story integration tests, and OutputUnit/GMBT generation independent; do not run GMBT unless explicitly requested

# If prompted to generate TTS: 
- generate TTS via `Tools/TTS/notebooks/generate_tts.ipynb`
- load dialogue data with `DialogueModel.from_repository()`; section filters operate on generated full section IDs
- user reviews generated .wav files manually, wait for it

# If prompted to generate dialogue/mission scripts:
- obtain `.d` placeholders using `Tools/TTS/notebooks/generate_d.ipynb`
- DO NOT modify generated OU name and trailing comment line in AI_Output calls; comments are used for OutputUnit generation
- Dialogues contain Russian dialogue/comments; preserve existing Win-1251 encoding
- Win-1251 safety rules for `.d` files:
  - do not write Cyrillic text through PowerShell heredocs or inline commands; it can silently turn comments into `????`
  - prefer editing with `apply_patch` when the text is ASCII-only; for Russian text, use `Tools/TTS/.venv/Scripts/python.exe` and write files as `encoding='cp1251'`
  - when generating Russian text from scripts, use Unicode escapes or data read from the UTF-8 Markdown source, not literal Cyrillic in the shell command body
  - after every write, verify the touched `.d` files for `????`, `\r\r\n`, and changed `AI_Output` trailing comments
  - normalize accidental doubled line endings bytewise from `\r\r\n` to `\r\n`
- look for appropriate place to insert the script: either `Gothic\_work\data\Scripts\Content\Story\Missions` (mission-related) or `Gothic\_work\data\Scripts\Content\Story\Dialogues` (optional side talks)
- Dialogues are described **only** by `instance ... (C_INFO)` blocks and related `condition` and `information` functions with matching names; Use placeholders generated with `generate_d` earlier. Separate condition checking and the dialogue itself.
- As exception, one or two AI_Output calls could be made outside of C_INFO, but it tends to be skipped sometimes and used for additional world feedback only. Example: NPC falls in the hole, touches trigger and cries "Oh no I felt!"
- dependent dialogues are primarily linked with `Npc_KnowsInfo(hero, ANOTHER_DIA_INST)`, but more complex conditions may be generated depending on mission context
- `permanent` flag in `C_INFO` says if it's possible to trigger dialogue multiple times; do not control it via custom bools
- `important` flag in `C_INFO` triggers dialogue automatically on player approach NPC; otherwise player should explicitly talk to NPC and select dialogue
- Complex trialogues should be implemented via `LeGo` trialoge API. Read `.agents/skills/missions-and-dialogues/lego-trialoge.md` before using it.
- missions often depend on level scripting: named Waypoints or Trigger zones may be required, feel free to introduce them and ask user to add them into ZEN world later
- Waypoints and Trigger function names are in UPPER_SNAKE_CASE
- When adding scripts, ensure they are reachable through `Reef.src`
- Add or update persistent `Tools/DaedalusMock/tests/integration` coverage only for meaningful behavior, flow, or regression risk. If a temporary red-green test is useful while implementing, keep it as working scaffolding only and remove it before the final implementation when it merely checks that a symbol, item, or `.d` file exists at a path.
- Mission and dialogue script changes require a green `test-thereef-story` integration test build. Run this exact command from the repository root:
  ```powershell
  Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\integration -q
  ```
- Do not run GMBT, `build-OU`, or `.agents/skills/missions-and-dialogues/scripts/build-ou.bat` by default. Ask the user to generate OutputUnits manually if needed. If the user explicitly asks the agent to run GMBT, verify that the Steam `Scripts` path is still a junction both before and after the run.

---
name: missions-and-dialogues
description: >
  Writing daedalus code to implement missions and dialogue scripts based on existing dialogue tables / natural language description
---

Use `.xlsx` table from `./Dialogues` as the source of truth for dialogue texts and notes.

Use the project Python environment from `Tools/TTS/.venv` when running Python scripts or notebooks. Do not bypass it with `py`, system `python`, or direct base-interpreter calls. If `Tools/TTS/.venv/Scripts/python.exe` reports `No Python at ...` under sandboxing, rerun that same venv command with elevation.

Follow step-by-step:

# If prompted to generate TTS: 
- generate TTS via `Tools/TTS/notebooks/generate_tts.ipynb`
- user reviews generated .wav files manually, wait for it

# If prompted to generate dialogue/mission scripts:
- obtain `.d` placeholders using `Tools/TTS/notebooks/generate_d.ipynb`
- DO NOT modify generated OU name and trailing comment line in AI_Output calls; comments are used for OutputUnit generation
- Dialogues contain Russian dialogue/comments; preserve existing Win-1251 encoding
- Win-1251 safety rules for `.d` files:
  - do not write Cyrillic text through PowerShell heredocs or inline commands; it can silently turn comments into `????`
  - prefer editing with `apply_patch` when the text is ASCII-only; for Russian text, use `Tools/TTS/.venv/Scripts/python.exe` and write files as `encoding='cp1251'`
  - when generating Russian text from scripts, use Unicode escapes or data read from `.xlsx`, not literal Cyrillic in the shell command body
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
- Integration tests should be added to `Tools/DaedalusMock/tests/integration`; update tests with updating game code
- Mission and dialogue script changes require a green `test-thereef-story` integration test build. Run this exact command from the repository root:
  ```powershell
  Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\integration -q
  ```
- After scripting done, generate OutputUnits via `.agents/skills/missions-and-dialogues/scripts/build-ou.bat`. This writes outside the workspace; request elevation

---
name: missions-and-dialogues
description: >
  Writing daedalus code to implement missions and dialogue scripts based on existing dialogue tables / natural language description
---

Follow step-by-step:

Use `.xlsx` table from `./Dialogues` as the source of truth for dialogue texts and notes.

# If prompted to generate TTS: 
- generate TTS via `Tools/TTS/notebooks/generate_tts.ipynb`
- user reviews generated .wav files manually, wait for it

# If prompted to generate dialogue/mission scripts:
- obtain `.d` placeholders using `Tools/TTS/notebooks/generate_d.ipynb`
- DO NOT modify generated OU name and trailing comment line in AI_Output calls; comments are used for OutputUnit generation
- Dialogues contain Russian dialogue/comments; preserve existing Win-1251 encoding
- look for appropriate place to insert the script: either `Gothic\_work\data\Scripts\Content\Story\Missions` (mission-related) or `Gothic\_work\data\Scripts\Content\Story\Dialogues` (optional side talks)
- Dialogue `instance ... (C_INFO)` blocks pair `condition` and `information` functions with matching names
- dependent dialogues are primarily linked with `Npc_KnowsInfo(hero, ANOTHER_DIA_INST)`, but more complex conditions may be generated depending on mission context
- `permanent` flag in `C_INFO` says if it's possible to trigger dialogue multiple times; do not control it via custom bools
- `important` flag in `C_INFO` triggers dialogue automatically on player approach NPC; otherwise player should explicitly talk to NPC and select dialogue
- Complex trialogues should be implemented via `LeGo` trialoge API, see `MIS_DestroyedBridge.d` as example.
- missions often depend on level scripting: named Waypoints or Trigger zones may be required, feel free to introduce them and ask user to add them into ZEN world later
- Waypoints and Trigger function names are in UPPER_SNAKE_CASE
- When adding scripts, ensure they are reachable through `Reef.src`
- After scripting done, generate OutputUnits via `build-OU` task (see `.vscode/tasks.json`)
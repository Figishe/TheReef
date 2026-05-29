# TheReef Agent Guide

This file is a working guide for AI/code agents in this repository.

## Project Snapshot

- TheReef is a Gothic 1 mod based on ZenGin engine and Unified Snowball Gothic 1 classic scripts
- `Obsidian/` contains design, story, quest, world, character, and technical notes.
- `Gothic/_work/data/` mirrors Gothic `_work/data` content used by the game.
- Ikarus and LeGo script extensions used.

## Important Paths

- `README.md` - setup notes and external tool list.
- `.vscode/tasks.json` - local VSCode tasks for linking data, copying config, and
  running Gothic/GMBT flows.
- `Obsidian/Story/` - design notes
- `Obsidian/Tech/` - technical notes
- `Gothic/_work/data/Scripts/Content/Story/Missions/` - mission scripts.
- `Gothic/_work/data/Scripts/Content/Story/Dialogues/` - dialogue scripts.
- `Gothic/_work/data/Scripts/Content/Story/NPC/` - NPC's - Hero, Baron, Rigger, Hermit.
- `Gothic/_work/data/Scripts/Content/Story/ZS/` - AI states and routines.
- `Gothic/_work/data/Scripts/Content/TheReef/` - mod-specific helpers/constants.
- `Tools/` - local helper scripts and notebooks.

## Setup And Build Notes

From `README.md` and `.vscode/tasks.json`:

- Install GMDK: `https://github.com/PhoenixTales/gothic-devkit`.
- Initialize submodules with `git submodule update --init --recursive`.
- Run VSCode task `Link Gothic Data (PS)` to create junctions from the Steam Gothic
  install into this repository's `Gothic/_work/data` folders.
- Launch Spacer with `-game:TheReef.ini -zreparse`.
- Compile `REEFINTRO_UC.ZEN` and `REEFCOAST_UC.ZEN` in Spacer, then save without
  the `_UC` suffix.
- Compile OutputUnits via Spacer or the configured GMBT flow.
- VSCode task `Run Gothic Starter` depends on `copy-ini` and `build-OU`.

Local machine paths in tasks currently assume:

- Gothic install: `C:/Program Files (x86)/Steam/steamapps/common/Gothic`
- Gothic data: `C:/Program Files (x86)/Steam/steamapps/common/Gothic/_work/DATA`

## Script Conventions To Preserve

- Gothic script files use Daedalus-style `.d` code and `.src` source lists.
- Prefer following nearby mission/dialogue patterns before introducing new helpers.
- Keep mission state in explicit `var int` flags when that matches the surrounding
  file.
- Dialogue `instance ... (C_INFO)` blocks pair `condition` and
  `information` functions with matching names.
- Dialogue phrases use OutputUnit UID's to link with the voiceover wav file, while subtitle text is taken from the code line comment `//` so text should be placed there. Example: `AI_Output(hero, self, "DIA_BARON_JERKY_00_15"); //А что не так с вяленым мясом?`
- Some files contain Russian dialogue/comments; preserve existing encoding and do
  not mass-reformat.
- When adding scripts, ensure they are reachable through `Reef.src` or an included
  wildcard path.

## Narrative Workflow

- Treat `Obsidian` notes as source-of-truth design context unless the user says the
  in-game scripts are newer.
- For quest work, read both the relevant note in `Obsidian/Story/Quests/` and the
  matching mission/dialogue scripts before editing.
- When story and script disagree, point out the mismatch instead of silently
  choosing one.
- Keep Russian naming and tone consistent with nearby notes/dialogue.

## Verification

There is no single confirmed automated test command yet.

Useful checks before claiming script work is complete:

- Search for newly referenced dialogue IDs, NPC names, item names, waypoint names,
  and routine names.
- Check that changed files are included by `Reef.src`.
- For tooling changes under `Tools/`, run the narrow script or notebook-related
  check that matches the changed file.

## Repository Hygiene

- The worktree may contain user changes. Do not revert unrelated edits.
- Avoid touching generated or external-submodule content unless the task clearly
  requires it.
- Keep documentation updates concise and evidence-based.

# TheReef Agent Guide

This file is a working guide for AI/code agents in this repository.

## Project Snapshot

- TheReef is a Gothic 1 mod based on ZenGin engine and Unified Snowball Gothic 1 classic scripts
- `Obsidian/` contains design, story, quest, world, character, and technical notes.
- `Gothic/_work/data/` mirrors Gothic `_work/data` content used by the game.
- Ikarus and LeGo script extensions used.

## Important Paths

- `README.md` - setup notes and external tool list.
- Read `README.local.md` if present when looking for local tools or reference sources.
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
- `./../OpenGothic/` - OpenGothic sources for engine behavior reference. It is a separate reimplementation; verify ZenGin-specific conclusions against Gothic runtime logs or disassembly.
- `./../SpacerNET_Union/` - Spacer.NET C++/Union back-end sources for editor hooks and engine integration reference: https://github.com/postm1/SpacerNET_Union.
- `./../SpacerNET_Interface/` - Spacer.NET C# interface sources for editor UI and back-end communication reference: https://github.com/postm1/SpacerNET_Interface.

## Setup And Build Notes

Read `README.md` if needed, but mostly you don't, user does it by hand.

## GMBT / OutputUnits Safety

- Agents must not run `gmbt`, the VS Code `build-OU` task, or
  `build-ou.bat` by default.
- Current GMBT flow uses `gmbt test --merge=scripts` against the configured Gothic
  `_work/DATA` directory. The root comes from `git config --worktree --get thereef.gothicRoot`.
  This may recreate or otherwise disturb the `Scripts`
  junction that points back into this repository.
- After script/dialogue edits ask the user to run
  OutputUnits/GMBT manually if needed.
- If the user explicitly asks an agent to run GMBT, first verify
  `<configured Gothic>\_work\data\Scripts` is a junction to this worktree
  both before and after the run.

## Script Conventions To Preserve

- Gothic script files use Daedalus-style `.d` code and `.src` source lists.
- `.d` files are encoded Win-1251 to preserve cyrillic texts
- Prefer following nearby script patterns before introducing new helpers.
- When adding scripts, ensure they are reachable through `Reef.src` or an included
  wildcard path.
- Keywords are written in lower-case (`func`, `int`, `instance`, `true`, `false`), even when there are lots of legacy `UPPERCASE` writings.

## Test Policy

- Do not add or expand tests without the user's explicit approval. Before asking
  for approval, describe exactly which behavior or invariant each proposed test
  will verify.
- Tests must not hard-code numeric values taken from live game scripts, balance
  configs, worlds, or other production content. Routine balance and content
  tweaks must not require test updates.
- Prefer structural, relational, and qualitative invariants for production-data
  tests. If a numerical algorithm itself needs coverage, use isolated test-owned
  inputs and derive expectations from that test contract rather than copying
  current production parameters.

## Narrative Workflow

- Treat `Obsidian` notes as source-of-truth design context unless the user says the
  in-game scripts are newer.
- For quest work, read both the relevant note in `Obsidian/Story/Quests/` and the
  matching mission/dialogue scripts before editing.
- When story and script disagree, point out the mismatch instead of silently
  choosing one.
- Keep Russian naming and tone consistent with nearby notes/dialogue.

## Repository Hygiene

- The worktree may contain user changes. Do not revert unrelated edits.
- Avoid touching generated or external-submodule content unless the task clearly
  requires it.
- Keep documentation updates concise and evidence-based.
- When an agent creates a Git commit, the commit subject must start with
  `[codex]` so agent-authored commits are easy to identify.
- Prefer committing agent-authored work with an explicit agent identity, for
  example `git -c user.name="Codex AI" -c user.email="codex@local" commit ...`,
  unless the user asks to use another identity.

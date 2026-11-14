
https://github.com/VaanaCZ/gothic-1-classic-scripts Unified Snowball scripts are used as a base.

See [TheReef licensing](LICENSE.md) for the terms covering original code and assets, and [third-party notices](THIRD_PARTY.md) for dependencies and Gothic resources.

To make the game use repository contents, add symlinks using VSCode task 'Link Gothic Data (PS)'

Initial workspace setup steps:
- Ikarus and LeGo are linked as git submodules, use `git submodule update --init --recursive` to obtain them
- Download Git LFS files: `brew install git-lfs && git lfs install && git lfs pull`
- Install GMDK - https://github.com/PhoenixTales/gothic-devkit
- Copy the GMDK tools into the `Gothic`, then run the VS Code task `setup-gmdk-textures`.
- Delete `_work/data/scripts` from the original GMDK; Run VSCode task 'Link Gothic Data (PS)' (Ctrl + Shift + P, Run Task)
- Launch Spacer with `-game:TheReef.ini -zreparse` arguments; for Spacer.NET set `Game=Content\Reef`
- Compile `REEFINTRO_UC.ZEN` and `REEFCOAST_UC.ZEN` using Spacer. Save without `_UC` postfix.
- Compile OutputUnits using Spacer (World - Reparse scriptfiles - OU window - Update - Save)

Toolset used:
- [GMDK](https://github.com/PhoenixTales/gothic-devkit)
- [Kerrax Blender Plugin (3ds, asc export)](https://krximpexp.sourceforge.net)
- [GMBT](https://github.com/Szmyk/gmbt/releases/tag/v0.22) for OU build automation
- [FFmpeg](https://ffmpeg.org) and [RAD Video Tools 1994i](https://www.videohelp.com/software/Rad-Video-Tools/old-versions) for [converting cinematics to Bink 1](Tools/Build/README.md#convert-cinematics-to-bink-1)

Workshop build/upload:
- `Tools/Build/README.md` documents the staged Steam Workshop packaging flow.
- Compile scripts, OutputUnits, worlds, textures, meshes, and animations with the normal Gothic/Spacer toolchain first.
- Build `.mod` archives with `Tools\Build\build_mod_archives.ps1`.
- Update the configured dev Workshop item with `Tools\Build\deploy_workshop.ps1 -ChangeNote "dev build" -Execute`.

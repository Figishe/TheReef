
https://github.com/VaanaCZ/gothic-1-classic-scripts Unified Snowball scripts are used as a base.

To make the game use repository contents, add symlinks using VSCode task 'Link Gothic Data (PS)'

Initial workspace setup steps:
0. git submodule update --init --recursive
1. Install GMDK - https://github.com/PhoenixTales/gothic-devkit
2. Ikarus and LeGo are linked as git submodules, use `git submodule update --init --recursive` to obtain them
3. Run VSCode task 'Link Gothic Data (PS)' (Ctrl + Shift + P, Run Task)
4. Launch spacer with `-game:TheReef.ini -zreparse` arguments
5. Compile `REEFINTRO_UC.ZEN` and `REEFCOAST_UC.ZEN` using Spacer. Save without `_UC` postfix. 
6. Compile OutputUnits using Spacer (World - Reparse scriptfiles - OU window - Update - Save)

Toolset used:
- [Kerrax Blender Plugin (3ds, asc export)](https://krximpexp.sourceforge.net)
- [GMBT](https://github.com/Szmyk/gmbt/releases/tag/v0.22) for OU build automation
- [ffmpeg](https://ffmpeg.org) for .wav to .avi convertion
- [RAD Video](https://www.videohelp.com/software/Rad-Video-Tools/old-versions) for .avi to .bik video convertion (specifically older **1994i** version)
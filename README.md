**The Reef** is a story mod for Gothic 1 classic, developed by Figishe.
- up to 3 hours of gameplay
- 1 hour of dubbed audio (AI)
- unique new world

## 🎮 How to Play

Navigate to **Releases** and download the latest installer. 
Also, you can subscribe to The Reef in Steam Workshop.

---

## ⚙️ How to Develop

https://github.com/VaanaCZ/gothic-1-classic-scripts Unified Snowball scripts are used as a base.

See [TheReef licensing](LICENSE.md) for the terms covering original code and assets, and [third-party notices](THIRD_PARTY.md) for dependencies and Gothic resources.

To make the game use repository contents, add symlinks using VSCode task 'Link Gothic Data (PS)'

Initial workspace setup steps:
- Initialize the Git submodules with `git submodule update --init --recursive`.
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
- [GMBT fork](Tools/GMBT) for OU build automation
- [FFmpeg](https://ffmpeg.org) and [RAD Video Tools 1994i](https://www.videohelp.com/software/Rad-Video-Tools/old-versions) for [converting cinematics to Bink 1](Tools/Build/README.md#convert-cinematics-to-bink-1)

### Build OutputUnits with GMBT

On Windows, run the VS Code task `build-OU` with the GMBT submodule already populated. Its `build-GMBT` dependency downloads a portable .NET SDK, NuGet CLI, and .NET Framework 4.7 reference assemblies into `tmp/gmbt` and builds the local sources in `Tools/GMBT`. The first build needs an internet connection. Later runs reuse the executable until the local build inputs change or the executable is missing.

To prepare the executable without generating OutputUnits, run `build-GMBT` in VS Code or run this command from the repository root.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File Tools/Setup/build_gmbt.ps1
```

The VS Code task `build-OU` runs this executable with `--code-page=1251` for Russian. Use `--code-page=1250` in the Polish checkout's task when its dialogue scripts are Windows-1250. The code page applies both to reading dialogue scripts and writing `OU.CSL`.

Workshop build/upload:
- `Tools/Build/README.md` documents the staged Steam Workshop packaging flow.
- Compile scripts, OutputUnits, worlds, textures, meshes, and animations with the normal Gothic/Spacer toolchain first.
- Build `.mod` archives with `Tools\Build\build_mod_archives.ps1`.
- Update the configured dev Workshop item with `Tools\Build\deploy_workshop.ps1 -ChangeNote "dev build" -Execute`.

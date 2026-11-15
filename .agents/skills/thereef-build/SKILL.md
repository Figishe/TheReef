---
name: thereef-build
description: Build and validate local TheReef assets for Steam Workshop and standalone distribution. Use for GothicVDFS archives, GOG test installers, GitHub release artifacts, and compiled language inputs.
---

# TheReef Build

Read the relevant section of [Tools/Build/README.md](../../../Tools/Build/README.md). Identify the target, compiled input tree and source revision for each language. When using the Steam Gothic tree, verify the target of its `Scripts` junction. It can point to either worktree.

## Speech archive permissions

Run full Workshop and standalone builds with elevated permissions when packaging Russian speech from the Steam Gothic tree. For agent-run builds, use the escalated shell. Without elevation, GothicVDFS can return exit code 0 while failing to create TheReef_Speech_ru.mod. Retry the full build with elevation and verify that the speech archive exists and is nonempty.

## Local Workshop package

1. Run `Tools\Build\build_mod_archives.ps1 -DryRun` to inspect the manifests and GothicVDFS commands. Run the same wrapper without `-DryRun` to build into `Tools/Build/out/workshop` by default.
2. Use `-LanguageGothicRoots` to supply separate compiled trees. Languages without overrides use `-GothicRoot`. Check that every INI mapped by `languages.yaml` references the common, script and speech archives.
3. For each mod-owned `PlayVideo(...)` call, check that its BIK exists in the repository, the Gothic build root and the VM manifest. Keep vanilla exclusions such as `Credits.bik`.
4. Verify that GothicVDFS wrote the expected archives to `Content/Data/ModVDF`. Report the package path and language inputs, including any test placeholder.

## Standalone Windows installer

1. Follow the Standalone Windows installer section in [Tools/Build/README.md](../../../Tools/Build/README.md). From the repo root, run:

   ```powershell
   Tools\DaedalusMock\.venv\Scripts\python.exe -m Tools.Build.build_installer --version <version>
   ```

2. RU defaults to `Gothic` and PL to `.worktrees/main-pl/Gothic`. Use `--ru-root` and `--pl-root` for alternate compiled trees. The standalone build requires each language's own REEF.DAT, OU.BIN, and OU.CSL. `OUINFO.INF` is included if present. The Steam build root supplies GothicVDFS, shared resources, Russian WAVs and the mod's BIKs. The installer places BIKs under `_work\Data\Video`. Check referenced videos in the repository and build tree.
3. The build requires Inno Setup. Use `--iscc` for an explicit `ISCC.exe` path. The outputs are `TheReef-<version>-Setup.exe` and `TheReef-<version>-Setup.exe.sha256` under `Tools/Build/out/standalone`, or under `--output-dir`. Give the user the exact artifact paths and verify that the checksum matches the EXE. Attach both to the GitHub release when publication is requested.
4. For installer changes, verify that the wizard language and game language can differ, the installed INI references the chosen script archive, and uninstall preserves saves. A test in a temporary target directory covers installation and file selection. GOG runtime validation uses `System\GothicStarter.exe` to check startup, subtitles, speech and BIK playback. Report which checks actually ran.

## Ensure `REEF.DAT` is current

1. For each language being packaged, find the newest source `.d` below its `_work/data/Scripts`, excluding `_compiled`.
2. Require that language's `REEF.DAT.LastWriteTime` to be strictly greater than that source timestamp. Stage its matching `OU.BIN` and `OU.CSL`. Use the repository's `AGENTS.md` instructions for OutputUnits/GMBT.
3. If `REEF.DAT` is missing or stale, compile it before packaging. The controlled Steam reparse below applies only when the Gothic installation is linked to the intended source tree. If the link points to another worktree, use the correct build tree or report which language needs a manual build.
   - Resolve `C:\Program Files (x86)\Steam\steamapps\common\Gothic\System\GothicMod.exe`.
   - Record the DAT timestamp and size before launch.
   - Refuse to take ownership of an already-running `GothicMod` or `GOTHIC` process. Do not terminate pre-existing Gothic processes.
   - Launch `GothicMod.exe` with `-game:TheReef.ini -zreparse`, its parent directory as `WorkingDirectory`, and `-PassThru`. Capture the returned PID and start time.
   - Poll the DAT timestamp and size every 5 seconds for at most 120 seconds. Treat an observed timestamp or size change as compilation progress; do not trust process exit by itself.
   - Use `try/finally` semantics. In cleanup, re-read the captured PID and verify both process name and start time before stopping it. Stop only the process launched by this run, including after timeout or failure.
   - Do not attempt to stop older, unrelated, or access-denied Gothic processes.
4. After the launched process is cleaned up, repeat the complete freshness gate. Proceed only when the DAT is strictly newer than every source `.d`.
5. If the DAT did not change within 120 seconds, the process exited without rebuilding it, or the strict gate still fails, stop packaging and report the before/after timestamp, size, PID, and newest source.

Do not substitute `-parse`: it was unreliable for rebuilding `REEF.DAT` on this installation. Success is the observed DAT change followed by the strict freshness gate.

## Verification

After build tool changes, run `Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\Build\tests -q -p no:cacheprovider`. Report the artifact paths and the runtime checks that actually ran.

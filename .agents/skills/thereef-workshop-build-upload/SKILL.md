---
name: thereef-workshop-build-upload
description: Build, validate, and upload TheReef Steam Workshop packages. Use for local mod archive builds, Workshop deploys or updates, stale REEF.DAT compilation, build documentation, packaged BIK checks, and Workshop Launcher language or world binding diagnostics.
---

# TheReef Workshop Build/Upload

## Gather context

1. Distinguish build-only, upload-only, combined deploy, documentation, and launcher-debug tasks.
2. Read `Tools/Build/README.md` and the relevant wrappers under `Tools/Build`.
3. Reuse the existing item id from `Tools/Build/workshop.local.json` when appropriate.
4. Capture live-upload changenotes verbatim.
5. Treat `Gothic/_work/data/Scripts/_compiled/REEF.DAT` as a packaged derived artifact and the `.d` files below `Gothic/_work/data/Scripts`, excluding `_compiled`, as its sources.

## Build and deploy

1. Use the local Gothic/Steam toolchain and the repository wrappers, not generic modding advice or GMBT.
2. Keep the staged commands distinct:
   - `Tools/Build/build_mod_archives.ps1` for local packaging
   - `Tools/Build/upload_workshop.ps1` for upload-only
   - `Tools/Build/deploy_workshop.ps1` for combined build and upload
3. Run a dry run when useful before a live deploy. Confirm the existing Workshop item and preserve the exact changenote.
4. Before every package or upload that includes scripts, run the DAT freshness gate described below.
5. For mod-owned `PlayVideo(...)` assets, require the BIK in the repository, the configured Gothic build root, and the VM manifest. Preserve explicit vanilla exclusions such as `Credits.bik`.
6. Continue to upload only after all preflights pass. Require uploader output to identify the intended Workshop item as successfully submitted.

## Ensure `REEF.DAT` is current

1. Find the newest source `.d` recursively below `Gothic/_work/data/Scripts`, excluding `_compiled`.
2. Require `REEF.DAT.LastWriteTime` to be strictly greater than that source timestamp.
3. If `REEF.DAT` is missing or stale, compile it before packaging:
   - Resolve `C:\Program Files (x86)\Steam\steamapps\common\Gothic\System\GothicMod.exe`.
   - Record the DAT timestamp and size before launch.
   - Refuse to take ownership of an already-running `GothicMod` or `GOTHIC` process. Do not terminate pre-existing Gothic processes.
   - Launch `GothicMod.exe` with `-game:TheReef.ini -zreparse`, its parent directory as `WorkingDirectory`, and `-PassThru`. Capture the returned PID and start time.
   - Poll the DAT timestamp and size every 5 seconds for at most 120 seconds. Treat an observed timestamp or size change as compilation progress; do not trust process exit by itself.
   - Use `try/finally` semantics. In cleanup, re-read the captured PID and verify both process name and start time before stopping it. Stop only the process launched by this run, including after timeout or failure.
   - Do not attempt to stop older, unrelated, or access-denied Gothic processes.
4. After the launched process is cleaned up, repeat the complete freshness gate. Proceed only when the DAT is strictly newer than every source `.d`.
5. If the DAT did not change within 120 seconds, the process exited without rebuilding it, or the strict gate still fails, stop the deploy and report the before/after timestamp, size, PID, and newest source.

Do not substitute `-parse`: it was unreliable for rebuilding `REEF.DAT` on this installation. Success is the observed DAT change followed by the strict freshness gate.

## Language and launcher diagnostics

- Keep launcher-visible languages as separate `.ini` files described by `languages.yaml`; placeholder languages may share a `.mod` archive.
- Treat launcher `mods.yml` as local state, not a release artifact.
- Inspect `launcher/logs.txt` before changing packages. Confirm `selectedMod`, the actual `-game:` INI, and the loaded world.
- For end-user-like validation, use the Workshop Launcher and avoid loose-content dev flags.

## Verification

1. After tool changes, run `Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\Build\tests -q -p no:cacheprovider`.
2. Confirm `REEF.DAT.LastWriteTime` is strictly newer than every source `.d` before packaging.
3. If reparse was required, confirm the DAT timestamp or size changed and the newly launched process no longer exists.
4. Confirm no pre-existing Gothic process was terminated.
5. Confirm dry-run or execute output contains the expected `GothicVDFS.exe -B` and uploader commands.
6. For live upload, require `Success! Item submitted: <expected id>` or equivalent explicit success output.


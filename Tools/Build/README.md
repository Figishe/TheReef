# TheReef Steam Workshop Build

Minimal staged pipeline for Gothic Workshop builds.

## Release versions and saved packages

The root [VERSION](../../VERSION) file in the primary checkout is the source of
truth for new release builds. It contains one version, such as `1.0.0-rc1` or
`1.0.0`. Update it when cutting the next candidate or final release. Read it
once per build and use the same value for the installer, the release folder and
the default Workshop changenote.

New VDF archives carry the comment `The Reef <version>`. Workshop builds read
`VERSION`, while standalone builds use the supplied installer version.
Reusing existing archives preserves their original comments.

Keep each completed release in the primary checkout under
`Tools/Build/out/releases/<version>/`. This directory is ignored by Git and
stays independent of the Workshop item or Git branch used for publication.
Keep previous releases when `VERSION` changes. If that version already has a
completed package, reuse it for publication or assign the changed build a new
version. The unversioned `out/workshop` and `out/standalone` remain available
for scratch builds.

```text
Tools/Build/out/releases/<version>/
  build.json
  workshop/
    Content/
    languages.yaml
    preview.jpg
  standalone/
    Gothic-TheReef-Setup.exe
    Gothic-TheReef-Setup.exe.sha256
```

Before building, compile and verify the language inputs. From the primary
checkout, use the versioned destination with the existing build commands:

```powershell
$version = (Get-Content -Raw -LiteralPath VERSION).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+(?:-[0-9A-Za-z]+(?:[.-][0-9A-Za-z]+)*)?$') {
    throw "Invalid release version in VERSION"
}
$release = Join-Path (Get-Location) "Tools/Build/out/releases/$version"
if (Test-Path "$release/build.json") {
    throw "Release already saved: $release"
}
$workshop = Join-Path $release 'workshop'
Tools\Build\build_mod_archives.ps1 -StagingRoot $workshop -DryRun
```

Run the same Workshop command without `-DryRun` to package the release.
Copy the selected preview to `workshop/preview.jpg`. Pass the same version
and the verified language roots to the installer:

```powershell
$ruRoot = & Tools\Setup\resolve_gothic_root.ps1
$plRoot = git -C .worktrees/main-pl config --worktree --get thereef.gothicRoot
Tools\DaedalusMock\.venv\Scripts\python.exe -m Tools.Build.build_installer --version $version --gothic-root $ruRoot --ru-root $ruRoot --pl-root $plRoot --output-dir "$release/standalone"
```

Once the requested packages pass verification, write `build.json` with
`version`, `sourceCommits` (full `ru` and `pl` hashes), and the UTC packaging
timestamps as `packages.workshop.packagedAtUtc` and
`packages.standalone.packagedAtUtc` for the targets that were built. Record
any local source changes included in the package. Treat `build.json` as the
completion record and keep the saved payloads together with it. To add a
missing target to a saved release, verify that it uses the same source
revisions and assets, then add its package entry to the record.

To upload a saved release, select the folder by its requested version and
check `build.json` and the Workshop language mapping. Pass the saved staging
root and preview to the uploader with the destination item ID. Run once as a
dry run, then add `-Execute` when publication is authorized:

```powershell
Tools\Build\upload_workshop.ps1 -StagingRoot "$release/workshop" -Preview "$release/workshop/preview.jpg" -WorkshopId $targetItemId -ChangeNote "Release $version"
```

Use the saved installer and its checksum for the matching GitHub release.

## One-command dev deploy

Before this step, compile scripts, OutputUnits, worlds, textures, meshes, and
animations with the normal Gothic/Spacer toolchain. This wrapper only packages
already-built game files.

Before packaging, verify that the compiled script DAT included by
`out/workshop/vm/TheReef_ru.vm` is strictly newer than every source `.d` file.
For the current package, the relevant output is
`Gothic/_work/data/Scripts/_compiled/REEF.DAT`. If any `.d` file has an equal or
newer modification time, recompile the scripts before deploying; otherwise the
archive may silently contain stale script code.

Packaging defaults to the Gothic directory configured for this worktree.
Example preflight against its `_work/data` tree:

```powershell
$scripts = Join-Path (& Tools\Setup\resolve_gothic_root.ps1) "_work\data\Scripts"
$dat = Get-Item "$scripts\_compiled\REEF.DAT"
$newestSource = Get-ChildItem $scripts -Recurse -File -Filter *.d |
  Where-Object FullName -NotLike "*\_compiled\*" |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

$dat.LastWriteTime -gt $newestSource.LastWriteTime
$dat, $newestSource | Select-Object FullName, LastWriteTime
```

The first command must print `True`. The second prints both timestamps for the
build log or a manual sanity check.

Set the uploader separately with
`git config --worktree thereef.workshopUploader 'C:/path/to/GothicSteamWorkshopUploader.exe'`
or pass `-Uploader` to the Workshop wrapper. The uploader can reside in a
different installation from the compiled inputs.

Dry-run:

```powershell
Tools\Build\deploy_workshop.ps1 -DryRun
```

Build `.mod` archives and update the dev Workshop item:

```powershell
Tools\Build\deploy_workshop.ps1 -ChangeNote "dev build" -Execute
```

By default, deploy reads the Workshop item id from
`Tools/Build/workshop.local.json`. Pass `-WorkshopId` to override it.

## Stage 1: build `.mod` archives

Before this step, compile scripts, OutputUnits, worlds, textures, meshes, and
animations with the normal Gothic/Spacer toolchain. This wrapper only packages
already-built game files.

Dry-run:

```powershell
Tools\Build\build_mod_archives.ps1 -DryRun
```

Build:

```powershell
Tools\Build\build_mod_archives.ps1
```

Output goes to:

```text
Tools/Build/out/workshop/
  Content/
    Data/ModVDF/TheReef_Common.mod
    Data/ModVDF/TheReef_Speech_ru.mod
    Data/ModVDF/TheReef_scripts_ru.mod
    Data/ModVDF/TheReef_scripts_pl.mod
    System/TheReef_ru.ini
    System/TheReef_ru.rtf
    System/TheReef_pl.ini
    System/TheReef_pl.rtf
  languages.yaml
  vm/TheReef_scripts_ru.vm
  vm/TheReef_scripts_pl.vm
  vm/TheReef_Common.vm
  vm/TheReef_Speech_ru.vm
```

The `.vm` manifest reads compiled files from the configured Gothic `_work/data`
directory and writes the `.mod` archive directly into the Workshop staging
folder.

## Stage 2: upload to Workshop

Put a `500x500` JPG or PNG preview at `Tools/Build/preview.jpg`, or pass a
custom path with `-Preview`.

Dry-run publish command:

```powershell
Tools\Build\upload_workshop.ps1
```

Publish a new hidden Workshop item:

```powershell
Tools\Build\upload_workshop.ps1 -Execute
```

Update an existing Workshop item:

```powershell
Tools\Build\upload_workshop.ps1 -WorkshopId 1234567890 -ChangeNote "dev build" -Execute
```

The official uploader creates new items as hidden/private-to-uploader first.
Use the Steam Workshop page to change visibility when a build is ready.

## Language packaging

The Workshop item is published with `--modinilanguages`. The launcher reads
`languages.yaml`:

```yaml
russian: TheReef_ru.ini
polish: TheReef_pl.ini
```

Each INI selects the shared resources, one scripts/OU archive, and Russian speech.
Archive names in `vdf` are separated by two spaces.

```ini
vdf=TheReef_Common.mod  TheReef_scripts_pl.mod  TheReef_Speech_ru.mod
```

Keep the GothicStarter descriptions `TheReef_ru.rtf` and `TheReef_pl.rtf`
in `Gothic/system` on `main`. When the Russian description changes, update
the Polish translation in the same change. Both packagers copy the RTFs from
the primary checkout and set `Description=!<symlink>...` in each language's
INI. The standalone installer installs the selected RTF beside
`TheReef_Standalone.ini`.

Workshop packages and standalone installers fill `BuildCommit` and `BuildTimestamp`
under `[THEREEF_DEBUG]` in every generated INI. The commit is the full hash of
local `main` and the timestamp is UTC in `YYYY-MM-DDTHH:MM:SSZ` format. Both
describe the packaging run, including when the standalone installer reuses archives.
When a world initializes, zSpy logs both values on an info line starting with
`[TheReef] Build commit=`.

- `TheReef_Common.mod` contains worlds, meshes, textures, animations, presets and videos.
- `TheReef_Speech_ru.mod` contains `SPEECH_THEREEF` WAV files.
- Each language archive contains `REEF.DAT`, `OU.BIN`, and `OU.CSL`. The packager includes
  `OUINFO.INF` when the language's build tree provides it.

Russian compiled files default to `-GothicRoot`. Polish compiled files default
to the game configured via `thereef.gothicRoot` in the `main-pl` worktree.
Use `-LanguageGothicRoots` on either PowerShell wrapper to override individual roots.
Keys match the language names in `languages.yaml`. Each root must contain
`_work/data/Scripts` with that language's compiled files.

```powershell
Tools\Build\build_mod_archives.ps1 -LanguageGothicRoots @{ polish = 'C:\Build\Gothic PL' } -DryRun
```

Python commands `prepare`, `build-mods` and `deploy` accept a repeatable
`--language-gothic-root LANGUAGE=PATH` option. Common resources and Russian
speech always use `-GothicRoot`.

Actual builds require `REEF.DAT`, `OU.BIN`, and `OU.CSL`, with a DAT newer than the `.d`
sources present in each input tree. OutputUnits must also be rebuilt for the same
source revision. `-DryRun` prepares manifests and prints commands without rebuilding
or validating freshness of compiled files.

## RU and PL worktrees

The selected localization workflow uses `main` for RU and shared gameplay and
`main-pl` for PL, checked out simultaneously in separate worktrees. Transfer shared
changes with explicit merges and review incoming text even when Git reports no
conflict. Git ancestry records integrated commits; translation review is still needed.

The initial `main-pl` worktree is `.worktrees/main-pl`, created from `main` at
`2aa2fb9`. It starts with Russian content. Uncommitted changes in the primary
worktree are not included. Obsidian is a separate submodule and must have its own
checkout and PL branch prepared before translation starts.

Compile RU and PL DAT/OU into separate output trees, then package from the primary
checkout using the configured worktree roots. A branch checkout does not create
ignored compiled files or redirect existing Gothic junctions. The packager reads
artifacts and never switches branches. Record both source revisions for a release.

## Standalone Windows installer

Install Inno Setup on the build PC. From the repository root, with compiled DAT
and OU in both worktrees, run:

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m Tools.Build.build_installer --version 0.1.0
```

The script uses `Gothic` and `.worktrees/main-pl/Gothic` for RU and PL. Override them
with `--ru-root` and `--pl-root` if the compiled files are elsewhere. The configured
Gothic tree supplies GothicVDFS, compiled common assets, speech and videos.
Override it with `--gothic-root`. Use `--iscc` to specify a compiler path.

For installer-only changes, add `--reuse-archives` to use the latest locally
saved set in `Tools/Build/out/standalone/archives`. You can also give it a path
to a `ModVDF` directory containing the common, speech, RU and PL archives. A
successful full build or import saves its archive set for future reuse.

The build writes `Gothic-TheReef-Setup.exe` and its SHA-256 file to
`Tools/Build/out/standalone`. `--version` sets the version inside the installer.
Attach both files to the corresponding GitHub release.

The installer asks for the Gothic 1 root and warns if `System\GothicStarter.exe`
is missing. Choose the game text language and either Russian voice acting or no
voice acting on the last page before installation. The text defaults to Polish
for the Polish wizard and Russian for the Russian or English wizard.
Start The Reef through GothicStarter. Reinstall in the same directory to change
the text or voice selection. The launcher entry references the selected script
archive and includes the speech archive only when voice acting is selected.
The uninstaller preserves saves.

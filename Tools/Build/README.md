# TheReef Steam Workshop Build

Minimal staged pipeline for Gothic Workshop builds.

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

Example preflight against the Steam `_work/data` tree:

```powershell
$scripts = "C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\data\Scripts"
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
    Data/ModVDF/TheReef_ru.mod
    System/TheReef_ru.ini
    System/TheReef_pl.ini
  languages.yaml
  vm/TheReef_ru.vm
```

The `.vm` manifest reads compiled files from the Steam Gothic `_work/data`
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

`TheReef_pl.ini` is currently a Polish launcher option that duplicates the
Russian build and points at the same `TheReef_ru.mod`. Replace its text/content
bindings later when Polish localization exists.

# TheReef Steam Workshop Build

Minimal staged pipeline for Gothic Workshop builds.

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

The Workshop item is published with `--modinilanguages`, even while it has only
one language. The launcher reads `languages.yaml`:

```yaml
russian: TheReef_ru.ini
```

Add more language-specific `.ini` files and `.mod` archives later, then extend
the mapping with Steam API language codes, for example:

```yaml
russian: TheReef_ru.ini
english: TheReef_en.ini
```

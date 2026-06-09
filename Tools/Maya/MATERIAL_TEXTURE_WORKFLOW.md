# Maya Material Normalization Workflow

`normalize_scene_materials.py` is the single Maya entry point for repairing
Gothic materials and texture nodes in the current scene.

It replaces the old `link_material_textures.py` and
`merge_material_duplicates.py` scripts.

## Why This Is Needed

Maya adds numeric suffixes when materials and file nodes are recreated:

```text
OWODFLGRASSMIMATERIAL
OWODFLGRASSMI13MATERIAL

OwOdFlGrassMi
OwOdFlGrassMi13
```

The resulting `.3ds` can still reference the correct TGA, but Spacer receives
the wrong material name. It then cannot reuse the matching material-library
settings, which can result in the default stone sound or other wrong material
properties.

## Running The Script

1. Open `normalize_scene_materials.py` in Maya Script Editor.
2. Keep `PREVIEW_ONLY = True` and execute the script.
3. Review the `MERGE`, `RENAME`, `RELINK`, `CLEANUP`, and `SKIPPED` lines.
4. Change `PREVIEW_ONLY = False` and execute it again.
5. Inspect the scene and save it manually.

Apply mode is wrapped in one Maya undo chunk. The script never saves the scene.

If the repository is not under `~/Projects/TheReef`, set the
`THEREEF_MAYA_TOOLS` environment variable to the repository's `Tools/Maya`
folder. This is only needed when Maya Script Editor executes the file without
providing `__file__`.

## Source Of Truth

The script indexes:

- `.tga` files under the installed Gothic `_work/DATA/TEXTURES`
- `.pml` material libraries under `_work/Tools/data`
- `.3ds` files under `_work/DATA/MESHES` for legacy mesh-slot lookup

Texture filename matching is case-insensitive, but the original filename case
is retained for Maya node names and paths.

Animated textures such as `Fire_Complete_A0.tga` and
`Fire_Complete_A1.tga` are treated as one `Fire_Complete` sequence.

## Canonical Material Names

The diffuse TGA is the primary identity of a scene material.

The canonical name is selected in this order:

1. Preserve the current name when it is an exact PML material-to-texture match.
2. Remove Maya artifacts such as `pasted__`, `_fileMaterial`, and numbered
   endings such as `13MATERIAL`, then preserve the cleaned name if it matches
   PML.
3. Prefer a PML material whose name exactly matches the TGA basename.
4. Use the only PML material mapped to the TGA when that mapping is unique.
5. Use the TGA basename when no PML material exists.

The script does not guess when several distinct PML materials use the same TGA.
For example, scrolling variants such as `RFODSEASHOREFOAM_FWD` and
`RFODSEASHOREFOAM_BWD` remain separate unless the current material name already
identifies the intended variant.

Intentional semantic exceptions are listed in `MATERIAL_NAME_OVERRIDES`. For
example, `RfOdWaForests` reuses `OW_W_PORTALFORESTS.TGA` for distant tree
trunks, but remains a regular material and must not inherit the portal material
name.

## Merge And Cleanup

Materials that resolve to the same canonical name are merged:

- all shading-engine assignments, including face assignments, move to one
  material;
- the surviving material receives the exact canonical name;
- materials sharing the same TGA reuse one file node;
- missing file nodes and `place2dTexture` nodes are created only when needed;
- obsolete file and placement nodes are deleted only after they have no
  remaining downstream connections.

The script does not run Maya's global `deleteUnusedNodes` command.

Referenced and namespaced materials, unsupported shaders, unresolved textures,
ambiguous paths, and ambiguous PML mappings are reported and skipped.

## Verification

Run the pure name-resolution tests:

```powershell
& 'C:\Program Files\Autodesk\Maya2026\bin\mayapy.exe' -m unittest Tools.Maya.test_material_name_utils
```

Run the temporary Maya-scene integration test:

```powershell
& 'C:\Program Files\Autodesk\Maya2026\bin\mayapy.exe' -m unittest Tools.Maya.test_normalize_scene_materials_maya
```

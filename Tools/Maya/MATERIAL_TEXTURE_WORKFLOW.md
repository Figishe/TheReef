# Maya Material Texture Workflow

This folder contains helper scripts for Maya workflow

## Scripts

- `link_material_textures.py` scans Gothic texture sources and connects matching
  `.tga` files to Maya materials
- `merge_material_duplicates.py` reassigns faces from obvious duplicate Maya
  materials back to an existing base material, then deletes
  unused nodes

**Scripts can be opened via Maya Script Editor.**

When Script Editor executes a file, Maya runs the text as console code and does
not provide a reliable `__file__`. Because of that, the main scripts try to
import `material_name_utils.py`, but also include fallback copies of the small
helper functions they need.

## Texture Linking Order

`link_material_textures.py` resolves a Maya material to a texture key:

1. Scan `.tga` files under `Gothic/_work/DATA/TEXTURES`
2. Scan Gothic material library `.PML` files under `Gothic/_work/Tools/data`
3. Index `.3ds` mesh names under `Gothic/_work/DATA/MESHES`
4. For each Maya material, build candidate material keys.
5. Prefer a `PML` material-name-to-texture mapping when one exists.
6. If the material looks like a mesh material slot, parse only that
   matching `.3ds` file to find the material slot's texture filename. Example: `OW_LOB_TREE_V9_1` implies `OW_LOB_TREE_V9.3DS`
7. Fall back to direct material-name-to-`.tga` matching.

## Name Cleanup Rules

Material names are normalized before lookup:

- Case is ignored.
- `pasted__` prefixes are removed.
- Maya file-material artifacts such as `OwOdFlGrassMi_fileMaterial` and
  `OwOdFlGrassMi_file3Material` become `OwOdFlGrassMi`.
- Duplicate suffixes like `OW_LOB_TREE_V9_1` produce two candidates:
  `ow_lob_tree_v9_1` first, then `ow_lob_tree_v9`.
- Water animation/material variants are aliased to `owodwat`:
  `owodwatstand`, `owodwatstop`, `owodwatfast`, `owodwatsea`.

## Why PML And 3DS Are Both Used

Spacer material libraries (`.PML`) are the cheapest and clearest source for many
bindings, such as:

```text
OWODFLGRASSMI4 -> OWODFLGRASSMI.TGA
MOWOBARK03 -> MOWOBARK03.TGA
MOWOTREETOP01 -> MOWOTREETOP01.TGA
```

However, mesh-local material slot names are not always present in `PML`. For
example, `OW_LOB_TREE_V9.3DS` contains local material slots like:

```text
OW_LOB_TREE_V9_1 -> MOWOTREETOP01.TGA
OW_LOB_TREE_V9_2 -> MOWOBARK03.TGA
```

That slot-to-texture relationship lives inside the `.3ds` file, so the linker
uses lazy `.3ds` parsing only for these cases.

## Duplicate Merge Behavior

`merge_material_duplicates.py` uses the same cleanup rules to find a base
material:

- `pasted__OWODFLGRASSMI` can merge into `OWODFLGRASSMI`.
- `OwOdFlGrassMi_fileMaterial` can merge into `OwOdFlGrassMi`.
- `OW_LOB_TREE_V9_1` can merge into `OW_LOB_TREE_V9` if that base material exists.

## Verification

Tests could be run with Maya Python:

```powershell
& 'C:\Program Files\Autodesk\Maya2026\bin\mayapy.exe' -m unittest Tools.Maya.test_material_name_utils
```
# Maya Plain Duplicate Material Suffix Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Resolve a Maya material such as `OWODFLTRGRASSLIDA1` through the existing `OWODFLTRGRASSLIDA` texture when the exact suffixed texture does not exist.

**Architecture:** Extend the shared ordered texture-key candidates with the existing plain-number duplicate base. Keep the complete material key first, so genuine digit-ending textures and PML entries retain priority, and let the existing scene analyzer perform canonical naming and file-node creation unchanged.

**Tech Stack:** Python 3, `unittest`, Maya 2026 standalone Python (`mayapy`), `maya.cmds`.

---

### Task 1: Add exact-first plain-number fallback

**Files:**
- Modify: `Tools/Maya/test_material_name_utils.py`
- Modify: `Tools/Maya/test_normalize_scene_materials_maya.py`
- Modify: `Tools/Maya/material_name_utils.py`

- [ ] **Step 1: Write the failing utility test**

Add this test to `MaterialNameUtilsTests`:

```python
def test_texture_keys_try_plain_duplicate_suffix_after_exact_name(self):
    self.assertEqual(
        material_texture_keys("OWODFLTRGRASSLIDA1"),
        ["owodfltrgrasslida1", "owodfltrgrasslida"],
    )
```

- [ ] **Step 2: Run the utility regression test and verify RED**

Run:

```powershell
python -m unittest Tools.Maya.test_material_name_utils.MaterialNameUtilsTests.test_texture_keys_try_plain_duplicate_suffix_after_exact_name
```

Expected: FAIL because only `owodfltrgrasslida1` is returned.

- [ ] **Step 3: Write the failing Maya integration test**

Add a test that creates `OwOdFlTrGrassLiDa.tga`, creates an untextured Lambert named `OWODFLTRGRASSLIDA1`, runs apply mode, and asserts that the canonical material has one connected file node whose `fileTextureName` is that TGA path:

```python
def test_plain_numbered_duplicate_uses_unsuffixed_texture(self):
    texture_path = self.texture_folder / "OwOdFlTrGrassLiDa.tga"
    texture_path.write_bytes(b"")
    material = cmds.shadingNode(
        "lambert", asShader=True, name="OWODFLTRGRASSLIDA1"
    )
    engine = cmds.sets(
        renderable=True,
        noSurfaceShader=True,
        empty=True,
        name=material + "SG",
    )
    cmds.connectAttr(material + ".outColor", engine + ".surfaceShader")

    normalize_scene_materials.run(preview=False)

    canonical_material = "OwOdFlTrGrassLiDa"
    connected_files = cmds.listConnections(
        canonical_material + ".color",
        source=True,
        destination=False,
        type="file",
    )
    self.assertEqual(len(connected_files), 1)
    self.assertEqual(
        os.path.normcase(cmds.getAttr(connected_files[0] + ".fileTextureName")),
        os.path.normcase(str(texture_path)),
    )
```

- [ ] **Step 4: Implement the minimal ordered candidate fallback**

In `material_texture_keys`, append the normalized `duplicate_base_name` result after the exact and underscore candidates, deduplicating it as the function already does:

```python
plain_duplicate = duplicate_base_name(material_name)
plain_duplicate_key = (
    normalize_texture_key(plain_duplicate) if plain_duplicate else None
)
if plain_duplicate_key and plain_duplicate_key not in keys:
    keys.append(plain_duplicate_key)
```

The existing `duplicate_base_name` protection for `_V9` prevents version suffixes from being treated as Maya duplicates.

- [ ] **Step 5: Run focused and full verification**

Run:

```powershell
python -m unittest Tools.Maya.test_material_name_utils
& 'C:\Program Files\Autodesk\Maya2026\bin\mayapy.exe' -m unittest Tools.Maya.test_normalize_scene_materials_maya
git diff --check -- Tools/Maya/material_name_utils.py Tools/Maya/test_material_name_utils.py Tools/Maya/test_normalize_scene_materials_maya.py
```

Expected: both unittest suites report `OK`; `git diff --check` exits 0 without output.

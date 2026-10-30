# Maya 3DS Export via Blender

`blender_proxy_3ds_exporter.py` adds the `3DS via Blender` file translator to
Maya. It exports the Maya scene to a temporary FBX file and launches Blender in
background mode to convert that file to 3DS.

Tested with:

- Maya 2026 and 2027
- Blender 5.1 installed through Steam

## Requirements

1. Install Blender 5.1 through Steam.
2. In Blender, open `Edit > Preferences > Get Extensions` and install and enable
   `Autodesk 3D Studio (.3ds)`.
3. Make sure Maya's `fbxmaya` plug-in is loaded.

The exporter locates Steam Blender automatically on Windows and macOS. On Linux,
the `blender` executable must be available in `PATH`.

The Maya-to-3DS centimeter conversion is applied explicitly by the conversion
script and does not depend on Blender's saved scene unit settings.

## Installation in Maya

1. Open `Windows > Settings/Preferences > Plug-in Manager`.
2. Click `Browse` and select `blender_proxy_3ds_exporter.py` from this folder.
3. Enable `Loaded` and, if desired, `Auto load`.

Reload the plug-in after updating either script.

## Export

1. Use `File > Export All` or `File > Export Selection`.
2. Select `3DS via Blender` as the file type.
3. Choose the output `.3ds` file and export.

`Local space` is available only with `Export Selection`. Select exactly one root
transform; multiple meshes may be grouped below it. Without this option, object
placement is exported in world space.

Progress, timings, and Blender errors are printed in Maya's Script Editor.

## Gothic compiled meshes

When exporting into a path containing a `MESHES` directory, the Blender script
also removes the corresponding stale compiled output so Gothic can rebuild it:

- a level export removes the matching 3DS file from the root `MESHES` directory;
- other mesh exports remove the matching `_compiled/*.MRM` file.

No compiled files are removed when the destination is outside a Gothic
`MESHES` directory.

## Morph mesh export via Blender / Kerrax

`blender_proxy_morphmesh_exporter.py` adds `Morph mesh via Blender` to Maya.
It exports one animated blendshape mesh through FBX 2014 binary and runs
`blender_fbx_2_morphmesh.py` in background mode. No Blender or Kerrax dialog
needs to be opened. Keep both Python files in the same directory.

This converter requires **Blender 2.78 with the original KrxImpExp add-on**,
separately from the Steam Blender used for 3DS. The default executable is
`C:\Program Files\Blender Foundation\Blender\blender.exe`. Override it with
the `THEREEF_MORPH_BLENDER` environment variable before starting Maya.

1. Load `blender_proxy_morphmesh_exporter.py` through Maya's Plug-in Manager.
2. Select one polygon mesh with animated blend shapes.
3. Set the playback range (inclusive, integer frames) and scene FPS.
4. Use **Export Selection > Morph mesh via Blender** and choose `NAME.mms`.
5. Set the animation name (default `S_NORMAL`) and Loop option (default enabled).

Enable **Local space (rotate pivot)** to export relative to the selected root's
local rotate pivot. This removes the root's world placement, rotation and scale,
including inherited transforms, just like the 3DS local-space exporter. Select
one root transform (a mesh or a group containing the single mesh). That pivot
becomes the visual's origin; animation targets use the same conversion. The
source scene is not moved or modified. Local space requires Export Selection.
With Local space disabled (the default), world placement/rotation/scale are baked.

In Maya's general export options, enable **Include these inputs > History**
and **Channels**. With History disabled, Maya temporarily disconnects the
blendShape before calling the translator. For scripted exports, pass
`constructionHistory=True, channels=True` to `cmds.file` explicitly.

The exporter writes `NAME.ASC`, `NAME_ANIM.ASC` and `NAME.MMS`. The reference
mesh is the evaluated first frame of the playback range, not the neutral Basis.
The trio is generated in a unique temporary directory and copied to the
destination only after successful conversion. Existing files with these names
are replaced, including any hand-edited MMS. Export All also works if the scene
contains exactly one mesh. Integer FPS must divide 4800 (e.g. 24/25/30/60).

### Axes and limitations

FBX imports Maya's axes and units into Blender's Z-up world coordinates. Kerrax
normally discards object transforms for morph meshes, which can lose the FBX
axis rotation. This converter bakes the imported world matrix into **every shape
key** and sets the object matrix to identity before exporting either ASC. The
same conversion applies to the reference mesh and every animation frame; output
units are centimeters. No arbitrary extra 90-degree correction is applied.
Local space additionally maps these coordinates into the selected Maya root's
frame and subtracts its local rotate pivot, retaining the ASC axis convention.

Animated object/parent transforms, mirrored/singular transforms, skinning and
Blender modifiers are rejected. Use one mesh with fixed topology and baked
blendshape animation. Multiple clips require separate exports/names and manual
combination of MMS entries. The converter uses Kerrax's internal saver API and
intentionally checks for Blender 2.78; newer Kerrax ports require a separate
compatibility check.

Compiled MMB files are not deleted. For the first Spacer check, use a fresh
visual name (or remove its stale compiled MMB manually), assign the MMS to a
`zCVobAnimate`, and start with identity rotation. Old wave instances already
rotated by 90 degrees need their compensating rotation reset for the new export.

### Verification

The existing `COAST_WAVE.fbx` was converted with Blender 2.78/Kerrax and also
imported into Maya 2026 and exported through the new file translator. Both paths
produced 120 animation frames, 192 vertices per frame and both texture names.
ASC coordinates differed from evaluated FBX world geometry by at most 0.004 cm;
the extra Maya round trip differed by at most 0.002 cm. This verifies the export
path and axis/scale baking, not compilation or visual orientation in ZenGin.

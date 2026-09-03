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

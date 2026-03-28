import bpy
import os

FBX_PATH = r"C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\DATA\MESHES\TheReef\Level\ReefCoast.fbx"
OUT_3DS   = r"C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\DATA\MESHES\TheReef\Level\ReefCoast.3ds"
SPACER_3DS   = r"C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\DATA\MESHES\REEFCOAST.3ds"

if not os.path.isfile(FBX_PATH):
    raise FileNotFoundError(FBX_PATH)

bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

for block in bpy.data.meshes:
    bpy.data.meshes.remove(block)

for block in bpy.data.materials:
    bpy.data.materials.remove(block)

for block in bpy.data.textures:
    bpy.data.textures.remove(block)

for block in bpy.data.images:
    bpy.data.images.remove(block)

bpy.ops.import_scene.fbx(filepath=FBX_PATH)

imported = [obj for obj in bpy.data.objects]

if not imported:
    raise RuntimeError("FBX imported, but no new objects presented")

bpy.ops.object.select_all(action='DESELECT')
for obj in imported:
    obj.select_set(True)

bpy.context.view_layer.objects.active = imported[0]

bpy.ops.export_scene.max3ds(
    filepath=OUT_3DS,
    use_selection=True,
    axis_forward='Y',
    axis_up='Z',
    use_scene_unit=True,
    use_images=False,
)

if os.path.isfile(SPACER_3DS):
    try:
        os.remove(SPACER_3DS)
        print(f"Removed old spacer file: {OUT_3DS}")
    except Exception as e:
        raise RuntimeError(f"Failed to remove old spacer file: {e}")

print(f"Done: {OUT_3DS}")
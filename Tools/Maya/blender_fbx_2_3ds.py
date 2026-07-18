import bpy
import sys
import os
from pathlib import Path

argv = sys.argv
if "--" not in argv:
    sys.exit(1)

args = argv[argv.index("--") + 1:]
if len(args) < 2:
    sys.exit(1)

FBX_PATH = args[0]
OUT_3DS = os.path.normpath(args[1])
COORDINATE_SPACE = args[2].lower() if len(args) >= 3 else "world"

if COORDINATE_SPACE not in {"local", "world"}:
    raise ValueError(f"Unknown coordinate space: {COORDINATE_SPACE}")

# Maya FBX files are imported as centimeter scenes with a 0.01 object scale.
# Local-space 3DS export omits the object matrix (and that unit conversion),
# while use_scene_unit adds the centimeter multiplier back. Compensate only
# in local space; world space already gets the 0.01 from the object matrix.
UNIT_SCALE_FACTOR = 0.01 if COORDINATE_SPACE == "local" else 1.0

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
    scale_factor=UNIT_SCALE_FACTOR,
    use_apply_transform=(COORDINATE_SPACE == "world"),
    use_images=False,
)

out_p = Path(OUT_3DS)
parts_upper = [p.upper() for p in out_p.parts]

if 'MESHES' in parts_upper:
    print(f"Gothic folder detected, attempting to remove old compiled mesh")
    meshes_index = parts_upper.index('MESHES')
    meshes_dir = Path(*out_p.parts[:meshes_index+1])
    
    if 'LEVEL' in parts_upper:
        spacer_3ds = meshes_dir / f"{out_p.stem.upper()}.3ds"
        if spacer_3ds.is_file():
            print(f"Level ZEN compiled mesh found: {spacer_3ds}, removing...")
            try:
                spacer_3ds.unlink()
                print(f"Removed spacer mesh: {spacer_3ds}")
            except Exception as e:
                raise RuntimeError(f"Failed to remove spacer mesh: {e}")
        else:
            print(f"Level ZEN compiled mesh {spacer_3ds} not found, skip deletion")
    else:
        compiled_mrm = meshes_dir / "_compiled" / f"{out_p.stem.upper()}.MRM"
        if compiled_mrm.is_file():
            print(f"MRM compiled mesh found: {compiled_mrm}, removing...")
            try:
                compiled_mrm.unlink()
                print(f"Removed compiled mesh: {compiled_mrm}")
            except Exception as e:
                raise RuntimeError(f"Failed to remove compiled mesh: {e}")
        else:
            print(f"MRM compiled mesh {compiled_mrm} not found, skip deletion")
else:
    print(f"Not a gothic folder, skip searching for compiled meshes")

print(f"Done ({COORDINATE_SPACE} space): {OUT_3DS}")

import bpy
import sys
import os
import time
from pathlib import Path

conversion_started_at = time.perf_counter()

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


def install_fast_3ds_triangle_extractor():
    """Avoid the upstream per-triangle scan of every material slot."""
    try:
        from bl_ext.blender_org.autodesk_3ds_format import export_3ds
    except ImportError as exc:
        print(f"[3DS exporter optimization] Runtime patch unavailable: {exc}")
        return None

    required_helpers = (
        "get_uv_image",
        "tri_wrapper",
        "uv_key",
    )
    missing_helpers = [
        name for name in required_helpers if not hasattr(export_3ds, name)
    ]
    if missing_helpers:
        print(
            "[3DS exporter optimization] Runtime patch skipped; "
            f"extension API changed: {', '.join(missing_helpers)}"
        )
        return None

    stats = {
        "meshes": 0,
        "triangles": 0,
        "material_lookups_avoided": 0,
        "extraction_seconds": 0.0,
    }

    def extract_triangles(mesh):
        started_at = time.perf_counter()
        mesh.calc_loop_triangles()
        polygroup, _ = mesh.calc_smooth_groups(use_bitflags=True)

        tri_list = []
        do_uv = bool(mesh.uv_layers)
        uv_data = mesh.uv_layers.active.data if do_uv else None

        # The Blender 5.1 extension scans every material slot for every
        # triangle, although only the final lookup result survives. Resolve it
        # once per mesh to preserve current output while making this pass
        # linear in the triangle count.
        image_name = None
        material_count = len(mesh.materials)
        if uv_data is not None and material_count:
            image = export_3ds.get_uv_image(mesh.materials[material_count - 1])
            if image is not None:
                image_name = image.name

        for face in mesh.loop_triangles:
            v1, v2, v3 = face.vertices

            if do_uv:
                uv1, uv2, uv3 = [
                    uv_data[loop_index].uv for loop_index in face.loops
                ]

            a_b = mesh.edges[mesh.loops[face.loops[0]].edge_index]
            b_c = mesh.edges[mesh.loops[face.loops[1]].edge_index]
            c_a = mesh.edges[mesh.loops[face.loops[2]].edge_index]

            if v3 == 0:
                v1, v2, v3 = v3, v1, v2
                a_b, b_c, c_a = c_a, a_b, b_c
                if do_uv:
                    uv1, uv2, uv3 = uv3, uv1, uv2

            face_flag = 0
            if c_a.use_edge_sharp:
                face_flag |= 0x1
            if b_c.use_edge_sharp:
                face_flag |= 0x2
            if a_b.use_edge_sharp:
                face_flag |= 0x4

            triangle = export_3ds.tri_wrapper(
                (v1, v2, v3),
                face.material_index,
                image_name,
            )
            if do_uv:
                triangle.faceuvs = (
                    export_3ds.uv_key(uv1),
                    export_3ds.uv_key(uv2),
                    export_3ds.uv_key(uv3),
                )
            triangle.flag = face_flag
            triangle.group = (
                polygroup[face.polygon_index] if face.use_smooth else 0
            )
            tri_list.append(triangle)

        triangle_count = len(tri_list)
        stats["meshes"] += 1
        stats["triangles"] += triangle_count
        if do_uv and material_count:
            stats["material_lookups_avoided"] += (
                triangle_count * material_count - 1
            )
        stats["extraction_seconds"] += time.perf_counter() - started_at
        return tri_list

    export_3ds.extract_triangles = extract_triangles
    print("[3DS exporter optimization] Runtime triangle patch enabled")
    return stats


# The Maya proxy pre-rebases local-space exports around the selected root's
# local rotate pivot. Both modes can therefore bake the FBX object matrix:
# world keeps scene placement, while local contains only the inverse pivot plus
# the Maya-to-Blender axis/unit conversion. Maya FBX imports carry a 0.01 unit
# scale, so compensate explicitly instead of depending on Blender's saved scene
# unit settings. Baking avoids a rotated 3DS matrix.
UNIT_SCALE_FACTOR = 100.0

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

import_started_at = time.perf_counter()
bpy.ops.import_scene.fbx(
    filepath=FBX_PATH,
    use_anim=False,
    use_image_search=False,
    use_custom_props=False,
)
print(
    f"[3DS exporter timing] Blender FBX import: "
    f"{time.perf_counter() - import_started_at:.3f} s"
)

imported = [obj for obj in bpy.data.objects]

if not imported:
    raise RuntimeError("FBX imported, but no new objects presented")

bpy.ops.object.select_all(action='DESELECT')
for obj in imported:
    obj.select_set(True)

bpy.context.view_layer.objects.active = imported[0]

optimization_stats = install_fast_3ds_triangle_extractor()

export_started_at = time.perf_counter()
bpy.ops.export_scene.max3ds(
    filepath=OUT_3DS,
    use_selection=True,
    object_filter={'MESH'},
    axis_forward='Y',
    axis_up='Z',
    use_scene_unit=False,
    scale_factor=UNIT_SCALE_FACTOR,
    use_apply_transform=True,
    use_images=False,
    use_keyframes=False,
    use_hierarchy=False,
)
print(
    f"[3DS exporter timing] Blender 3DS export: "
    f"{time.perf_counter() - export_started_at:.3f} s"
)
if optimization_stats is not None:
    print(
        "[3DS exporter optimization] Triangle extraction total: "
        f"{optimization_stats['meshes']} meshes, "
        f"{optimization_stats['triangles']} triangles, "
        f"{optimization_stats['material_lookups_avoided']} material lookups avoided, "
        f"{optimization_stats['extraction_seconds']:.3f} s"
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
print(
    f"[3DS exporter timing] Blender conversion total: "
    f"{time.perf_counter() - conversion_started_at:.3f} s"
)

"""Background converter for Blender 2.78 + the original Kerrax add-on.

Usage: blender -b --factory-startup --python-exit-code 1 -P this.py -- job.json
Keep this file compatible with Blender's Python 3.5.
"""
import json
import os
import re
import sys
import traceback

import bpy
from mathutils import Matrix, Vector


def convert(job):
    if bpy.app.version[:2] != (2, 78):
        raise RuntimeError("Use Blender 2.78 with KrxImpExp, not Steam Blender.")
    from KrxImpExp import KrxAscExp as asc

    start, end = int(job['start']), int(job['end'])
    fps = int(job['fps'])
    if start >= end or fps <= 0 or 4800 % fps:
        raise ValueError("Need at least two frames and an integer FPS dividing 4800.")
    stem = os.path.splitext(os.path.basename(job['output']))[0]
    name = job.get('animation', 'S_NORMAL')
    if not all(re.match(r'^[A-Za-z0-9_]+$', s) for s in (stem, name)):
        raise ValueError("Output basename and animation name must use ASCII letters/digits/_.")

    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    bpy.ops.import_scene.fbx(filepath=job['fbx'], use_anim=True,
                             anim_offset=0.0, use_image_search=False)
    scene = bpy.context.scene
    imported_fps = scene.render.fps / scene.render.fps_base
    if abs(imported_fps - fps) > 0.001:
        raise RuntimeError("FBX FPS {} differs from requested {}".format(imported_fps, fps))
    meshes = [o for o in scene.objects if o.type == 'MESH']
    if len(meshes) != 1:
        raise RuntimeError("Export exactly one mesh; FBX contains {}.".format(len(meshes)))
    obj = meshes[0]
    keys = obj.data.shape_keys
    if keys is None or len(keys.key_blocks) < 2:
        raise RuntimeError("FBX contains no blend shapes.")
    if not keys.animation_data or not keys.animation_data.action:
        raise RuntimeError("FBX contains no active shape-key animation.")
    if obj.modifiers:
        raise RuntimeError("Skin/modifiers are unsupported; export a blendshape-only mesh.")

    # Kerrax morph output ignores object transforms. Bake the FBX axis/unit
    # conversion into EVERY shape, once. Blender world is Z-up (ASC convention).
    # World mode retains placement; local mode rebases around the Maya pivot.
    scene.frame_set(start)
    matrix = obj.matrix_world.copy()
    for frame in range(start, end + 1):
        scene.frame_set(frame)
        if any(abs(obj.matrix_world[r][c] - matrix[r][c]) > 1e-6
               for r in range(4) for c in range(4)):
            raise RuntimeError("Animated object/parent transforms are unsupported.")
    if matrix.to_3x3().determinant() <= 0:
        raise RuntimeError("Mirrored or singular transforms are unsupported; fix in Maya.")
    local = job.get('localFrame')
    if local:
        # Maya x/y/z -> Blender x/-z/y, with explicit scene units -> meters.
        # Conjugate the Maya world-to-pivot transform into Blender coordinates.
        units = local['metersPerUnit']
        coordinates = Matrix(((units, 0, 0, 0), (0, 0, -units, 0),
                              (0, units, 0, 0), (0, 0, 0, 1)))
        if local.get('upAxis', 'y') == 'z':
            coordinates = Matrix(((units, 0, 0, 0), (0, units, 0, 0),
                                  (0, 0, units, 0), (0, 0, 0, 1)))
        values = local['matrix']
        world = Matrix([values[i:i + 4] for i in range(0, 16, 4)]).transposed()
        if abs(world.to_3x3().determinant()) < 1e-12:
            raise RuntimeError('Selected local root has a singular matrix.')
        pivot_offset = Matrix.Translation(-Vector(local['pivot']))
        matrix = coordinates * pivot_offset * world.inverted() * coordinates.inverted() * matrix
    for key in keys.key_blocks:
        for vertex in key.data:
            vertex.co = matrix * vertex.co
    obj.parent = None
    obj.animation_data_clear()
    obj.matrix_world = Matrix.Identity(4)
    for other in list(scene.objects):
        if other != obj:
            scene.objects.unlink(other)
    obj.name = 'zm_Morph'
    obj.data.name = 'zm_Morph'
    scene.objects.active = obj
    obj.select = True
    scene.frame_start, scene.frame_end = start, end
    scene.render.fps, scene.render.fps_base = fps, 1.0
    scene.frame_set(start)
    scene.update()

    hierarchy = asc.AnalyzeScene().GetModelHierarchyByPrefix('')
    if hierarchy is None or hierarchy.GetModelType() != 3:
        raise RuntimeError("Kerrax did not recognize a single morph mesh.")
    timing = asc.NewTimeTransform()
    for suffix in ('File', 'Scene'):
        getattr(timing, 'SetStartFrameIn' + suffix)(start)
        getattr(timing, 'SetEndFrameIn' + suffix)(end)
    space = asc.NewSpaceTransform()
    space.SetFileUnitsPerSystemUnit(100.0)  # FBX meters -> Gothic centimeters
    # Avoid all Kerrax UI entry points, including its external dialog executable.
    asc.show_progress_bar = lambda *args: None
    base = os.path.join(os.path.dirname(job['output']), stem)
    for path, animated in ((base + '.ASC', False), (base + '_ANIM.ASC', True)):
        asc.NewASCFileSaver().WriteASCFile(
            path, hierarchy, ['zm_Morph'], animated, timing, space)
        if not os.path.isfile(path) or os.path.getsize(path) == 0:
            raise RuntimeError("Kerrax failed to write " + path)
    flags = 'L' if job.get('loop', True) else ''
    with open(base + '.MMS', 'w', encoding='ascii') as output:
        output.write('morphMesh ("{0}")\n{{\n\tmorphRef ("{0}.ASC")\n'
                     '\tmorphAni ("{1}" 1 0.1 -1 0.1 {2} "{0}_ANIM.ASC" '
                     '{3} {4} SPD:{5})\n}}\n'.format(stem, name, flags, start, end, fps))
    print("Morph mesh exported: {} ({}..{}, {} FPS)".format(base, start, end, fps))


if __name__ == '__main__':
    try:
        with open(sys.argv[sys.argv.index('--') + 1], encoding='utf-8-sig') as source:
            convert(json.load(source))
    except Exception:
        traceback.print_exc(file=sys.stdout)
        sys.stdout.flush()
        raise

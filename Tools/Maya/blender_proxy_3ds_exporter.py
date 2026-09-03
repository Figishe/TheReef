import maya.OpenMaya as om
import maya.OpenMayaMPx as ompx
import maya.cmds as cmds
import maya.mel as mel
import subprocess
import os
import tempfile
import sys
import time

OPTIONS_SCRIPT_NAME = "blender3dsExportOptions"
DEFAULT_OPTIONS = "localSpace=0"

OPTIONS_SCRIPT = r'''
global proc int blender3dsExportOptions(
    string $parent,
    string $action,
    string $initialSettings,
    string $resultCallback)
{
    if ($action == "post")
    {
        setParent $parent;
        columnLayout -adjustableColumn true blender3dsExportOptionsColumn;
        checkBox -label "Local space" -value 0 blender3dsLocalSpace;

        string $options[];
        string $optionParts[];
        tokenize($initialSettings, ";", $options);

        for ($option in $options)
        {
            tokenize($option, "=", $optionParts);
            if (size($optionParts) == 2 && $optionParts[0] == "localSpace")
            {
                checkBox -edit -value (int($optionParts[1]) != 0) blender3dsLocalSpace;
            }
        }

        return 1;
    }
    else if ($action == "query")
    {
        int $localSpace = `checkBox -query -value blender3dsLocalSpace`;
        string $optionsString = "localSpace=" + $localSpace;
        eval($resultCallback + " \"" + $optionsString + "\"");
        return 1;
    }

    return 0;
}
'''


def parse_export_options(options_string):
    options = {"localSpace": "0"}

    for option in options_string.split(";"):
        name, separator, value = option.partition("=")
        if separator:
            options[name.strip()] = value.strip()

    return options


def selected_root_transforms():
    selected_nodes = cmds.ls(selection=True, long=True, objectsOnly=True) or []
    selected_transforms = []

    for node in selected_nodes:
        if cmds.nodeType(node) == "transform":
            transform = node
        else:
            parents = cmds.listRelatives(node, parent=True, fullPath=True) or []
            if not parents:
                continue
            transform = parents[0]

        if transform not in selected_transforms:
            selected_transforms.append(transform)

    return [
        transform
        for transform in selected_transforms
        if not any(
            transform.startswith(other + "|")
            for other in selected_transforms
            if other != transform
        )
    ]


def export_local_space_fbx(temp_fbx):
    original_selection = cmds.ls(selection=True, long=True) or []
    roots = selected_root_transforms()

    if len(roots) != 1:
        raise RuntimeError(
            "Local space export requires exactly one selected root transform. "
            "Group multiple meshes under one transform before exporting."
        )

    source_root = roots[0]
    local_pivot = cmds.xform(
        source_root,
        query=True,
        objectSpace=True,
        rotatePivot=True,
    )
    duplicate_root = None
    export_root = None

    try:
        duplicate_root = cmds.duplicate(
            source_root,
            returnRootsOnly=True,
            renameChildren=True,
        )[0]
        duplicate_root_uuid = cmds.ls(duplicate_root, uuid=True)[0]

        if cmds.listRelatives(duplicate_root, parent=True, fullPath=True):
            duplicate_root = cmds.parent(duplicate_root, world=True)[0]

        # Remove scene placement from the duplicate and offset its contents by
        # the inverse local pivot. The offset is frozen into mesh vertices below
        # because the 3DS format can otherwise retain it in an object track.
        cmds.xform(duplicate_root, objectSpace=True, pivots=(0.0, 0.0, 0.0))
        local_export_matrix = [
            1.0, 0.0, 0.0, 0.0,
            0.0, 1.0, 0.0, 0.0,
            0.0, 0.0, 1.0, 0.0,
            -local_pivot[0], -local_pivot[1], -local_pivot[2], 1.0,
        ]
        cmds.xform(duplicate_root, worldSpace=True, matrix=local_export_matrix)

        mesh_shapes = cmds.listRelatives(
            duplicate_root,
            allDescendents=True,
            fullPath=True,
            type="mesh",
        ) or []
        direct_shapes = cmds.listRelatives(
            duplicate_root,
            shapes=True,
            fullPath=True,
            type="mesh",
        ) or []
        mesh_shapes.extend(direct_shapes)

        mesh_transforms = []
        for shape in mesh_shapes:
            parents = cmds.listRelatives(shape, parent=True, fullPath=True) or []
            if parents and parents[0] not in mesh_transforms:
                mesh_transforms.append(parents[0])

        if not mesh_transforms:
            raise RuntimeError("Local space selection contains no polygon meshes.")

        # Detach deepest meshes first, preserve their evaluated world matrices,
        # then freeze those matrices into vertex positions. This also supports a
        # selected group containing several material-separated mesh transforms.
        mesh_transforms.sort(key=lambda node: node.count("|"), reverse=True)
        baked_meshes = []
        baked_mesh_uuids = []
        for mesh_transform in mesh_transforms:
            baked_mesh_uuids.append(cmds.ls(mesh_transform, uuid=True)[0])
            if cmds.listRelatives(mesh_transform, parent=True, fullPath=True):
                mesh_transform = cmds.parent(mesh_transform, world=True)[0]
            cmds.makeIdentity(
                mesh_transform,
                apply=True,
                translate=True,
                rotate=True,
                scale=True,
                normal=0,
            )
            baked_meshes.append(mesh_transform)

        export_root = cmds.group(empty=True, world=True, name="localSpaceExport")
        for mesh_transform in baked_meshes:
            cmds.parent(mesh_transform, export_root)

        if duplicate_root_uuid in baked_mesh_uuids:
            duplicate_root = None
        elif cmds.objExists(duplicate_root):
            cmds.delete(duplicate_root)
            duplicate_root = None

        cmds.select(export_root, replace=True)
        cmds.file(
            temp_fbx,
            force=True,
            options="v=0;",
            typ="FBX export",
            pr=True,
            es=True,
        )

        om.MGlobal.displayInfo(
            "Prepared local-space FBX around local rotate pivot "
            f"({local_pivot[0]:.6f}, {local_pivot[1]:.6f}, {local_pivot[2]:.6f})"
        )
    finally:
        if export_root and cmds.objExists(export_root):
            cmds.delete(export_root)
        if duplicate_root and cmds.objExists(duplicate_root):
            cmds.delete(duplicate_root)

        existing_selection = [
            node for node in original_selection if cmds.objExists(node)
        ]
        if existing_selection:
            cmds.select(existing_selection, replace=True)
        else:
            cmds.select(clear=True)


class Blender3dsTranslator(ompx.MPxFileTranslator):
    kPluginTranslatorTypeName = "3DS via Blender"

    def __init__(self):
        ompx.MPxFileTranslator.__init__(self)

    def haveWriteMethod(self):
        return True

    def haveReadMethod(self):
        return False

    def filter(self):
        return "*.3ds"

    def defaultExtension(self):
        return "3ds"

    def writer(self, fileObject, optionsString, accessMode):
        total_started_at = time.perf_counter()
        output_path = fileObject.fullName()
        options = parse_export_options(optionsString)
        coordinate_space = "local" if options.get("localSpace") == "1" else "world"
        
        temp_dir = tempfile.gettempdir()
        temp_fbx = os.path.join(temp_dir, "maya_to_blender_temp.fbx")

        is_selection = (accessMode == ompx.MPxFileTranslator.kExportActiveAccessMode)

        try:
            mel.eval("FBXPushSettings;")
            
            mel.eval('FBXProperty "Export|IncludeGrp|Animation" -v 0;')
            mel.eval('FBXProperty "Export|IncludeGrp|CameraGrp|Camera" -v 0;')
            mel.eval('FBXProperty "Export|IncludeGrp|LightGrp|Light" -v 0;')
            # The Blender converter consumes static polygon geometry only.
            # Avoid traversing and serializing Maya history, deformers, and
            # other data that cannot affect the resulting Gothic 3DS file.
            mel.eval("FBXExportIncludeChildren -v true;")
            mel.eval("FBXExportInputConnections -v false;")
            mel.eval("FBXExportConstraints -v false;")
            mel.eval("FBXExportSkins -v false;")
            mel.eval("FBXExportShapes -v false;")
            mel.eval("FBXExportAudio -v false;")

            fbx_started_at = time.perf_counter()
            if coordinate_space == "local":
                if not is_selection:
                    raise RuntimeError(
                        "Local space is available only for Export Selection."
                    )
                export_local_space_fbx(temp_fbx)
            else:
                cmds.file(temp_fbx, force=True, options="v=0;", typ="FBX export", pr=True,
                          es=is_selection, ea=not is_selection)
            om.MGlobal.displayInfo(
                "[3DS exporter timing] Maya FBX preparation/export: "
                f"{time.perf_counter() - fbx_started_at:.3f} s"
            )

            if sys.platform == "win32":
                blender_exe = r"C:\Program Files (x86)\Steam\steamapps\common\Blender\blender.exe"
            elif sys.platform == "darwin":
                blender_exe = os.path.expanduser(
                    "~/Library/Application Support/Steam/steamapps/common/"
                    "Blender/Blender.app/Contents/MacOS/Blender"
                )
            else:
                blender_exe = "blender"
            
            plugin_path = cmds.pluginInfo("blender_proxy_3ds_exporter", query=True, path=True)
            plugin_dir = os.path.dirname(plugin_path)
            blender_script = os.path.join(plugin_dir, "blender_fbx_2_3ds.py")
            
            command = [
                blender_exe, 
                "-b", 
                "-P", blender_script, 
                "--", 
                temp_fbx, 
                output_path,
                coordinate_space
            ]
            
            om.MGlobal.displayInfo(
                f"Launching Blender to convert {output_path} ({coordinate_space} space)..."
            )
            
            blender_started_at = time.perf_counter()
            result = subprocess.run(command, check=True, capture_output=True, text=True)
            om.MGlobal.displayInfo(
                "[3DS exporter timing] Blender process: "
                f"{time.perf_counter() - blender_started_at:.3f} s"
            )
            
            if result.stdout:
                for line in result.stdout.splitlines():
                    if line.strip():  
                        om.MGlobal.displayInfo(f"[Blender] {line.strip()}")
            
            if result.stderr:
                for line in result.stderr.splitlines():
                    if line.strip():
                        om.MGlobal.displayWarning(f"[Blender] {line.strip()}")

            if not os.path.exists(output_path):
                error_msg = f"Blender script failed to create the file.\nCheck Script Editor for Blender logs."
                raise RuntimeError(error_msg)

            om.MGlobal.displayInfo(f"Successfully exported: {output_path}")
            om.MGlobal.displayInfo(
                "[3DS exporter timing] Total: "
                f"{time.perf_counter() - total_started_at:.3f} s"
            )

        except subprocess.CalledProcessError as e:
            om.MGlobal.displayError("Blender process crashed!")
            if e.stdout:
                for line in e.stdout.splitlines():
                    if line.strip(): om.MGlobal.displayInfo(f"[Blender] {line.strip()}")
            if e.stderr:
                for line in e.stderr.splitlines():
                    if line.strip(): om.MGlobal.displayError(f"[Blender ERROR] {line.strip()}")
            raise RuntimeError("Blender process failed. Check Script Editor.")
            
        except Exception as e:
            om.MGlobal.displayError(f"3DS export error: {str(e)}")
            raise
            
        finally:
            mel.eval("FBXPopSettings;")
            
            if os.path.exists(temp_fbx):
                try:
                    os.remove(temp_fbx)
                except OSError:
                    pass

def translatorCreator():
    return ompx.asMPxPtr(Blender3dsTranslator())

def initializePlugin(mobject):
    mplugin = ompx.MFnPlugin(mobject, "Figishe", "1.0", "Any")
    try:
        mel.eval(OPTIONS_SCRIPT)
        mplugin.registerFileTranslator(
                    Blender3dsTranslator.kPluginTranslatorTypeName,
                    None,
                    translatorCreator,
                    OPTIONS_SCRIPT_NAME,
                    DEFAULT_OPTIONS
                )
    except Exception as e:
        sys.stderr.write(f"Failed to register translator: {e}\n")
        raise

def uninitializePlugin(mobject):
    mplugin = ompx.MFnPlugin(mobject)
    try:
        mplugin.deregisterFileTranslator(Blender3dsTranslator.kPluginTranslatorTypeName)
    except Exception as e:
        sys.stderr.write(f"Failed to delete translator registration: {e}\n")
        raise

"""Maya file translator: animated blendshape mesh -> Kerrax ASC pair + MMS."""
import json
import os
import shutil
import subprocess
import tempfile

import maya.OpenMaya as om
import maya.OpenMayaMPx as ompx
import maya.cmds as cmds
import maya.mel as mel

OPTIONS_SCRIPT_NAME = 'blenderMorphExportOptions'
DEFAULT_OPTIONS = 'animation=S_NORMAL;loop=1;localSpace=0'
OPTIONS_SCRIPT = r'''
global proc int blenderMorphExportOptions(string $parent, string $action,
    string $initialSettings, string $resultCallback)
{
    if ($action == "post") {
        setParent $parent;
        columnLayout -adjustableColumn true;
        text -label "Exports playback range; reference mesh = first frame.";
        text -label "Include these inputs: History and Channels must be enabled.";
        textFieldGrp -label "Animation" -text "S_NORMAL" blenderMorphName;
        checkBox -label "Loop" -value 1 blenderMorphLoop;
        checkBox -label "Local space (rotate pivot)" -value 0 blenderMorphLocalSpace;
        string $options[], $parts[];
        tokenize($initialSettings, ";", $options);
        for ($option in $options) {
            tokenize($option, "=", $parts);
            if (size($parts) == 2) {
                if ($parts[0] == "animation")
                    textFieldGrp -edit -text $parts[1] blenderMorphName;
                if ($parts[0] == "loop")
                    checkBox -edit -value (int($parts[1]) != 0) blenderMorphLoop;
                if ($parts[0] == "localSpace")
                    checkBox -edit -value (int($parts[1]) != 0) blenderMorphLocalSpace;
            }
        }
        return 1;
    }
    if ($action == "query") {
        string $name = `textFieldGrp -query -text blenderMorphName`;
        int $loop = `checkBox -query -value blenderMorphLoop`;
        int $localSpace = `checkBox -query -value blenderMorphLocalSpace`;
        string $options = "animation=" + $name + ";loop=" + $loop + ";localSpace=" + $localSpace;
        eval($resultCallback + " \"" + $options + "\"");
        return 1;
    }
    return 0;
}
'''


class BlenderMorphTranslator(ompx.MPxFileTranslator):
    kPluginTranslatorTypeName = 'Morph mesh via Blender'

    def haveWriteMethod(self):
        return True

    def haveReadMethod(self):
        return False

    def filter(self):
        return '*.mms'

    def defaultExtension(self):
        return 'mms'

    def writer(self, fileObject, optionsString, accessMode):
        options = dict(part.split('=', 1) for part in optionsString.split(';') if '=' in part)
        blender = os.environ.get('THEREEF_MORPH_BLENDER',
                                 r'C:\Program Files\Blender Foundation\Blender\blender.exe')
        if not os.path.isfile(blender):
            raise RuntimeError('Set THEREEF_MORPH_BLENDER to Blender 2.78 with Kerrax.')
        if not cmds.pluginInfo('fbxmaya', query=True, loaded=True):
            cmds.loadPlugin('fbxmaya')
        start = cmds.playbackOptions(query=True, minTime=True)
        end = cmds.playbackOptions(query=True, maxTime=True)
        fps = om.MTime(1.0, om.MTime.kSeconds).asUnits(om.MTime.uiUnit())
        if start != int(start) or end != int(end) or start >= end:
            raise RuntimeError('Playback range must contain at least two integer frames.')
        if abs(fps - round(fps)) > 0.001 or 4800 % int(round(fps)):
            raise RuntimeError('Use integer FPS dividing 4800 (for example 24, 25, 30, 60).')
        output = os.path.splitext(fileObject.fullName())[0] + '.MMS'
        selection = accessMode == ompx.MPxFileTranslator.kExportActiveAccessMode
        roots = cmds.ls(selection=True, long=True, objectsOnly=True) if selection else cmds.ls(assemblies=True, long=True)
        shapes = set()
        for root in roots or []:
            if cmds.nodeType(root) == 'mesh':
                shapes.add(root)
            shapes.update(cmds.listRelatives(root, allDescendents=True,
                                            fullPath=True, type='mesh') or [])
        shapes = [s for s in shapes if not cmds.getAttr(s + '.intermediateObject')]
        if len(shapes) != 1:
            raise RuntimeError('Export exactly one polygon mesh with blend shapes.')
        history = cmds.listHistory(shapes[0]) or []
        # Query types directly on the history nodes instead of filtering their
        # names through a second ls() lookup.
        history_types = {cmds.nodeType(node) for node in history}
        if 'blendShape' not in history_types:
            raise RuntimeError('Mesh {} has no blendShape visible during export. '
                               'Enable Include these inputs > History in the export dialog '
                               '(file -constructionHistory true). History types: {}.'.format(
                shapes[0], ', '.join(sorted(history_types))))
        if 'skinCluster' in history_types:
            raise RuntimeError('Skinned meshes are unsupported; use a blendshape-only mesh.')
        old_time = cmds.currentTime(query=True)
        local_frame = None
        if options.get('localSpace', '0') == '1':
            if not selection:
                raise RuntimeError('Local space is available only for Export Selection.')
            transforms = set()
            for node in roots or []:
                transforms.add(node if cmds.nodeType(node) == 'transform' else
                               cmds.listRelatives(node, parent=True, fullPath=True)[0])
            selected_roots = [node for node in transforms if not any(
                node.startswith(other + '|') for other in transforms if other != node)]
            if len(selected_roots) != 1:
                raise RuntimeError('Local space requires exactly one selected root transform.')
            try:
                cmds.currentTime(start, edit=True)
                local_frame = dict(
                    matrix=cmds.xform(selected_roots[0], query=True, worldSpace=True, matrix=True),
                    pivot=cmds.xform(selected_roots[0], query=True, objectSpace=True, rotatePivot=True),
                    upAxis=cmds.upAxis(query=True, axis=True),
                    metersPerUnit=om.MDistance(1.0, om.MDistance.uiUnit()).asMeters())
            finally:
                cmds.currentTime(old_time, edit=True)
        with tempfile.TemporaryDirectory(prefix='thereef_morph_') as temporary:
            fbx = os.path.join(temporary, 'source.fbx')
            staged = os.path.join(temporary, os.path.basename(output))
            mel.eval('FBXPushSettings;')
            try:
                mel.eval('FBXResetExport;')
                for command in (
                    'FBXExportFileVersion -v "FBX201400"',
                    'FBXExportInAscii -v false',
                    'FBXExportShapes -v true',
                    'FBXExportSkins -v false',
                    'FBXExportBakeComplexAnimation -v true',
                    'FBXExportBakeResampleAnimation -v true',
                    'FBXExportBakeComplexStart -v {}'.format(int(start)),
                    'FBXExportBakeComplexEnd -v {}'.format(int(end)),
                    'FBXExportBakeComplexStep -v 1',
                    'FBXExportCameras -v false',
                    'FBXExportLights -v false',
                    'FBXExportInputConnections -v true',
                    'FBXExportIncludeChildren -v true',
                ):
                    mel.eval(command + ';')
                cmds.file(fbx, force=True, options='v=0;', typ='FBX export',
                          pr=True, es=selection, ea=not selection)
            finally:
                mel.eval('FBXPopSettings;')
                cmds.currentTime(old_time, edit=True)
            job = dict(fbx=fbx, output=staged, start=int(start), end=int(end),
                       fps=int(round(fps)), animation=options.get('animation', 'S_NORMAL'),
                       loop=options.get('loop', '1') == '1', localFrame=local_frame)
            job_path = os.path.join(temporary, 'job.json')
            with open(job_path, 'w', encoding='utf-8') as target:
                json.dump(job, target)
            plugin = cmds.pluginInfo('blender_proxy_morphmesh_exporter', query=True, path=True)
            script = os.path.join(os.path.dirname(plugin), 'blender_fbx_2_morphmesh.py')
            result = subprocess.run(
                [blender, '-b', '--factory-startup', '--python-exit-code', '1',
                 '-P', script, '--', job_path], capture_output=True, text=True,
                errors='replace', creationflags=getattr(subprocess, 'CREATE_NO_WINDOW', 0))
            for stream in (result.stdout, result.stderr):
                for line in stream.splitlines():
                    om.MGlobal.displayInfo('[Morph Blender] ' + line)
            if result.returncode:
                raise RuntimeError('Morph export failed; see Blender log in Script Editor.')
            staged_base = os.path.splitext(staged)[0]
            output_base = os.path.splitext(output)[0]
            extensions = ('.ASC', '_ANIM.ASC', '.MMS')
            for extension in extensions:
                if not os.path.isfile(staged_base + extension) or not os.path.getsize(staged_base + extension):
                    raise RuntimeError('Missing converter output: ' + extension)
            for extension in extensions:
                shutil.copyfile(staged_base + extension, output_base + extension)
            om.MGlobal.displayInfo('Exported morph ASC pair and MMS: ' + output)


def translatorCreator():
    return ompx.asMPxPtr(BlenderMorphTranslator())


def initializePlugin(mobject):
    mel.eval(OPTIONS_SCRIPT)
    ompx.MFnPlugin(mobject, 'Codex AI', '1.0', 'Any').registerFileTranslator(
        BlenderMorphTranslator.kPluginTranslatorTypeName, None, translatorCreator,
        OPTIONS_SCRIPT_NAME, DEFAULT_OPTIONS)


def uninitializePlugin(mobject):
    ompx.MFnPlugin(mobject).deregisterFileTranslator(BlenderMorphTranslator.kPluginTranslatorTypeName)

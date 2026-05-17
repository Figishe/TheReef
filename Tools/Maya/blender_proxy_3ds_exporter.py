import maya.OpenMaya as om
import maya.OpenMayaMPx as ompx
import maya.cmds as cmds
import maya.mel as mel
import subprocess
import os
import tempfile
import sys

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
        output_path = fileObject.fullName()
        
        temp_dir = tempfile.gettempdir()
        temp_fbx = os.path.join(temp_dir, "maya_to_blender_temp.fbx")

        is_selection = (accessMode == ompx.MPxFileTranslator.kExportActiveAccessMode)

        try:
            mel.eval("FBXPushSettings;")
            
            mel.eval('FBXProperty "Export|IncludeGrp|Animation" -v 0;')
            mel.eval('FBXProperty "Export|IncludeGrp|CameraGrp|Camera" -v 0;')
            mel.eval('FBXProperty "Export|IncludeGrp|LightGrp|Light" -v 0;')

            cmds.file(temp_fbx, force=True, options="v=0;", typ="FBX export", pr=True, 
                      es=is_selection, ea=not is_selection)

            blender_exe = r"C:\Program Files (x86)\Steam\steamapps\common\Blender\blender.exe"  
            
            plugin_path = cmds.pluginInfo("blender_proxy_3ds_exporter", query=True, path=True)
            plugin_dir = os.path.dirname(plugin_path)
            blender_script = os.path.join(plugin_dir, "blender_fbx_2_3ds.py")
            
            command = [
                blender_exe, 
                "-b", 
                "-P", blender_script, 
                "--", 
                temp_fbx, 
                output_path
            ]
            
            om.MGlobal.displayInfo(f"Launching Blender to convert {output_path}...")
            
            result = subprocess.run(command, check=True, capture_output=True, text=True)
            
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
        mplugin.registerFileTranslator(
                    Blender3dsTranslator.kPluginTranslatorTypeName,
                    None,
                    translatorCreator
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
import maya.cmds as cmds
import os
import sys

script_dir = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else os.getcwd()
if script_dir not in sys.path:
    sys.path.insert(0, script_dir)
try:
    from material_name_utils import duplicate_base_name
except ImportError:
    import re

    MAYA_DUPLICATE_SUFFIX = re.compile(r"^(.+)_\d+$")
    PLAIN_DUPLICATE_SUFFIX = re.compile(r"^(.+?)(\d+)$")
    VERSIONED_MATERIAL_SUFFIX = re.compile(r"_v\d+$", re.IGNORECASE)
    FILE_MATERIAL_SUFFIX = re.compile(r"^(.+?)_file\d*material$", re.IGNORECASE)

    def strip_maya_artifacts(material_name):
        while material_name.lower().startswith("pasted__"):
            material_name = material_name[len("pasted__"):]

        match = FILE_MATERIAL_SUFFIX.match(material_name)
        if match:
            material_name = match.group(1)

        return material_name

    def duplicate_base_name(material_name):
        artifact_name = strip_maya_artifacts(material_name)
        if artifact_name != material_name:
            return artifact_name

        match = MAYA_DUPLICATE_SUFFIX.match(material_name)
        if match:
            return match.group(1)

        if VERSIONED_MATERIAL_SUFFIX.search(material_name):
            return None

        match = PLAIN_DUPLICATE_SUFFIX.match(material_name)
        if match:
            return match.group(1)

        return None

materials = cmds.ls(materials=True)

for mat in materials:
    base_name = duplicate_base_name(mat)
    if not base_name:
        continue

    if not cmds.objExists(base_name):
        continue

    # shading groups
    sg_list = cmds.listConnections(mat, type='shadingEngine')
    base_sg_list = cmds.listConnections(base_name, type='shadingEngine')

    if not sg_list or not base_sg_list:
        continue

    sg = sg_list[0]
    base_sg = base_sg_list[0]

    # faces
    members = cmds.sets(sg, q=True)

    if not members:
        continue

    valid_members = []

    for m in members:
        if cmds.objExists(m):
            valid_members.append(m)

    if valid_members:
        try:
            cmds.sets(valid_members, e=True, forceElement=base_sg)
            print(f"Reassigned {mat} → {base_name}")
        except:
            print(f"Skipped broken assignment on {mat}")
print("Reassign done")

import maya.mel as mel
mel.eval('hyperShadePanelMenuCommand("hyperShadePanel1", "deleteUnusedNodes");')
            
print("Cleanup done")

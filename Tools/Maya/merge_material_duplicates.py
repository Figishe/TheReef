import maya.cmds as cmds
import re

materials = cmds.ls(materials=True)

for mat in materials:
    match = re.match(r"(.+?)(\d+)$", mat)
    if not match:
        continue

    base_name = match.group(1)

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
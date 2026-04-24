import maya.cmds as cmds
import os
import re

texture_folder = "C:/Program Files (x86)/Steam/steamapps/common/Gothic/_work/DATA/TEXTURES"

print("Scanning textures...")

textures = {}
sequences = {}

pattern = re.compile(r"(.*)_a(\d+)\.tga$", re.IGNORECASE)

for root, dirs, files in os.walk(texture_folder):

    for f in files:

        name = f.lower()

        if not name.endswith(".tga"):
            continue

        path = os.path.join(root, f)

        match = pattern.match(name)

        if match:
            base = match.group(1)
            frame = int(match.group(2))

            if base not in sequences:
                sequences[base] = []

            sequences[base].append((frame, path))

        else:
            base = name.replace(".tga","")
            textures[base] = path


print("Static textures:", len(textures))
print("Animated textures:", len(sequences))

materials = cmds.ls(materials=True)

NORMALIZE = {
    "owodwatstand": "owodwat",
    "owodwatstop": "owodwat",
    "owodwatfast": "owodwat",
    "owodwatsea": "owodwat",
}

for mat in materials:
        
    if "P:" in mat:
        continue
    
    try:
        cmds.setAttr(mat + ".specularColor", 0, 0, 0, type="double3")
        cmds.setAttr(mat + ".reflectivity", 0)
    except Exception:
        pass
    
    key = mat.lower()
    
    for prefix in NORMALIZE:
        if key.startswith(prefix):
            key = NORMALIZE[prefix]

    # ---- animated texture ----

    if key in sequences:

        frames = sorted(sequences[key])

        first_frame_path = frames[0][1]
        tex_name = os.path.basename(first_frame_path).replace(".tga", "")

        file_node = cmds.shadingNode("file", asTexture=True, name=tex_name + "_file")
        place_node = cmds.shadingNode("place2dTexture", asUtility=True, name=tex_name + "_place2d")

        cmds.connectAttr(place_node + ".outUV", file_node + ".uvCoord")
        cmds.connectAttr(place_node + ".outUvFilterSize", file_node + ".uvFilterSize")

        cmds.setAttr(file_node + ".fileTextureName", first_frame_path, type="string")

        cmds.setAttr(file_node + ".useFrameExtension", 1)

        expr = file_node + ".frameExtension = frame % " + str(len(frames))
        cmds.expression(s=expr)

        cmds.connectAttr(file_node + ".outColor", mat + ".color", force=True)

        print("Animated:", mat)

    # ---- static texture ----

    elif key in textures:

        tex_path = textures[key]
        tex_name = os.path.basename(tex_path).replace(".tga", "")
        
        file_node = cmds.shadingNode("file", asTexture=True, name=tex_name + "_file")
        place_node = cmds.shadingNode("place2dTexture", asUtility=True, name=tex_name + "_place2d")

        cmds.connectAttr(place_node + ".outUV", file_node + ".uvCoord")
        cmds.connectAttr(place_node + ".outUvFilterSize", file_node + ".uvFilterSize")

        cmds.setAttr(file_node + ".fileTextureName", tex_path, type="string")

        cmds.connectAttr(file_node + ".outColor", mat + ".color", force=True)

        print("Static:", mat)
        
    else:
        print("! Unknown:", mat)
print("Done linking textures")
import maya.cmds as cmds
import os
import re
import sys

script_dir = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else os.getcwd()
if script_dir not in sys.path:
    sys.path.insert(0, script_dir)
try:
    from material_name_utils import (
        material_texture_keys,
        mesh_stem_from_material_name,
        read_3ds_material_texture_map,
        read_pml_material_texture_map,
    )
except ImportError:
    NORMALIZE = {
        "owodwatstand": "owodwat",
        "owodwatstop": "owodwat",
        "owodwatfast": "owodwat",
        "owodwatsea": "owodwat",
    }
    MAYA_DUPLICATE_SUFFIX = re.compile(r"^(.+)_\d+$")
    FILE_MATERIAL_SUFFIX = re.compile(r"^(.+?)_file\d*material$", re.IGNORECASE)

    def strip_maya_artifacts(material_name):
        while material_name.lower().startswith("pasted__"):
            material_name = material_name[len("pasted__"):]

        match = FILE_MATERIAL_SUFFIX.match(material_name)
        if match:
            material_name = match.group(1)

        return material_name

    def normalize_texture_key(material_name):
        key = material_name.lower()
        for prefix, normalized in NORMALIZE.items():
            if key.startswith(prefix):
                return normalized
        return key

    def material_texture_keys(material_name):
        material_name = strip_maya_artifacts(material_name)
        keys = [normalize_texture_key(material_name)]

        match = MAYA_DUPLICATE_SUFFIX.match(material_name)
        if match:
            key = normalize_texture_key(match.group(1))
            if key not in keys:
                keys.append(key)

        return keys

    def mesh_stem_from_material_name(material_name):
        material_name = strip_maya_artifacts(material_name)
        match = MAYA_DUPLICATE_SUFFIX.match(material_name)
        if match:
            return normalize_texture_key(match.group(1))
        return None

    def read_pml_material_texture_map(path):
        result = {}
        material_name = None
        texture_name = None

        with open(path, "r", encoding="latin1") as f:
            for line in f:
                line = line.strip()

                if line.startswith("[% zCMaterial"):
                    material_name = None
                    texture_name = None
                    continue

                if line == "[]":
                    if material_name and texture_name:
                        texture_key = normalize_texture_key(texture_name.rsplit(".", 1)[0])
                        result[normalize_texture_key(material_name)] = texture_key
                    material_name = None
                    texture_name = None
                    continue

                if line.startswith("name=string:"):
                    material_name = line.split(":", 1)[1]
                elif line.startswith("texture=string:"):
                    texture_name = line.split(":", 1)[1]

        if material_name and texture_name:
            texture_key = normalize_texture_key(texture_name.rsplit(".", 1)[0])
            result[normalize_texture_key(material_name)] = texture_key

        return result

    def read_zstring(data):
        end = data.find(b"\0")
        if end < 0:
            end = len(data)
        return data[:end].decode("latin1", "ignore")

    def iter_child_3ds_chunks(data):
        offset = 0
        data_len = len(data)

        while offset + 6 <= data_len:
            chunk_id = int.from_bytes(data[offset:offset + 2], "little")
            size = int.from_bytes(data[offset + 2:offset + 6], "little")
            if size < 6 or offset + size > data_len:
                break

            yield chunk_id, data[offset + 6:offset + size]
            offset += size

    def iter_3ds_chunks(data, wanted_id):
        for chunk_id, payload in iter_child_3ds_chunks(data):
            if chunk_id == wanted_id:
                yield payload
            else:
                for child_payload in iter_3ds_chunks(payload, wanted_id):
                    yield child_payload

    def read_first_3ds_string_chunk(data, wanted_id):
        for payload in iter_3ds_chunks(data, wanted_id):
            value = read_zstring(payload)
            if value:
                return value
        return None

    def read_3ds_material_texture_map(path):
        with open(path, "rb") as f:
            data = f.read()

        result = {}
        for material_payload in iter_3ds_chunks(data, 0xAFFF):
            material_name = None
            texture_name = None

            for chunk_id, payload in iter_child_3ds_chunks(material_payload):
                if chunk_id == 0xA000:
                    material_name = read_zstring(payload)
                elif chunk_id == 0xA200:
                    texture_name = read_first_3ds_string_chunk(payload, 0xA300)

            if material_name and texture_name:
                texture_key = normalize_texture_key(texture_name.rsplit(".", 1)[0])
                result[normalize_texture_key(material_name)] = texture_key

        return result

texture_folder = "C:/Program Files (x86)/Steam/steamapps/common/Gothic/_work/DATA/TEXTURES"
mesh_folder = os.path.join(os.path.dirname(texture_folder), "MESHES")
material_library_folder = "C:/Program Files (x86)/Steam/steamapps/common/Gothic/_work/Tools/data"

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

material_library_textures = {}

if os.path.isdir(material_library_folder):
    print("Scanning material library...")
    for root, dirs, files in os.walk(material_library_folder):
        for f in files:
            if not f.lower().endswith(".pml"):
                continue

            path = os.path.join(root, f)
            try:
                material_library_textures.update(read_pml_material_texture_map(path))
            except Exception as e:
                print("! Skipped PML material map:", path, e)

print("Material library maps:", len(material_library_textures))

mesh_paths = {}
mesh_material_textures = {}

if os.path.isdir(mesh_folder):
    print("Indexing meshes...")
    for root, dirs, files in os.walk(mesh_folder):
        for f in files:
            if f.lower().endswith(".3ds"):
                mesh_paths[os.path.splitext(f)[0].lower()] = os.path.join(root, f)

print("Indexed meshes:", len(mesh_paths))

materials = cmds.ls(materials=True)

for mat in materials:
        
    if ":" in mat:
        continue
    
    try:
        cmds.setAttr(mat + ".specularColor", 0, 0, 0, type="double3")
        cmds.setAttr(mat + ".reflectivity", 0)
    except Exception:
        pass
    
    keys = []
    for key in material_texture_keys(mat):
        mapped_key = material_library_textures.get(key)
        if mapped_key and mapped_key not in keys:
            keys.append(mapped_key)

        mapped_key = mesh_material_textures.get(key)
        if mapped_key and mapped_key not in keys:
            keys.append(mapped_key)
        if key not in keys:
            keys.append(key)

    mesh_stem = mesh_stem_from_material_name(mat)
    if mesh_stem and mesh_stem in mesh_paths:
        mesh_map_loaded = False
        for key in material_texture_keys(mat):
            if key not in mesh_material_textures and not mesh_map_loaded:
                try:
                    mesh_material_textures.update(read_3ds_material_texture_map(mesh_paths[mesh_stem]))
                except Exception as e:
                    print("! Skipped 3DS material map:", mesh_paths[mesh_stem], e)
                mesh_map_loaded = True

            mapped_key = mesh_material_textures.get(key)
            if mapped_key and mapped_key not in keys:
                keys.insert(0, mapped_key)

    key = None
    for candidate in keys:
        if candidate in sequences or candidate in textures:
            key = candidate
            break

    # ---- animated texture ----

    if key and key in sequences:

        frames = sorted(sequences[key])

        first_frame_path = frames[0][1]
        tex_name = os.path.basename(first_frame_path).replace(".tga", "")

        file_node = cmds.shadingNode("file", asTexture=True, name=tex_name)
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

    elif key and key in textures:

        tex_path = textures[key]
        tex_name = os.path.basename(tex_path).replace(".tga", "")
        
        file_node = cmds.shadingNode("file", asTexture=True, name=tex_name)
        place_node = cmds.shadingNode("place2dTexture", asUtility=True, name=tex_name + "_place2d")

        cmds.connectAttr(place_node + ".outUV", file_node + ".uvCoord")
        cmds.connectAttr(place_node + ".outUvFilterSize", file_node + ".uvFilterSize")

        cmds.setAttr(file_node + ".fileTextureName", tex_path, type="string")

        cmds.connectAttr(file_node + ".outColor", mat + ".color", force=True)

        print("Static:", mat)
        
    else:
        print("! Unknown:", mat)
print("Done linking textures")

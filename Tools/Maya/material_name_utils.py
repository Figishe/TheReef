import re


NORMALIZE = {
    "owodwatstand": "owodwat",
    "owodwatstop": "owodwat",
    "owodwatfast": "owodwat",
    "owodwatsea": "owodwat",
}

MAYA_DUPLICATE_SUFFIX = re.compile(r"^(.+)_\d+$")
PLAIN_DUPLICATE_SUFFIX = re.compile(r"^(.+?)(\d+)$")
VERSIONED_MATERIAL_SUFFIX = re.compile(r"_v\d+$", re.IGNORECASE)
FILE_MATERIAL_SUFFIX = re.compile(r"^(.+?)_file\d*material$", re.IGNORECASE)


def strip_maya_duplicate_suffix(name):
    match = MAYA_DUPLICATE_SUFFIX.match(name)
    if match:
        return match.group(1)
    return name


def strip_maya_artifacts(name):
    while name.lower().startswith("pasted__"):
        name = name[len("pasted__"):]

    match = FILE_MATERIAL_SUFFIX.match(name)
    if match:
        name = match.group(1)

    return name


def normalize_texture_key(name):
    key = name.lower()
    for prefix, normalized in NORMALIZE.items():
        if key.startswith(prefix):
            return normalized

    return key


def material_texture_keys(material_name):
    material_name = strip_maya_artifacts(material_name)
    keys = [normalize_texture_key(material_name)]

    stripped = strip_maya_duplicate_suffix(material_name)
    stripped_key = normalize_texture_key(stripped)
    if stripped_key not in keys:
        keys.append(stripped_key)

    return keys


def material_texture_key(material_name):
    return material_texture_keys(material_name)[-1]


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


def read_first_3ds_string_chunk(data, wanted_id):
    for payload in iter_3ds_chunks(data, wanted_id):
        value = read_zstring(payload)
        if value:
            return value
    return None


def iter_3ds_chunks(data, wanted_id):
    for chunk_id, payload in iter_child_3ds_chunks(data):
        if chunk_id == wanted_id:
            yield payload
        else:
            for child_payload in iter_3ds_chunks(payload, wanted_id):
                yield child_payload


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


def read_zstring(data):
    end = data.find(b"\0")
    if end < 0:
        end = len(data)
    return data[:end].decode("latin1", "ignore")

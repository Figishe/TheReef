import re
from collections import defaultdict
from pathlib import Path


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
MAYA_MATERIAL_SUFFIX = re.compile(r"^(.+?)(\d*)material$", re.IGNORECASE)
ANIMATION_FRAME_SUFFIX = re.compile(r"^(.*)_a(\d+)$", re.IGNORECASE)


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
    key = Path(name).stem.lower()
    match = ANIMATION_FRAME_SUFFIX.match(key)
    if match:
        key = match.group(1)

    for prefix, normalized in NORMALIZE.items():
        if key.startswith(prefix):
            return normalized

    return key


def material_name_candidates(material_name):
    candidates = []

    def add(value):
        if value and value.lower() not in [item.lower() for item in candidates]:
            candidates.append(value)

    add(material_name)
    artifact_name = strip_maya_artifacts(material_name)
    add(artifact_name)

    match = MAYA_MATERIAL_SUFFIX.match(artifact_name)
    if match:
        add(match.group(1))

    return candidates


def choose_canonical_material_name(
    material_name,
    texture_name,
    material_to_texture,
    texture_to_materials,
    texture_display_names=None,
):
    texture_key = normalize_texture_key(texture_name)
    material_candidates = material_name_candidates(material_name)
    library_names = list(texture_to_materials.get(texture_key, []))

    for candidate in material_candidates:
        candidate_key = normalize_texture_key(candidate)
        if material_to_texture.get(candidate_key) == texture_key:
            return canonical_case(candidate, library_names), "existing-pml-name"

    texture_display_name = (
        (texture_display_names or {}).get(texture_key)
        or Path(texture_name).stem
    )
    for library_name in library_names:
        if library_name.lower() == texture_display_name.lower():
            return library_name, "texture-name-pml-match"

    if len(library_names) == 1:
        return library_names[0], "single-pml-match"

    if len(library_names) > 1:
        return None, "ambiguous-pml-match"

    return texture_display_name, "texture-name"


def canonical_case(value, names):
    for name in names:
        if name.lower() == value.lower():
            return name
    return value


def invert_material_texture_map(material_to_texture, material_display_names=None):
    result = defaultdict(list)
    display_names = material_display_names or {}

    for material_key, texture_key in material_to_texture.items():
        material_name = display_names.get(material_key, material_key)
        if material_name not in result[texture_key]:
            result[texture_key].append(material_name)

    return dict(result)


def material_texture_keys(material_name):
    material_name = strip_maya_artifacts(material_name)
    keys = [normalize_texture_key(material_name)]

    stripped = strip_maya_duplicate_suffix(material_name)
    stripped_key = normalize_texture_key(stripped)
    if stripped_key not in keys:
        keys.append(stripped_key)

    plain_duplicate = duplicate_base_name(material_name)
    plain_duplicate_key = (
        normalize_texture_key(plain_duplicate) if plain_duplicate else None
    )
    if plain_duplicate_key and plain_duplicate_key not in keys:
        keys.append(plain_duplicate_key)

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
    result, _ = read_pml_material_texture_data(path)
    return result


def read_pml_material_texture_data(path):
    result = {}
    display_names = {}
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
                    material_key = normalize_texture_key(material_name)
                    result[material_key] = texture_key
                    display_names[material_key] = material_name
                material_name = None
                texture_name = None
                continue

            if line.startswith("name=string:"):
                material_name = line.split(":", 1)[1]
            elif line.startswith("texture=string:"):
                texture_name = line.split(":", 1)[1]

    if material_name and texture_name:
        texture_key = normalize_texture_key(texture_name.rsplit(".", 1)[0])
        material_key = normalize_texture_key(material_name)
        result[material_key] = texture_key
        display_names[material_key] = material_name

    return result, display_names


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

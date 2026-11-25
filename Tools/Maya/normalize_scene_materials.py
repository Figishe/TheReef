import os
import sys
from collections import defaultdict
from pathlib import Path

import maya.cmds as cmds


TEXTURE_FOLDER = None
MESH_FOLDER = None
MATERIAL_LIBRARY_FOLDER = None

# Run once with True, inspect the report, then change to False and run again.
PREVIEW_ONLY = False

DEFAULT_MATERIALS = {
    "lambert1",
    "particleCloud1",
    "shaderGlow1",
    "standardSurface1",
}

# Intentional scene materials that reuse another material's texture without
# inheriting its Spacer/PML semantics.
MATERIAL_NAME_OVERRIDES = {
    "rfodwaforests": "RfOdWaForests",
}


def _load_name_utils():
    candidates = []
    if "__file__" in globals():
        candidates.append(os.path.dirname(os.path.abspath(__file__)))

    configured_folder = os.environ.get("THEREEF_MAYA_TOOLS")
    if configured_folder:
        candidates.append(configured_folder)
    candidates.append(os.path.expanduser("~/Projects/TheReef/Tools/Maya"))
    candidates.append(os.getcwd())
    scene_path = (
        cmds.file(query=True, sceneName=True)
        if hasattr(cmds, "file")
        else ""
    )
    if scene_path:
        current = os.path.dirname(scene_path)
        while current and os.path.dirname(current) != current:
            candidates.append(os.path.join(current, "Tools", "Maya"))
            current = os.path.dirname(current)

    for candidate in candidates:
        helper_path = os.path.join(candidate, "material_name_utils.py")
        if os.path.isfile(helper_path) and candidate not in sys.path:
            sys.path.insert(0, candidate)
            break

    try:
        from material_name_utils import (
            choose_canonical_material_name,
            invert_material_texture_map,
            material_name_candidates,
            material_texture_keys,
            mesh_stem_from_material_name,
            normalize_texture_key,
            read_3ds_material_texture_map,
            read_pml_material_texture_data,
        )
    except ImportError as exc:
        raise RuntimeError(
            "Cannot find material_name_utils.py. Execute this file from disk so "
            "__file__ is available, or add Tools/Maya to Maya's sys.path."
        ) from exc

    return {
        "choose_canonical_material_name": choose_canonical_material_name,
        "invert_material_texture_map": invert_material_texture_map,
        "material_name_candidates": material_name_candidates,
        "material_texture_keys": material_texture_keys,
        "mesh_stem_from_material_name": mesh_stem_from_material_name,
        "normalize_texture_key": normalize_texture_key,
        "read_3ds_material_texture_map": read_3ds_material_texture_map,
        "read_pml_material_texture_data": read_pml_material_texture_data,
    }


UTILS = _load_name_utils()


def material_folders():
    if TEXTURE_FOLDER and MESH_FOLDER and MATERIAL_LIBRARY_FOLDER:
        return TEXTURE_FOLDER, MESH_FOLDER, MATERIAL_LIBRARY_FOLDER

    import material_name_utils

    script_path = globals().get("__file__") or material_name_utils.__file__
    repository = Path(script_path).resolve().parents[2]
    if str(repository) not in sys.path:
        sys.path.insert(0, str(repository))
    from Tools.Setup.gothic_installation import gothic_root

    work = gothic_root(repository) / "_work"
    return (
        TEXTURE_FOLDER or str(work / "DATA" / "TEXTURES"),
        MESH_FOLDER or str(work / "DATA" / "MESHES"),
        MATERIAL_LIBRARY_FOLDER or str(work / "Tools" / "data"),
    )


class Reporter:
    def __init__(self, preview):
        self.preview = preview
        self.counts = defaultdict(int)

    def add(self, category, message):
        self.counts[category] += 1
        prefix = "PREVIEW" if self.preview else "APPLY"
        print("[{}] {:<10} {}".format(prefix, category.upper() + ":", message))

    def summary(self):
        print("")
        print("Material normalization summary")
        for category in sorted(self.counts):
            print("  {}: {}".format(category, self.counts[category]))
        if not self.counts:
            print("  No changes or warnings.")


def scan_textures(folder):
    paths = defaultdict(list)
    sequences = defaultdict(lambda: defaultdict(list))
    display_names = {}

    for root, _, files in os.walk(folder):
        for filename in files:
            if not filename.lower().endswith(".tga"):
                continue

            path = os.path.normpath(os.path.join(root, filename))
            stem = os.path.splitext(filename)[0]
            key = UTILS["normalize_texture_key"](stem)
            display_names.setdefault(key, animation_base_name(stem))

            frame = animation_frame_number(stem)
            if frame is None:
                paths[key].append(path)
            else:
                sequences[key][frame].append(path)

    return dict(paths), dict(sequences), display_names


def animation_frame_number(stem):
    lower = stem.lower()
    marker = lower.rfind("_a")
    if marker < 0:
        return None

    suffix = stem[marker + 2:]
    if not suffix.isdigit():
        return None
    return int(suffix)


def animation_base_name(stem):
    frame = animation_frame_number(stem)
    if frame is None:
        return stem
    return stem[:stem.lower().rfind("_a")]


def scan_material_libraries(folder, reporter):
    material_to_texture = {}
    material_display_names = {}

    if not os.path.isdir(folder):
        reporter.add("warning", "Material library folder is missing: " + folder)
        return material_to_texture, material_display_names

    for root, _, files in os.walk(folder):
        for filename in files:
            if not filename.lower().endswith(".pml"):
                continue

            path = os.path.join(root, filename)
            try:
                file_map, file_names = UTILS["read_pml_material_texture_data"](path)
            except Exception as exc:
                reporter.add("warning", "Skipped PML {}: {}".format(path, exc))
                continue

            for material_key, texture_key in file_map.items():
                old_texture = material_to_texture.get(material_key)
                if old_texture and old_texture != texture_key:
                    reporter.add(
                        "warning",
                        "PML material {} maps to both {} and {}".format(
                            file_names.get(material_key, material_key),
                            old_texture,
                            texture_key,
                        ),
                    )
                    continue

                material_to_texture[material_key] = texture_key
                material_display_names[material_key] = file_names.get(
                    material_key,
                    material_key,
                )

    return material_to_texture, material_display_names


def index_meshes(folder):
    result = {}
    if not os.path.isdir(folder):
        return result

    for root, _, files in os.walk(folder):
        for filename in files:
            if filename.lower().endswith(".3ds"):
                result[os.path.splitext(filename)[0].lower()] = os.path.join(
                    root,
                    filename,
                )
    return result


def direct_file_nodes(material):
    return list(dict.fromkeys(cmds.listConnections(
        material + ".color",
        source=True,
        destination=False,
        type="file",
    ) or []))


def file_texture_name(file_node):
    try:
        return cmds.getAttr(file_node + ".fileTextureName") or ""
    except Exception:
        return ""


def texture_key_from_file(file_node):
    path = file_texture_name(file_node)
    if not path:
        return None
    return UTILS["normalize_texture_key"](os.path.basename(path))


def resolve_texture_key(
    material,
    file_nodes,
    material_to_texture,
    texture_paths,
    sequences,
    mesh_paths,
    mesh_cache,
    reporter,
):
    if len(file_nodes) > 1:
        reporter.add(
            "skipped",
            "{} has multiple direct diffuse file nodes: {}".format(
                material,
                ", ".join(file_nodes),
            ),
        )
        return None

    if file_nodes:
        key = texture_key_from_file(file_nodes[0])
        if key:
            return key

    keys = []
    for material_candidate in UTILS["material_name_candidates"](material):
        for material_key in UTILS["material_texture_keys"](material_candidate):
            mapped_key = material_to_texture.get(material_key)
            if mapped_key and mapped_key not in keys:
                keys.append(mapped_key)
            if material_key not in keys:
                keys.append(material_key)

    mesh_stem = UTILS["mesh_stem_from_material_name"](material)
    mesh_path = mesh_paths.get(mesh_stem) if mesh_stem else None
    if mesh_path:
        if mesh_path not in mesh_cache:
            try:
                mesh_cache[mesh_path] = UTILS["read_3ds_material_texture_map"](
                    mesh_path
                )
            except Exception as exc:
                reporter.add(
                    "warning",
                    "Skipped 3DS material map {}: {}".format(mesh_path, exc),
                )
                mesh_cache[mesh_path] = {}

        for material_key in UTILS["material_texture_keys"](material):
            mapped_key = mesh_cache[mesh_path].get(material_key)
            if mapped_key and mapped_key not in keys:
                keys.insert(0, mapped_key)

    for key in keys:
        if key in texture_paths or key in sequences:
            return key

    reporter.add("skipped", "{} has no resolvable diffuse texture".format(material))
    return None


def unique_texture_path(texture_key, texture_paths, sequences, reporter):
    static_paths = texture_paths.get(texture_key, [])
    frame_paths = sequences.get(texture_key, {})

    if frame_paths:
        ambiguous_frames = [
            frame for frame, paths in frame_paths.items() if len(paths) != 1
        ]
        if ambiguous_frames:
            reporter.add(
                "skipped",
                "{} has ambiguous animation frames: {}".format(
                    texture_key,
                    ", ".join(str(frame) for frame in sorted(ambiguous_frames)),
                ),
            )
            return None, None

        frames = sorted(frame_paths)
        expected = list(range(frames[0], frames[-1] + 1))
        if frames != expected:
            reporter.add(
                "skipped",
                "{} animation has frame gaps: {}".format(texture_key, frames),
            )
            return None, None
        return frame_paths[frames[0]][0], frames

    if len(static_paths) == 1:
        return static_paths[0], None

    if len(static_paths) > 1:
        reporter.add(
            "skipped",
            "{} exists at multiple paths: {}".format(
                texture_key,
                ", ".join(static_paths),
            ),
        )
    else:
        reporter.add("skipped", "{} has no TGA on disk".format(texture_key))
    return None, None


def analyze_scene(
    texture_paths,
    sequences,
    texture_display_names,
    material_to_texture,
    texture_to_materials,
    mesh_paths,
    reporter,
):
    records = []
    mesh_cache = {}

    for material in cmds.ls(materials=True) or []:
        if material in DEFAULT_MATERIALS or ":" in material:
            continue
        if not cmds.objExists(material + ".color"):
            continue
        if cmds.referenceQuery(material, isNodeReferenced=True):
            reporter.add("skipped", material + " is referenced")
            continue

        file_nodes = direct_file_nodes(material)
        texture_key = resolve_texture_key(
            material,
            file_nodes,
            material_to_texture,
            texture_paths,
            sequences,
            mesh_paths,
            mesh_cache,
            reporter,
        )
        if not texture_key:
            continue

        texture_path, frames = unique_texture_path(
            texture_key,
            texture_paths,
            sequences,
            reporter,
        )
        if not texture_path:
            continue

        override_name = MATERIAL_NAME_OVERRIDES.get(material.lower())
        if override_name:
            canonical_name, reason = override_name, "material-name-override"
        else:
            canonical_name, reason = UTILS["choose_canonical_material_name"](
                material,
                texture_path,
                material_to_texture,
                texture_to_materials,
                texture_display_names,
            )
        if not canonical_name:
            reporter.add(
                "skipped",
                "{} uses {}, which has ambiguous PML materials: {}".format(
                    material,
                    texture_display_names.get(texture_key, texture_key),
                    ", ".join(texture_to_materials.get(texture_key, [])),
                ),
            )
            continue

        records.append({
            "material": material,
            "canonical_name": canonical_name,
            "reason": reason,
            "texture_key": texture_key,
            "texture_path": texture_path,
            "frames": frames,
            "file_nodes": file_nodes,
        })

    return records


def choose_material_winner(records):
    canonical_name = records[0]["canonical_name"]
    exact = [
        record
        for record in records
        if record["material"].lower() == canonical_name.lower()
    ]
    if exact:
        return sorted(exact, key=lambda record: record["material"])[0]
    return sorted(records, key=lambda record: (len(record["material"]), record["material"]))[0]


def shading_engines(material):
    return list(dict.fromkeys(cmds.listConnections(
        material,
        source=False,
        destination=True,
        type="shadingEngine",
    ) or []))


def ensure_shading_engine(material):
    engines = shading_engines(material)
    if engines:
        return engines[0]

    engine = cmds.sets(
        renderable=True,
        noSurfaceShader=True,
        empty=True,
        name=material + "SG",
    )
    cmds.connectAttr(material + ".outColor", engine + ".surfaceShader", force=True)
    return engine


def reassign_material(loser, winner, reporter, preview):
    loser_engines = shading_engines(loser)
    if not loser_engines:
        reporter.add("merge", "{} -> {} (no assignments)".format(loser, winner))
        if not preview:
            cmds.delete(loser)
        return True

    members_to_move = []
    for engine in loser_engines:
        members_to_move.extend(cmds.sets(engine, query=True) or [])

    if not preview:
        winner_engine = ensure_shading_engine(winner)
        if members_to_move:
            try:
                cmds.sets(members_to_move, edit=True, forceElement=winner_engine)
            except (ValueError, RuntimeError) as exc:
                reporter.add(
                    "warning",
                    "Could not merge {} into {}: {}".format(loser, winner, exc),
                )
                return False

    reporter.add(
        "merge",
        "{} -> {} ({} assignments)".format(loser, winner, len(members_to_move)),
    )

    if preview:
        return True

    for engine in loser_engines:
        if not (cmds.sets(engine, query=True) or []):
            try:
                cmds.delete(engine)
            except Exception:
                pass
    if cmds.objExists(loser):
        cmds.delete(loser)
    return True


def configure_file_node(file_node, texture_path, frames):
    cmds.setAttr(file_node + ".fileTextureName", texture_path, type="string")
    cmds.setAttr(file_node + ".useFrameExtension", 1 if frames else 0)

    expressions = cmds.listConnections(
        file_node + ".frameExtension",
        source=True,
        destination=False,
        type="expression",
    ) or []
    for expression in expressions:
        cmds.delete(expression)

    if frames:
        first_frame = frames[0]
        frame_count = len(frames)
        expression = "{}.frameExtension = {} + ((frame - 1) % {});".format(
            file_node,
            first_frame,
            frame_count,
        )
        cmds.expression(string=expression, name=file_node + "_frameExpression")


def create_file_node(texture_name, texture_path, frames):
    file_node = cmds.shadingNode("file", asTexture=True, name=texture_name)
    place_node = cmds.shadingNode(
        "place2dTexture",
        asUtility=True,
        name=texture_name + "_place2d",
    )
    cmds.connectAttr(place_node + ".outUV", file_node + ".uvCoord", force=True)
    cmds.connectAttr(
        place_node + ".outUvFilterSize",
        file_node + ".uvFilterSize",
        force=True,
    )
    configure_file_node(file_node, texture_path, frames)
    return file_node


def choose_file_node(records, texture_name):
    canonical_material = choose_material_winner(records)["material"]
    preferred = []
    remaining = []

    for record in records:
        target = preferred if record["material"] == canonical_material else remaining
        target.extend(record["file_nodes"])

    nodes = list(dict.fromkeys(preferred + remaining))
    canonical_nodes = [
        node for node in nodes
        if node.rsplit("|", 1)[-1].lower() == texture_name.lower()
    ]
    if canonical_nodes:
        return canonical_nodes[0]

    exact = [
        node
        for node in nodes
        if texture_key_from_file(node) == records[0]["texture_key"]
    ]
    return exact[0] if exact else (nodes[0] if nodes else None)


def delete_unused_texture_node(file_node):
    if has_output_connections(
        file_node,
        ("outColor", "outAlpha", "outTransparency"),
    ):
        return False

    place_nodes = cmds.listConnections(
        file_node,
        source=True,
        destination=False,
        type="place2dTexture",
    ) or []
    cmds.delete(file_node)

    for place_node in place_nodes:
        if (
            cmds.objExists(place_node)
            and not has_output_connections(
                place_node,
                ("outUV", "outUvFilterSize"),
            )
        ):
            cmds.delete(place_node)
    return True


def has_output_connections(node, attributes):
    for attribute in attributes:
        if not cmds.objExists(node + "." + attribute):
            continue
        if cmds.listConnections(
            node + "." + attribute,
            source=False,
            destination=True,
        ):
            return True
    return False


def normalize_group(records, texture_display_names, reporter, preview):
    winner_record = choose_material_winner(records)
    winner = winner_record["material"]
    canonical_name = winner_record["canonical_name"]

    existing = cmds.ls(canonical_name, long=False) or []
    group_materials = {record["material"] for record in records}
    collisions = [node for node in existing if node not in group_materials]
    if collisions:
        reporter.add(
            "skipped",
            "{} cannot be renamed to {}; name is occupied by {}".format(
                winner,
                canonical_name,
                ", ".join(collisions),
            ),
        )
        return

    records_to_link = []
    for record in records:
        material = record["material"]
        if material == winner or reassign_material(material, winner, reporter, preview):
            records_to_link.append(record)

    if winner != canonical_name:
        reporter.add(
            "rename",
            "{} -> {} ({})".format(
                winner,
                canonical_name,
                winner_record["reason"],
            ),
        )
        if not preview:
            winner = cmds.rename(winner, canonical_name)

    texture_name = texture_display_names.get(
        winner_record["texture_key"],
        winner_record["texture_key"],
    )
    file_node = choose_file_node(records_to_link, texture_name)
    if not file_node:
        reporter.add(
            "relink",
            "{}: create {} -> {}".format(
                canonical_name,
                texture_name,
                winner_record["texture_path"],
            ),
        )
        if not preview:
            file_node = create_file_node(
                texture_name,
                winner_record["texture_path"],
                winner_record["frames"],
            )
    else:
        old_path = file_texture_name(file_node)
        if os.path.normcase(os.path.normpath(old_path)) != os.path.normcase(
            os.path.normpath(winner_record["texture_path"])
        ):
            reporter.add(
                "relink",
                "{}: {} -> {}".format(
                    file_node,
                    old_path or "<empty>",
                    winner_record["texture_path"],
                ),
            )
        if not preview:
            configure_file_node(
                file_node,
                winner_record["texture_path"],
                winner_record["frames"],
            )

    all_file_nodes = list(dict.fromkeys(
        node
        for record in records_to_link
        for node in record["file_nodes"]
    ))
    for material_record in records_to_link:
        material = (
            winner
            if material_record["material"] == winner_record["material"]
            else material_record["material"]
        )
        if preview or not cmds.objExists(material):
            continue
        connected_files = direct_file_nodes(material)
        if connected_files != [file_node]:
            cmds.connectAttr(file_node + ".outColor", material + ".color", force=True)
        try:
            cmds.setAttr(material + ".specularColor", 0, 0, 0, type="double3")
            cmds.setAttr(material + ".reflectivity", 0)
        except Exception:
            pass

    for duplicate_file in all_file_nodes:
        if duplicate_file == file_node:
            continue
        if preview:
            reporter.add(
                "cleanup",
                "Remove duplicate texture node if unused after merge: "
                + duplicate_file,
            )
        elif delete_unused_texture_node(duplicate_file):
            reporter.add(
                "cleanup",
                "Removed unused duplicate texture node " + duplicate_file,
            )
        else:
            reporter.add(
                "warning",
                "Kept texture node with other output connections: "
                + duplicate_file,
            )


def run(preview=True):
    reporter = Reporter(preview)
    print("Scanning Gothic textures and material libraries...")

    texture_folder, mesh_folder, library_folder = material_folders()
    texture_paths, sequences, texture_display_names = scan_textures(texture_folder)
    material_to_texture, material_display_names = scan_material_libraries(
        library_folder,
        reporter,
    )
    texture_to_materials = UTILS["invert_material_texture_map"](
        material_to_texture,
        material_display_names,
    )
    mesh_paths = index_meshes(mesh_folder)

    print(
        "Found {} static texture keys, {} animation sequences, {} PML materials.".format(
            len(texture_paths),
            len(sequences),
            len(material_to_texture),
        )
    )

    records = analyze_scene(
        texture_paths,
        sequences,
        texture_display_names,
        material_to_texture,
        texture_to_materials,
        mesh_paths,
        reporter,
    )
    groups = defaultdict(list)
    for record in records:
        groups[record["canonical_name"].lower()].append(record)

    if preview:
        for records_for_name in groups.values():
            normalize_group(
                records_for_name,
                texture_display_names,
                reporter,
                preview=True,
            )
    else:
        cmds.undoInfo(openChunk=True, chunkName="Normalize Gothic materials")
        try:
            for records_for_name in groups.values():
                normalize_group(
                    records_for_name,
                    texture_display_names,
                    reporter,
                    preview=False,
                )
        finally:
            cmds.undoInfo(closeChunk=True)

    reporter.summary()
    return reporter.counts


if __name__ == "__main__":
    run(preview=PREVIEW_ONLY)

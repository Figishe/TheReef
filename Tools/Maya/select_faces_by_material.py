import maya.cmds as cmds


MATERIALS = [
    "OWODWABAUMSEITE03",
    "OWODWABAUMDECKE02",
    "OWODWABAUM01",
    "P:_WALD1",
]


def select_faces_by_material(material_names=MATERIALS):
    faces = []

    for material_name in material_names:
        materials = cmds.ls(material_name, materials=True) or []

        for material in materials:
            shading_groups = cmds.listConnections(
                material,
                source=False,
                destination=True,
                type="shadingEngine",
            ) or []

            for shading_group in shading_groups:
                members = cmds.sets(shading_group, query=True) or []
                converted = cmds.polyListComponentConversion(
                    members,
                    toFace=True,
                ) or []
                faces.extend(cmds.ls(converted, flatten=True) or [])

    faces = list(dict.fromkeys(faces))
    cmds.select(faces, replace=True)
    print("Selected {} polygons.".format(len(faces)))

    return faces


select_faces_by_material()

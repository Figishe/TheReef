import os
import tempfile
import unittest
from pathlib import Path

import maya.standalone

maya.standalone.initialize(name="python")

import maya.cmds as cmds

from Tools.Maya import normalize_scene_materials


class NormalizeSceneMaterialsMayaTests(unittest.TestCase):
    def setUp(self):
        cmds.file(new=True, force=True)
        self.temp_dir = tempfile.TemporaryDirectory()
        root = Path(self.temp_dir.name)
        self.texture_folder = root / "TEXTURES"
        self.mesh_folder = root / "MESHES"
        self.library_folder = root / "PML"
        self.texture_folder.mkdir()
        self.mesh_folder.mkdir()
        self.library_folder.mkdir()

        (self.texture_folder / "OwOdFlGrassMi.TGA").write_bytes(b"")
        (self.library_folder / "BODEN.PML").write_text(
            "\n".join([
                "[% zCMaterial 17408 0]",
                "\tname=string:OWODFLGRASSMI",
                "\ttexture=string:OWODFLGRASSMI.TGA",
                "[]",
                "[% zCMaterial 17408 1]",
                "\tname=string:OWODFLGRASSMI4",
                "\ttexture=string:OWODFLGRASSMI.TGA",
                "[]",
            ]),
            encoding="latin1",
        )

        self.old_paths = (
            normalize_scene_materials.TEXTURE_FOLDER,
            normalize_scene_materials.MESH_FOLDER,
            normalize_scene_materials.MATERIAL_LIBRARY_FOLDER,
        )
        normalize_scene_materials.TEXTURE_FOLDER = str(self.texture_folder)
        normalize_scene_materials.MESH_FOLDER = str(self.mesh_folder)
        normalize_scene_materials.MATERIAL_LIBRARY_FOLDER = str(self.library_folder)

    def tearDown(self):
        (
            normalize_scene_materials.TEXTURE_FOLDER,
            normalize_scene_materials.MESH_FOLDER,
            normalize_scene_materials.MATERIAL_LIBRARY_FOLDER,
        ) = self.old_paths
        self.temp_dir.cleanup()

    def test_preview_then_merge_duplicate_materials_and_file_nodes(self):
        first_shape = self.create_mesh_with_material(
            "first",
            "OWODFLGRASSMIMATERIAL",
            "OwOdFlGrassMi23",
        )
        second_shape = self.create_mesh_with_material(
            "second",
            "OWODFLGRASSMI13MATERIAL",
            "OwOdFlGrassMi",
        )

        normalize_scene_materials.run(preview=True)
        self.assertTrue(cmds.objExists("OWODFLGRASSMIMATERIAL"))
        self.assertTrue(cmds.objExists("OWODFLGRASSMI13MATERIAL"))

        normalize_scene_materials.run(preview=False)

        self.assertTrue(cmds.objExists("OWODFLGRASSMI"))
        self.assertFalse(cmds.objExists("OWODFLGRASSMIMATERIAL"))
        self.assertFalse(cmds.objExists("OWODFLGRASSMI13MATERIAL"))
        self.assertEqual(
            cmds.listConnections(first_shape, type="shadingEngine"),
            cmds.listConnections(second_shape, type="shadingEngine"),
        )

        connected_files = cmds.listConnections(
            "OWODFLGRASSMI.color",
            source=True,
            destination=False,
            type="file",
        )
        self.assertEqual(len(connected_files), 1)
        self.assertEqual(connected_files[0], "OwOdFlGrassMi")
        self.assertEqual(
            os.path.normcase(cmds.getAttr(connected_files[0] + ".fileTextureName")),
            os.path.normcase(str(self.texture_folder / "OwOdFlGrassMi.TGA")),
        )
        self.assertEqual(len(cmds.ls(type="file")), 1)

        second_run = normalize_scene_materials.run(preview=False)
        self.assertNotIn("merge", second_run)
        self.assertNotIn("rename", second_run)
        self.assertNotIn("cleanup", second_run)

    def test_material_without_diffuse_is_resolved_after_maya_suffix_cleanup(self):
        material = cmds.shadingNode(
            "lambert",
            asShader=True,
            name="OWODFLGRASSMI13MATERIAL",
        )
        engine = cmds.sets(
            renderable=True,
            noSurfaceShader=True,
            empty=True,
            name=material + "SG",
        )
        cmds.connectAttr(material + ".outColor", engine + ".surfaceShader")

        normalize_scene_materials.run(preview=False)

        self.assertTrue(cmds.objExists("OWODFLGRASSMI"))
        connected_files = cmds.listConnections(
            "OWODFLGRASSMI.color",
            source=True,
            destination=False,
            type="file",
        )
        self.assertEqual(len(connected_files), 1)

    def test_plain_numbered_duplicate_uses_unsuffixed_texture(self):
        texture_path = self.texture_folder / "OwOdFlTrGrassLiDa.tga"
        texture_path.write_bytes(b"")
        material = cmds.shadingNode(
            "lambert",
            asShader=True,
            name="OWODFLTRGRASSLIDA1",
        )
        engine = cmds.sets(
            renderable=True,
            noSurfaceShader=True,
            empty=True,
            name=material + "SG",
        )
        cmds.connectAttr(material + ".outColor", engine + ".surfaceShader")

        normalize_scene_materials.run(preview=False)

        canonical_material = "OwOdFlTrGrassLiDa"
        connected_files = cmds.listConnections(
            canonical_material + ".color",
            source=True,
            destination=False,
            type="file",
        )
        self.assertEqual(len(connected_files), 1)
        self.assertEqual(
            os.path.normcase(cmds.getAttr(connected_files[0] + ".fileTextureName")),
            os.path.normcase(str(texture_path)),
        )

    def test_intentional_material_name_override_does_not_inherit_pml_name(self):
        (self.texture_folder / "OW_W_PORTALFORESTS.TGA").write_bytes(b"")
        (self.library_folder / "PORTALS.PML").write_text(
            "\n".join([
                "[% zCMaterial 17408 0]",
                "\tname=string:OW_W_PORTALFORESTS",
                "\ttexture=string:OW_W_PORTALFORESTS.TGA",
                "[]",
            ]),
            encoding="latin1",
        )
        material = cmds.shadingNode(
            "lambert",
            asShader=True,
            name="RfOdWaForests",
        )
        file_node = cmds.shadingNode(
            "file",
            asTexture=True,
            name="OW_W_PORTALFORESTS",
        )
        cmds.setAttr(
            file_node + ".fileTextureName",
            str(self.texture_folder / "OW_W_PORTALFORESTS.TGA"),
            type="string",
        )
        cmds.connectAttr(file_node + ".outColor", material + ".color")

        result = normalize_scene_materials.run(preview=True)

        self.assertTrue(cmds.objExists("RfOdWaForests"))
        self.assertNotIn("OW_W_PORTALFORESTS", cmds.ls(materials=True))
        self.assertNotIn("rename", result)

    def create_mesh_with_material(self, mesh_name, material_name, file_name):
        transform, shape = cmds.polyCube(name=mesh_name)
        material = cmds.shadingNode("lambert", asShader=True, name=material_name)
        engine = cmds.sets(
            renderable=True,
            noSurfaceShader=True,
            empty=True,
            name=material_name + "SG",
        )
        cmds.connectAttr(material + ".outColor", engine + ".surfaceShader")
        cmds.sets(transform, edit=True, forceElement=engine)

        file_node = cmds.shadingNode("file", asTexture=True, name=file_name)
        cmds.setAttr(
            file_node + ".fileTextureName",
            str(self.texture_folder / "OwOdFlGrassMi.TGA"),
            type="string",
        )
        cmds.connectAttr(file_node + ".outColor", material + ".color")
        return shape


if __name__ == "__main__":
    unittest.main()

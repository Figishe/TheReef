import tempfile
import unittest
from pathlib import Path

from Tools.Maya.material_name_utils import (
    duplicate_base_name,
    material_texture_key,
    material_texture_keys,
    mesh_stem_from_material_name,
    read_3ds_material_texture_map,
    read_pml_material_texture_map,
)


class MaterialNameUtilsTests(unittest.TestCase):
    def test_texture_key_ignores_maya_duplicate_suffix(self):
        self.assertEqual(material_texture_key("OW_LOB_TREE_V9_1"), "ow_lob_tree_v9")

    def test_texture_keys_keep_original_before_duplicate_suffix(self):
        self.assertEqual(
            material_texture_keys("OW_LOB_TREE_V9_1"),
            ["ow_lob_tree_v9_1", "ow_lob_tree_v9"],
        )

    def test_texture_key_keeps_real_trailing_digits(self):
        self.assertEqual(material_texture_key("OW_LOB_TREE_V9"), "ow_lob_tree_v9")

    def test_texture_key_strips_pasted_prefix(self):
        self.assertEqual(material_texture_key("pasted__OWODFLGRASSMI"), "owodflgrassmi")

    def test_texture_key_strips_file_material_suffix(self):
        self.assertEqual(material_texture_key("OwOdFlGrassMi_file3Material"), "owodflgrassmi")

    def test_texture_key_applies_legacy_water_alias_after_suffix_strip(self):
        self.assertEqual(material_texture_key("OWODWATSEA_1"), "owodwat")

    def test_duplicate_base_name_prefers_underscore_suffix(self):
        self.assertEqual(duplicate_base_name("OW_LOB_TREE_V9_1"), "OW_LOB_TREE_V9")

    def test_duplicate_base_name_strips_pasted_prefix(self):
        self.assertEqual(duplicate_base_name("pasted__OWODFLGRASSMI"), "OWODFLGRASSMI")

    def test_duplicate_base_name_strips_file_material_suffix(self):
        self.assertEqual(duplicate_base_name("OwOdFlGrassMi_fileMaterial"), "OwOdFlGrassMi")

    def test_duplicate_base_name_supports_old_plain_digit_suffix(self):
        self.assertEqual(duplicate_base_name("Material1"), "Material")

    def test_duplicate_base_name_does_not_break_versioned_names(self):
        self.assertIsNone(duplicate_base_name("OW_LOB_TREE_V9"))

    def test_reads_3ds_material_texture_map(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "tree.3ds"
            path.write_bytes(
                chunk(0x4D4D, [
                    chunk(0x3D3D, [
                        material_chunk("OW_LOB_TREE_V9_1", "MOWOBARK03.TGA"),
                    ]),
                ])
            )

            self.assertEqual(
                read_3ds_material_texture_map(str(path)),
                {"ow_lob_tree_v9_1": "mowobark03"},
            )

    def test_reads_pml_material_texture_map(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "NATUR.PML"
            path.write_text(
                "\n".join([
                    "ZenGin Archive",
                    "[% zCMaterial 17408 0]",
                    "\tname=string:OWODFLGRASSMI4",
                    "\ttexture=string:OWODFLGRASSMI.TGA",
                    "[]",
                ]),
                encoding="latin1",
            )

            self.assertEqual(
                read_pml_material_texture_map(str(path)),
                {"owodflgrassmi4": "owodflgrassmi"},
            )

    def test_mesh_stem_from_material_name_uses_duplicate_slot(self):
        self.assertEqual(mesh_stem_from_material_name("OW_LOB_TREE_V9_1"), "ow_lob_tree_v9")

    def test_mesh_stem_from_material_name_ignores_non_slot_material(self):
        self.assertIsNone(mesh_stem_from_material_name("OWODFLGRASSMI"))


def zstring(value):
    return value.encode("ascii") + b"\0"


def chunk(chunk_id, parts):
    payload = b"".join(parts)
    size = 6 + len(payload)
    return chunk_id.to_bytes(2, "little") + size.to_bytes(4, "little") + payload


def material_chunk(material_name, texture_name):
    return chunk(0xAFFF, [
        chunk(0xA000, [zstring(material_name)]),
        chunk(0xA200, [
            chunk(0xA300, [zstring(texture_name)]),
        ]),
    ])


if __name__ == "__main__":
    unittest.main()

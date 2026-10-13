from __future__ import annotations

from pathlib import Path
import warnings

from daedalus_mock.builtins import UnimplementedBuiltinWarning
from daedalus_mock.interpreter import Interpreter
from daedalus_mock.linker import Linker, load_external_symbols
from daedalus_mock.parser import parse_document
from daedalus_mock.source_loader import load_manifest
from daedalus_mock.values import RuntimeObject

from .models import ArmorDefinition, WeaponDefinition


def _int_field(item: RuntimeObject, name: str) -> int:
    return int(item[name])


def _array_int_field(item: RuntimeObject, name: str, index: int) -> int:
    values = item[name]
    if not isinstance(values, list) or len(values) <= index:
        raise ValueError(f"{getattr(item, 'name', '<item>')}.{name}[{index}] is missing")
    return int(values[index])


def _weapon_type(flags: int, constants: dict[str, int], *, ranged: bool) -> str:
    candidates = (
        (("ITEM_BOW", "bow"), ("ITEM_CROSSBOW", "crossbow"))
        if ranged
        else (
            ("ITEM_SWD", "melee_1h"),
            ("ITEM_AXE", "melee_1h"),
            ("ITEM_2HD_SWD", "melee_2h"),
            ("ITEM_2HD_AXE", "melee_2h"),
        )
    )
    for constant_name, weapon_type in candidates:
        if flags & constants[constant_name]:
            return weapon_type
    return "ranged" if ranged else "melee"


def load_item_definitions(
    manifest_path: str | Path,
    external_symbols_path: str | Path,
) -> tuple[dict[str, WeaponDefinition], dict[str, ArmorDefinition]]:
    corpus = load_manifest(manifest_path)
    modules = [parse_document(document) for document in corpus.documents]
    externals = load_external_symbols(external_symbols_path)

    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        interpreter = Interpreter(Linker(externals).link(modules))

    constant_names = (
        "ITEM_KAT_NF",
        "ITEM_KAT_FF",
        "ITEM_KAT_ARMOR",
        "ITEM_SWD",
        "ITEM_AXE",
        "ITEM_2HD_SWD",
        "ITEM_2HD_AXE",
        "ITEM_BOW",
        "ITEM_CROSSBOW",
        "ATR_STRENGTH",
        "ATR_DEXTERITY",
        "DAM_BLUNT",
        "DAM_EDGE",
        "DAM_POINT",
        "PROT_BLUNT",
        "PROT_EDGE",
        "PROT_POINT",
        "PROT_FIRE",
        "PROT_MAGIC",
    )
    constants = {
        name: int(interpreter.get_global(name)) for name in constant_names
    }
    light_marker = str(interpreter.get_global("NAME_OneHandedLight"))

    definitions: dict[str, WeaponDefinition] = {}
    armors: dict[str, ArmorDefinition] = {}
    for item in interpreter.instances("C_ITEM"):
        mainflag = _int_field(item, "mainflag")
        if mainflag == constants["ITEM_KAT_ARMOR"]:
            instance = item.name.upper()
            armors[instance] = ArmorDefinition(
                instance=instance,
                display_name=str(item["name"]),
                protection_blunt=_array_int_field(
                    item, "protection", constants["PROT_BLUNT"]
                ),
                protection_edge=_array_int_field(
                    item, "protection", constants["PROT_EDGE"]
                ),
                protection_point=_array_int_field(
                    item, "protection", constants["PROT_POINT"]
                ),
                protection_fire=_array_int_field(
                    item, "protection", constants["PROT_FIRE"]
                ),
                protection_magic=_array_int_field(
                    item, "protection", constants["PROT_MAGIC"]
                ),
            )
            continue
        if mainflag == constants["ITEM_KAT_NF"]:
            required_stat = "strength"
            expected_attribute = constants["ATR_STRENGTH"]
            ranged = False
        elif mainflag == constants["ITEM_KAT_FF"]:
            required_stat = "dexterity"
            expected_attribute = constants["ATR_DEXTERITY"]
            ranged = True
        else:
            continue

        requirement_attribute = _array_int_field(item, "cond_atr", 2)
        required_value = _array_int_field(item, "cond_value", 2)
        has_no_requirement = requirement_attribute == 0 and required_value == 0
        if requirement_attribute != expected_attribute and not has_no_requirement:
            raise ValueError(
                f"{item.name} has unexpected cond_atr[2]={requirement_attribute}; "
                f"expected {expected_attribute} for {required_stat}"
            )
        dex_attribute = _array_int_field(item, "cond_atr", 1)
        dex_requirement = _array_int_field(item, "cond_value", 1)
        if (dex_attribute, dex_requirement) != (0, 0) and (
            ranged or dex_attribute != constants["ATR_DEXTERITY"] or dex_requirement <= 0
        ):
            raise ValueError(f"{item.name} has unsupported cond_atr[1] requirement")

        instance = item.name.upper()
        definitions[instance] = WeaponDefinition(
            instance=instance,
            display_name=str(item["name"]),
            weapon_type=_weapon_type(
                _int_field(item, "flags"), constants, ranged=ranged
            ),
            damage=_int_field(item, "damageTotal"),
            required_stat=required_stat,
            required_value=required_value,
            required_dexterity=dex_requirement,
            damage_type=(
                "blunt"
                if _int_field(item, "damagetype") & constants["DAM_BLUNT"]
                else "point"
                if _int_field(item, "damagetype") & constants["DAM_POINT"]
                else "edge"
            ),
            light_one_handed=(
                not ranged
                and _weapon_type(_int_field(item, "flags"), constants, ranged=False) == "melee_1h"
                and item["text"][1] == light_marker
            ),
        )

    if not definitions:
        raise ValueError("Daedalus item manifest did not materialize any weapons")
    return definitions, armors


def load_weapon_definitions(
    manifest_path: str | Path,
    external_symbols_path: str | Path,
) -> dict[str, WeaponDefinition]:
    weapons, _ = load_item_definitions(manifest_path, external_symbols_path)
    return weapons

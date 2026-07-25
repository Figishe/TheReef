from __future__ import annotations

from pathlib import Path


TOOL_ROOT = Path(__file__).resolve().parents[1]
REPO_ROOT = TOOL_ROOT.parents[1]

WEAPON_NAMES = {
    "ItMwRf_1H_Sword_Short_01_NAME": "Короткий меч",
    "ItMwRf_1H_Sword_Short_04_NAME": "Ранящий шип",
    "ItMwRf_2H_Staff_03_NAME": "Посох священника",
    "ItMwRf_1H_Mace_01_NAME": "Булава",
    "ItMwRf_1H_Mace_02_NAME": "Жалящая булава",
    "ItMwRf_1H_Sword_01_NAME": "Простой меч",
    "ItMwRf_1H_Sword_Long_01_NAME": "Длинный меч",
    "ItMwRf_2H_Sword_Old_01_NAME": "Ржавый двуручник",
    "ItRwRf_Bow_Small_02_NAME": "Лук для конника",
    "ItRwRf_Bow_Small_05_NAME": "Костяной лук",
    "ItRwRf_Bow_Long_02_NAME": "Осиновый лук",
    "ItMwRf_1H_Warhammer_03_NAME": "Тяжёлый молот",
    "ItMwRf_1H_Axe_03_NAME": "Тяжёлый топор",
    "ItMwRf_1H_Sword_Bastard_02_NAME": "Полуторный меч",
    "ItMwRf_2H_Axe_Old_01_NAME": "Старый двуручный топор",
    "ItMwRf_2H_Sword_Light_02_NAME": "Лёгкий двуручник",
    "ItMwRf_2H_Axe_Light_01_NAME": "Двуручный боевой топор",
    "ItRwRf_Bow_Long_03_NAME": "Ивовый лук",
    "ItRwRf_Bow_Long_06_NAME": "Усиленный длинный лук",
    "ItRwRf_Bow_War_01_NAME": "Боевой лук",
}

INSTANCE_MAPPING = {
    "ITMW_1H_SWORD_SHORT_01": "ITMWRF_1H_SWORD_SHORT_01",
    "ITMW_1H_SWORD_SHORT_04": "ITMWRF_1H_SWORD_SHORT_04",
    "ITMW_2H_STAFF_03": "ITMWRF_2H_STAFF_03",
    "ITMW_1H_MACE_01": "ITMWRF_1H_MACE_01",
    "ITMW_1H_MACE_02": "ITMWRF_1H_MACE_02",
    "ITMW_1H_SWORD_01": "ITMWRF_1H_SWORD_01",
    "ITMW_1H_SWORD_LONG_01": "ITMWRF_1H_SWORD_LONG_01",
    "ITMW_2H_SWORD_OLD_01": "ITMWRF_2H_SWORD_OLD_01",
    "ITRW_BOW_SMALL_02": "ITRWRF_BOW_SMALL_02",
    "ITRW_BOW_SMALL_05": "ITRWRF_BOW_SMALL_05",
    "ITRW_BOW_LONG_02": "ITRWRF_BOW_LONG_02",
}


def update_reef_text() -> bool:
    path = (
        REPO_ROOT
        / "Gothic"
        / "_work"
        / "data"
        / "Scripts"
        / "Content"
        / "TheReef"
        / "ReefText.d"
    )
    text = path.read_bytes().decode("cp1251")
    missing = {
        constant: name
        for constant, name in WEAPON_NAMES.items()
        if f"const string {constant} " not in text
    }
    if not missing:
        return False

    constants = "\r\n".join(
        f'const string {constant} = "{name}";'
        for constant, name in missing.items()
    )
    block = f"\r\n{constants}\r\n"
    path.write_bytes((text.rstrip("\r\n") + block).encode("cp1251"))
    return True


def update_source_lists() -> list[Path]:
    content_root = (
        REPO_ROOT / "Gothic" / "_work" / "data" / "Scripts" / "Content"
    )
    anchor = b"ITEMS\\REEFITEMS.D\r\n"
    replacement = (
        anchor
        + b"ITEMS\\REEFMELEEWEAPONS.D\r\n"
        + b"ITEMS\\REEFRANGEDWEAPONS.D\r\n"
    )
    changed: list[Path] = []
    path = content_root / "Reef.src"
    data = path.read_bytes()
    if b"ITEMS\\REEFMELEEWEAPONS.D" not in data:
        if data.count(anchor) != 1:
            raise RuntimeError(f"Expected one ReefItems source entry in {path}")
        path.write_bytes(data.replace(anchor, replacement, 1))
        changed.append(path)
    return changed


def update_world() -> int:
    path = (
        REPO_ROOT
        / "Gothic"
        / "_work"
        / "data"
        / "Worlds"
        / "TheReef"
        / "REEFCOAST_UC.ZEN"
    )
    data = path.read_bytes()
    changed = 0
    for old_instance, new_instance in INSTANCE_MAPPING.items():
        old = old_instance.encode("ascii")
        new = new_instance.encode("ascii")
        old_count = data.count(old)
        new_count = data.count(new)
        if old_count == 2 and new_count == 0:
            data = data.replace(old, new)
            changed += old_count
        elif old_count == 0 and new_count == 2:
            continue
        else:
            raise RuntimeError(
                f"Unexpected ZEN references for {old_instance}: "
                f"old={old_count}, new={new_count}"
            )
    if changed:
        path.write_bytes(data)
    return changed


def main() -> int:
    text_changed = update_reef_text()
    source_lists = update_source_lists()
    world_references = update_world()
    print(f"ReefText.d updated: {text_changed}")
    print(f"Source lists updated: {len(source_lists)}")
    print(f"ZEN references replaced: {world_references}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

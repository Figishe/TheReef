from __future__ import annotations

from pathlib import Path
import re

from .models import LootableNpcDefinition, WorldObject, ZenWorld


_EQUIP_ITEM = re.compile(
    r"\bEquipItem\s*\(\s*self\s*,\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)\s*;",
    re.IGNORECASE,
)

_MEATBUG_SPAWN = re.compile(
    r'\bWld_InsertNpc\s*\(\s*Meatbug\s*,\s*"([^"]+)"\s*\)\s*;',
    re.IGNORECASE,
)
_MEATBUG_DROP = re.compile(
    r'\bCreateInvItems\s*\(\s*self\s*,\s*(\w+)\s*,\s*(\d+)\s*\)\s*;',
    re.IGNORECASE,
)


def add_meatbug_loot(world: ZenWorld, content_root: str | Path) -> ZenWorld:
    root = Path(content_root)
    monster_text = (root / "AI/Monster/MST_Meatbug.d").read_text(encoding="cp1251")
    drops = _MEATBUG_DROP.findall(monster_text)
    if len(drops) != 1:
        raise ValueError("Expected one Meatbug CreateInvItems drop")
    item, quantity = drops[0]
    spawn_text = (root / "TheReef/Spawn.d").read_text(encoding="cp1251")
    waypoints = {waypoint.name.upper(): waypoint for waypoint in world.waypoints}
    objects = list(world.objects)
    for index, name in enumerate(_MEATBUG_SPAWN.findall(spawn_text), start=1):
        waypoint = waypoints.get(name.upper())
        if waypoint is None:
            raise ValueError(f"Meatbug spawn references missing waypoint: {name}")
        for copy in range(int(quantity)):
            objects.append(WorldObject(
                object_id=f"meatbug:{index}:{copy + 1}",
                instance=item.upper(),
                position=waypoint.position,
                source="monster:Meatbug",
            ))
    return ZenWorld(world.path, tuple(objects), world.waypoints)


def add_lootable_npc_weapons(
    world: ZenWorld,
    content_root: str | Path,
    definitions: tuple[LootableNpcDefinition, ...],
) -> ZenWorld:
    waypoint_by_name = {waypoint.name: waypoint for waypoint in world.waypoints}
    objects = list(world.objects)
    root = Path(content_root)

    for npc in definitions:
        waypoint = waypoint_by_name.get(npc.waypoint)
        if waypoint is None:
            raise ValueError(
                f"Lootable NPC {npc.instance} references missing waypoint: "
                f"{npc.waypoint}"
            )

        source_path = root / npc.source
        text = source_path.read_text(encoding="cp1251")
        uncommented = "\n".join(line.split("//", 1)[0] for line in text.splitlines())
        equipped_items = _EQUIP_ITEM.findall(uncommented)
        if not equipped_items:
            raise ValueError(
                f"Lootable NPC {npc.instance} has no EquipItem calls: {source_path}"
            )

        for index, instance in enumerate(equipped_items, start=1):
            objects.append(
                WorldObject(
                    object_id=f"npc:{npc.instance}:{index}",
                    instance=instance.upper(),
                    position=waypoint.position,
                    source=f"npc:{npc.instance}",
                    stage_override=npc.stage,
                )
            )

    return ZenWorld(
        path=world.path,
        objects=tuple(objects),
        waypoints=world.waypoints,
    )

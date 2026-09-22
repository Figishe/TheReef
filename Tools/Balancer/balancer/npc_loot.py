from __future__ import annotations

from pathlib import Path
import re

from .models import LootableNpcDefinition, WorldObject, ZenWorld


_EQUIP_ITEM = re.compile(
    r"\bEquipItem\s*\(\s*self\s*,\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)\s*;",
    re.IGNORECASE,
)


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

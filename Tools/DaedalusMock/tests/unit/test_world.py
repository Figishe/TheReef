import pytest

from daedalus_mock.values import RuntimeObject, TypeSpec
from daedalus_mock.waynet import MissingWaypointError, Waynet, Waypoint
from daedalus_mock.world import World


def _template(name: str, type_name: str = "C_NPC") -> RuntimeObject:
    return RuntimeObject.create(name, TypeSpec(type_name), {})


def _waynet() -> Waynet:
    return Waynet(
        (
            Waypoint("START", (0.0, 0.0, 0.0)),
            Waypoint("NEAR", (3.0, 4.0, 0.0)),
            Waypoint("FAR", (30.0, 40.0, 0.0)),
        )
    )


def test_repeated_insertion_creates_distinct_entities_and_live_lookup() -> None:
    world = World(_waynet())
    molerat = _template("Molerat")

    first = world.insert_npc(molerat, "START")
    second = world.insert_npc(molerat, "NEAR")

    assert first.id != second.id
    assert first.template is molerat
    assert world.lookup_npc(molerat) is first

    world.set_alive(first, False)

    assert world.is_dead(first)
    assert world.lookup_npc(molerat) is second


def test_placement_movement_routines_and_distances_are_immediate() -> None:
    world = World(_waynet())
    baron = world.place_npc(_template("NPC_Baron"), "START")
    rigger = world.place_npc(_template("NPC_Rigger"), "FAR")

    assert world.distance_to_waypoint(baron, "NEAR") == 5.0
    assert world.distance_between(baron, rigger) == 50.0

    world.move_to_waypoint(baron, "NEAR")
    world.move_to_entity(rigger, baron)
    world.set_routine(baron, "Rtn_Arrival_101")

    assert baron.position == (3.0, 4.0, 0.0)
    assert rigger.position == baron.position
    assert baron.routine == "rtn_arrival_101"


def test_world_rejects_unknown_waypoints() -> None:
    world = World(_waynet())

    with pytest.raises(MissingWaypointError, match="UNKNOWN"):
        world.insert_npc(_template("NPC"), "UNKNOWN")


def test_inventory_counts_and_equipped_armor_use_template_identity() -> None:
    world = World(_waynet())
    npc = world.insert_npc(_template("NPC_Rigger"), "START")
    soup = _template("ItFoSoup", "C_ITEM")
    another_soup = _template("ItFoSoup", "C_ITEM")
    armor = _template("ORG_ARMOR_L", "C_ITEM")

    world.add_items(npc, soup, 3)
    world.remove_items(npc, soup, 1)
    world.add_items(npc, another_soup, 5)
    world.equip_armor(npc, armor)

    assert world.item_count(npc, soup) == 2
    assert world.item_count(npc, another_soup) == 5
    assert world.equipped_armor(npc) is armor


def test_inventory_rejects_negative_counts_and_over_removal() -> None:
    world = World(_waynet())
    npc = world.insert_npc(_template("NPC"), "START")
    item = _template("Item", "C_ITEM")

    with pytest.raises(ValueError, match="positive"):
        world.add_items(npc, item, 0)
    with pytest.raises(ValueError, match="only has"):
        world.remove_items(npc, item, 1)

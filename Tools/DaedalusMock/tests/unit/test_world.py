from pathlib import Path
import warnings

import pytest

from daedalus_mock.builtins import (
    GothicRuntime,
    MissingWaypointWarning,
    TIER_A_BUILTINS,
    UnimplementedBuiltinWarning,
    gothic_builtin_registry,
)
from daedalus_mock.diagnostics import SourceLocation
from daedalus_mock.interpreter import Interpreter
from daedalus_mock.linker import (
    ExternalSymbols,
    Linker,
    load_external_symbols,
)
from daedalus_mock.parser import parse_document, parse_source
from daedalus_mock.source_loader import load_manifest
from daedalus_mock.symbols import Symbol, SymbolKind
from daedalus_mock.values import RuntimeObject, TypeSpec
from daedalus_mock.waynet import MissingWaypointError, Waynet, Waypoint
from daedalus_mock.world import Entity, RoutineEntry, World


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


def _call(
    runtime: GothicRuntime,
    name: str,
    *arguments: object,
    returns: str = "int",
) -> object:
    symbol = Symbol(
        name,
        SymbolKind.EXTERNAL_FUNCTION,
        TypeSpec(returns),
    )
    return runtime.registry.dispatch(
        symbol,
        arguments,
        SourceLocation(Path("Story/Test.d"), 1),
    )


def test_repeated_insertion_creates_distinct_entities_and_live_lookup() -> None:
    world = World(_waynet())
    molerat = _template("Molerat")

    first = world.insert_npc(molerat, "START")
    second = world.insert_npc(molerat, "NEAR")

    assert first.entity_id != second.entity_id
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


def test_routine_entries_use_half_open_intervals_and_cross_midnight() -> None:
    daytime = RoutineEntry("TA_Stand", 16, 33, 23, 0, "NEAR")
    overnight = RoutineEntry("TA_Stand", 23, 0, 6, 0, "FAR")

    assert not daytime.is_active(16, 32)
    assert daytime.is_active(16, 33)
    assert daytime.is_active(22, 59)
    assert not daytime.is_active(23, 0)

    assert overnight.is_active(23, 0)
    assert overnight.is_active(0, 0)
    assert overnight.is_active(5, 59)
    assert not overnight.is_active(6, 0)


def test_world_applies_active_routine_entry_immediately() -> None:
    world = World(_waynet())
    baron = world.insert_npc(_template("NPC_Baron"), "START")
    entries = (
        RoutineEntry("TA_Stand", 0, 0, 16, 33, "NEAR"),
        RoutineEntry("TA_Smalltalk", 16, 33, 24, 0, "FAR"),
    )

    world.apply_routine(baron, "detour", entries, 16, 33)

    assert baron.routine == "detour"
    assert baron.waypoint == "FAR"
    assert baron.action == "TA_Smalltalk"
    assert baron.routine_interval == ((16, 33), (24, 0))
    assert baron.position == (30.0, 40.0, 0.0)


def test_world_preserves_position_for_missing_routine_location() -> None:
    world = World(_waynet())
    baron = world.insert_npc(_template("NPC_Baron"), "START")

    world.apply_routine(
        baron,
        "missing",
        (RoutineEntry("TA_Stand", 0, 0, 24, 0, "UNKNOWN"),),
        12,
        0,
    )

    assert baron.waypoint == "UNKNOWN"
    assert not baron.routine_location_resolved
    assert baron.position == (0.0, 0.0, 0.0)


def test_entity_handle_delegates_script_fields_to_its_template() -> None:
    template = RuntimeObject.create(
        "NPC_Baron",
        TypeSpec("C_NPC"),
        {"id": 42, "aivar": [0, 0], "guild": 1},
    )
    entity = World(_waynet()).insert_npc(template, "START")

    entity.aivar[1] = 7
    entity.guild = 3

    assert template["aivar"] == [0, 7]
    assert template["guild"] == 3
    assert entity.id == 42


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


def test_tier_a_spawn_lookup_identity_and_validity() -> None:
    runtime = GothicRuntime(World(_waynet()))
    molerat = _template("Molerat")

    _call(runtime, "Wld_InsertNpc", molerat, "START", returns="void")
    _call(runtime, "Wld_InsertNpc", molerat, "NEAR", returns="void")
    first = _call(runtime, "Hlp_GetNpc", molerat, returns="C_NPC")

    assert isinstance(first, Entity)
    assert len(runtime.world.entities) == 2
    assert _call(runtime, "Hlp_IsValidNpc", first) == 1
    assert _call(runtime, "Hlp_IsValidNpc", None) == 0
    assert _call(runtime, "Hlp_GetInstanceID", first) == _call(
        runtime, "Hlp_GetInstanceID", molerat
    )


def test_tier_a_position_movement_death_and_routine() -> None:
    runtime = GothicRuntime(World(_waynet()))
    baron = runtime.world.insert_npc(_template("NPC_Baron"), "START")
    rigger = runtime.world.insert_npc(_template("NPC_Rigger"), "FAR")

    assert _call(runtime, "Npc_GetDistToWP", baron, "NEAR") == 5
    assert _call(runtime, "Npc_GetDistToNpc", baron, rigger) == 50

    _call(runtime, "AI_GotoWP", baron, "NEAR", returns="void")
    _call(runtime, "AI_GotoNpc", rigger, baron, returns="void")
    _call(runtime, "Npc_ExchangeRoutine", baron, "Rtn_Test", returns="void")

    assert baron.position == (3.0, 4.0, 0.0)
    assert rigger.position == baron.position
    assert baron.routine == "rtn_test"

    runtime.world.set_alive(baron, False)
    assert _call(runtime, "Npc_IsDead", baron) == 1


def test_npc_is_dead_resolves_dead_entity_from_template() -> None:
    runtime = GothicRuntime(World(_waynet()))
    shadowbeast = _template("Shadowbeast_Hunt")
    entity = runtime.world.insert_npc(shadowbeast, "START")
    runtime.world.set_alive(entity, False)

    assert _call(runtime, "Npc_IsDead", shadowbeast) == 1


def test_missing_position_returns_sentinel_and_diagnostic() -> None:
    runtime = GothicRuntime(World(_waynet()))
    missing = _template("NPC_Missing")

    result = _call(runtime, "Npc_GetDistToWP", missing, "START")

    assert result == runtime.missing_distance
    assert "NPC_Missing" in runtime.registry.diagnostics.messages[0]


def test_missing_waypoint_builtins_warn_and_do_not_raise() -> None:
    runtime = GothicRuntime(World(_waynet()))
    baron = runtime.world.insert_npc(_template("NPC_Baron"), "START")
    snap_before = baron.position

    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        _call(runtime, "Wld_InsertNpc", _template("NPC_Hermit"), "UNKNOWN", returns="void")
        _call(runtime, "AI_GotoWP", baron, "UNKNOWN", returns="void")
        _call(runtime, "AI_Teleport", baron, "UNKNOWN", returns="void")

    missing = [
        warning
        for warning in caught
        if issubclass(warning.category, MissingWaypointWarning)
    ]
    assert len(missing) == 3
    assert len(runtime.world.entities) == 1
    assert baron.position == snap_before
    assert runtime.registry.diagnostics.messages == (
        "cannot insert NPC_Hermit: waypoint 'UNKNOWN' is missing",
        "cannot move NPC_Baron: waypoint 'UNKNOWN' is missing",
        "cannot move NPC_Baron: waypoint 'UNKNOWN' is missing",
    )


def test_tier_a_inventory_and_equipment_builtins_use_identity() -> None:
    runtime = GothicRuntime(World(_waynet()))
    source = runtime.world.insert_npc(_template("Source"), "START")
    target = runtime.world.insert_npc(_template("Target"), "NEAR")
    soup = _template("ItFoSoup", "C_ITEM")
    same_name = _template("ItFoSoup", "C_ITEM")
    armor = _template("ORG_ARMOR_L", "C_ITEM")

    _call(runtime, "CreateInvItems", source, soup, 3, returns="void")
    _call(runtime, "Npc_GiveItem", source, same_name, returns="void")
    _call(runtime, "B_GiveInvItems", source, target, soup, 2, returns="void")
    _call(runtime, "Npc_RemoveInvItems", source, soup, 1, returns="void")
    _call(runtime, "EquipItem", target, armor, returns="void")

    assert _call(runtime, "Npc_HasItems", source, soup) == 0
    assert _call(runtime, "Npc_HasItems", source, same_name) == 1
    assert _call(runtime, "Npc_HasItems", target, soup) == 2
    assert _call(runtime, "Npc_GetEquippedArmor", target, returns="C_ITEM") is armor
    assert _call(runtime, "Hlp_IsItem", armor, armor) == 1
    assert _call(runtime, "Hlp_IsItem", armor, same_name) == 0


def test_give_inv_items_with_zero_count_is_a_noop() -> None:
    runtime = GothicRuntime(World(_waynet()))
    source = runtime.world.insert_npc(_template("Source"), "START")
    target = runtime.world.insert_npc(_template("Target"), "NEAR")
    meat = _template("ItFoMoleratMeatRaw", "C_ITEM")

    _call(runtime, "B_GiveInvItems", source, target, meat, 0, returns="void")

    assert runtime.world.item_count(source, meat) == 0
    assert runtime.world.item_count(target, meat) == 0


def test_template_loadout_is_copied_to_each_spawned_entity() -> None:
    runtime = GothicRuntime(World(_waynet()))
    npc = _template("NPC_Baron")
    bolts = _template("ItAmBolt", "C_ITEM")
    armor = _template("GRD_ARMOR_M", "C_ITEM")

    _call(runtime, "CreateInvItems", npc, bolts, 20, returns="void")
    _call(runtime, "EquipItem", npc, armor, returns="void")
    _call(runtime, "Wld_InsertNpc", npc, "START", returns="void")
    _call(runtime, "Wld_InsertNpc", npc, "NEAR", returns="void")

    first, second = runtime.world.entities
    assert runtime.world.item_count(first, bolts) == 20
    assert runtime.world.item_count(second, bolts) == 20
    assert runtime.world.equipped_armor(first) is armor
    assert runtime.world.equipped_armor(second) is armor


def test_interpreter_initializers_use_tier_a_template_loadout_without_warning() -> None:
    module = parse_source(
        """
        class C_NPC { var int id; };
        class C_ITEM { var int id; };
        var C_NPC self;
        instance Bolts(C_ITEM);
        instance Armor(C_ITEM);
        instance Baron(C_NPC) {
            CreateInvItems(self, Bolts, 20);
            EquipItem(self, Armor);
        };
        """,
        "Story/NPC/Test.d",
    )
    externals = ExternalSymbols(
        functions=(
            ("CreateInvItems", TypeSpec("void")),
            ("EquipItem", TypeSpec("void")),
        )
    )
    runtime = GothicRuntime(World(_waynet()))

    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        interpreter = Interpreter(
            Linker(externals).link([module]),
            builtin_registry=runtime.registry,
        )

    baron = interpreter.get_instance("Baron")
    bolts = interpreter.get_instance("Bolts")
    armor = interpreter.get_instance("Armor")
    entity = runtime.world.insert_npc(baron, "START")

    assert runtime.world.item_count(entity, bolts) == 20
    assert runtime.world.equipped_armor(entity) is armor
    assert not [
        warning
        for warning in caught
        if issubclass(warning.category, UnimplementedBuiltinWarning)
    ]


def test_tier_a_dialogue_state_choices_and_debug_override() -> None:
    runtime = GothicRuntime(World(_waynet()))
    npc = _template("NPC_Rigger")
    runtime.world.insert_npc(npc, "START")
    info = RuntimeObject.create(
        "DIA_Test",
        TypeSpec("C_INFO"),
        {"npc": npc, "important": 1},
    )
    callback = Symbol("Choice", SymbolKind.FUNCTION, TypeSpec("void"))

    runtime.set_info_available(info, True)
    assert _call(runtime, "Npc_CheckInfo", npc, 1) == 1
    assert _call(runtime, "Npc_KnowsInfo", npc, info) == 0

    _call(runtime, "Info_AddChoice", info, "Answer", callback, returns="void")
    _call(runtime, "AI_ProcessInfos", npc, returns="void")
    _call(runtime, "MIS_Debug_SetKnowsInfo", info, 1, returns="void")

    assert runtime.choices(info)[0].text == "Answer"
    assert runtime.choices(info)[0].callback is callback
    assert runtime.dialogue_active
    assert _call(runtime, "Npc_KnowsInfo", npc, info) == 1

    _call(runtime, "Info_ClearChoices", info, returns="void")
    _call(runtime, "AI_StopProcessInfos", npc, returns="void")

    assert runtime.choices(info) == ()
    assert not runtime.dialogue_active


def test_tier_a_clock_handles_normal_and_wrapped_ranges() -> None:
    runtime = GothicRuntime(World(_waynet()))

    _call(runtime, "Wld_SetTime", 23, 30, returns="void")

    assert _call(runtime, "Wld_IsTime", 22, 0, 1, 0) == 1
    assert _call(runtime, "Wld_IsTime", 9, 0, 17, 0) == 0


def test_tier_a_string_helpers_match_story_debug_parser_contract() -> None:
    runtime = GothicRuntime(World(_waynet()))

    assert _call(runtime, "STR_SplitCount", " bridge", " ") == 2
    assert _call(runtime, "STR_Split", " bridge", " ", 1, returns="string") == (
        "bridge"
    )
    assert _call(runtime, "STR_Upper", "bridge", returns="string") == "BRIDGE"
    assert _call(runtime, "Hlp_StrCmp", "BRIDGE", "BRIDGE") == 1
    assert _call(
        runtime,
        "ConcatStrings",
        "Story checkpoint applied: ",
        "BRIDGE",
        returns="string",
    ) == "Story checkpoint applied: BRIDGE"


def test_every_tier_a_builtin_is_registered_without_fallback_warning() -> None:
    runtime = GothicRuntime(World(_waynet()))
    registry = gothic_builtin_registry(runtime)

    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        for name in TIER_A_BUILTINS:
            assert registry.is_registered(name)

    assert not [
        warning
        for warning in caught
        if issubclass(warning.category, UnimplementedBuiltinWarning)
    ]


def test_mvp_initialization_has_no_tier_a_fallback_warnings() -> None:
    project_dir = Path(__file__).parents[2]
    corpus = load_manifest(project_dir / "config" / "thereef_mvp.toml")
    modules = [parse_document(document) for document in corpus.documents]
    externals = load_external_symbols(
        project_dir / "config" / "external_symbols.toml"
    )
    waynet = Waynet.load(
        project_dir / "fixtures" / "reefcoast_waynet.json"
    )
    runtime = GothicRuntime(World(waynet))

    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        Interpreter(
            Linker(externals).link(modules),
            builtin_registry=runtime.registry,
        )

    fallback_messages = [
        str(warning.message)
        for warning in caught
        if issubclass(warning.category, UnimplementedBuiltinWarning)
    ]
    assert not [
        name
        for name in TIER_A_BUILTINS
        if any(f"builtin {name}(" in message for message in fallback_messages)
    ]

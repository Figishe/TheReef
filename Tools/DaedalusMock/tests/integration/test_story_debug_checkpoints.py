import re
import warnings
from pathlib import Path

import pytest

from daedalus_mock import TheReefGame, TheReefProject
from daedalus_mock.builtins import (
    MissingWaypointWarning,
    UnimplementedBuiltinWarning,
)


def _call(game: TheReefGame, function: str) -> None:
    game.interpreter.call(function)


def _completed(game: TheReefGame) -> int:
    return game.script.int("MIS_COMPLETED")


def _mark_known(game: TheReefGame, name: str) -> None:
    game.runtime.mark_info_known(game.dialogue.info(name))


def _function_body(path: Path, name: str) -> str:
    source = path.read_text(encoding="cp1251")
    match = re.search(
        rf"func void {name}\(\)\s*\{{(?P<body>.*?)\n\}};",
        source,
        re.DOTALL,
    )
    assert match is not None
    return match.group("body")


@pytest.fixture
def testreefcoast_game(reef_project: TheReefProject) -> TheReefGame:
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        game = reef_project.new_game(
            "TESTREEFCOAST",
            hero_waypoint="CAMP_REACHED_BARON",
        )

    game.world.place_npc("NPC_Baron", "CAMP_REACHED_BARON")
    game.world.place_npc("NPC_Rigger", "CAMP_REACHED_RIGGER")
    try:
        game.npc("NPC_Hermit")
    except ValueError:
        game.world.place_npc("NPC_Hermit", "HERMIT_BENCH")
    return game


def test_finish_arrival_does_not_finish_intro(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.script.set_int("ArrivedToReefCoast", 0)

    game.interpreter.call("MIS_Debug_Finish_Arrival")

    assert game.script.int("MIS_Arrival_status") == _completed(game)
    assert game.script.int("ArrivedToReefCoast") == 0


def test_finish_riggers_greed_does_not_change_arrival(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.script.set_int("MIS_Arrival_status", 77)

    game.interpreter.call("MIS_Debug_Finish_RiggersGreed")

    assert game.knows_info("DIA_Rigger_TripleSalary")
    assert game.script.int("MIS_Arrival_status") == 77


def test_finish_destroyed_bridge_does_not_change_arrival(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.script.set_int("MIS_Arrival_status", 77)

    game.interpreter.call("MIS_Debug_Finish_DestroyedBridge")

    assert game.script.int("MIS_DestroyedBridge_status") == _completed(game)
    assert game.script.int("MIS_Arrival_status") == 77


def test_finish_hunt_does_not_change_destroyed_bridge(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.script.set_int("MIS_DestroyedBridge_status", 77)

    game.interpreter.call("MIS_Debug_Finish_Hunt")

    assert game.script.int("MIS_Hunt_status") == _completed(game)
    assert game.script.int("MIS_DestroyedBridge_status") == 77


def test_finish_detour_does_not_change_neighboring_missions(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    for status in (
        "MIS_Hunt_status",
        "MIS_Headache_status",
        "MIS_Ascent_status",
    ):
        game.script.set_int(status, 77)

    game.interpreter.call("MIS_Debug_Finish_Detour")

    assert game.script.int("MIS_Detour_status") == _completed(game)
    assert game.script.int("MIS_Hunt_status") == 77
    assert game.script.int("MIS_Headache_status") == 77
    assert game.script.int("MIS_Ascent_status") == 77


def test_finish_headache_completes_only_headache(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.script.set_int("MIS_Detour_status", 77)
    game.script.set_int("MIS_WindCatcher_status", 77)

    game.interpreter.call("MIS_Debug_Finish_Headache")

    assert game.script.int("MIS_Headache_status") == _completed(game)
    assert game.script.int("MIS_Detour_status") == 77
    assert game.script.int("MIS_WindCatcher_status") == 77
    assert game.knows_info("DIA_Hermit_HerbsAsk")
    assert game.knows_info("DIA_Baron_HerbsDelivered")


def test_enter_crossbow_skips_stolen_crossbow_dialogue(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.world.give_item("hero", "ItRw_Crossbow_Baron", 2)
    game.world.give_item("NPC_Baron", "ItRw_Crossbow_Baron", 3)

    game.interpreter.call("MIS_Debug_Enter_Crossbow")

    assert game.script.int("HarpiesAttackedCamp") == 1
    assert game.script.int("HeroDefeatedHarpiesInFortEarlier") == 0
    assert game.script.int("MIS_Crossbow_status") == game.script.int("MIS_ACTIVE")
    assert not game.knows_info("DIA_Baron_CrossbowStolen")
    assert game.world.item_count("hero", "ItRw_Crossbow_Baron") == 0
    assert game.world.item_count("NPC_Baron", "ItRw_Crossbow_Baron") == 0


def test_finish_crossbow_returns_exactly_one_crossbow(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.interpreter.call("MIS_Debug_Enter_Crossbow")
    game.world.give_item("hero", "ItRw_Crossbow_Baron", 2)
    game.world.give_item("NPC_Baron", "ItRw_Crossbow_Baron", 3)

    game.interpreter.call("MIS_Debug_Finish_Crossbow")

    assert game.world.item_count("hero", "ItRw_Crossbow_Baron") == 0
    assert game.world.item_count("NPC_Baron", "ItRw_Crossbow_Baron") == 1
    assert game.knows_info("DIA_Baron_CrossbowReturn")
    assert game.script.int("MIS_Crossbow_status") == _completed(game)


def test_crossbow_stolen_checkpoint_inserts_the_world_item() -> None:
    path = Path(
        "Gothic/_work/data/Scripts/Content/Story/Missions/MIS_Crossbow.d"
    )
    body = _function_body(path, "MIS_Debug_Apply_CrossbowStolen")

    assert 'Wld_InsertItem(ItRw_Crossbow_Baron, "NEST_CROSSBOW")' in body


def test_finish_crossbow_synchronously_equips_the_restored_baron_crossbow() -> None:
    path = Path(
        "Gothic/_work/data/Scripts/Content/Story/Missions/MIS_Crossbow.d"
    )
    body = _function_body(path, "MIS_Debug_Finish_Crossbow")

    assert "EquipItem(Baron, ItRw_Crossbow_Baron);" in body


def test_clear_windcatcher_resets_all_checkpoint_state(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.script.set_int("MIS_WindCatcher_status", 77)
    game.script.set_int("WindCatcherHeardMutter", 1)
    game.script.set_int("Knows_GetBFWings", 1)
    game.script.set_int("HermitMutterTheme", 77)
    _mark_known(game, "DIA_Hermit_WindcatcherWhatWings")
    _mark_known(game, "DIA_Hermit_WindcatcherDeliverWings")

    game.interpreter.call("MIS_Debug_Clear_WindCatcher")

    assert game.script.int("MIS_WindCatcher_status") == game.script.int(
        "MIS_INACTIVE"
    )
    assert game.script.int("WindCatcherHeardMutter") == 0
    assert game.script.int("Knows_GetBFWings") == 0
    assert game.script.int("HermitMutterTheme") == game.script.int(
        "MUTTER_SHIPWRECK"
    )
    assert not game.knows_info("DIA_Hermit_WindcatcherWhatWings")
    assert not game.knows_info("DIA_Hermit_WindcatcherDeliverWings")


def test_finish_windcatcher_does_not_change_headache(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.script.set_int("MIS_Headache_status", 77)
    game.script.set_int("Knows_GetBFWings", 0)
    game.script.set_int("HermitMutterTheme", 77)

    game.interpreter.call("MIS_Debug_Finish_WindCatcher")

    assert game.script.int("MIS_WindCatcher_status") == _completed(game)
    assert game.script.int("MIS_Headache_status") == 77
    assert game.script.int("WindCatcherHeardMutter") == 1
    assert game.script.int("Knows_GetBFWings") == 1
    assert game.script.int("HermitMutterTheme") == game.script.int(
        "MUTTER_SHIPWRECK"
    )
    assert game.knows_info("DIA_Hermit_WindcatcherWhatWings")
    assert game.knows_info("DIA_Hermit_WindcatcherDeliverWings")


def test_enter_foliant_starts_level_one_without_finding_book(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    _mark_known(game, "DIA_Rigger_AscentBaseCargo")
    game.world.place_npc("NPC_Hermit", "CAMP_REACHED_BARON")
    for npc in ("hero", "NPC_Baron", "NPC_Hermit", "NPC_Rigger"):
        game.world.give_item(npc, "ItWrMagicFoliant", 2)

    game.interpreter.call("MIS_Debug_Enter_Foliant")
    game.interpreter.call("MIS_Debug_Enter_Foliant")

    assert game.script.int("MIS_Ascent_status") == game.script.int("MIS_ACTIVE")
    assert game.script.int("AscentLevel") == 1
    assert not game.knows_info("DIA_Rigger_AscentBaseCargo")
    assert not game.knows_info("DIA_Rigger_AscentFoliantFound")
    assert game.world.item_count("hero", "ItWrMagicFoliant") == 0
    assert game.world.item_count("NPC_Baron", "ItWrMagicFoliant") == 0
    assert game.world.item_count("NPC_Hermit", "ItWrMagicFoliant") == 0
    assert game.world.item_count("NPC_Rigger", "ItWrMagicFoliant") == 1
    assert game.npc("NPC_Rigger").waypoint == "REEF_LEVEL1_RIGGER"


def test_finish_ascent_completes_level_two_only(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.script.set_int("MIS_Headache_status", 77)

    game.interpreter.call("MIS_Debug_Finish_Ascent")

    assert game.script.int("MIS_Ascent_status") == _completed(game)
    assert game.script.int("AscentLevel") == 2
    assert game.script.int("MIS_Headache_status") == 77


@pytest.mark.parametrize(
    ("checkpoint", "world"),
    (
        ("Bridge", "reefcoast"),
        ("Hunt", "reefcoast"),
        ("Slope", "reefcoast"),
        ("Wreck", "reefcoast"),
        ("Camp", "reefcoast"),
        ("Crossbow", "testreefcoast"),
        ("Foliant", "testreefcoast"),
    ),
)
def test_all_story_checkpoint_functions_are_callable(
    reefcoast_game: TheReefGame,
    testreefcoast_game: TheReefGame,
    checkpoint: str,
    world: str,
) -> None:
    game = (
        testreefcoast_game
        if world == "testreefcoast"
        else reefcoast_game
    )
    _call(game, f"StoryDebug_Goto_{checkpoint}")


def test_bridge_checkpoint_stops_before_bridge_dialogue(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    _call(game, "StoryDebug_Goto_Bridge")

    assert game.script.int("MIS_Arrival_status") == game.script.int(
        "MIS_COMPLETED"
    )
    assert not game.knows_info("DIA_Baron_ReachDestroyedBridge")
    assert game.npc("NPC_Baron").waypoint == "BRIDGE_OBSERVE_BARON"


def test_configured_checkpoint_is_applied_only_once(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.interpreter.set_global("DbgStorySkipStage", "bridge")

    _call(game, "StoryDebug_ApplyConfiguredCheckpoint")
    game.script.set_int("MIS_Arrival_status", 77)
    _call(game, "StoryDebug_ApplyConfiguredCheckpoint")

    assert game.script.int("DbgStoryCheckpointApplied") == 1
    assert game.script.int("MIS_Arrival_status") == 77


def test_hunt_checkpoint_stops_before_hunt_dialogue(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    _call(game, "StoryDebug_Goto_Hunt")

    assert game.script.int("MIS_DestroyedBridge_status") == game.script.int(
        "MIS_ACTIVE"
    )
    assert game.knows_info("DIA_Rigger_PlanksFoundInBarn")
    assert not game.knows_info("DIA_Rigger_PlanksDelivered")
    assert not game.knows_info("DIA_Baron_GoHunt")


def test_slope_checkpoint_stops_before_slope_dialogue(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    _call(game, "StoryDebug_Goto_Slope")

    assert game.script.int("MIS_Hunt_status") == game.script.int(
        "MIS_COMPLETED"
    )
    assert game.knows_info("DIA_Baron_RoadRockslideObserve")
    assert not game.knows_info("DIA_Rigger_SlopeApproach")
    assert game.npc("NPC_Rigger").waypoint == "SLOPE_APPROACH_RIGGER"


def test_wreck_checkpoint_stops_before_wreck_dialogue(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    _call(game, "StoryDebug_Goto_Wreck")

    assert game.knows_info("DIA_Rigger_SlopeApproach")
    assert not game.knows_info("DIA_Rigger_WreckFirstImpression")
    assert game.npc("NPC_Rigger").waypoint == "DETOUR_SHIP_OBSERVE_RIGGER"


def test_camp_checkpoint_stops_before_camp_reached_dialogue(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    _call(game, "StoryDebug_Goto_Camp")

    assert game.script.int("DetourCampPrepared") == 1
    assert not game.knows_info("DIA_Baron_CampReached")
    assert game.npc("NPC_Baron").waypoint == "CAMP_REACHED_BARON"


def test_crossbow_checkpoint_keeps_parallel_missions_explicit(
    testreefcoast_game: TheReefGame,
) -> None:
    game = testreefcoast_game
    game.world.give_item("hero", "ItPl_HeadacheHerb", 2)

    _call(game, "StoryDebug_Goto_Crossbow")

    assert game.script.int("MIS_Detour_status") == game.script.int(
        "MIS_COMPLETED"
    )
    assert game.script.int("MIS_Headache_status") == game.script.int(
        "MIS_ACTIVE"
    )
    assert game.script.int("MIS_WindCatcher_status") == game.script.int(
        "MIS_ACTIVE"
    )
    assert game.script.int("MIS_Ascent_status") == game.script.int("MIS_ACTIVE")
    assert game.script.int("MIS_Crossbow_status") == game.script.int(
        "MIS_ACTIVE"
    )
    assert game.script.int("AscentLevel") == 1
    assert game.knows_info("DIA_Hermit_HerbsAsk")
    assert game.world.item_count("hero", "ItPl_HeadacheHerb") == 1
    assert not game.knows_info("DIA_Baron_CrossbowStolen")
    assert game.world.item_count("NPC_Baron", "ItRw_Crossbow_Baron") == 0
    assert game.npc("NPC_Rigger").waypoint == "CAMP_REACHED_RIGGER"


def test_foliant_checkpoint_stops_before_foliant_dialogue(
    testreefcoast_game: TheReefGame,
) -> None:
    game = testreefcoast_game

    _call(game, "StoryDebug_Goto_Foliant")

    assert game.script.int("MIS_Headache_status") == game.script.int(
        "MIS_COMPLETED"
    )
    assert game.script.int("MIS_WindCatcher_status") == game.script.int(
        "MIS_ACTIVE"
    )
    assert game.script.int("MIS_Crossbow_status") == game.script.int(
        "MIS_ACTIVE"
    )
    assert game.script.int("MIS_Ascent_status") == game.script.int("MIS_ACTIVE")
    assert game.script.int("AscentLevel") == 1
    assert not game.knows_info("DIA_Rigger_AscentFoliantFound")
    assert game.world.item_count("hero", "ItWrMagicFoliant") == 0
    assert game.world.item_count("NPC_Rigger", "ItWrMagicFoliant") == 1
    assert game.npc("NPC_Rigger").waypoint == "REEF_LEVEL1_RIGGER"


STORY_HELP = "goto story bridge|hunt|slope|wreck|camp|crossbow|foliant"


def test_goto_story_help_and_unknown_input_are_side_effect_free(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    before = (
        game.script.int("MIS_Arrival_status"),
        game.script.int("MIS_Detour_status"),
        game.npc("NPC_Baron").position,
    )

    assert game.interpreter.call("CC_GotoStory", "") == STORY_HELP
    assert game.interpreter.call("CC_GotoStory", " help") == STORY_HELP
    assert game.interpreter.call("CC_GotoStory", " unknown") == STORY_HELP
    assert game.interpreter.call("CC_GotoStory", " bridge extra") == STORY_HELP

    after = (
        game.script.int("MIS_Arrival_status"),
        game.script.int("MIS_Detour_status"),
        game.npc("NPC_Baron").position,
    )
    assert after == before


@pytest.mark.parametrize(
    ("checkpoint", "world"),
    (
        ("bridge", "REEFCOAST"),
        ("hunt", "REEFCOAST"),
        ("slope", "REEFCOAST"),
        ("wreck", "REEFCOAST"),
        ("camp", "REEFCOAST"),
        ("crossbow", "TESTREEFCOAST"),
        ("foliant", "TESTREEFCOAST"),
    ),
)
def test_goto_story_dispatches_every_public_checkpoint(
    reef_project,
    checkpoint: str,
    world: str,
) -> None:
    game = reef_project.new_game(world)

    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always", MissingWaypointWarning)
        result = game.interpreter.call("CC_GotoStory", f" {checkpoint}")

    assert result == f"Story checkpoint applied: {checkpoint.upper()}"
    assert not [
        warning
        for warning in caught
        if issubclass(warning.category, MissingWaypointWarning)
    ]


def test_debug_config_exposes_story_checkpoint_stage() -> None:
    globals_source = Path(
        "Gothic/_work/data/Scripts/Content/TheReef/TheReefStoryGlobals.d"
    ).read_text(encoding="cp1251")
    ini_source = Path("Gothic/system/TheReef.ini").read_text(encoding="cp1251")

    assert 'MEM_GetModOpt("THEREEF_DEBUG", "DbgStorySkipStage")' in globals_source
    assert "DbgStorySkipStage=" in ini_source


def test_manual_goto_story_remembers_stage_in_process() -> None:
    globals_source = Path(
        "Gothic/_work/data/Scripts/Content/TheReef/TheReefStoryGlobals.d"
    ).read_text(encoding="cp1251")
    debug_source = Path(
        "Gothic/_work/data/Scripts/Content/TheReef/StoryDebug.d"
    ).read_text(encoding="cp1251")

    assert 'MEM_SetModOptTransient("THEREEF_DEBUG", "DbgStorySkipStage", stage)' in (
        globals_source
    )
    assert "RememberTheReefDebugStage(checkpoint);" in debug_source


def test_post_bridge_equipment_is_deferred_by_one_frame() -> None:
    debug_path = Path(
        "Gothic/_work/data/Scripts/Content/TheReef/StoryDebug.d"
    )
    prepare_body = _function_body(
        debug_path,
        "StoryDebug_PrepareChapterTwoHero",
    )
    equip_body = _function_body(
        debug_path,
        "StoryDebug_EquipChapterTwoHero",
    )

    assert "FF_ApplyExt(StoryDebug_EquipChapterTwoHero, 0, 1);" in prepare_body
    assert "EquipItem(hero, ItMw_1H_Nailmace_01);" in equip_body
    assert "EquipItem(hero, RF_ARMOR_BARN);" in equip_body
    assert "EquipItem(" not in prepare_body
    assert "FF_ApplyOnce(StoryDebug_EquipChapterTwoHero);" not in prepare_body


def test_coast_startup_applies_configured_story_checkpoint_once() -> None:
    startup = Path(
        "Gothic/_work/data/Scripts/Content/Story/Startup.d"
    ).read_text(encoding="cp1251")

    globals_source = Path(
        "Gothic/_work/data/Scripts/Content/TheReef/TheReefStoryGlobals.d"
    ).read_text(encoding="cp1251")
    debug_source = Path(
        "Gothic/_work/data/Scripts/Content/TheReef/StoryDebug.d"
    ).read_text(encoding="cp1251")

    assert "FF_ApplyExt(StoryDebug_ApplyConfiguredCheckpoint, 0, 1);" in startup
    assert "FF_ApplyOnce(StoryDebug_ApplyConfiguredCheckpoint);" not in startup
    assert "var int DbgStoryCheckpointApplied;" in globals_source
    assert "if (DbgStoryCheckpointApplied)" in debug_source


def test_startup_registers_only_goto_story() -> None:
    startup = (
        Path(__file__).parents[4]
        / "Gothic/_work/data/Scripts/Content/Story/Startup.d"
    ).read_text(encoding="cp1251")

    assert 'CC_Register(CC_GotoStory, "goto story"' in startup
    assert "CC_GotoMission" not in startup
    assert '"goto mission"' not in startup

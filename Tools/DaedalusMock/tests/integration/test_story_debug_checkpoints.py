import re
from pathlib import Path

from daedalus_mock import TheReefGame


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


def test_enter_crossbow_recreates_stolen_crossbow_checkpoint(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    game.world.give_item("hero", "ItRw_Crossbow_Baron", 2)
    game.world.give_item("NPC_Baron", "ItRw_Crossbow_Baron", 3)

    game.interpreter.call("MIS_Debug_Enter_Crossbow")

    assert game.script.int("HarpiesAttackedCamp") == 1
    assert game.script.int("HeroDefeatedHarpiesInFortEarlier") == 0
    assert game.script.int("MIS_Crossbow_status") == game.script.int("MIS_ACTIVE")
    assert game.knows_info("DIA_Baron_CrossbowStolen")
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

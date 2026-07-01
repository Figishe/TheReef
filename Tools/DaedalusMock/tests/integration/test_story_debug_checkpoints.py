from daedalus_mock import TheReefGame


def _completed(game: TheReefGame) -> int:
    return game.script.int("MIS_COMPLETED")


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

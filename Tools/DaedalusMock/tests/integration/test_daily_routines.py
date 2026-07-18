from daedalus_mock import TheReefGame


def test_rigger_camp_reached_routine_uses_live_time_boundaries(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    game.world.set_time(16, 32)
    game.world.exchange_routine("NPC_Rigger", "camp_reached_arrival")

    rigger = game.npc("NPC_Rigger")
    assert rigger.waypoint == "ROAD_ROCKSLIDE_RIGGER"
    assert rigger.action == "TA_Stand"
    assert rigger.routine_interval == ((0, 0), (16, 33))

    game.world.set_time(16, 33)

    rigger = game.npc("NPC_Rigger")
    assert rigger.waypoint == "CAMP_REACHED_RIGGER"
    assert rigger.routine_location_resolved


def test_rigger_inspects_rocks_after_reaching_ascent_level_zero(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    game.world.set_time(17, 19)
    game.world.exchange_routine("NPC_Rigger", "reef_level0")

    rigger = game.npc("NPC_Rigger")
    assert rigger.waypoint == "CAMP_REACHED_RIGGER"
    assert rigger.action == "TA_Stand"

    game.world.set_time(17, 20)

    rigger = game.npc("NPC_Rigger")
    assert rigger.waypoint == "REEF_LEVEL0_RIGGER"
    assert rigger.action == "TA_RiggerInspectRock"
    assert rigger.routine_location_resolved

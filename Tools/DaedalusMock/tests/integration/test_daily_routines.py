from daedalus_mock import TheReefGame


def test_rigger_detour_camp_routine_uses_live_time_boundaries(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    game.world.set_time(16, 32)
    game.world.exchange_routine("NPC_Rigger", "detour_camp_arrival")

    rigger = game.npc("NPC_Rigger")
    assert rigger.waypoint == "ROAD_ROCKSLIDE_RIGGER"
    assert rigger.action == "TA_Stand"
    assert rigger.routine_interval == ((0, 0), (16, 33))

    game.world.set_time(16, 33)

    rigger = game.npc("NPC_Rigger")
    assert rigger.waypoint == "DETOUR_CAMP_RIGGER"
    assert not rigger.routine_location_resolved

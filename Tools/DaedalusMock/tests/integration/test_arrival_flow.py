import warnings

from daedalus_mock import TheReefGame
from daedalus_mock.builtins import UnimplementedBuiltinWarning


def _new_game() -> TheReefGame:
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        return TheReefGame.new_game("REEFCOAST")


def test_arrival_important_infos_start_mission_and_party_routines() -> None:
    game = _new_game()

    game.goto_wp("ARRIVAL_BARON")
    game.talk_to("NPC_Baron")

    assert game.knows_info("DIA_Baron_ArrivalBoat")

    game.goto_wp("ARRIVAL_RIGGER")
    rigger_dialogue = game.talk_to("NPC_Rigger").snapshot()

    assert rigger_dialogue.ended
    assert game.knows_info("DIA_Rigger_ArrivalRigger")
    assert game.script.int("MIS_Arrival_status") == game.script.int("MIS_ACTIVE")
    assert game.npc("NPC_Baron").routine == "to_bridge"
    assert game.npc("NPC_Rigger").routine == "to_bridge"

    party_member = game.script.int("AIV_PARTYMEMBER")
    baron = game.interpreter.get_instance("NPC_Baron")
    rigger = game.interpreter.get_instance("NPC_Rigger")
    assert baron["aivar"][party_member] == 1
    assert rigger["aivar"][party_member] == 1

import warnings

from daedalus_mock import TheReefGame
from daedalus_mock.builtins import UnimplementedBuiltinWarning


def _new_game() -> TheReefGame:
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        return TheReefGame.new_game("REEFCOAST")


def _mark_known(game: TheReefGame, name: str) -> None:
    game.runtime.mark_info_known(game.dialogue.info(name))


def test_destroyed_bridge_condition_choices_and_followup_state() -> None:
    game = _new_game()
    _mark_known(game, "DIA_Baron_ArrivalBoat")
    _mark_known(game, "DIA_Rigger_ArrivalRigger")
    game.script.set_int("MIS_Arrival_status", game.script.int("MIS_ACTIVE"))
    game.world.place_npc("NPC_Baron", "BRIDGE_OBSERVE_BARON")
    game.world.place_npc("NPC_Rigger", "BRIDGE_OBSERVE_RIGGER")
    game.goto_wp("BRIDGE_OBSERVE_BARON")

    bridge_dialogue = game.talk_to("NPC_Baron")
    opened = bridge_dialogue.snapshot()

    assert game.knows_info("DIA_Baron_ReachDestroyedBridge")
    assert game.script.int("MIS_Arrival_status") == game.script.int(
        "MIS_COMPLETED"
    )
    assert game.script.int("MIS_DestroyedBridge_status") == game.script.int(
        "MIS_ACTIVE"
    )
    assert tuple(choice.callback for choice in opened.choices) == (
        "DIA_Baron_BridgeDestroyedIdea3",
        "DIA_Baron_BridgeDestroyedIdea1",
        "DIA_Baron_BridgeDestroyedIdea2",
    )

    after_first_idea = game.select_choice(1)
    assert after_first_idea.active
    assert game.script.int("DestroyedBridge_IdeasProposed") == 1

    after_second_idea = game.select_choice(2)
    assert after_second_idea.ended
    assert game.script.int("DestroyedBridge_IdeasProposed") == 2

    rigger_dialogue = game.talk_to("NPC_Rigger").snapshot()

    assert rigger_dialogue.ended
    assert game.knows_info("DIA_Rigger_ReachDestroyedBridge")
    assert game.npc("NPC_Rigger").routine == (
        "follow_seek_planks_bridge_rigger"
    )
    assert game.npc("NPC_Baron").routine == "wait_bridge_repair"
    party_member = game.script.int("AIV_PARTYMEMBER")
    assert game.interpreter.get_instance("NPC_Baron")["aivar"][party_member] == 0
    assert game.interpreter.get_instance("NPC_Rigger")["aivar"][party_member] == 1

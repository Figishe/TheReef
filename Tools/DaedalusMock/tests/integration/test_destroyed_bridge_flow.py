from daedalus_mock import TheReefGame


def _mark_known(game: TheReefGame, name: str) -> None:
    game.runtime.mark_info_known(game.dialogue.info(name))


def _setup_pending_barn_delivery(game: TheReefGame) -> None:
    game.script.set_int("MIS_DestroyedBridge_status", game.script.int("MIS_ACTIVE"))
    game.script.set_int("PlanksFoundInBarn", 1)
    _mark_known(game, "DIA_Rigger_ReachDestroyedBridge")
    _mark_known(game, "DIA_Rigger_GoSeekPlanksInBarn")
    game.world.place_npc("NPC_Rigger", "SEEK_PLANKS_BARN")
    game.goto_wp("SEEK_PLANKS_BARN")


def test_barn_story_checkpoint_starts_at_found_planks_dialogue(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    assert game.interpreter.call("StoryDebug_ApplyCheckpoint", "barn") == 1

    assert game.script.int("MIS_DestroyedBridge_status") == game.script.int(
        "MIS_ACTIVE"
    )
    assert game.script.int("PlanksFoundInBarn") == 1
    assert game.script.int("PlanksFoundInGrotto") == 0
    assert game.script.int("PlanksDelivered") == 0
    assert game.knows_info("DIA_Rigger_GoSeekPlanksInBarn")
    assert not game.knows_info("DIA_Rigger_PlanksFoundInBarn")
    assert game.npc("PC_Hero").waypoint == "SEEK_PLANKS_BARN"
    assert game.npc("NPC_Rigger").waypoint == "SEEK_PLANKS_BARN"
    assert game.npc("NPC_Rigger").routine == "wait_near_barn"

    opened = game.talk_to("NPC_Rigger").snapshot()

    assert any(
        event.name == "AI_Output"
        and "'DIA_RIGGER_PLANKS_IN_BARN_00_05'" in event.arguments
        for event in opened.events
    )
    assert tuple(choice.callback for choice in opened.choices) == (
        "DIA_Rigger_PlanksDeliveryReady",
        "DIA_Rigger_PlanksDeliveryPause",
    )


def test_destroyed_bridge_condition_choices_and_followup_state(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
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


def test_barn_planks_prompt_offers_shared_ready_and_pause_choices(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    _setup_pending_barn_delivery(game)

    opened = game.talk_to("NPC_Rigger").snapshot()

    assert tuple(choice.callback for choice in opened.choices) == (
        "DIA_Rigger_PlanksDeliveryReady",
        "DIA_Rigger_PlanksDeliveryPause",
    )


def test_planks_delivery_ready_always_uses_shared_hero_output(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    _setup_pending_barn_delivery(game)
    game.talk_to("NPC_Rigger")

    closed = game.select_choice(0)
    output_units = {
        argument.strip("'")
        for event in closed.events
        if event.name == "AI_Output"
        for argument in event.arguments
        if argument.startswith("'DIA_")
    }

    assert "DIA_HERO_PLANKS_DELIVER_READY_00_15" in output_units
    assert "DIA_RIGGER_PLANKS_IN_BARN_03_15" not in output_units


def test_pausing_planks_delivery_arms_three_minute_reminder(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    _setup_pending_barn_delivery(game)
    game.talk_to("NPC_Rigger")

    closed = game.select_choice(1)

    assert closed.ended
    assert game.script.int("PlanksDelivered") == 0
    assert game.script.int("PlanksDeliveryReminderAt") == 180_000


def test_reminder_and_status_reuse_the_shared_delivery_decision(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    _setup_pending_barn_delivery(game)
    game.script.set_int("PlanksDeliveryReminderAt", -1)

    reminder = game.talk_to("NPC_Rigger").snapshot()

    assert any(
        event.name == "AI_Output"
        and "'DIA_RIGGER_PLANKS_DELIVER_REMINDER_00_05'" in event.arguments
        for event in reminder.events
    )
    assert tuple(choice.callback for choice in reminder.choices) == (
        "DIA_Rigger_PlanksDeliveryReady",
        "DIA_Rigger_PlanksDeliveryPause",
    )

    game.select_choice(1)
    game.script.set_int("PlanksDeliveryReminderAt", 180_000)
    status_dialogue = game.talk_to("NPC_Rigger")
    status = status_dialogue.select_info("DIA_Rigger_DestroyedBridgeStatus")

    assert tuple(choice.callback for choice in status.choices) == (
        "DIA_Rigger_PlanksDeliveryReady",
        "DIA_Rigger_PlanksDeliveryPause",
    )

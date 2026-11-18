import pytest

from daedalus_mock import TheReefGame


def _mark_known(game: TheReefGame, name: str) -> None:
    game.runtime.mark_info_known(game.dialogue.info(name))


def _condition(game: TheReefGame, name: str) -> int:
    hero = game.entity("hero").template
    baron = game.entity("NPC_Baron").template
    return int(
        game.interpreter.call(
            name,
            bindings={"self": baron, "other": hero, "hero": hero},
        )
    )


def _prepare_hunt_delivery(game: TheReefGame, *, shadowbeast: bool) -> None:
    _mark_known(game, "DIA_Baron_ArrivalBoat")
    if shadowbeast:
        _mark_known(game, "DIA_Baron_HuntShadowbeastDead")
    else:
        _mark_known(game, "DIA_Baron_MoleratsDead")

    game.script.set_int("MIS_Hunt_status", game.script.int("MIS_ACTIVE"))
    game.script.set_int("Hunt_Butcher_Done", 1)
    game.world.place_npc("NPC_Baron", "HUNT_MOLERAT_HOLE")
    game.goto_wp("HUNT_MOLERAT_HOLE")


def test_dead_hunt_npcs_and_carried_meat_drive_hunt_dialogues(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    _mark_known(game, "DIA_Baron_ArrivalBoat")
    _mark_known(game, "DIA_Baron_MoleratHoleOutside")
    game.script.set_int("MIS_Hunt_status", game.script.int("MIS_ACTIVE"))
    game.world.place_npc("Molerat_Hunt_1", "FP_ROAM_HUNT_MOLERAT1")
    game.world.place_npc("Molerat_Hunt_2", "FP_ROAM_HUNT_MOLERAT2")

    assert _condition(game, "DIA_Baron_MoleratsDead_Condition") == 0

    game.world.kill("Molerat_Hunt_1")
    game.world.kill("Molerat_Hunt_2")

    assert _condition(game, "DIA_Baron_MoleratsDead_Condition") == 1

    _mark_known(game, "DIA_Baron_MoleratsDead")
    game.script.set_int("Hunt_Butcher_Done", 1)
    game.world.give_item("hero", "ItFoMoleratMeatRaw", 2)
    delivered_meat = game.world.item_count("hero", "ItFoMoleratMeatRaw")
    game.world.place_npc("NPC_Baron", "HUNT_MOLERAT_HOLE")
    game.goto_wp("HUNT_MOLERAT_HOLE")

    assert _condition(game, "DIA_Baron_HuntFinallyMeat_Condition") == 1

    hunt_dialogue = game.talk_to("NPC_Baron").snapshot()

    assert hunt_dialogue.ended
    assert game.knows_info("DIA_Baron_HuntFinallyMeat")
    assert game.script.int("MIS_Hunt_status") == game.script.int("MIS_COMPLETED")
    assert game.world.item_count("hero", "ItFoMoleratMeatRaw") == 0
    assert (
        game.world.item_count("NPC_Baron", "ItFoMoleratMeatRaw")
        == delivered_meat
    )


def test_eating_all_hunt_meat_fails_the_quest(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    _prepare_hunt_delivery(game, shadowbeast=False)

    hunt_dialogue = game.talk_to("NPC_Baron").snapshot()

    assert hunt_dialogue.ended
    assert game.script.int("MIS_Hunt_status") == game.script.int("MIS_FAILED")


@pytest.mark.parametrize(
    (
        "shadowbeast",
        "molerat_meat",
        "shadowbeast_meat",
        "reward_instance",
    ),
    [
        (False, 2, 0, "ItFoMoleratMeatRoasted"),
        (True, 2, 4, "ItFoShadowbeastMeatRoasted"),
        (True, 0, 1, "ItFoShadowbeastMeatRoasted"),
    ],
)
def test_baron_meat_reward_depends_on_the_total_delivered_hunt_meat(
    reefcoast_game: TheReefGame,
    shadowbeast: bool,
    molerat_meat: int,
    shadowbeast_meat: int,
    reward_instance: str,
) -> None:
    game = reefcoast_game
    _prepare_hunt_delivery(game, shadowbeast=shadowbeast)
    if molerat_meat:
        game.world.give_item("hero", "ItFoMoleratMeatRaw", molerat_meat)
    if shadowbeast_meat:
        game.world.give_item("hero", "ItFoShadowbeastMeatRaw", shadowbeast_meat)

    game.talk_to("NPC_Baron")
    game.interpreter.call("MIS_Hunt_BaronCooksMeat")
    cooked_dialogue = game.talk_to("NPC_Baron").snapshot()

    assert cooked_dialogue.ended
    delivered_reward_meat = (
        shadowbeast_meat
        if reward_instance == "ItFoShadowbeastMeatRoasted"
        else molerat_meat
    )
    hunt_type = "SHADOWBEAST" if shadowbeast else "MOLERAT"
    expected_meat = game.script.int(f"HUNT_{hunt_type}_MEAT_TOTAL")
    reward_limit = (
        game.script.int(f"HUNT_{hunt_type}_MEAT_REWARD")
        if molerat_meat + shadowbeast_meat >= expected_meat
        else 1
    )
    assert game.world.item_count("hero", reward_instance) == min(
        delivered_reward_meat, reward_limit
    )
    assert game.world.item_count("NPC_Baron", "ItFoMoleratMeatRoasted") == 0
    assert game.world.item_count("NPC_Baron", "ItFoShadowbeastMeatRoasted") == 0

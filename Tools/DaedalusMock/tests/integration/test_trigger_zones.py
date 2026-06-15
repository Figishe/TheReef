from daedalus_mock import TheReefGame


def test_dead_fish_trigger_runs_when_hero_enters_its_zen_bbox(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    assert game.script.int("Arrival_DeadFishObserved") == 0
    assert game.trigger("TRIGGER_DEAD_FISH").activation_count == 0

    game.goto_wp("ARRIVAL_BEACH_09")

    assert game.script.int("Arrival_DeadFishObserved") == 1
    trigger = game.trigger("TRIGGER_DEAD_FISH")
    assert trigger.activation_count == 1
    assert trigger.remaining_activations is None

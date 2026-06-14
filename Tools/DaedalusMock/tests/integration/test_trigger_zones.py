import warnings

from daedalus_mock import TheReefGame
from daedalus_mock.builtins import UnimplementedBuiltinWarning


def _new_game() -> TheReefGame:
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        return TheReefGame.new_game("REEFCOAST")


def test_dead_fish_trigger_runs_when_hero_enters_its_zen_bbox() -> None:
    game = _new_game()

    assert game.script.int("Arrival_DeadFishObserved") == 0
    assert game.trigger("TRIGGER_DEAD_FISH").activation_count == 0

    game.goto_wp("ARRIVAL_BEACH_09")

    assert game.script.int("Arrival_DeadFishObserved") == 1
    trigger = game.trigger("TRIGGER_DEAD_FISH")
    assert trigger.activation_count == 1
    assert trigger.remaining_activations is None

"""Banking constraints are enforced by both the menu and its callback.

LeGo presentation and asynchronous AI events are intentionally outside this
story harness; these checks do not claim to exercise keyboard or rendering.
"""
import pytest

from daedalus_mock import TheReefGame


pytestmark = pytest.mark.filterwarnings("ignore:.*unimplemented builtin Zonk_UIStatus.*")


def _choices(game: TheReefGame) -> tuple[bool, bool]:
    vm = game.interpreter
    availability = []
    vm.builtin_registry.register(
        "Zonk_UIDecide", lambda reroll, bank: availability.append((bool(reroll), bool(bank)))
    )
    vm.call("_Zonk_Menu")
    (choices,) = availability
    return choices


def test_bank_choice_requires_both_constraints(reefcoast_game: TheReefGame) -> None:
    game = reefcoast_game
    vm = game.interpreter
    vm.call("Zonk_Start", vm.get_global("ZONK_LIMIT_SHORT"))
    vm.set_global("Zonk_Turn", 0)
    vm.set_global("Zonk_Faces", sum(face << (slot * 3) for slot, face in enumerate((2, 2, 2, 4, 4, 6))))
    vm.set_global("Zonk_Selected", 7)
    score = vm.call("Zonk_SelectedScore")
    threshold = vm.get_global("ZONK_MIN_BANK")
    vm.set_global("Zonk_Bank", threshold - score - 1)
    assert _choices(game) == (True, False)
    vm.set_global("Zonk_Bank", threshold - score)
    assert _choices(game) == (True, True)
    vm.set_global("Zonk_Faces", 1)
    vm.set_global("Zonk_Selected", 1)
    vm.set_global("Zonk_Bank", threshold)
    assert _choices(game) == (True, False)


def test_invalid_bank_callback_cannot_bypass_menu(reefcoast_game: TheReefGame) -> None:
    vm = reefcoast_game.interpreter
    vm.call("Zonk_Start", vm.get_global("ZONK_LIMIT_SHORT"))
    vm.set_global("Zonk_Turn", 0)
    vm.set_global("Zonk_Faces", 1)
    vm.set_global("Zonk_Selected", 1)
    vm.set_global("Zonk_Bank", vm.get_global("ZONK_MIN_BANK"))
    before = tuple(vm.get_global(key) for key in ("Zonk_Bank", "Zonk_HeroScore", "Zonk_Selected", "Zonk_Available"))
    vm.call("_Zonk_HeroBank")
    assert before == tuple(vm.get_global(key) for key in ("Zonk_Bank", "Zonk_HeroScore", "Zonk_Selected", "Zonk_Available"))

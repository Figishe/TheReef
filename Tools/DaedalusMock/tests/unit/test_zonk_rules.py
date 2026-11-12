"""Execute the real Zonk Daedalus core with isolated, test-owned dice.

Score examples specify the KCD numerical rule contract; banking thresholds,
target presets and result identifiers are read from the script, not duplicated.
No renderer, game content or production random sequence is mocked as a result.
"""
from pathlib import Path

import pytest

from daedalus_mock.interpreter import Interpreter
from daedalus_mock.linker import Linker
from daedalus_mock.parser import parse_source


ROOT = Path(__file__).resolve().parents[4]
RULES = ROOT / "Gothic/_work/data/Scripts/Content/TheReef/ZonkRules.d"


def pack(*faces: int) -> int:
    return sum(face << (3 * slot) for slot, face in enumerate(faces))


@pytest.fixture
def vm() -> Interpreter:
    rng = parse_source("""
        var int Test_Rng;
        func int Hlp_Random(var int bound) {
            Test_Rng = (Test_Rng + 1) % bound;
            return Test_Rng;
        };
    """)
    return Interpreter(Linker().link([
        rng, parse_source(RULES.read_text(encoding="cp1251"), RULES),
    ]))


def setup_turn(vm: Interpreter, *faces: int) -> None:
    assert vm.call("Zonk_Start", vm.get_global("ZONK_LIMIT_SHORT"))
    vm.set_global("Zonk_Turn", 0)
    vm.set_global("Zonk_Faces", pack(*faces))


@pytest.mark.parametrize(("faces", "expected"), [
    ((1,), 100), ((5,), 50), ((2,), -1), ((1, 2), -1),
    ((1, 1), 200), ((5, 5), 100),
    ((1, 1, 1), 1000), ((4, 4, 4), 400),
    ((4, 4, 4, 4), 800), ((4, 4, 4, 4, 4), 1600),
    ((4, 4, 4, 4, 4, 4), 3200),
    ((2, 2, 2, 3, 3, 3), 500),
    ((1, 2, 3, 4, 5), 500), ((2, 3, 4, 5, 6), 750),
    ((1, 2, 3, 4, 5, 6), 1500),
    ((1, 1, 2, 3, 4, 5), 600), ((2, 3, 4, 5, 5, 6), 800),
    ((1, 2, 2, 3, 4, 5), -1),  # duplicate 2 cannot ride along with a straight
    ((2, 2, 3, 3, 4, 4), -1),  # no three-pairs house rule
])
def test_scoring_contract(vm: Interpreter, faces: tuple[int, ...], expected: int) -> None:
    assert vm.call("Zonk_Score", pack(*faces), (1 << len(faces)) - 1) == expected
    # The same set, in a different slot order, has the same score.
    assert vm.call("Zonk_Score", pack(*reversed(faces)), (1 << len(faces)) - 1) == expected


def test_empty_invalid_and_unavailable_selection_do_not_mutate(vm: Interpreter) -> None:
    setup_turn(vm, 1, 2, 3, 4, 5, 6)
    before = (vm.get_global("Zonk_Available"), vm.get_global("Zonk_Bank"))
    for mask in (0, 2, 3, 64):
        vm.set_global("Zonk_Selected", mask)
        assert not vm.call("Zonk_Accept")
        assert not vm.call("Zonk_BankTurn")
        assert before == (vm.get_global("Zonk_Available"), vm.get_global("Zonk_Bank"))
    vm.set_global("Zonk_Available", 62)
    vm.set_global("Zonk_Selected", 1)
    assert vm.call("Zonk_SelectedScore") < 0


def test_bank_requires_both_threshold_and_remaining_count(vm: Interpreter) -> None:
    setup_turn(vm, 2, 2, 2, 4, 4, 6)
    vm.set_global("Zonk_Selected", 7)
    score = vm.call("Zonk_SelectedScore")
    threshold = vm.get_global("ZONK_MIN_BANK")
    vm.set_global("Zonk_Bank", threshold - score - 1)
    assert not vm.call("Zonk_CanBank")
    vm.set_global("Zonk_Bank", threshold - score)
    assert vm.call("Zonk_CanBank")
    # Enough points alone cannot bypass the remaining-dice restriction.
    vm.set_global("Zonk_Faces", pack(1, 2, 3, 4, 2, 6))
    vm.set_global("Zonk_Selected", 1)
    vm.set_global("Zonk_Bank", threshold)
    assert not vm.call("Zonk_CanBank")


def test_reroll_preserves_bank_but_does_not_merge_combinations(vm: Interpreter) -> None:
    setup_turn(vm, 1, 2, 3, 4, 2, 6)
    vm.set_global("Zonk_Selected", 1)
    single = vm.call("Zonk_SelectedScore")
    assert vm.call("Zonk_Reroll")
    vm.set_global("Zonk_Faces", pack(1, 1, 1, 2, 4, 6))
    vm.set_global("Zonk_Selected", 6)
    assert vm.call("Zonk_SelectedScore") == 2 * single
    assert vm.call("Zonk_Accept")
    assert vm.get_global("Zonk_Bank") == 3 * single


def test_all_dice_can_be_banked_or_rerolled_with_bank_preserved(vm: Interpreter) -> None:
    setup_turn(vm, 1, 2, 3, 4, 5, 6)
    vm.set_global("Zonk_Selected", vm.get_global("ZONK_ALL"))
    score = vm.call("Zonk_SelectedScore")
    assert vm.call("Zonk_CanBank")
    assert vm.call("Zonk_Reroll")
    assert vm.get_global("Zonk_Available") == vm.get_global("ZONK_ALL")
    assert vm.get_global("Zonk_Bank") == score
    assert vm.get_global("Zonk_HeroScore") == 0
    assert vm.get_global("Zonk_Selected") == 0


def test_roll_changes_only_remaining_dice_and_clears_selection(vm: Interpreter) -> None:
    setup_turn(vm, 6, 6, 6, 6, 6, 6)
    vm.set_global("Zonk_Available", 0b010101)
    vm.set_global("Zonk_Selected", 1)
    vm.call("Zonk_Roll")
    after = vm.get_global("Zonk_Faces")
    assert vm.get_global("Zonk_Selected") == 0
    for slot in range(6):
        face = vm.call("Zonk_Face", after, slot)
        assert 1 <= face <= 6
        if slot % 2:
            assert face == 6


def test_bust_loses_only_turn_bank_and_switches_player(vm: Interpreter) -> None:
    setup_turn(vm, 2, 3, 4, 6, 2, 3)
    vm.set_global("Zonk_HeroScore", 123)
    vm.set_global("Zonk_RiggerScore", 456)
    vm.set_global("Zonk_Bank", 789)
    assert not vm.call("Zonk_HasScore")
    vm.call("Zonk_Bust")
    assert vm.get_global("Zonk_Bank") == 0
    assert vm.get_global("Zonk_HeroScore") == 123
    assert vm.get_global("Zonk_RiggerScore") == 456
    assert vm.get_global("Zonk_Turn") == 1
    assert vm.get_global("Zonk_Available") == vm.get_global("ZONK_ALL")
    assert vm.get_global("Zonk_GamesFinished") == 0


def test_banked_dice_cannot_prevent_a_bust(vm: Interpreter) -> None:
    setup_turn(vm, 1, 5, 1, 2, 3, 4)
    vm.set_global("Zonk_Available", 0b111000)
    assert not vm.call("Zonk_HasScore")


@pytest.mark.parametrize("turn", [0, 1])
def test_target_is_checked_on_banking_and_result_is_recorded_once(vm: Interpreter, turn: int) -> None:
    setup_turn(vm, 1, 2, 3, 4, 5, 6)
    vm.set_global("Zonk_Turn", turn)
    vm.set_global("Zonk_Selected", vm.get_global("ZONK_ALL"))
    score = vm.call("Zonk_SelectedScore")
    target = vm.get_global("Zonk_Limit")
    key = "Zonk_HeroScore" if turn == 0 else "Zonk_RiggerScore"
    vm.set_global(key, target - score)
    assert vm.get_global("Zonk_Active")
    assert vm.get_global("Zonk_GamesFinished") == 0
    assert vm.call("Zonk_BankTurn")
    result = vm.get_global("ZONK_RESULT_WIN" if turn == 0 else "ZONK_RESULT_LOSS")
    assert vm.get_global("Zonk_LastResult") == result
    assert vm.get_global(key) == target
    assert not vm.get_global("Zonk_Active")
    assert vm.get_global("Zonk_Turn") == turn  # no reply turn after victory
    vm.call("Zonk_Finish", vm.get_global("ZONK_RESULT_ABORT"))
    assert not vm.call("Zonk_BankTurn")
    assert vm.get_global("Zonk_LastResult") == result
    assert vm.get_global("Zonk_GamesFinished") == 1


def test_aborted_game_has_its_own_result_and_next_game_keeps_ledger(vm: Interpreter) -> None:
    setup_turn(vm, 1, 2, 3, 4, 5, 6)
    vm.call("Zonk_Finish", vm.get_global("ZONK_RESULT_ABORT"))
    vm.call("Zonk_Finish", vm.get_global("ZONK_RESULT_ABORT"))
    assert vm.get_global("Zonk_GamesAborted") == 1
    assert vm.get_global("Zonk_GamesLost") == 0
    assert vm.call("Zonk_Start", vm.get_global("ZONK_LIMIT_LONG"))
    assert vm.get_global("Zonk_GamesFinished") == 1
    assert vm.get_global("Zonk_HeroScore") == vm.get_global("Zonk_RiggerScore") == 0

from pathlib import Path

from daedalus_mock import TheReefGame


CONTENT_ROOT = (
    Path(__file__).resolve().parents[4]
    / "Gothic"
    / "_work"
    / "data"
    / "Scripts"
    / "Content"
)


def read_script(relative_path: str) -> str:
    return (CONTENT_ROOT / relative_path).read_text(encoding="cp1251")


def test_undying_damage_stops_at_configured_minimum_hp(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    rigger = game.entity("NPC_Rigger").template
    hitpoints = game.script.int("ATR_HITPOINTS")
    max_hitpoints = game.script.int("ATR_HITPOINTS_MAX")
    maximum = rigger["attribute"][max_hitpoints]
    lethal_delta = -maximum
    expected_minimum = game.interpreter.call(
        "B_Undying_GetMinHitpoints", rigger
    )

    rigger["attribute"][hitpoints] = maximum
    game.interpreter.call(
        "B_Undying_PrepareHitpointChange",
        rigger,
        lethal_delta,
    )

    # Emulate the displaced engine ADD at 0x68D7EA.
    rigger["attribute"][hitpoints] += lethal_delta

    assert rigger["attribute"][hitpoints] == expected_minimum


def test_undying_heals_to_configured_threshold_after_combat(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    rigger = game.entity("NPC_Rigger").template
    hitpoints = game.script.int("ATR_HITPOINTS")
    target = game.interpreter.call(
        "B_Undying_GetHitpointsForPercent",
        rigger,
        game.script.int("UNDYING_POST_COMBAT_HP_PERCENT"),
    )

    rigger["attribute"][hitpoints] = game.interpreter.call(
        "B_Undying_GetMinHitpoints", rigger
    )
    game.interpreter.call("B_Undying_HealAfterCombat", rigger)

    assert rigger["attribute"][hitpoints] == target


def test_post_combat_heal_never_reduces_current_hp(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game
    rigger = game.entity("NPC_Rigger").template
    hitpoints = game.script.int("ATR_HITPOINTS")
    max_hitpoints = game.script.int("ATR_HITPOINTS_MAX")
    current = rigger["attribute"][max_hitpoints]

    rigger["attribute"][hitpoints] = current
    game.interpreter.call("B_Undying_HealAfterCombat", rigger)

    assert rigger["attribute"][hitpoints] == current


def test_attack_end_heals_before_vanilla_post_combat_logic() -> None:
    attack = read_script("AI/ZS_Human/ZS_Attack.d")
    end = attack.index("func void ZS_Attack_End()")
    heal = attack.index("B_Undying_HealAfterCombat(self)", end)
    restore_other = attack.index(
        "other = Hlp_GetNpc(self.aivar[AIV_LASTTARGET])",
        end,
    )

    assert heal < restore_other


def test_low_hp_svm_uses_the_reachable_fatigue_threshold() -> None:
    source = read_script("TheReef/RiggerUndying.d")
    start = source.index("func void RiggerUndying_UpdateLowHpShout()")
    end = source.index("func void RiggerUndying_Update()", start)
    update_shout = source[start:end]

    assert "RIGGER_UNDYING_SHOUT_HP_PERCENT" not in source
    assert (
        "> (Rigger.attribute[ATR_HITPOINTS_MAX]\n"
        "            * RIGGER_UNDYING_FATIGUE_HP_PERCENT)"
    ) in update_shout
    assert update_shout.index(
        "!Npc_IsInState(Rigger, ZS_Attack)"
    ) < update_shout.index(
        "RIGGER_UNDYING_FATIGUE_HP_PERCENT"
    )

from pathlib import Path

import pytest

from daedalus_mock import TheReefGame, TheReefProject
from daedalus_mock.dialogue import DialogueEngine
from daedalus_mock.linker import ExternalSymbols
from daedalus_mock.values import TypeSpec


FIXTURE_DIR = Path(__file__).parents[1] / "fixtures" / "scenario"
EXTERNALS = ExternalSymbols(
    data=(("ExternalItem", TypeSpec("C_ITEM")),),
    functions=(("TA_Stand", TypeSpec("void")),),
)


def _write_zen_waynet(path: Path) -> Path:
    waypoints = (
        ("HERO", 1, "0 0 0"),
        ("BARON", 2, "100 0 0"),
        ("FAR", 3, "1000 0 0"),
    )
    bodies = "\n".join(
        (
            f"[waypoint{index} zCWaypoint 0 {object_id}]\n"
            f"wpName=string:{name}\n"
            f"position=vec3:{position}\n"
            "[]"
        )
        for index, (name, object_id, position) in enumerate(waypoints)
    )
    path.write_text(
        "\n".join(
            (
                "ZenGin Archive",
                "ver 1",
                "zCArchiverGeneric",
                "ASCII",
                "END",
                "[WayNet % 0 0]",
                "[% zCWayNet 0 10]",
                "numWaypoints=int:3",
                bodies,
                "numWays=int:0",
                "[% oCTriggerScript:zCTrigger:zCVob 24577 20]",
                "bbox3DWS=rawFloat:900 -100 -100 1100 100 100",
                "vobName=string:TRIGGER_PC_TEST",
                "[visual % 0 0]",
                "[]",
                "[ai % 0 0]",
                "[]",
                "filterFlags=raw:10",
                "numCanBeActivated=int:2",
                "scriptFunc=string:TRIGGER_PC_TEST",
                "[]",
                "[% oCTriggerScript:zCTrigger:zCVob 24577 21]",
                "bbox3DWS=rawFloat:900 -100 -100 1100 100 100",
                "vobName=string:TRIGGER_NPC_TEST",
                "filterFlags=raw:20",
                "numCanBeActivated=int:-1",
                "scriptFunc=string:TRIGGER_NPC_TEST",
                "[]",
                "[]",
                "[]",
            )
        ),
        encoding="cp1251",
    )
    return path


def _new_game() -> TheReefGame:
    return TheReefGame.new_game(
        "TESTWORLD",
        manifest=FIXTURE_DIR / "manifest.toml",
        waynet=FIXTURE_DIR / "testworld_waynet.json",
        external_symbols=EXTERNALS,
        hero_waypoint="HERO",
    )


def test_new_game_accepts_an_explicit_uc_zen_waynet(tmp_path: Path) -> None:
    game = TheReefGame.new_game(
        "TESTWORLD",
        manifest=FIXTURE_DIR / "manifest.toml",
        waynet=_write_zen_waynet(tmp_path / "TESTWORLD_UC.ZEN"),
        external_symbols=EXTERNALS,
        hero_waypoint="HERO",
    )

    assert game.hero.position == (0.0, 0.0, 0.0)
    assert game.npc("NPC_Baron").position == (100.0, 0.0, 0.0)


def test_new_game_runs_startup_then_init_and_binds_npc_globals() -> None:
    game = _new_game()

    assert game.script.int("boot_order") == 12
    assert game.hero.name == "PC_Hero"
    assert game.npc("NPC_Baron").position == (100.0, 0.0, 0.0)
    assert game.interpreter.get_global("Baron") is game.entity("NPC_Baron")


def test_new_game_applies_daily_routine_and_time_changes() -> None:
    game = _new_game()

    assert game.npc("NPC_Baron").waypoint == "BARON"
    assert game.npc("NPC_Baron").action == "TA_Stand"
    assert game.npc("NPC_Baron").routine_interval == ((0, 0), (12, 0))

    game.world.set_time(12, 0)

    assert game.npc("NPC_Baron").waypoint == "FAR"
    assert game.npc("NPC_Baron").routine_interval == ((12, 0), (24, 0))


def test_exchange_routine_resolves_npc_id_and_crosses_midnight() -> None:
    game = _new_game()

    game.world.set_time(23, 0)
    game.world.exchange_routine("NPC_Baron", "night")

    assert game.npc("NPC_Baron").routine == "night"
    assert game.npc("NPC_Baron").waypoint == "FAR"

    game.world.set_time(6, 0)

    assert game.npc("NPC_Baron").waypoint == "BARON"


def test_waypoint_movement_activates_filtered_trigger_on_entry(
    tmp_path: Path,
) -> None:
    game = TheReefGame.new_game(
        "TESTWORLD",
        manifest=FIXTURE_DIR / "manifest.toml",
        waynet=_write_zen_waynet(tmp_path / "TESTWORLD_TRIGGER_UC.ZEN"),
        external_symbols=EXTERNALS,
        hero_waypoint="HERO",
    )

    game.goto_wp("FAR")
    game.goto_wp("FAR")

    assert game.script.int("pc_trigger_runs") == 1
    assert game.script.int("npc_trigger_runs") == 0

    game.goto_wp("HERO")
    game.goto_wp("FAR")
    game.goto_wp("HERO")
    game.goto_wp("FAR")

    assert game.script.int("pc_trigger_runs") == 2
    assert game.trigger("TRIGGER_PC_TEST").activation_count == 2
    assert game.trigger("TRIGGER_PC_TEST").remaining_activations == 0

    game.world.place_npc("NPC_Baron", "FAR")

    assert game.script.int("npc_trigger_runs") == 1
    assert game.script.int("pc_trigger_runs") == 2


def test_command_api_moves_talks_selects_and_queries_snapshots() -> None:
    game = _new_game()

    game.goto_wp("BARON")
    assert game.at_waypoint("hero", "BARON")

    dialogue = game.talk_to("NPC_Baron")
    assert isinstance(dialogue, DialogueEngine)
    assert tuple(info.name for info in dialogue.snapshot().infos) == (
        "DIA_Baron_Test",
    )

    snapshot = game.select_info("DIA_Baron_Test")
    assert snapshot.infos == ()
    assert tuple(choice.text for choice in snapshot.choices) == ("Continue",)
    assert game.knows_info("DIA_Baron_Test")
    assert game.script.int("dialogue_runs") == 1

    choice_snapshot = game.select_choice("Continue")
    assert choice_snapshot.choices == ()
    assert game.script.int("choice_runs") == 1


def test_setup_api_controls_flags_npcs_items_and_death() -> None:
    game = _new_game()

    game.script.set_int("scenario_flag", 7)
    game.world.place_npc("NPC_Baron", "FAR")
    game.world.give_item("NPC_Baron", "ExternalItem", 2)

    assert game.script.int("scenario_flag") == 7
    assert game.npc("NPC_Baron").position == (1000.0, 0.0, 0.0)
    assert game.world.item_count("NPC_Baron", "ExternalItem") == 2

    game.world.kill("NPC_Baron")

    dead = game.npc("NPC_Baron")
    assert not dead.alive
    with pytest.raises(ValueError, match="not alive"):
        game.talk_to("NPC_Baron")


def test_new_games_do_not_share_script_world_or_dialogue_state() -> None:
    project = TheReefProject.load(
        manifest=FIXTURE_DIR / "manifest.toml",
        external_symbols=EXTERNALS,
    )
    first = project.new_game(
        "TESTWORLD",
        waynet=FIXTURE_DIR / "testworld_waynet.json",
        hero_waypoint="HERO",
    )
    second = project.new_game(
        "TESTWORLD",
        waynet=FIXTURE_DIR / "testworld_waynet.json",
        hero_waypoint="HERO",
    )

    first.script.set_int("scenario_flag", 9)
    first.goto_wp("BARON")
    first.talk_to("NPC_Baron")
    first.select_info("DIA_Baron_Test")
    first.world.place_npc("NPC_Baron", "FAR")
    assert first.interpreter.call("NextLocal") == 1
    assert first.interpreter.call("NextLocal") == 2

    assert second.script.int("scenario_flag") == 0
    assert second.npc("NPC_Baron").position == (100.0, 0.0, 0.0)
    assert not second.knows_info("DIA_Baron_Test")
    assert second.interpreter.call("NextLocal") == 1
    assert (
        second.interpreter.get_instance("PC_Hero")
        is not first.interpreter.get_instance("PC_Hero")
    )
    assert first.interpreter.program is second.interpreter.program

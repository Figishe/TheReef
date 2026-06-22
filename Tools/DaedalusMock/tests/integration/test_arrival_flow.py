from pathlib import Path

from daedalus_mock import TheReefGame


ARRIVAL_SCRIPT = (
    Path(__file__).parents[4]
    / "Gothic/_work/data/Scripts/Content/Story/Missions/MIS_Arrival.d"
)


def test_arrival_debug_skip_preserves_output_units_in_source() -> None:
    source = ARRIVAL_SCRIPT.read_text(encoding="cp1251")

    assert "const int DebugSkipArrivalDialogues = TRUE;" in source
    assert source.count("if (!DebugSkipArrivalDialogues)") == 2

    expected_output_units = (
        *(f"DIA_BARON_ARRIVAL_GOAL_{index:02d}" for index in range(8)),
        *(f"DIA_RIGGER_ARRIVAL_RIGGER_{index:02d}" for index in range(6)),
    )
    for output_unit in expected_output_units:
        assert output_unit in source


def test_arrival_important_infos_start_mission_and_party_routines(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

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

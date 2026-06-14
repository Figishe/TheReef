from pathlib import Path
import warnings

from daedalus_mock import TheReefGame
from daedalus_mock.builtins import (
    TIER_A_BUILTINS,
    UnimplementedBuiltinWarning,
)
from daedalus_mock.linker import Linker, load_external_symbols
from daedalus_mock.parser import parse_document
from daedalus_mock.source_loader import load_manifest


PROJECT_DIR = Path(__file__).parents[2]


def test_current_mvp_manifest_parses_and_links() -> None:
    corpus = load_manifest(PROJECT_DIR / "config" / "thereef_mvp.toml")
    modules = tuple(parse_document(document) for document in corpus.documents)
    externals = load_external_symbols(
        PROJECT_DIR / "config" / "external_symbols.toml"
    )

    program = Linker(externals).link(modules)

    assert len(program.modules) == len(corpus.documents)
    assert program.unresolved_data == ()
    assert program.symbols.get("STARTUP_REEFCOAST") is not None
    assert program.symbols.get("DIA_Baron_ArrivalBoat") is not None
    assert program.symbols.get("DIA_Baron_ReachDestroyedBridge") is not None
    assert program.symbols.get("DIA_Baron_MoleratsDead") is not None


def test_reefcoast_startup_places_npcs_and_sets_distance_constants() -> None:
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        game = TheReefGame.new_game("REEFCOAST")

    assert game.npc("NPC_Baron").position == game.runtime.world.waynet.position(
        "ARRIVAL_BARON"
    )
    assert game.npc("NPC_Rigger").position == game.runtime.world.waynet.position(
        "ARRIVAL_RIGGER"
    )
    assert game.script.int("Dist_ReactBridgeDestroyed") == 350
    assert game.script.int("Dist_ReactRoadRockslide") == 500
    assert game.script.int("Dist_ReactGoSeekPlanksFarAway") == 22000
    assert game.script.int("Dist_RiggerFarEnoughFromBaronForPrivate") == 10000
    assert game.script.int("Dist_WaypointMid") == 600

    tier_a = {name.casefold() for name in TIER_A_BUILTINS}
    fallen_through = {
        call.symbol
        for call in game.interpreter.diagnostics.fallback_calls
        if call.symbol.casefold() in tier_a
    }
    assert fallen_through == set()

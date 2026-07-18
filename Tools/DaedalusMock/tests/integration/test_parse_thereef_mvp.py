from pathlib import Path

from daedalus_mock import TheReefGame
from daedalus_mock.builtins import TIER_A_BUILTINS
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


def test_reefcoast_startup_places_npcs_and_uses_tier_a_builtins(
    reefcoast_game: TheReefGame,
) -> None:
    game = reefcoast_game

    assert game.npc("NPC_Baron").position == game.runtime.world.waynet.position(
        "ARRIVAL_BARON"
    )
    assert game.npc("NPC_Rigger").position == game.runtime.world.waynet.position(
        "ARRIVAL_RIGGER"
    )
    tier_a = {name.casefold() for name in TIER_A_BUILTINS}
    fallen_through = {
        call.symbol
        for call in game.interpreter.diagnostics.fallback_calls
        if call.symbol.casefold() in tier_a
    }
    assert fallen_through == set()

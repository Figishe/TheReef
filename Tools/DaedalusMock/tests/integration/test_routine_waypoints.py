from pathlib import Path

from daedalus_mock import ast
from daedalus_mock.parser import parse_document
from daedalus_mock.source_loader import SourceLoader
from daedalus_mock.waynet import Waynet, audit_missing_waypoints


PROJECT_ROOT = Path(__file__).parents[4]
CONTENT_ROOT = (
    PROJECT_ROOT / "Gothic" / "_work" / "data" / "Scripts" / "Content"
)
WORLD_ROOT = PROJECT_ROOT / "Gothic" / "_work" / "data" / "Worlds" / "TheReef"
MAIN_WORLDS = ("REEFINTRO_UC.ZEN", "REEFCOAST_UC.ZEN")
TRAILER_WORLDS = ("MINEVALLEY_FRIENDSSPOT_UC.ZEN",)
TRAILER_NPC_SCRIPTS = {"pc_thief.d", "pc_psionic.d"}


def test_all_npc_routine_waypoints_exist_in_their_worlds() -> None:
    documents = SourceLoader(CONTENT_ROOT, encoding="cp1251").load_entries(
        ("Story/NPC/*.d",)
    )
    routine_modules = tuple(
        ast.Module(
            module.path,
            tuple(
                declaration
                for declaration in module.declarations
                if isinstance(declaration, ast.FunctionDecl)
                and declaration.name.casefold().startswith("rtn_")
            ),
        )
        for module in map(parse_document, documents)
    )
    modules_by_worlds: dict[tuple[str, ...], list[ast.Module]] = {
        MAIN_WORLDS: [],
        TRAILER_WORLDS: [],
    }
    for module in routine_modules:
        worlds = (
            TRAILER_WORLDS
            if module.path.name.casefold() in TRAILER_NPC_SCRIPTS
            else MAIN_WORLDS
        )
        modules_by_worlds[worlds].append(module)

    for worlds, modules in modules_by_worlds.items():
        waynets = tuple(Waynet.load_zen(WORLD_ROOT / world) for world in worlds)
        missing = audit_missing_waypoints(modules, waynets)
        assert not missing, (
            f"NPC routines reference waypoints missing from {' and '.join(worlds)}: "
            f"{', '.join(missing)}"
        )

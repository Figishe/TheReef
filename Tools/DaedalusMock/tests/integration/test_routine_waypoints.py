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


def test_all_npc_routine_waypoints_exist_in_thereef_worlds() -> None:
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
    waynets = tuple(
        Waynet.load_zen(WORLD_ROOT / world)
        for world in ("REEFINTRO_UC.ZEN", "REEFCOAST_UC.ZEN")
    )

    missing = audit_missing_waypoints(routine_modules, waynets)

    assert not missing, (
        "NPC routines reference waypoints missing from REEFINTRO_UC.ZEN and "
        f"REEFCOAST_UC.ZEN: {', '.join(missing)}"
    )

from __future__ import annotations

from collections import Counter
from pathlib import Path
import re
import warnings

from daedalus_mock.builtins import UnimplementedBuiltinWarning
from daedalus_mock.interpreter import Interpreter
from daedalus_mock.linker import Linker, load_external_symbols
from daedalus_mock.parser import parse_document
from daedalus_mock.source_loader import SourceLoader
from daedalus_mock.values import RuntimeObject

from .models import MonsterDefinition


INSERT_NPC_RE = re.compile(
    r"\bWld_InsertNpc\s*\(\s*([A-Za-z_][A-Za-z0-9_]*)",
    re.IGNORECASE,
)
INSTANCE_RE = re.compile(
    r"\bINSTANCE\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(",
    re.IGNORECASE,
)
FORCED_INSTANCES = ("HARPIE", "BLACKGOBBOMACE", "BLACKGOBBOWARRIOR")
BASE_SOURCES = (
    "_intern/Constants.d",
    "_intern/Classes.d",
    "AI/AI_Intern/AI_Constants.d",
    "AI/AI_Intern/AI_MM_Constants.d",
)


def _array_int_field(npc: RuntimeObject, name: str, index: int) -> int:
    values = npc[name]
    if not isinstance(values, list) or len(values) <= index:
        raise ValueError(f"{npc.name}.{name}[{index}] is missing")
    return int(values[index])


def _display_name(npc: RuntimeObject) -> str:
    names = npc["name"]
    if isinstance(names, list):
        return str(names[0]) if names else npc.name
    return str(names)


def _startup_spawns(startup_path: Path) -> Counter[str]:
    text = startup_path.read_bytes().decode("cp1251")
    return Counter(match.upper() for match in INSERT_NPC_RE.findall(text))


def _selected_mst_sources(
    content_root: Path, startup_instances: set[str]
) -> tuple[tuple[str, ...], dict[str, str]]:
    wanted = startup_instances | set(FORCED_INSTANCES)
    sources: list[str] = []
    instance_source: dict[str, str] = {}
    mst_root = content_root / "AI" / "Monster"
    for path in sorted(mst_root.glob("MST_*.d"), key=lambda item: item.name.casefold()):
        text = path.read_bytes().decode("cp1251")
        declared = {name.upper() for name in INSTANCE_RE.findall(text)}
        if not declared.intersection(wanted):
            continue
        relative = path.relative_to(content_root).as_posix()
        sources.append(relative)
        for instance in declared:
            instance_source[instance] = relative

    missing = sorted(
        instance
        for instance in wanted
        if instance not in instance_source
        and not instance.startswith("NPC_")
        and not instance.startswith("HARPIE_")
    )
    if missing:
        raise ValueError(
            "Startup monster instances have no Mst_* declaration: "
            + ", ".join(missing)
        )
    return tuple(sources), instance_source


def load_monster_definitions(
    content_root: str | Path,
    startup_path: str | Path,
    external_symbols_path: str | Path,
) -> dict[str, MonsterDefinition]:
    root = Path(content_root).resolve(strict=True)
    startup = Path(startup_path).resolve(strict=True)
    spawn_counts = _startup_spawns(startup)
    mst_sources, instance_source = _selected_mst_sources(root, set(spawn_counts))

    loader = SourceLoader(root, encoding="cp1251")
    documents = loader.load_entries((*BASE_SOURCES, *mst_sources))
    modules = [parse_document(document) for document in documents]
    externals = load_external_symbols(external_symbols_path)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        interpreter = Interpreter(Linker(externals).link(modules))

    constant_names = (
        "ATR_STRENGTH",
        "ATR_HITPOINTS_MAX",
        "PROT_BLUNT",
        "PROT_EDGE",
        "PROT_POINT",
        "PROT_FIRE",
        "PROT_FLY",
        "PROT_MAGIC",
        "DAM_BLUNT",
        "DAM_EDGE",
        "DAM_POINT",
    )
    constants = {
        name: int(interpreter.get_global(name)) for name in constant_names
    }

    materialized = {
        npc.name.upper(): npc for npc in interpreter.instances("C_NPC")
    }
    selected = {
        instance for instance in spawn_counts if instance in instance_source
    } | set(FORCED_INSTANCES)
    definitions: dict[str, MonsterDefinition] = {}
    for instance in sorted(selected):
        npc = materialized.get(instance)
        if npc is None:
            raise ValueError(f"Mst_* instance did not materialize: {instance}")
        count = spawn_counts.get(instance, 0)
        if instance == "HARPIE":
            count += sum(
                amount
                for spawned, amount in spawn_counts.items()
                if spawned.startswith("HARPIE_")
            )
        definitions[instance] = MonsterDefinition(
            instance=instance,
            display_name=_display_name(npc),
            source_mst=instance_source[instance],
            spawn_count=count,
            strength=_array_int_field(
                npc, "attribute", constants["ATR_STRENGTH"]
            ),
            hitpoints=_array_int_field(
                npc, "attribute", constants["ATR_HITPOINTS_MAX"]
            ),
            protection_blunt=_array_int_field(
                npc, "protection", constants["PROT_BLUNT"]
            ),
            protection_edge=_array_int_field(
                npc, "protection", constants["PROT_EDGE"]
            ),
            protection_point=_array_int_field(
                npc, "protection", constants["PROT_POINT"]
            ),
            protection_fire=_array_int_field(
                npc, "protection", constants["PROT_FIRE"]
            ),
            protection_fly=_array_int_field(
                npc, "protection", constants["PROT_FLY"]
            ),
            protection_magic=_array_int_field(
                npc, "protection", constants["PROT_MAGIC"]
            ),
            damage_type=(
                "blunt"
                if int(npc["damagetype"]) & constants["DAM_BLUNT"]
                else "point"
                if int(npc["damagetype"]) & constants["DAM_POINT"]
                else "edge"
            ),
        )
    return definitions

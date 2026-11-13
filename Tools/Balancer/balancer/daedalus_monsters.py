from __future__ import annotations

from collections import Counter
from pathlib import Path
import re
import warnings

from daedalus_mock.ast import InstanceDecl, Module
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
INSERT_NPC_AT_POINT_RE = re.compile(
    r'\bWld_InsertNpc\s*\(\s*(\w+)\s*,\s*"([^"]+)"\s*\)',
    re.IGNORECASE,
)
INSTANCE_RE = re.compile(
    r"\bINSTANCE\s+([A-Za-z_][A-Za-z0-9_]*)\s*"
    r"\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)",
    re.IGNORECASE,
)
PROTOTYPE_RE = re.compile(
    r"\bPROTOTYPE\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(",
    re.IGNORECASE,
)
FORCED_INSTANCES = ("HARPIE", "BLACKGOBBOMACE", "BLACKGOBBOWARRIOR")
SPAWN_SOURCES = ("TheReef/Spawn.d",)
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


def load_monster_spawn_points(
    content_root: Path, startup_path: Path,
) -> list[tuple[str, str]]:
    spawns = []
    for path in (startup_path, *(content_root / source for source in SPAWN_SOURCES)):
        if not path.exists():
            continue
        text = path.read_text(encoding="cp1251")
        text = re.sub(r"/\*.*?\*/|//[^\n]*", "", text, flags=re.DOTALL)
        spawns.extend(
            (instance.upper(), point.upper())
            for instance, point in INSERT_NPC_AT_POINT_RE.findall(text)
        )
    return spawns


def _instance_parents(path: Path) -> dict[str, str]:
    text = path.read_bytes().decode("cp1251")
    return {
        instance.upper(): parent.upper()
        for instance, parent in INSTANCE_RE.findall(text)
    }


def _selected_monster_sources(
    content_root: Path, startup_instances: set[str]
) -> tuple[tuple[str, ...], dict[str, str], set[str]]:
    wanted = startup_instances | set(FORCED_INSTANCES)
    sources: list[str] = []
    instance_source: dict[str, str] = {}
    local_sources: set[str] = set()
    mst_instances: dict[Path, dict[str, str]] = {}
    prototype_source: dict[str, Path] = {}
    mst_root = content_root / "AI" / "Monster"
    for path in sorted(mst_root.glob("MST_*.d"), key=lambda item: item.name.casefold()):
        text = path.read_bytes().decode("cp1251")
        declared = _instance_parents(path)
        mst_instances[path] = declared
        for prototype in PROTOTYPE_RE.findall(text):
            prototype_source[prototype.upper()] = path

    selected_mst_paths = {
        path
        for path, declared in mst_instances.items()
        if set(declared).intersection(wanted)
    }
    for path in selected_mst_paths:
        relative = path.relative_to(content_root).as_posix()
        for instance in mst_instances[path]:
            instance_source[instance] = relative

    missing = {
        instance
        for instance in wanted.difference(instance_source)
        if not instance.startswith("NPC_")
        and not instance.startswith("HARPIE_")
    }
    mission_root = content_root / "Story" / "Missions"
    for path in sorted(mission_root.glob("*.d"), key=lambda item: item.name.casefold()):
        declared = _instance_parents(path)
        selected = set(declared).intersection(missing)
        if not selected:
            continue
        relative = path.relative_to(content_root).as_posix()
        local_sources.add(relative)
        for instance in selected:
            instance_source[instance] = relative
            parent_path = prototype_source.get(declared[instance])
            if parent_path is None:
                raise ValueError(
                    f"Mission monster {instance} inherits unknown prototype "
                    f"{declared[instance]}"
                )
            selected_mst_paths.add(parent_path)

    for path in sorted(selected_mst_paths, key=lambda item: item.name.casefold()):
        sources.append(path.relative_to(content_root).as_posix())
    sources.extend(sorted(local_sources, key=str.casefold))

    missing = sorted(
        instance
        for instance in wanted
        if instance not in instance_source
        and not instance.startswith("NPC_")
        and not instance.startswith("HARPIE_")
    )
    if missing:
        raise ValueError(
            "Startup monster instances have no Mst_* or mission declaration: "
            + ", ".join(missing)
        )
    return tuple(sources), instance_source, local_sources


def _monster_modules(
    documents: tuple,
    content_root: Path,
    local_sources: set[str],
    wanted: set[str],
) -> list[Module]:
    modules: list[Module] = []
    for document in documents:
        module = parse_document(document)
        relative = document.path.resolve().relative_to(content_root).as_posix()
        if relative in local_sources:
            declarations = tuple(
                declaration
                for declaration in module.declarations
                if isinstance(declaration, InstanceDecl)
                and any(name.upper() in wanted for name in declaration.names)
            )
            module = Module(path=module.path, declarations=declarations)
        modules.append(module)
    return modules


def load_monster_definitions(
    content_root: str | Path,
    startup_path: str | Path,
    external_symbols_path: str | Path,
) -> dict[str, MonsterDefinition]:
    root = Path(content_root).resolve(strict=True)
    startup = Path(startup_path).resolve(strict=True)
    spawn_counts = _startup_spawns(startup)
    for relative in SPAWN_SOURCES:
        spawn_source = root / relative
        if spawn_source.exists():
            spawn_counts.update(_startup_spawns(spawn_source))
    wanted = set(spawn_counts) | set(FORCED_INSTANCES)
    monster_sources, instance_source, local_sources = _selected_monster_sources(
        root, set(spawn_counts)
    )

    loader = SourceLoader(root, encoding="cp1251")
    documents = loader.load_entries((*BASE_SOURCES, *monster_sources))
    modules = _monster_modules(documents, root, local_sources, wanted)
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

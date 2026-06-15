from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

from daedalus_mock.builtins import GothicRuntime
from daedalus_mock.dialogue import DialogueEngine, DialogueSnapshot
from daedalus_mock.interpreter import Interpreter, InterpreterError
from daedalus_mock.linker import (
    ExternalSymbols,
    LinkedProgram,
    Linker,
    load_external_symbols,
)
from daedalus_mock.parser import parse_document
from daedalus_mock.routines import RoutineCoordinator
from daedalus_mock.source_loader import load_manifest
from daedalus_mock.symbols import SymbolKind
from daedalus_mock.triggers import TriggerCoordinator, TriggerSnapshot
from daedalus_mock.values import RuntimeObject
from daedalus_mock.waynet import Waynet
from daedalus_mock.world import Entity, World


_PROJECT_DIR = Path(__file__).resolve().parents[2]
_WORLD_DIR = (
    _PROJECT_DIR.parents[1]
    / "Gothic"
    / "_work"
    / "data"
    / "Worlds"
    / "TheReef"
)
_DEFAULT_MANIFEST = _PROJECT_DIR / "config" / "thereef_mvp.toml"
_DEFAULT_EXTERNALS = _PROJECT_DIR / "config" / "external_symbols.toml"
_DEFAULT_HERO_WAYPOINTS = {
    "reefcoast": "ARRIVAL_BARON",
    "reefintro": "BALCONY_HERO_START",
}


@dataclass(frozen=True, slots=True)
class NpcSnapshot:
    name: str
    entity_id: int
    position: tuple[float, float, float]
    waypoint: str | None
    routine: str | None
    action: str | None
    routine_interval: tuple[tuple[int, int], tuple[int, int]] | None
    routine_location_resolved: bool
    alive: bool


class ScriptCommands:
    def __init__(self, interpreter: Interpreter) -> None:
        self._interpreter = interpreter

    def int(self, name: str) -> int:
        value = self._interpreter.get_global(name)
        if not isinstance(value, int):
            raise TypeError(f"global {name!r} is not an int")
        return value

    def set_int(self, name: str, value: int) -> None:
        if not isinstance(value, int):
            raise TypeError("script integer value must be an int")
        current = self._interpreter.get_global(name)
        if not isinstance(current, int):
            raise TypeError(f"global {name!r} is not an int")
        self._interpreter.set_global(name, value)


class WorldCommands:
    def __init__(self, game: TheReefGame) -> None:
        self._game = game

    def place_npc(self, npc: str, waypoint: str) -> NpcSnapshot:
        template = self._game.template(npc)
        entity = self._game.runtime.world.lookup_any_npc(template)
        if entity is None:
            entity = self._game.runtime.world.insert_npc(template, waypoint)
        else:
            self._game.runtime.world.set_alive(entity, True)
            self._game.runtime.world.move_to_waypoint(entity, waypoint)
        return _snapshot(entity)

    def give_item(self, npc: str, item: str, count: int = 1) -> None:
        entity = self._game.entity(npc)
        if not entity.alive:
            raise ValueError(f"NPC {npc!r} is not alive")
        template = self._game.template(item)
        self._game.runtime.world.add_items(entity, template, count)

    def item_count(self, npc: str, item: str) -> int:
        entity = self._game.entity(npc)
        template = self._game.template(item)
        return self._game.runtime.world.item_count(entity, template)

    def kill(self, npc: str) -> NpcSnapshot:
        entity = self._game.entity(npc)
        self._game.runtime.world.set_alive(entity, False)
        return _snapshot(entity)

    def set_time(self, hour: int, minute: int) -> None:
        self._game.runtime.set_time(hour, minute)

    def exchange_routine(self, npc: str, routine: str) -> NpcSnapshot:
        entity = self._game.entity(npc)
        self._game.runtime.exchange_routine(entity, routine)
        return _snapshot(entity)


@dataclass(frozen=True, slots=True)
class TheReefProject:
    program: LinkedProgram

    @classmethod
    def load(
        cls,
        *,
        manifest: Path | str | None = None,
        external_symbols: Path | str | ExternalSymbols | None = None,
    ) -> TheReefProject:
        manifest_path = Path(manifest) if manifest is not None else _DEFAULT_MANIFEST
        corpus = load_manifest(manifest_path)
        modules = tuple(parse_document(document) for document in corpus.documents)

        if isinstance(external_symbols, ExternalSymbols):
            externals = external_symbols
        elif external_symbols is not None:
            externals = load_external_symbols(external_symbols)
        elif manifest is None:
            externals = load_external_symbols(_DEFAULT_EXTERNALS)
        else:
            externals = ExternalSymbols()

        return cls(Linker(externals).link(modules))

    def new_game(
        self,
        world: str,
        *,
        waynet: Path | str | Waynet | None = None,
        hero: str = "PC_Hero",
        hero_waypoint: str | None = None,
        talk_distance: float = 500.0,
        strict: bool = False,
    ) -> TheReefGame:
        return TheReefGame._from_project(
            self,
            world,
            waynet=waynet,
            hero=hero,
            hero_waypoint=hero_waypoint,
            talk_distance=talk_distance,
            strict=strict,
        )


class TheReefGame:
    def __init__(
        self,
        interpreter: Interpreter,
        runtime: GothicRuntime,
        hero: Entity,
        triggers: TriggerCoordinator,
        *,
        talk_distance: float = 500.0,
    ) -> None:
        self.interpreter = interpreter
        self.runtime = runtime
        self._hero = hero
        self._triggers = triggers
        self.dialogue = DialogueEngine(
            interpreter,
            runtime,
            hero,
            talk_distance=talk_distance,
        )
        self.script = ScriptCommands(interpreter)
        self.world = WorldCommands(self)

    @classmethod
    def new_game(
        cls,
        world: str,
        *,
        manifest: Path | str | None = None,
        waynet: Path | str | Waynet | None = None,
        external_symbols: Path | str | ExternalSymbols | None = None,
        hero: str = "PC_Hero",
        hero_waypoint: str | None = None,
        talk_distance: float = 500.0,
        strict: bool = False,
    ) -> TheReefGame:
        project = TheReefProject.load(
            manifest=manifest,
            external_symbols=external_symbols,
        )
        return cls._from_project(
            project,
            world,
            waynet=waynet,
            hero=hero,
            hero_waypoint=hero_waypoint,
            talk_distance=talk_distance,
            strict=strict,
        )

    @classmethod
    def _from_project(
        cls,
        project: TheReefProject,
        world: str,
        *,
        waynet: Path | str | Waynet | None = None,
        hero: str = "PC_Hero",
        hero_waypoint: str | None = None,
        talk_distance: float = 500.0,
        strict: bool = False,
    ) -> TheReefGame:
        world_name = world.strip()
        if not world_name:
            raise ValueError("world name cannot be empty")

        loaded_waynet = _load_waynet(world_name, waynet)
        engine_world = World(loaded_waynet)
        runtime = GothicRuntime(engine_world)
        runtime.registry.strict = strict
        interpreter = Interpreter(
            project.program,
            builtin_registry=runtime.registry,
        )
        routines = RoutineCoordinator(interpreter, runtime)

        hero_template = interpreter.get_instance(hero)
        if project.program.symbols.get("hero") is not None:
            interpreter.set_global("hero", hero_template)
        spawnpoint = hero_waypoint or _default_hero_waypoint(
            world_name, loaded_waynet
        )
        hero_entity = engine_world.insert_npc(hero_template, spawnpoint)

        _call_if_available(interpreter, f"STARTUP_{world_name}")
        _call_if_available(interpreter, f"INIT_{world_name}")
        _call_if_available(interpreter, "B_InitNpcGlobals")
        routines.apply_initial_all()
        triggers = TriggerCoordinator(interpreter, engine_world, hero_entity)

        return cls(
            interpreter,
            runtime,
            hero_entity,
            triggers,
            talk_distance=talk_distance,
        )

    @property
    def hero(self) -> NpcSnapshot:
        return _snapshot(self._hero)

    def entity(self, name: str) -> Entity:
        if name.casefold() in {"hero", self._hero.template.name.casefold()}:
            return self._hero

        template: RuntimeObject | None = None
        try:
            template = self.interpreter.get_instance(name)
        except InterpreterError:
            try:
                value = self.interpreter.get_global(name)
            except InterpreterError:
                value = None
            if isinstance(value, Entity):
                if self.runtime.world.contains(value):
                    return value
            elif isinstance(value, RuntimeObject):
                template = value

        if template is not None:
            entity = self.runtime.world.lookup_any_npc(template)
            if entity is not None:
                return entity
        raise ValueError(f"NPC {name!r} is not spawned")

    def template(self, name: str) -> RuntimeObject:
        try:
            return self.interpreter.get_instance(name)
        except InterpreterError:
            try:
                value = self.interpreter.get_global(name)
            except InterpreterError as error:
                raise ValueError(f"unknown template {name!r}") from error
        if isinstance(value, Entity):
            return value.template
        if isinstance(value, RuntimeObject):
            return value
        raise ValueError(f"global {name!r} is not an object template")

    def npc(self, name: str) -> NpcSnapshot:
        return _snapshot(self.entity(name))

    def goto_wp(self, waypoint: str) -> NpcSnapshot:
        self.runtime.world.move_to_waypoint(self._hero, waypoint)
        return self.hero

    def at_waypoint(self, npc: str, waypoint: str) -> bool:
        return self.runtime.world.distance_to_waypoint(
            self.entity(npc), waypoint
        ) == 0

    def talk_to(self, npc: str) -> DialogueEngine:
        target = self.entity(npc)
        if not target.alive:
            raise ValueError(f"NPC {npc!r} is not alive")
        self.dialogue.start(target)
        return self.dialogue

    def select_info(self, name: str) -> DialogueSnapshot:
        return self.dialogue.select_info(name)

    def select_choice(self, choice: str | int) -> DialogueSnapshot:
        return self.dialogue.select_choice(choice)

    def knows_info(self, name: str) -> bool:
        return self.runtime.knows_info(self.dialogue.info(name))

    def trigger(self, name: str) -> TriggerSnapshot:
        return self._triggers.snapshot(name)


def _load_waynet(
    world: str, waynet: Path | str | Waynet | None
) -> Waynet:
    if isinstance(waynet, Waynet):
        return waynet
    path = (
        Path(waynet)
        if waynet is not None
        else _WORLD_DIR / f"{world.upper()}_UC.ZEN"
    )
    return (
        Waynet.load_zen(path)
        if path.suffix.casefold() == ".zen"
        else Waynet.load(path)
    )


def _default_hero_waypoint(world: str, waynet: Waynet) -> str:
    configured = _DEFAULT_HERO_WAYPOINTS.get(world.casefold())
    if configured is not None and configured in waynet:
        return configured
    try:
        return next(iter(waynet)).name
    except StopIteration as error:
        raise ValueError("cannot spawn hero in an empty waynet") from error


def _call_if_available(interpreter: Interpreter, name: str) -> None:
    symbol = interpreter.program.symbols.get(name)
    if symbol is not None and symbol.kind is SymbolKind.FUNCTION:
        interpreter.call(symbol.name)


def _snapshot(entity: Entity) -> NpcSnapshot:
    return NpcSnapshot(
        name=entity.template.name,
        entity_id=entity.entity_id,
        position=entity.position,
        waypoint=entity.waypoint,
        routine=entity.routine,
        action=entity.action,
        routine_interval=entity.routine_interval,
        routine_location_resolved=entity.routine_location_resolved,
        alive=entity.alive,
    )

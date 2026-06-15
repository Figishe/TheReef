from __future__ import annotations

from dataclasses import dataclass
from typing import Iterable

from daedalus_mock.builtins import DialogueChoice, GothicRuntime
from daedalus_mock.events import Event
from daedalus_mock.interpreter import Interpreter
from daedalus_mock.symbols import Symbol
from daedalus_mock.values import RuntimeObject
from daedalus_mock.world import Entity


class DialogueError(RuntimeError):
    pass


class DialogueRangeError(DialogueError):
    pass


class DialogueLoopError(DialogueError):
    pass


class UnavailableDialogueOptionError(DialogueError):
    pass


@dataclass(frozen=True, slots=True)
class InfoSnapshot:
    name: str
    description: str
    nr: int
    important: bool
    permanent: bool


@dataclass(frozen=True, slots=True)
class ChoiceSnapshot:
    text: str
    callback: str


@dataclass(frozen=True, slots=True)
class DialogueSnapshot:
    npc: str | None
    active: bool
    ended: bool
    infos: tuple[InfoSnapshot, ...]
    choices: tuple[ChoiceSnapshot, ...]
    events: tuple[Event, ...]


class DialogueEngine:
    def __init__(
        self,
        interpreter: Interpreter,
        runtime: GothicRuntime,
        hero: Entity,
        *,
        talk_distance: float = 500.0,
        max_auto_infos: int = 100,
    ) -> None:
        if talk_distance < 0:
            raise ValueError("talk_distance cannot be negative")
        if max_auto_infos <= 0:
            raise ValueError("max_auto_infos must be positive")
        if not runtime.world.contains(hero):
            raise ValueError("hero must belong to the dialogue world")
        self.interpreter = interpreter
        self.runtime = runtime
        self.hero = hero
        self.talk_distance = talk_distance
        self.max_auto_infos = max_auto_infos
        self._infos = interpreter.instances("C_INFO")
        self._info_by_name = {info.name.casefold(): info for info in self._infos}
        self._source_order = {
            id(info): index for index, info in enumerate(self._infos)
        }
        self._target: Entity | None = None
        self._current_info: RuntimeObject | None = None

    def info(self, name: str) -> RuntimeObject:
        try:
            return self._info_by_name[name.casefold()]
        except KeyError as error:
            raise DialogueError(f"unknown C_INFO {name!r}") from error

    def start(self, target: Entity) -> DialogueSnapshot:
        if not self.runtime.world.contains(target) or not target.alive:
            raise DialogueError("dialogue target must be a live spawned NPC")
        distance = self.runtime.world.distance_between(self.hero, target)
        if distance > self.talk_distance:
            raise DialogueRangeError(
                f"{target.template.name} is {distance:g} units away; "
                f"talk distance is {self.talk_distance:g}"
            )
        self._target = target
        self._current_info = None
        self.runtime.begin_dialogue(target)
        self._run_important_infos()
        return self.snapshot()

    def select_info(self, name: str) -> DialogueSnapshot:
        self._require_active()
        available = self._available_infos(important=False)
        selected = next(
            (info for info in available if info.name.casefold() == name.casefold()),
            None,
        )
        if selected is None:
            self._raise_unavailable(name, (info.name for info in available))
        assert selected is not None
        self._execute_info(selected)
        return self.snapshot()

    def select_choice(self, choice: str | int) -> DialogueSnapshot:
        self._require_active()
        if self._current_info is None:
            self._raise_unavailable(str(choice), ())
        assert self._current_info is not None
        choices = self.runtime.choices(self._current_info)
        selected = self._find_choice(choices, choice)
        if selected is None:
            self._raise_unavailable(
                str(choice), (item.text for item in choices)
            )
        assert selected is not None
        self._call(
            selected.callback,
            self._target,
        )
        return self.snapshot()

    def snapshot(self) -> DialogueSnapshot:
        active = self.runtime.dialogue_active and self._target is not None
        infos = (
            tuple(
                self._info_snapshot(info)
                for info in self._available_infos(important=False)
            )
            if active
            else ()
        )
        choices = (
            tuple(
                ChoiceSnapshot(choice.text, choice.callback.name)
                for choice in self.runtime.choices(self._current_info)
            )
            if active and self._current_info is not None
            else ()
        )
        return DialogueSnapshot(
            npc=self._target.template.name if self._target is not None else None,
            active=active,
            ended=not active,
            infos=infos,
            choices=choices,
            events=tuple(self.interpreter.events),
        )

    def _run_important_infos(self) -> None:
        executed: set[int] = set()
        count = 0
        while self.runtime.dialogue_active:
            candidates = [
                info
                for info in self._available_infos(important=True)
                if id(info) not in executed
            ]
            if not candidates:
                return
            candidates.sort(
                key=lambda info: (
                    int(self._field(info, "nr", 0)),
                    self._source_order[id(info)],
                )
            )
            if count >= self.max_auto_infos:
                raise DialogueLoopError(
                    f"important info loop exceeded {self.max_auto_infos} executions"
                )
            selected = candidates[0]
            executed.add(id(selected))
            count += 1
            self._execute_info(selected)

    def _available_infos(
        self, *, important: bool
    ) -> tuple[RuntimeObject, ...]:
        if self._target is None:
            return ()
        result: list[RuntimeObject] = []
        self.runtime.clear_available_infos()
        for info in self._infos:
            if self._field(info, "npc") is not self._target.template:
                continue
            if bool(self._field(info, "important", 0)) is not important:
                continue
            if (
                self.runtime.knows_info(info)
                and not bool(self._field(info, "permanent", 0))
            ):
                continue
            if not self._condition_passes(info):
                continue
            result.append(info)
            self.runtime.set_info_available(info, True)
        return tuple(result)

    def _condition_passes(self, info: RuntimeObject) -> bool:
        condition = self._field(info, "condition")
        if condition is None:
            return True
        if not isinstance(condition, Symbol):
            raise DialogueError(f"{info.name}.condition is not callable")
        return bool(self._call(condition, self._target))

    def _execute_info(self, info: RuntimeObject) -> None:
        information = self._field(info, "information")
        if not isinstance(information, Symbol):
            raise DialogueError(f"{info.name}.information is not callable")
        self._current_info = info
        self._call(information, self._target)
        self.runtime.mark_info_known(info)

    def _call(self, function: Symbol, target: Entity | None) -> object:
        if target is None:
            raise DialogueError("dialogue has no target")
        return self.interpreter.call(
            function.name,
            bindings={
                "self": target.template,
                "other": self.hero.template,
                "hero": self.hero.template,
            },
        )

    def _info_snapshot(self, info: RuntimeObject) -> InfoSnapshot:
        return InfoSnapshot(
            name=info.name,
            description=str(self._field(info, "description", "")),
            nr=int(self._field(info, "nr", 0)),
            important=bool(self._field(info, "important", 0)),
            permanent=bool(self._field(info, "permanent", 0)),
        )

    @staticmethod
    def _field(
        info: RuntimeObject, name: str, default: object = None
    ) -> object:
        return info[name] if info.has_field(name) else default

    @staticmethod
    def _find_choice(
        choices: tuple[DialogueChoice, ...], choice: str | int
    ) -> DialogueChoice | None:
        if isinstance(choice, int):
            return choices[choice] if 0 <= choice < len(choices) else None
        return next(
            (
                item
                for item in choices
                if item.text.casefold() == choice.casefold()
            ),
            None,
        )

    def _require_active(self) -> None:
        if not self.runtime.dialogue_active or self._target is None:
            raise DialogueError("dialogue session is not active")

    @staticmethod
    def _raise_unavailable(
        requested: str, available: Iterable[str]
    ) -> None:
        options = tuple(available)
        summary = ", ".join(options) if options else "<none>"
        raise UnavailableDialogueOptionError(
            f"dialogue option {requested!r} is unavailable; "
            f"current options: {summary}"
        )

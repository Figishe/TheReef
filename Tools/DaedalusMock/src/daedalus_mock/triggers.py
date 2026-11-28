from __future__ import annotations

from dataclasses import dataclass

from daedalus_mock.interpreter import Interpreter
from daedalus_mock.waynet import ScriptTrigger
from daedalus_mock.world import Entity, World


@dataclass(frozen=True, slots=True)
class TriggerSnapshot:
    name: str
    script_function: str
    react_to_pc: bool
    react_to_npc: bool
    max_activations: int
    activation_count: int

    @property
    def remaining_activations(self) -> int | None:
        if self.max_activations < 0:
            return None
        return max(self.max_activations - self.activation_count, 0)


@dataclass(slots=True)
class _TriggerState:
    definition: ScriptTrigger
    activation_count: int = 0


class TriggerCoordinator:
    def __init__(
        self,
        interpreter: Interpreter,
        world: World,
        hero: Entity,
    ) -> None:
        self._interpreter = interpreter
        self._world = world
        self._hero = hero
        self._states: dict[str, _TriggerState] = {}
        self._inside: set[tuple[str, int]] = set()

        for trigger in world.waynet.triggers:
            if trigger.key in self._states:
                raise ValueError(f"duplicate trigger {trigger.name!r}")
            self._states[trigger.key] = _TriggerState(trigger)

        for entity in world.entities:
            self._remember_position(entity)
        world.add_movement_listener(self.entity_moved)

    def entity_moved(self, entity: Entity) -> None:
        for key, state in self._states.items():
            trigger = state.definition
            membership = (key, entity.entity_id)
            was_inside = membership in self._inside
            is_inside = trigger.contains(entity.position)

            if is_inside:
                self._inside.add(membership)
            else:
                self._inside.discard(membership)

            if was_inside or not is_inside or not trigger.script_function:
                continue
            if entity is self._hero:
                if not trigger.react_to_pc:
                    continue
            elif not trigger.react_to_npc:
                continue
            if not self._can_activate(state):
                continue

            state.activation_count += 1
            try:
                self._interpreter.call(
                    trigger.script_function,
                    bindings={
                        "self": entity,
                        "hero": self._hero,
                        "other": self._hero,
                    },
                )
            except Exception:
                state.activation_count -= 1
                raise

    def snapshot(self, name: str) -> TriggerSnapshot:
        state = self._states.get(name.casefold())
        if state is None:
            raise ValueError(f"unknown trigger {name!r}")
        trigger = state.definition
        return TriggerSnapshot(
            name=trigger.name,
            script_function=trigger.script_function,
            react_to_pc=trigger.react_to_pc,
            react_to_npc=trigger.react_to_npc,
            max_activations=trigger.max_activations,
            activation_count=state.activation_count,
        )

    def _remember_position(self, entity: Entity) -> None:
        for key, state in self._states.items():
            if state.definition.contains(entity.position):
                self._inside.add((key, entity.entity_id))

    @staticmethod
    def _can_activate(state: _TriggerState) -> bool:
        maximum = state.definition.max_activations
        return maximum < 0 or state.activation_count < maximum

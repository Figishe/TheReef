from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True, slots=True, eq=False)
class TypeSpec:
    name: str

    @property
    def key(self) -> str:
        return self.name.casefold()

    def __eq__(self, other: object) -> bool:
        return isinstance(other, TypeSpec) and self.key == other.key

    def __hash__(self) -> int:
        return hash(self.key)


def default_value(type_spec: TypeSpec) -> int | float | str | None:
    match type_spec.key:
        case "int":
            return 0
        case "float":
            return 0.0
        case "string":
            return ""
        case _:
            return None

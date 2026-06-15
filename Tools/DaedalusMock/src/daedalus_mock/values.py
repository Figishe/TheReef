from __future__ import annotations

from dataclasses import dataclass
from typing import Iterator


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


@dataclass(slots=True)
class RuntimeObject:
    name: str
    type: TypeSpec
    _fields: dict[str, tuple[str, object]]

    @classmethod
    def create(
        cls,
        name: str,
        type_spec: TypeSpec,
        fields: dict[str, object],
    ) -> RuntimeObject:
        return cls(
            name,
            type_spec,
            {
                field_name.casefold(): (field_name, value)
                for field_name, value in fields.items()
            },
        )

    def has_field(self, name: str) -> bool:
        return name.casefold() in self._fields

    def __getitem__(self, name: str) -> object:
        return self._fields[name.casefold()][1]

    def __setitem__(self, name: str, value: object) -> None:
        key = name.casefold()
        original_name, current = self._fields[key]
        if isinstance(current, list) and not isinstance(value, list):
            if not current:
                raise IndexError(f"cannot assign to empty array field {name!r}")
            current[0] = value
            return
        self._fields[key] = (original_name, value)

    def items(self) -> Iterator[tuple[str, object]]:
        for original_name, value in self._fields.values():
            yield original_name, value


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

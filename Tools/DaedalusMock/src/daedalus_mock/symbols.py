from __future__ import annotations

from dataclasses import dataclass, field
from enum import Enum
from pathlib import Path
from typing import Iterator

from daedalus_mock import ast
from daedalus_mock.values import TypeSpec


class DuplicateSymbolError(ValueError):
    pass


class SymbolKind(str, Enum):
    TYPE = "type"
    CONSTANT = "constant"
    GLOBAL = "global"
    CLASS = "class"
    FIELD = "field"
    PROTOTYPE = "prototype"
    INSTANCE = "instance"
    FUNCTION = "function"
    PARAMETER = "parameter"
    LOCAL = "local"
    EXTERNAL_DATA = "external_data"
    EXTERNAL_FUNCTION = "external_function"
    FALLBACK_FUNCTION = "fallback_function"


@dataclass(slots=True)
class Symbol:
    name: str
    kind: SymbolKind
    type: TypeSpec
    declaration: ast.Declaration | ast.VarDecl | None = None
    path: Path | None = None
    parent: Symbol | None = None
    fields: dict[str, Symbol] = field(default_factory=dict)
    references: dict[str, Symbol] = field(default_factory=dict)
    reference_paths: set[Path] = field(default_factory=set)

    @property
    def key(self) -> str:
        return self.name.casefold()


class SymbolTable:
    def __init__(self) -> None:
        self._symbols: dict[str, Symbol] = {}

    def declare(
        self,
        name: str,
        kind: SymbolKind,
        type_spec: TypeSpec,
        *,
        declaration: ast.Declaration | ast.VarDecl | None = None,
        path: Path | None = None,
    ) -> Symbol:
        key = name.casefold()
        if key in self._symbols:
            existing = self._symbols[key]
            raise DuplicateSymbolError(
                f"duplicate symbol {name!r}; first declared as {existing.name!r}"
            )
        symbol = Symbol(name, kind, type_spec, declaration, path)
        self._symbols[key] = symbol
        return symbol

    def get(self, name: str, default: Symbol | None = None) -> Symbol | None:
        return self._symbols.get(name.casefold(), default)

    def __getitem__(self, name: str) -> Symbol:
        return self._symbols[name.casefold()]

    def __contains__(self, name: object) -> bool:
        return isinstance(name, str) and name.casefold() in self._symbols

    def __iter__(self) -> Iterator[Symbol]:
        return iter(self._symbols.values())

    def __len__(self) -> int:
        return len(self._symbols)

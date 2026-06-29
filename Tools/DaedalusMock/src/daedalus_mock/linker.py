from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
import tomllib

from daedalus_mock import ast
from daedalus_mock.symbols import (
    DuplicateSymbolError,
    Symbol,
    SymbolKind,
    SymbolTable,
)
from daedalus_mock.values import TypeSpec


class LinkError(ValueError):
    pass


@dataclass(frozen=True, slots=True)
class ExternalType:
    name: str
    fields: tuple[tuple[str, TypeSpec], ...] = ()


@dataclass(frozen=True, slots=True)
class ExternalSymbols:
    types: tuple[ExternalType, ...] = ()
    data: tuple[tuple[str, TypeSpec], ...] = ()
    prototypes: tuple[tuple[str, TypeSpec], ...] = ()
    functions: tuple[tuple[str, TypeSpec], ...] = ()


@dataclass(slots=True)
class LinkedProgram:
    symbols: SymbolTable
    modules: tuple[ast.Module, ...]
    unresolved_data: tuple[str, ...] = ()

    def audit_report(self) -> str:
        grouped: dict[Path, dict[SymbolKind, set[str]]] = {}
        for symbol in self.symbols:
            if symbol.kind not in (
                SymbolKind.EXTERNAL_DATA,
                SymbolKind.EXTERNAL_FUNCTION,
                SymbolKind.FALLBACK_FUNCTION,
            ):
                continue
            for path in symbol.reference_paths:
                grouped.setdefault(path, {}).setdefault(symbol.kind, set()).add(
                    symbol.name
                )

        lines: list[str] = []
        for path in sorted(grouped, key=lambda value: value.as_posix().casefold()):
            lines.append(path.as_posix())
            for kind in sorted(grouped[path], key=lambda value: value.value):
                names = sorted(grouped[path][kind], key=str.casefold)
                lines.append(f"  {kind.value}: {', '.join(names)}")
        return "\n".join(lines)


def load_external_symbols(path: Path | str) -> ExternalSymbols:
    config_path = Path(path).resolve(strict=True)
    data = tomllib.loads(config_path.read_text(encoding="utf-8"))

    type_entries: list[ExternalType] = []
    for entry in data.get("types", []):
        name = _required_string(entry, "name", "types")
        raw_fields = entry.get("fields", [])
        if not isinstance(raw_fields, list):
            raise LinkError("types.fields must be an array")
        fields = tuple(
            (
                _required_string(field, "name", "types.fields"),
                TypeSpec(_required_string(field, "type", "types.fields")),
            )
            for field in raw_fields
        )
        type_entries.append(ExternalType(name, fields))

    def typed(section: str, type_key: str) -> tuple[tuple[str, TypeSpec], ...]:
        entries = data.get(section, [])
        return tuple(
            (
                _required_string(entry, "name", section),
                TypeSpec(_required_string(entry, type_key, section)),
            )
            for entry in entries
        )

    return ExternalSymbols(
        types=tuple(type_entries),
        data=typed("data", "type"),
        prototypes=typed("prototypes", "type"),
        functions=typed("functions", "returns"),
    )


def _required_string(entry: object, key: str, section: str) -> str:
    if not isinstance(entry, dict) or not isinstance(entry.get(key), str):
        raise LinkError(f"{section}.{key} must be a string")
    return entry[key]


@dataclass(slots=True)
class _Scope:
    symbols: dict[str, Symbol] = field(default_factory=dict)
    initializer_type: TypeSpec | None = None

    def declare(self, symbol: Symbol) -> None:
        key = symbol.key
        if key in self.symbols:
            raise DuplicateSymbolError(f"duplicate local symbol {symbol.name!r}")
        self.symbols[key] = symbol

    def get(self, name: str) -> Symbol | None:
        return self.symbols.get(name.casefold())


class Linker:
    def __init__(self, externals: ExternalSymbols | None = None) -> None:
        self.externals = externals or ExternalSymbols()
        self.symbols = SymbolTable()
        self._types: dict[str, Symbol] = {}
        self._errors: set[str] = set()
        self._declaration_order: dict[int, int] = {}
        self._symbol_order: dict[str, int] = {}
        self._current_declaration_order: int | None = None

    def link(self, modules: list[ast.Module] | tuple[ast.Module, ...]) -> LinkedProgram:
        self.symbols = SymbolTable()
        self._types = {}
        self._errors = set()
        self._declaration_order = {}
        self._symbol_order = {}
        self._current_declaration_order = None
        self._declare_builtin_and_external_types()
        for module in modules:
            self._declare_module(module)
        self._declare_external_symbols()
        self._resolve_inheritance()
        for module in modules:
            self._resolve_module(module)
        if self._errors:
            raise LinkError("\n".join(sorted(self._errors, key=str.casefold)))
        return LinkedProgram(self.symbols, tuple(modules))

    def _declare_builtin_and_external_types(self) -> None:
        for name in ("void", "int", "float", "string", "func"):
            self._declare_type(name)
        for external_type in self.externals.types:
            type_symbol = self._declare_type(external_type.name)
            for name, field_type in external_type.fields:
                type_symbol.fields[name.casefold()] = Symbol(
                    name, SymbolKind.FIELD, field_type
                )

    def _declare_external_symbols(self) -> None:
        for name, type_spec in self.externals.data:
            self._require_type(type_spec)
            self.symbols.declare(name, SymbolKind.EXTERNAL_DATA, type_spec)
        for name, type_spec in self.externals.prototypes:
            self._require_type(type_spec)
            self.symbols.declare(name, SymbolKind.PROTOTYPE, type_spec)
        for name, return_type in self.externals.functions:
            self._require_type(return_type)
            self.symbols.declare(
                name, SymbolKind.EXTERNAL_FUNCTION, return_type
            )

    def _declare_type(self, name: str) -> Symbol:
        key = name.casefold()
        if key in self._types:
            raise DuplicateSymbolError(f"duplicate type {name!r}")
        symbol = Symbol(name, SymbolKind.TYPE, TypeSpec(name))
        self._types[key] = symbol
        return symbol

    def _declare_module(self, module: ast.Module) -> None:
        for declaration in module.declarations:
            order = len(self._declaration_order)
            self._declaration_order[id(declaration)] = order
            if isinstance(declaration, ast.ClassDecl):
                symbol = self.symbols.declare(
                    declaration.name,
                    SymbolKind.CLASS,
                    TypeSpec(declaration.name),
                    declaration=declaration,
                    path=module.path,
                )
                self._types[symbol.key] = symbol
                for field_decl in declaration.fields:
                    field_type = TypeSpec(field_decl.type.name)
                    for variable in field_decl.variables:
                        key = variable.name.casefold()
                        if key in symbol.fields:
                            raise DuplicateSymbolError(
                                f"duplicate field {variable.name!r} in {symbol.name}"
                            )
                        symbol.fields[key] = Symbol(
                            variable.name,
                            SymbolKind.FIELD,
                            field_type,
                            field_decl,
                            module.path,
                        )
            elif isinstance(declaration, ast.ConstDecl):
                self.symbols.declare(
                    declaration.name,
                    SymbolKind.CONSTANT,
                    TypeSpec(declaration.type.name),
                    declaration=declaration,
                    path=module.path,
                )
            elif isinstance(declaration, ast.VarDecl):
                for variable in declaration.variables:
                    self.symbols.declare(
                        variable.name,
                        SymbolKind.GLOBAL,
                        TypeSpec(declaration.type.name),
                        declaration=declaration,
                        path=module.path,
                    )
            elif isinstance(declaration, ast.PrototypeDecl):
                self.symbols.declare(
                    declaration.name,
                    SymbolKind.PROTOTYPE,
                    TypeSpec("<unresolved>"),
                    declaration=declaration,
                    path=module.path,
                )
            elif isinstance(declaration, ast.InstanceDecl):
                for name in declaration.names:
                    self.symbols.declare(
                        name,
                        SymbolKind.INSTANCE,
                        TypeSpec("<unresolved>"),
                        declaration=declaration,
                        path=module.path,
                    )
            elif isinstance(declaration, ast.FunctionDecl):
                self.symbols.declare(
                    declaration.name,
                    SymbolKind.FUNCTION,
                    TypeSpec(declaration.return_type.name),
                    declaration=declaration,
                    path=module.path,
                )
            for name in _declaration_names(declaration):
                self._symbol_order[name.casefold()] = order

    def _resolve_inheritance(self) -> None:
        pending = [
            symbol
            for symbol in self.symbols
            if symbol.kind in (SymbolKind.PROTOTYPE, SymbolKind.INSTANCE)
            and symbol.declaration is not None
        ]
        while pending:
            progress = False
            for symbol in pending[:]:
                declaration = symbol.declaration
                assert isinstance(
                    declaration, (ast.PrototypeDecl, ast.InstanceDecl)
                )
                parent = self.symbols.get(declaration.parent)
                parent_type = self._types.get(declaration.parent.casefold())
                if parent is not None and parent.type.key != "<unresolved>":
                    symbol.parent = parent
                    symbol.type = parent.type
                elif parent_type is not None:
                    symbol.parent = parent_type
                    symbol.type = TypeSpec(parent_type.name)
                else:
                    continue
                pending.remove(symbol)
                progress = True
            if not progress:
                names = ", ".join(
                    f"{symbol.name} -> {symbol.declaration.parent}"
                    for symbol in pending
                    if isinstance(
                        symbol.declaration, (ast.PrototypeDecl, ast.InstanceDecl)
                    )
                )
                raise LinkError(f"unresolved inheritance: {names}")

    def _resolve_module(self, module: ast.Module) -> None:
        for declaration in module.declarations:
            self._current_declaration_order = self._declaration_order[
                id(declaration)
            ]
            self._resolve_declaration(declaration, module.path)

    def _resolve_declaration(self, declaration: ast.Declaration, path: Path) -> None:
        if isinstance(declaration, ast.ConstDecl):
            self._require_type(TypeSpec(declaration.type.name))
            if declaration.size is not None:
                self._resolve_expr(declaration.size, _Scope(), path)
            self._resolve_expr(declaration.value, _Scope(), path)
        elif isinstance(declaration, ast.VarDecl):
            self._require_type(TypeSpec(declaration.type.name))
            for variable in declaration.variables:
                if variable.size is not None:
                    self._resolve_expr(variable.size, _Scope(), path)
        elif isinstance(declaration, ast.ClassDecl):
            for field_decl in declaration.fields:
                self._require_type(TypeSpec(field_decl.type.name))
                for variable in field_decl.variables:
                    if variable.size is not None:
                        self._resolve_expr(variable.size, _Scope(), path)
        elif isinstance(declaration, (ast.PrototypeDecl, ast.InstanceDecl)):
            owner_names = (
                (declaration.name,)
                if isinstance(declaration, ast.PrototypeDecl)
                else declaration.names
            )
            for owner_name in owner_names:
                owner = self.symbols[owner_name]
                self._resolve_block(
                    declaration.body, _Scope(initializer_type=owner.type), path
                )
                for statement in declaration.body.statements:
                    if (
                        isinstance(statement, ast.Assignment)
                        and isinstance(statement.target, ast.Name)
                        and isinstance(statement.value, ast.Name)
                    ):
                        target = self._find_field(owner.type, statement.target.value)
                        value = self._resolve_name(
                            statement.value.value,
                            _Scope(initializer_type=owner.type),
                            path,
                        )
                        if target is not None:
                            owner.references[target.name.casefold()] = value
        elif isinstance(declaration, ast.FunctionDecl):
            self._require_type(TypeSpec(declaration.return_type.name))
            scope = _Scope()
            for parameter in declaration.parameters:
                type_spec = TypeSpec(parameter.type.name)
                self._require_type(type_spec)
                scope.declare(
                    Symbol(parameter.name, SymbolKind.PARAMETER, type_spec, path=path)
                )
                if parameter.size is not None:
                    self._resolve_expr(parameter.size, scope, path)
            if declaration.body is not None:
                self._resolve_block(declaration.body, scope, path)

    def _resolve_block(self, block: ast.Block, scope: _Scope, path: Path) -> None:
        for statement in block.statements:
            if isinstance(statement, ast.VarDecl):
                type_spec = TypeSpec(statement.type.name)
                self._require_type(type_spec)
                for variable in statement.variables:
                    scope.declare(
                        Symbol(
                            variable.name,
                            SymbolKind.LOCAL,
                            type_spec,
                            statement,
                            path,
                        )
                    )
                    if variable.size is not None:
                        self._resolve_expr(variable.size, scope, path)
            elif isinstance(statement, ast.Assignment):
                self._resolve_expr(statement.target, scope, path, assignment_target=True)
                self._resolve_expr(statement.value, scope, path)
            elif isinstance(statement, ast.ExprStmt):
                self._resolve_expr(statement.expression, scope, path)
            elif isinstance(statement, ast.ReturnStmt):
                if statement.value is not None:
                    self._resolve_expr(statement.value, scope, path)
            elif isinstance(statement, ast.IfStmt):
                for branch in statement.branches:
                    self._resolve_expr(branch.condition, scope, path)
                    self._resolve_block(branch.body, scope, path)
                if statement.else_body is not None:
                    self._resolve_block(statement.else_body, scope, path)
            elif isinstance(statement, ast.Block):
                self._resolve_block(statement, scope, path)

    def _resolve_expr(
        self,
        expression: ast.Expression,
        scope: _Scope,
        path: Path,
        *,
        assignment_target: bool = False,
    ) -> Symbol | None:
        if isinstance(expression, ast.Name):
            if assignment_target and scope.initializer_type is not None:
                field = self._find_field(scope.initializer_type, expression.value)
                if field is not None:
                    return field
            return self._resolve_name(expression.value, scope, path)
        if isinstance(expression, ast.Literal):
            return None
        if isinstance(expression, ast.ArrayLiteral):
            for value in expression.values:
                self._resolve_expr(value, scope, path)
            return None
        if isinstance(expression, ast.Unary):
            return self._resolve_expr(expression.operand, scope, path)
        if isinstance(expression, ast.Binary):
            self._resolve_expr(expression.left, scope, path)
            self._resolve_expr(expression.right, scope, path)
            return None
        if isinstance(expression, ast.Call):
            if isinstance(expression.function, ast.Name):
                function = self._resolve_callable(
                    expression.function.value, path, expression.span.line
                )
            else:
                function = self._resolve_expr(expression.function, scope, path)
            for argument in expression.arguments:
                self._resolve_expr(argument, scope, path)
            return function
        if isinstance(expression, ast.Member):
            owner = self._resolve_expr(expression.value, scope, path)
            if owner is None:
                raise LinkError(f"{path.as_posix()}: unresolved member owner")
            field = self._find_field(owner.type, expression.name)
            if field is None:
                self._errors.add(
                    f"{path.as_posix()}: unresolved field "
                    f"{owner.type.name}.{expression.name}"
                )
                return Symbol(
                    expression.name, SymbolKind.FIELD, TypeSpec("<unresolved>")
                )
            return field
        if isinstance(expression, ast.Index):
            owner = self._resolve_expr(expression.value, scope, path)
            self._resolve_expr(expression.index, scope, path)
            return owner
        raise AssertionError(f"unsupported expression {type(expression).__name__}")

    def _resolve_name(self, name: str, scope: _Scope, path: Path) -> Symbol:
        symbol = scope.get(name) or self.symbols.get(name)
        if symbol is None and scope.initializer_type is not None:
            symbol = self._find_field(scope.initializer_type, name)
        if symbol is None:
            self._errors.add(f"{path.as_posix()}: unresolved data symbol {name}")
            return Symbol(name, SymbolKind.EXTERNAL_DATA, TypeSpec("<unresolved>"))
        if symbol.kind is SymbolKind.EXTERNAL_DATA:
            symbol.reference_paths.add(path)
        return symbol

    def _resolve_callable(self, name: str, path: Path, line: int) -> Symbol:
        symbol = self.symbols.get(name)
        if symbol is None:
            symbol = self.symbols.declare(
                name, SymbolKind.FALLBACK_FUNCTION, TypeSpec("int")
            )
        elif symbol.kind not in (
            SymbolKind.FUNCTION,
            SymbolKind.EXTERNAL_FUNCTION,
            SymbolKind.FALLBACK_FUNCTION,
        ):
            raise LinkError(f"{path.as_posix()}: {name} is not callable")
        self._check_forward_reference(symbol, path, line)
        symbol.reference_paths.add(path)
        return symbol

    def _find_field(self, type_spec: TypeSpec, name: str) -> Symbol | None:
        type_symbol = self._types.get(type_spec.key)
        if type_symbol is None:
            return None
        return type_symbol.fields.get(name.casefold())

    def _require_type(self, type_spec: TypeSpec) -> Symbol:
        symbol = self._types.get(type_spec.key)
        if symbol is None:
            self._errors.add(f"unresolved type {type_spec.name}")
            symbol = Symbol(type_spec.name, SymbolKind.TYPE, type_spec)
            self._types[type_spec.key] = symbol
        return symbol

    def _check_forward_reference(
        self,
        symbol: Symbol,
        path: Path,
        line: int | None,
    ) -> None:
        symbol_order = self._symbol_order.get(symbol.key)
        if (
            symbol_order is None
            or self._current_declaration_order is None
            or symbol_order <= self._current_declaration_order
        ):
            return
        location = path.as_posix()
        if line is not None:
            location = f"{location}:{line}"
        self._errors.add(
            f"{location}: direct call to function {symbol.name} "
            "before its declaration"
        )


def _declaration_names(declaration: ast.Declaration) -> tuple[str, ...]:
    if isinstance(declaration, ast.VarDecl):
        return tuple(variable.name for variable in declaration.variables)
    if isinstance(declaration, ast.InstanceDecl):
        return declaration.names
    return (declaration.name,)

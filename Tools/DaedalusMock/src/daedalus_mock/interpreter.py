from __future__ import annotations

from dataclasses import dataclass
from typing import Callable, Mapping

from daedalus_mock import ast
from daedalus_mock.builtins import BuiltinRegistry, default_builtin_registry
from daedalus_mock.diagnostics import SourceLocation
from daedalus_mock.linker import LinkedProgram
from daedalus_mock.symbols import Symbol, SymbolKind
from daedalus_mock.values import RuntimeObject, TypeSpec, default_value


class InterpreterError(RuntimeError):
    pass


class InstructionLimitExceeded(InterpreterError):
    pass


class PersistentLocalRecursionError(InterpreterError):
    pass


@dataclass(slots=True)
class _Cell:
    value: object
    readonly: bool = False

    def set(self, value: object) -> None:
        if self.readonly:
            raise InterpreterError("cannot assign to a constant")
        self.value = value


@dataclass(slots=True)
class _Reference:
    get: Callable[[], object]
    set: Callable[[object], None]


@dataclass(slots=True)
class _Frame:
    function: Symbol
    parameters: dict[str, _Cell]
    bindings: dict[str, _Cell]
    locals: dict[str, _Cell]
    initializer: RuntimeObject | None = None


@dataclass(frozen=True, slots=True)
class _FieldLayout:
    name: str
    type: TypeSpec
    size: ast.Expression | None


class _ReturnSignal(Exception):
    def __init__(self, value: object) -> None:
        self.value = value


class Interpreter:
    def __init__(
        self,
        program: LinkedProgram,
        *,
        max_instructions: int = 100_000,
        host_functions: Mapping[str, Callable[..., object]] | None = None,
        builtin_registry: BuiltinRegistry | None = None,
    ) -> None:
        if max_instructions <= 0:
            raise ValueError("max_instructions must be positive")
        self.program = program
        self.max_instructions = max_instructions
        self.builtin_registry = builtin_registry or default_builtin_registry()
        for name, function in (host_functions or {}).items():
            self.builtin_registry.register(name, function)
        self.diagnostics = self.builtin_registry.diagnostics
        self.events = self.builtin_registry.events
        self._globals: dict[str, _Cell] = {}
        self._layouts: dict[str, tuple[_FieldLayout, ...]] = {}
        self._instances: dict[str, RuntimeObject] = {}
        self._persistent_locals: dict[tuple[str, str], _Cell] = {}
        self._active_functions: set[str] = set()
        self._call_depth = 0
        self._instructions = 0
        self._initialize_globals()

    def get_instance(self, name: str) -> RuntimeObject:
        try:
            return self._instances[name.casefold()]
        except KeyError as error:
            raise InterpreterError(f"unknown instance {name!r}") from error

    def instances(self, type_name: str | None = None) -> tuple[RuntimeObject, ...]:
        instances = tuple(self._instances.values())
        if type_name is None:
            return instances
        key = type_name.casefold()
        return tuple(instance for instance in instances if instance.type.key == key)

    def get_global(self, name: str) -> object:
        try:
            return self._globals[name.casefold()].value
        except KeyError as error:
            raise InterpreterError(f"unknown global {name!r}") from error

    def set_global(self, name: str, value: object) -> None:
        try:
            self._globals[name.casefold()].set(value)
        except KeyError as error:
            raise InterpreterError(f"unknown global {name!r}") from error

    def call(
        self,
        function_name: str,
        *arguments: object,
        bindings: Mapping[str, object] | None = None,
    ) -> object:
        symbol = self.program.symbols.get(function_name)
        if symbol is None:
            raise InterpreterError(f"unknown function {function_name!r}")

        top_level = self._call_depth == 0
        if top_level:
            self._instructions = 0
        self._call_depth += 1
        try:
            return self._invoke(symbol, arguments, bindings or {}, None)
        finally:
            self._call_depth -= 1

    def _initialize_globals(self) -> None:
        for symbol in self.program.symbols:
            if symbol.kind is SymbolKind.EXTERNAL_DATA:
                self._globals[symbol.key] = _Cell(default_value(symbol.type))

        for module in self.program.modules:
            for declaration in module.declarations:
                if isinstance(declaration, ast.ConstDecl):
                    value = self._evaluate(declaration.value, None)
                    self._globals[declaration.name.casefold()] = _Cell(
                        value, readonly=True
                    )
                elif isinstance(declaration, ast.VarDecl):
                    type_spec = TypeSpec(declaration.type.name)
                    for variable in declaration.variables:
                        self._globals[variable.name.casefold()] = _Cell(
                            self._declaration_default(type_spec, variable.size, None)
                        )
                elif isinstance(declaration, ast.InstanceDecl):
                    for name in declaration.names:
                        self._globals[name.casefold()] = _Cell(None)
        self._build_class_layouts()
        self._allocate_external_objects()
        self._allocate_instances()
        self._initialize_instances()

    def _build_class_layouts(self) -> None:
        for module in self.program.modules:
            for declaration in module.declarations:
                if not isinstance(declaration, ast.ClassDecl):
                    continue
                fields: list[_FieldLayout] = []
                for field_declaration in declaration.fields:
                    type_spec = TypeSpec(field_declaration.type.name)
                    fields.extend(
                        _FieldLayout(variable.name, type_spec, variable.size)
                        for variable in field_declaration.variables
                    )
                self._layouts[declaration.name.casefold()] = tuple(fields)

    def _allocate_external_objects(self) -> None:
        for symbol in self.program.symbols:
            if (
                symbol.kind is SymbolKind.EXTERNAL_DATA
                and symbol.type.key in self._layouts
            ):
                self._globals[symbol.key].value = self._new_runtime_object(
                    symbol.name, symbol.type
                )

    def _allocate_instances(self) -> None:
        for symbol in self.program.symbols:
            if symbol.kind is not SymbolKind.INSTANCE:
                continue
            instance = self._new_runtime_object(symbol.name, symbol.type)
            self._instances[symbol.key] = instance
            self._globals[symbol.key].value = instance

    def _new_runtime_object(
        self, name: str, type_spec: TypeSpec
    ) -> RuntimeObject:
        fields = {
            field.name: self._declaration_default(field.type, field.size, None)
            for field in self._layouts.get(type_spec.key, ())
        }
        return RuntimeObject.create(name, type_spec, fields)

    def _initialize_instances(self) -> None:
        for module in self.program.modules:
            for declaration in module.declarations:
                if not isinstance(declaration, ast.InstanceDecl):
                    continue
                for name in declaration.names:
                    symbol = self.program.symbols[name]
                    instance = self._instances[symbol.key]
                    for prototype in self._prototype_chain(symbol):
                        prototype_declaration = prototype.declaration
                        assert isinstance(prototype_declaration, ast.PrototypeDecl)
                        self._execute_initializer(
                            prototype, prototype_declaration.body, instance
                        )
                    self._execute_initializer(symbol, declaration.body, instance)

    @staticmethod
    def _prototype_chain(symbol: Symbol) -> tuple[Symbol, ...]:
        chain: list[Symbol] = []
        parent = symbol.parent
        while parent is not None:
            if (
                parent.kind is SymbolKind.PROTOTYPE
                and isinstance(parent.declaration, ast.PrototypeDecl)
            ):
                chain.append(parent)
            parent = parent.parent
        chain.reverse()
        return tuple(chain)

    def _execute_initializer(
        self, owner: Symbol, body: ast.Block, instance: RuntimeObject
    ) -> None:
        frame = _Frame(
            owner,
            {},
            {"self": _Cell(instance)},
            {},
            initializer=instance,
        )
        self._execute_block(body, frame)

    def _declaration_default(
        self,
        type_spec: TypeSpec,
        size: ast.Expression | None,
        frame: _Frame | None,
    ) -> object:
        if size is None:
            return default_value(type_spec)
        length = int(self._evaluate(size, frame))
        if length < 0:
            raise InterpreterError("array size cannot be negative")
        return [default_value(type_spec) for _ in range(length)]

    def _invoke(
        self,
        symbol: Symbol,
        arguments: tuple[object, ...],
        bindings: Mapping[str, object],
        source: SourceLocation | None,
    ) -> object:
        if symbol.kind in (
            SymbolKind.EXTERNAL_FUNCTION,
            SymbolKind.FALLBACK_FUNCTION,
        ):
            return self.builtin_registry.dispatch(symbol, arguments, source)
        if symbol.kind is not SymbolKind.FUNCTION:
            raise InterpreterError(f"{symbol.name!r} is not callable")

        declaration = symbol.declaration
        assert isinstance(declaration, ast.FunctionDecl)
        if len(arguments) != len(declaration.parameters):
            raise InterpreterError(
                f"{symbol.name} expects {len(declaration.parameters)} arguments, "
                f"got {len(arguments)}"
            )

        local_specs = self._collect_local_specs(declaration.body)
        if symbol.key in self._active_functions and local_specs:
            raise PersistentLocalRecursionError(
                f"function {symbol.name} re-entered with persistent locals"
            )

        parameters = {
            parameter.name.casefold(): _Cell(value)
            for parameter, value in zip(declaration.parameters, arguments, strict=True)
        }
        frame = _Frame(
            symbol,
            parameters,
            {
                name.casefold(): _Cell(value)
                for name, value in bindings.items()
            },
            {},
        )
        for name, type_spec, size in local_specs:
            slot_key = (symbol.key, name.casefold())
            cell = self._persistent_locals.get(slot_key)
            if cell is None:
                cell = _Cell(self._declaration_default(type_spec, size, frame))
                self._persistent_locals[slot_key] = cell
            frame.locals[name.casefold()] = cell

        self._step()
        if local_specs:
            self._active_functions.add(symbol.key)
        try:
            if declaration.body is None:
                return default_value(symbol.type)
            try:
                self._execute_block(declaration.body, frame)
            except _ReturnSignal as signal:
                return signal.value
            return default_value(symbol.type)
        finally:
            if local_specs:
                self._active_functions.remove(symbol.key)

    def _collect_local_specs(
        self, block: ast.Block | None
    ) -> tuple[tuple[str, TypeSpec, ast.Expression | None], ...]:
        if block is None:
            return ()
        result: list[tuple[str, TypeSpec, ast.Expression | None]] = []
        for statement in block.statements:
            if isinstance(statement, ast.VarDecl):
                type_spec = TypeSpec(statement.type.name)
                result.extend(
                    (variable.name, type_spec, variable.size)
                    for variable in statement.variables
                )
            elif isinstance(statement, ast.IfStmt):
                for branch in statement.branches:
                    result.extend(self._collect_local_specs(branch.body))
                result.extend(self._collect_local_specs(statement.else_body))
            elif isinstance(statement, ast.Block):
                result.extend(self._collect_local_specs(statement))
        return tuple(result)

    def _execute_block(self, block: ast.Block, frame: _Frame) -> None:
        for statement in block.statements:
            self._execute_statement(statement, frame)

    def _execute_statement(self, statement: ast.Statement, frame: _Frame) -> None:
        self._step()
        if isinstance(statement, ast.VarDecl):
            return
        if isinstance(statement, ast.Block):
            self._execute_block(statement, frame)
            return
        if isinstance(statement, ast.ExprStmt):
            self._evaluate(statement.expression, frame)
            return
        if isinstance(statement, ast.ReturnStmt):
            value = (
                self._evaluate(statement.value, frame)
                if statement.value is not None
                else None
            )
            raise _ReturnSignal(value)
        if isinstance(statement, ast.Assignment):
            reference = self._reference(statement.target, frame)
            value = self._evaluate(statement.value, frame)
            if statement.operator != "=":
                value = self._binary(
                    statement.operator.removesuffix("="), reference.get(), value
                )
            reference.set(value)
            return
        if isinstance(statement, ast.IfStmt):
            for branch in statement.branches:
                if self._truthy(self._evaluate(branch.condition, frame)):
                    self._execute_block(branch.body, frame)
                    return
            if statement.else_body is not None:
                self._execute_block(statement.else_body, frame)
            return
        raise InterpreterError(f"unsupported statement {type(statement).__name__}")

    def _evaluate(
        self, expression: ast.Expression, frame: _Frame | None
    ) -> object:
        if isinstance(expression, ast.Literal):
            return expression.value
        if isinstance(expression, ast.ArrayLiteral):
            return [self._evaluate(value, frame) for value in expression.values]
        if isinstance(expression, ast.Name):
            return self._name_value(expression.value, frame)
        if isinstance(expression, ast.Member):
            return self._reference(expression, frame).get()
        if isinstance(expression, ast.Index):
            return self._reference(expression, frame).get()
        if isinstance(expression, ast.Unary):
            value = self._evaluate(expression.operand, frame)
            match expression.operator:
                case "!":
                    return int(not self._truthy(value))
                case "-":
                    return -value
                case "+":
                    return +value
                case "~":
                    return ~int(value)
                case _:
                    raise InterpreterError(
                        f"unsupported unary operator {expression.operator!r}"
                    )
        if isinstance(expression, ast.Binary):
            if expression.operator == "&&":
                left = self._evaluate(expression.left, frame)
                if not self._truthy(left):
                    return 0
                return int(self._truthy(self._evaluate(expression.right, frame)))
            if expression.operator == "||":
                left = self._evaluate(expression.left, frame)
                if self._truthy(left):
                    return 1
                return int(self._truthy(self._evaluate(expression.right, frame)))
            return self._binary(
                expression.operator,
                self._evaluate(expression.left, frame),
                self._evaluate(expression.right, frame),
            )
        if isinstance(expression, ast.Call):
            function = self._evaluate(expression.function, frame)
            if not isinstance(function, Symbol):
                raise InterpreterError("call target is not a function")
            arguments = tuple(
                self._evaluate(argument, frame)
                for argument in expression.arguments
            )
            bindings = (
                {
                    name: cell.value
                    for name, cell in frame.bindings.items()
                }
                if frame is not None
                else {}
            )
            return self._invoke(
                function,
                arguments,
                bindings,
                SourceLocation(
                    expression.span.path,
                    expression.span.line,
                    expression.span.column,
                ),
            )
        raise InterpreterError(f"unsupported expression {type(expression).__name__}")

    def _name_value(self, name: str, frame: _Frame | None) -> object:
        key = name.casefold()
        if frame is not None:
            for scope in (frame.parameters, frame.bindings, frame.locals):
                if key in scope:
                    return scope[key].value
        if key in self._globals:
            return self._globals[key].value
        if frame is not None and frame.initializer is not None:
            if frame.initializer.has_field(name):
                return frame.initializer[name]
        symbol = self.program.symbols.get(name)
        if symbol is not None and symbol.kind in (
            SymbolKind.FUNCTION,
            SymbolKind.EXTERNAL_FUNCTION,
            SymbolKind.FALLBACK_FUNCTION,
        ):
            return symbol
        raise InterpreterError(f"unknown value {name!r}")

    def _reference(
        self, expression: ast.Expression, frame: _Frame | None
    ) -> _Reference:
        if isinstance(expression, ast.Name):
            if (
                frame is not None
                and frame.initializer is not None
                and frame.initializer.has_field(expression.value)
            ):
                return self._member_reference(
                    frame.initializer, expression.value
                )
            cell = self._find_cell(expression.value, frame)
            return _Reference(lambda: cell.value, cell.set)
        if isinstance(expression, ast.Member):
            owner = self._evaluate(expression.value, frame)
            return self._member_reference(owner, expression.name)
        if isinstance(expression, ast.Index):
            owner = self._evaluate(expression.value, frame)
            index = int(self._evaluate(expression.index, frame))
            return _Reference(
                lambda: owner[index],
                lambda value: owner.__setitem__(index, value),
            )
        raise InterpreterError("expression is not assignable")

    def _find_cell(self, name: str, frame: _Frame | None) -> _Cell:
        key = name.casefold()
        if frame is not None:
            for scope in (frame.parameters, frame.bindings, frame.locals):
                if key in scope:
                    return scope[key]
        try:
            return self._globals[key]
        except KeyError as error:
            raise InterpreterError(f"unknown assignment target {name!r}") from error

    def _member_reference(self, owner: object, name: str) -> _Reference:
        if isinstance(owner, RuntimeObject):
            if not owner.has_field(name):
                raise InterpreterError(
                    f"{owner.type.name} has no field {name!r}"
                )
            return _Reference(
                lambda: owner[name],
                lambda value: owner.__setitem__(name, value),
            )
        if isinstance(owner, dict):
            key = next(
                (
                    candidate
                    for candidate in owner
                    if candidate.casefold() == name.casefold()
                ),
                name,
            )
            return _Reference(
                lambda: owner[key],
                lambda value: owner.__setitem__(key, value),
            )
        if owner is None:
            raise InterpreterError(f"cannot access member {name!r} on null")
        return _Reference(
            lambda: getattr(owner, name),
            lambda value: setattr(owner, name, value),
        )

    def _binary(self, operator: str, left: object, right: object) -> object:
        match operator:
            case "+":
                return left + right
            case "-":
                return left - right
            case "*":
                return left * right
            case "/":
                if isinstance(left, int) and isinstance(right, int):
                    return int(left / right)
                return left / right
            case "%":
                return left % right
            case "<<":
                return int(left) << int(right)
            case ">>":
                return int(left) >> int(right)
            case "&":
                return int(left) & int(right)
            case "|":
                return int(left) | int(right)
            case "^":
                return int(left) ^ int(right)
            case "==":
                return int(left == right)
            case "!=":
                return int(left != right)
            case "<":
                return int(left < right)
            case "<=":
                return int(left <= right)
            case ">":
                return int(left > right)
            case ">=":
                return int(left >= right)
            case _:
                raise InterpreterError(f"unsupported binary operator {operator!r}")

    @staticmethod
    def _truthy(value: object) -> bool:
        return bool(value)

    def _step(self) -> None:
        self._instructions += 1
        if self._instructions > self.max_instructions:
            raise InstructionLimitExceeded(
                f"instruction limit {self.max_instructions} exceeded"
            )

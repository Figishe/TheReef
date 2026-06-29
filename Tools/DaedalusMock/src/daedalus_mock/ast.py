from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import TypeAlias


@dataclass(frozen=True, slots=True)
class SourceSpan:
    path: Path
    line: int
    column: int
    end_line: int
    end_column: int


@dataclass(frozen=True, slots=True)
class TypeRef:
    name: str


@dataclass(frozen=True, slots=True)
class VarSpec:
    name: str
    size: Expression | None = None


@dataclass(frozen=True, slots=True)
class Module:
    path: Path
    declarations: tuple[Declaration, ...]


@dataclass(frozen=True, slots=True)
class ConstDecl:
    type: TypeRef
    name: str
    size: Expression | None
    value: Expression
    span: SourceSpan


@dataclass(frozen=True, slots=True)
class VarDecl:
    type: TypeRef
    variables: tuple[VarSpec, ...]
    span: SourceSpan


@dataclass(frozen=True, slots=True)
class ClassDecl:
    name: str
    fields: tuple[VarDecl, ...]
    span: SourceSpan


@dataclass(frozen=True, slots=True)
class PrototypeDecl:
    name: str
    parent: str
    body: Block
    span: SourceSpan


@dataclass(frozen=True, slots=True)
class InstanceDecl:
    names: tuple[str, ...]
    parent: str
    body: Block
    span: SourceSpan


@dataclass(frozen=True, slots=True)
class Parameter:
    type: TypeRef
    name: str
    size: Expression | None = None


@dataclass(frozen=True, slots=True)
class FunctionDecl:
    return_type: TypeRef
    name: str
    parameters: tuple[Parameter, ...]
    body: Block | None
    span: SourceSpan


@dataclass(frozen=True, slots=True)
class Block:
    statements: tuple[Statement, ...]


@dataclass(frozen=True, slots=True)
class IfBranch:
    condition: Expression
    body: Block


@dataclass(frozen=True, slots=True)
class IfStmt:
    branches: tuple[IfBranch, ...]
    else_body: Block | None = None


@dataclass(frozen=True, slots=True)
class ReturnStmt:
    value: Expression | None = None


@dataclass(frozen=True, slots=True)
class Assignment:
    target: Expression
    operator: str
    value: Expression


@dataclass(frozen=True, slots=True)
class ExprStmt:
    expression: Expression


@dataclass(frozen=True, slots=True)
class Name:
    value: str


@dataclass(frozen=True, slots=True)
class Literal:
    value: int | float | str | None


@dataclass(frozen=True, slots=True)
class ArrayLiteral:
    values: tuple[Expression, ...]


@dataclass(frozen=True, slots=True)
class Unary:
    operator: str
    operand: Expression


@dataclass(frozen=True, slots=True)
class Binary:
    left: Expression
    operator: str
    right: Expression


@dataclass(frozen=True, slots=True)
class Member:
    value: Expression
    name: str


@dataclass(frozen=True, slots=True)
class Index:
    value: Expression
    index: Expression


@dataclass(frozen=True, slots=True)
class Call:
    function: Expression
    arguments: tuple[Expression, ...]
    span: SourceSpan


Declaration: TypeAlias = (
    ConstDecl | VarDecl | ClassDecl | PrototypeDecl | InstanceDecl | FunctionDecl
)
Statement: TypeAlias = VarDecl | IfStmt | ReturnStmt | Assignment | ExprStmt | Block
Expression: TypeAlias = (
    Name | Literal | ArrayLiteral | Unary | Binary | Member | Index | Call
)

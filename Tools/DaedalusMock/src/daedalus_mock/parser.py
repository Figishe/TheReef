from __future__ import annotations

import ast as python_ast
from functools import lru_cache
from hashlib import sha256
import os
from pathlib import Path
import pickle
import sys
import tempfile
from typing import Any

from lark import Lark, Token, Transformer, UnexpectedInput, v_args

from daedalus_mock import ast
from daedalus_mock.source_loader import SourceDocument


class DaedalusSyntaxError(SyntaxError):
    pass


def _span(meta: Any, path: Path) -> ast.SourceSpan:
    return ast.SourceSpan(
        path=path,
        line=meta.line,
        column=meta.column,
        end_line=meta.end_line,
        end_column=meta.end_column,
    )


@v_args(inline=True)
class _AstBuilder(Transformer):
    def __init__(self, path: Path) -> None:
        super().__init__()
        self.path = path

    def start(self, *declarations: ast.Declaration) -> tuple[ast.Declaration, ...]:
        return tuple(item for item in declarations if item is not None)

    def type(self, name: Token) -> ast.TypeRef:
        return ast.TypeRef(str(name))

    def array_size(self, value: ast.Expression) -> ast.Expression:
        return value

    def var_spec(self, name: Token, size: ast.Expression | None = None) -> ast.VarSpec:
        return ast.VarSpec(str(name), size)

    @v_args(meta=True, inline=True)
    def const_decl(
        self,
        meta: Any,
        _keyword: Token,
        type_ref: ast.TypeRef,
        name: Token,
        *tail: ast.Expression,
    ) -> ast.ConstDecl:
        size: ast.Expression | None = None
        value: ast.Expression | None = None
        for item in tail:
            if value is None and isinstance(item, ast.ArrayLiteral | ast.Binary | ast.Call | ast.Index | ast.Literal | ast.Member | ast.Name | ast.Unary):
                if size is not None:
                    value = item
                elif len(tail) == 1:
                    value = item
                else:
                    size = item
            else:
                value = item
        assert value is not None
        return ast.ConstDecl(type_ref, str(name), size, value, _span(meta, self.path))

    @v_args(meta=True, inline=True)
    def var_decl(
        self,
        meta: Any,
        _keyword: Token,
        type_ref: ast.TypeRef,
        *variables: ast.VarSpec,
    ) -> ast.VarDecl:
        return ast.VarDecl(type_ref, tuple(variables), _span(meta, self.path))

    @v_args(meta=True, inline=True)
    def class_decl(
        self, meta: Any, _keyword: Token, name: Token, *fields: ast.VarDecl
    ) -> ast.ClassDecl:
        return ast.ClassDecl(str(name), tuple(fields), _span(meta, self.path))

    def name_list(self, *names: Token) -> tuple[str, ...]:
        return tuple(map(str, names))

    @v_args(meta=True, inline=True)
    def prototype_decl(
        self,
        meta: Any,
        _keyword: Token,
        name: Token,
        parent: Token,
        body: ast.Block | None = None,
    ) -> ast.PrototypeDecl:
        return ast.PrototypeDecl(
            str(name), str(parent), body or ast.Block(()), _span(meta, self.path)
        )

    @v_args(meta=True, inline=True)
    def instance_decl(
        self,
        meta: Any,
        _keyword: Token,
        names: tuple[str, ...],
        parent: Token,
        body: ast.Block | None = None,
    ) -> ast.InstanceDecl:
        return ast.InstanceDecl(
            names, str(parent), body or ast.Block(()), _span(meta, self.path)
        )

    def parameter(
        self,
        _keyword: Token,
        type_ref: ast.TypeRef,
        name: Token,
        size: ast.Expression | None = None,
    ) -> ast.Parameter:
        return ast.Parameter(type_ref, str(name), size)

    def parameters(self, *parameters: ast.Parameter) -> tuple[ast.Parameter, ...]:
        return tuple(parameters)

    @v_args(meta=True, inline=True)
    def function_decl(
        self,
        meta: Any,
        _keyword: Token,
        return_type: ast.TypeRef,
        name: Token,
        *tail: Any,
    ) -> ast.FunctionDecl:
        parameters: tuple[ast.Parameter, ...] = ()
        body: ast.Block | None = None
        for item in tail:
            if isinstance(item, tuple):
                parameters = item
            elif isinstance(item, ast.Block):
                body = item
        return ast.FunctionDecl(
            return_type, str(name), parameters, body, _span(meta, self.path)
        )

    def block(self, *statements: ast.Statement) -> ast.Block:
        return ast.Block(tuple(item for item in statements if item is not None))

    def else_if(
        self, _else: Token, _if: Token, condition: ast.Expression, body: ast.Block
    ) -> ast.IfBranch:
        return ast.IfBranch(condition, body)

    def else_clause(self, _else: Token, body: ast.Block) -> ast.Block:
        return body

    def if_stmt(
        self,
        _if: Token,
        condition: ast.Expression,
        body: ast.Block,
        *tail: ast.IfBranch | ast.Block,
    ) -> ast.IfStmt:
        branches = [ast.IfBranch(condition, body)]
        else_body = None
        for item in tail:
            if isinstance(item, ast.IfBranch):
                branches.append(item)
            else:
                else_body = item
        return ast.IfStmt(tuple(branches), else_body)

    def return_stmt(
        self, _return: Token, value: ast.Expression | None = None
    ) -> ast.ReturnStmt:
        return ast.ReturnStmt(value)

    def assign(self, target: ast.Expression, value: ast.Expression) -> ast.Assignment:
        return ast.Assignment(target, "=", value)

    def assign_add(self, target: ast.Expression, value: ast.Expression) -> ast.Assignment:
        return ast.Assignment(target, "+=", value)

    def assign_sub(self, target: ast.Expression, value: ast.Expression) -> ast.Assignment:
        return ast.Assignment(target, "-=", value)

    def assign_mul(self, target: ast.Expression, value: ast.Expression) -> ast.Assignment:
        return ast.Assignment(target, "*=", value)

    def assign_div(self, target: ast.Expression, value: ast.Expression) -> ast.Assignment:
        return ast.Assignment(target, "/=", value)

    def expr_stmt(self, value: ast.Expression) -> ast.ExprStmt:
        return ast.ExprStmt(value)

    def name(self, value: Token) -> ast.Name:
        return ast.Name(str(value))

    def integer(self, value: Token) -> ast.Literal:
        text = str(value)
        return ast.Literal(int(text, 16 if text.lower().startswith("0x") else 10))

    def float(self, value: Token) -> ast.Literal:
        return ast.Literal(float(str(value)))

    def string(self, value: Token) -> ast.Literal:
        return ast.Literal(python_ast.literal_eval(str(value)))

    def array_literal(self, *values: ast.Expression) -> ast.ArrayLiteral:
        return ast.ArrayLiteral(tuple(values))

    def true(self, _value: Token) -> ast.Literal:
        return ast.Literal(1)

    def false(self, _value: Token) -> ast.Literal:
        return ast.Literal(0)

    def null(self, _value: Token) -> ast.Literal:
        return ast.Literal(None)

    def arguments(self, *values: ast.Expression) -> tuple[ast.Expression, ...]:
        return tuple(values)

    @v_args(meta=True, inline=True)
    def call_part(
        self,
        meta: Any,
        arguments: tuple[ast.Expression, ...] | None = None,
    ) -> tuple[str, Any]:
        return ("call", (arguments or (), _span(meta, self.path)))

    def member_part(self, name: Token) -> tuple[str, Any]:
        return ("member", str(name))

    def index_part(self, index: ast.Expression) -> tuple[str, Any]:
        return ("index", index)

    def postfix(self, value: ast.Expression, *parts: tuple[str, Any]) -> ast.Expression:
        for kind, payload in parts:
            if kind == "call":
                arguments, span = payload
                value = ast.Call(value, arguments, span)
            elif kind == "member":
                value = ast.Member(value, payload)
            else:
                value = ast.Index(value, payload)
        return value

    def unary(self, operator: Token, operand: ast.Expression) -> ast.Unary:
        return ast.Unary(str(operator), operand)


def _binary(operator: str):
    def build(self: _AstBuilder, children: list[ast.Expression]) -> ast.Binary:
        left, right = children
        return ast.Binary(left, operator, right)

    return build


for _rule, _operator in {
    "binary_or": "||",
    "binary_and": "&&",
    "binary_bitor": "|",
    "binary_bitxor": "^",
    "binary_bitand": "&",
    "binary_eq": "==",
    "binary_ne": "!=",
    "binary_lt": "<",
    "binary_le": "<=",
    "binary_gt": ">",
    "binary_ge": ">=",
    "binary_shl": "<<",
    "binary_shr": ">>",
    "binary_add": "+",
    "binary_sub": "-",
    "binary_mul": "*",
    "binary_div": "/",
    "binary_mod": "%",
}.items():
    setattr(_AstBuilder, _rule, _binary(_operator))


_PARSER = Lark.open(
    Path(__file__).with_name("grammar.lark"),
    parser="lalr",
    propagate_positions=True,
    maybe_placeholders=False,
)


def parse_source(text: str, path: Path | str = Path("<memory>")) -> ast.Module:
    return _parse_source(text, Path(path))


@lru_cache(maxsize=256)
def _parse_source(text: str, source_path: Path) -> ast.Module:
    # AST nodes are frozen; cache by content so edited documents cannot go stale.
    try:
        tree = _PARSER.parse(text)
    except UnexpectedInput as error:
        context = error.get_context(text, span=50).rstrip()
        message = (
            f"{source_path.as_posix()}:{error.line}:{error.column}: {error}\n{context}"
        )
        raise DaedalusSyntaxError(message) from error
    for function in tree.find_data("function_decl"):
        _keyword, return_type, name, *_ = function.children
        if return_type.children[0].casefold() != "void":
            continue
        for statement in function.find_data("return_stmt"):
            if len(statement.children) > 1:
                position = statement.meta
                raise DaedalusSyntaxError(
                    f"{source_path.as_posix()}:{position.line}:{position.column}: "
                    f"void function {name} cannot return a value"
                )
    declarations = _AstBuilder(source_path).transform(tree)
    return ast.Module(source_path, declarations)


_CACHE_DIR = Path(__file__).with_name("__pycache__") / "daedalus_ast"
_CACHE_VERSION = sha256(
    Path(__file__).read_bytes()
    + Path(ast.__file__).read_bytes()
    + Path(__file__).with_name("grammar.lark").read_bytes()
    + sys.version.encode()
).digest()


@lru_cache(maxsize=256)
def parse_document(document: SourceDocument) -> ast.Module:
    # Keep only immutable syntax on disk. Linking and runtime state stay fresh.
    key = sha256(str(document.path).encode()).hexdigest()
    digest = sha256(
        _CACHE_VERSION
        + str(document.relative_path).encode()
        + document.text.encode("utf-8")
    ).digest()
    cache_path = _CACHE_DIR / f"{key}.pickle"
    try:
        with cache_path.open("rb") as stream:
            if stream.read(len(digest)) == digest:
                module = pickle.load(stream)
                if isinstance(module, ast.Module):
                    return module
    except (OSError, EOFError, pickle.UnpicklingError, AttributeError, ValueError, TypeError):
        pass

    module = parse_source(document.text, document.relative_path)
    temporary = None
    try:
        _CACHE_DIR.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=_CACHE_DIR, delete=False) as stream:
            temporary = Path(stream.name)
            stream.write(digest)
            pickle.dump(module, stream, protocol=pickle.HIGHEST_PROTOCOL)
        os.replace(temporary, cache_path)
    except OSError:
        # Read-only installations must still be able to parse scripts.
        pass
    finally:
        if temporary is not None:
            try:
                temporary.unlink(missing_ok=True)
            except OSError:
                pass
    return module

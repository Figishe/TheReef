import pytest

from daedalus_mock import ast
from daedalus_mock.parser import DaedalusSyntaxError, parse_source


def test_parses_if_forms_else_if_assignments_and_trailing_semicolons() -> None:
    module = parse_source(
        """
        func int Check()
        {
            if ready { count += 1; }
            else if (!blocked) { self.aivar[index] = TRUE; }
            else { return FALSE; };
            return count;
        };
        """
    )

    function = module.declarations[0]
    assert isinstance(function, ast.FunctionDecl)
    statement = function.body.statements[0]
    assert isinstance(statement, ast.IfStmt)
    assert len(statement.branches) == 2
    assert statement.else_body is not None


def test_expression_precedence_matches_daedalus_layers() -> None:
    module = parse_source(
        "const int VALUE = 1 + 2 * 3 << 1 & 15 == 14 || 0 && Call();"
    )
    declaration = module.declarations[0]
    assert isinstance(declaration, ast.ConstDecl)
    expression = declaration.value
    assert isinstance(expression, ast.Binary)
    assert expression.operator == "||"
    assert isinstance(expression.right, ast.Binary)
    assert expression.right.operator == "&&"


def test_syntax_error_contains_path_location_and_source_context() -> None:
    with pytest.raises(DaedalusSyntaxError) as caught:
        parse_source("func void Broken() {\n  return @;\n};", "Story/Broken.d")

    message = str(caught.value)
    assert "Story/Broken.d:2:" in message
    assert "return @;" in message

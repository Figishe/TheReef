from daedalus_mock.interpreter import Interpreter
from daedalus_mock.linker import Linker
from daedalus_mock.parser import parse_source


def _interpreter(source: str) -> Interpreter:
    return Interpreter(Linker().link([parse_source(source)]))


def test_executes_expressions_with_daedalus_precedence() -> None:
    interpreter = _interpreter(
        """
        func int Arithmetic() { return 1 + 2 * 3 - 8 / 4; };
        func int Bitwise() { return (1 << 4) | 3 & 1; };
        func int Comparison() { return !0 && (7 >= 7) && (3 != 4); };
        """
    )

    assert interpreter.call("Arithmetic") == 5
    assert interpreter.call("Bitwise") == 17
    assert interpreter.call("Comparison") == 1


def test_logical_operators_short_circuit() -> None:
    interpreter = _interpreter(
        """
        var int touched;

        func int Touch() {
            touched += 1;
            return 1;
        };

        func int Run() {
            return 0 && Touch() || 1;
        };
        """
    )

    assert interpreter.call("Run") == 1
    assert interpreter.get_global("touched") == 0


def test_if_else_and_return_propagate_out_of_nested_blocks() -> None:
    interpreter = _interpreter(
        """
        func int Classify(var int value) {
            if (value < 0) {
                return -1;
            } else if (value == 0) {
                return 0;
            } else {
                {
                    return 1;
                };
            };
        };
        """
    )

    assert interpreter.call("Classify", -5) == -1
    assert interpreter.call("Classify", 0) == 0
    assert interpreter.call("Classify", 8) == 1


def test_member_and_index_targets_are_readable_and_assignable() -> None:
    interpreter = _interpreter(
        """
        class C_HOLDER {
            var int value;
            var int items[3];
        };
        instance Self(C_HOLDER);

        func int Update() {
            self.items[1] += 3;
            self.value = self.items[1];
            return self.value;
        };
        """
    )
    bound_self = {"value": 0, "items": [1, 2, 3]}

    result = interpreter.call("Update", bindings={"self": bound_self})

    assert result == 5
    assert bound_self == {"value": 5, "items": [1, 5, 3]}

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True, slots=True)
class SourceLocation:
    path: Path
    line: int
    column: int = 1

    def __str__(self) -> str:
        if self.line <= 0:
            return self.path.as_posix()
        return f"{self.path.as_posix()}:{self.line}"


@dataclass(frozen=True, slots=True)
class FallbackCall:
    symbol: str
    arguments: tuple[str, ...]
    source: SourceLocation


class Diagnostics:
    def __init__(self) -> None:
        self._fallback_calls: list[FallbackCall] = []
        self._messages: list[str] = []

    @property
    def fallback_calls(self) -> tuple[FallbackCall, ...]:
        return tuple(self._fallback_calls)

    @property
    def messages(self) -> tuple[str, ...]:
        return tuple(self._messages)

    def record(self, message: str) -> None:
        self._messages.append(message)

    def record_fallback(
        self,
        symbol: str,
        arguments: tuple[str, ...],
        source: SourceLocation,
    ) -> FallbackCall:
        call = FallbackCall(symbol, arguments, source)
        self._fallback_calls.append(call)
        return call

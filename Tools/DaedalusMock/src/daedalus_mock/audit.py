from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

from daedalus_mock.builtins import (
    GothicRuntime,
    TIER_A_BUILTINS,
    TIER_B_RECORDED_NOOPS,
)
from daedalus_mock.linker import (
    ExternalSymbols,
    Linker,
    load_external_symbols,
)
from daedalus_mock.parser import parse_document
from daedalus_mock.source_loader import load_manifest
from daedalus_mock.symbols import SymbolKind
from daedalus_mock.waynet import Waynet, audit_missing_waypoints
from daedalus_mock.world import World


_PROJECT_DIR = Path(__file__).resolve().parents[2]
_WORLD_DIR = (
    _PROJECT_DIR.parents[1]
    / "Gothic"
    / "_work"
    / "data"
    / "Worlds"
    / "TheReef"
)


@dataclass(frozen=True, slots=True)
class FallbackReference:
    symbol: str
    sources: tuple[str, ...]


@dataclass(frozen=True, slots=True)
class AuditReport:
    config: Path
    document_count: int
    parse_failures: tuple[str, ...]
    link_failure: str | None
    unresolved_symbols: tuple[str, ...]
    fallback_calls: tuple[FallbackReference, ...]
    missing_waypoints: tuple[str, ...]
    tier_a_registered: int
    tier_b_registered: int
    missing_required_builtins: tuple[str, ...]

    @property
    def ok(self) -> bool:
        return not (
            self.parse_failures
            or self.link_failure
            or self.unresolved_symbols
            or self.missing_required_builtins
        )

    def render(self) -> str:
        lines = [
            "DaedalusMock audit",
            f"config: {self.config.as_posix()}",
            f"documents: {self.document_count}",
            f"parse failures: {len(self.parse_failures)}",
        ]
        lines.extend(f"  {failure}" for failure in self.parse_failures)
        lines.append(f"link failure: {self.link_failure or '<none>'}")
        lines.append(f"unresolved symbols: {len(self.unresolved_symbols)}")
        lines.extend(f"  {name}" for name in self.unresolved_symbols)
        lines.append(f"missing waypoints: {len(self.missing_waypoints)}")
        lines.extend(f"  {name}" for name in self.missing_waypoints)
        lines.append(
            "Tier A builtin coverage: "
            f"{self.tier_a_registered}/{len(TIER_A_BUILTINS)}"
        )
        lines.append(
            "Tier B builtin coverage: "
            f"{self.tier_b_registered}/{len(TIER_B_RECORDED_NOOPS)}"
        )
        lines.append(
            f"missing required builtins: {len(self.missing_required_builtins)}"
        )
        lines.extend(f"  {name}" for name in self.missing_required_builtins)
        lines.append(f"fallback calls: {len(self.fallback_calls)}")
        for call in self.fallback_calls:
            sources = ", ".join(call.sources) if call.sources else "<unknown>"
            lines.append(f"  {call.symbol}: {sources}")
        lines.append(f"status: {'ok' if self.ok else 'failed'}")
        return "\n".join(lines)


def audit_project(
    config: Path | str,
    *,
    external_symbols: Path | str | ExternalSymbols | None = None,
    waynets: Iterable[Path | str | Waynet] | None = None,
) -> AuditReport:
    config_path = Path(config).resolve()
    registry = GothicRuntime(World(Waynet(()))).registry
    tier_a_registered = sum(
        registry.is_registered(name) for name in TIER_A_BUILTINS
    )
    tier_b_registered = sum(
        registry.is_registered(name) for name in TIER_B_RECORDED_NOOPS
    )
    missing_required = tuple(
        name
        for name in (*TIER_A_BUILTINS, *TIER_B_RECORDED_NOOPS)
        if not registry.is_registered(name)
    )

    try:
        corpus = load_manifest(config_path)
    except Exception as error:
        return AuditReport(
            config_path,
            0,
            (str(error),),
            None,
            (),
            (),
            (),
            tier_a_registered,
            tier_b_registered,
            missing_required,
        )

    modules = []
    parse_failures: list[str] = []
    for document in corpus.documents:
        try:
            modules.append(parse_document(document))
        except Exception as error:
            parse_failures.append(f"{document.relative_path.as_posix()}: {error}")

    if parse_failures:
        return AuditReport(
            config_path,
            len(corpus.documents),
            tuple(parse_failures),
            None,
            (),
            (),
            (),
            tier_a_registered,
            tier_b_registered,
            missing_required,
        )

    externals = _load_externals(config_path, external_symbols)
    try:
        program = Linker(externals).link(modules)
    except Exception as error:
        return AuditReport(
            config_path,
            len(corpus.documents),
            (),
            str(error),
            (),
            (),
            (),
            tier_a_registered,
            tier_b_registered,
            missing_required,
        )

    loaded_waynets = _load_waynets(config_path, waynets)
    missing_waypoints = (
        audit_missing_waypoints(modules, loaded_waynets)
        if loaded_waynets
        else ()
    )
    fallback_calls = tuple(
        FallbackReference(
            symbol.name,
            tuple(
                sorted(
                    (path.as_posix() for path in symbol.reference_paths),
                    key=str.casefold,
                )
            ),
        )
        for symbol in sorted(program.symbols, key=lambda item: item.name.casefold())
        if symbol.kind
        in (SymbolKind.EXTERNAL_FUNCTION, SymbolKind.FALLBACK_FUNCTION)
        and symbol.reference_paths
        and not registry.is_registered(symbol.name)
        and not symbol.name.casefold().startswith("ta_")
    )
    return AuditReport(
        config_path,
        len(corpus.documents),
        (),
        None,
        tuple(program.unresolved_data),
        fallback_calls,
        missing_waypoints,
        tier_a_registered,
        tier_b_registered,
        missing_required,
    )


def _load_externals(
    config: Path,
    external_symbols: Path | str | ExternalSymbols | None,
) -> ExternalSymbols:
    if isinstance(external_symbols, ExternalSymbols):
        return external_symbols
    if external_symbols is not None:
        return load_external_symbols(external_symbols)
    default_path = config.parent / "external_symbols.toml"
    return (
        load_external_symbols(default_path)
        if default_path.is_file()
        else ExternalSymbols()
    )


def _load_waynets(
    config: Path,
    waynets: Iterable[Path | str | Waynet] | None,
) -> tuple[Waynet, ...]:
    if waynets is None:
        paths = sorted(
            _WORLD_DIR.glob("*_UC.ZEN"),
            key=lambda path: path.name.casefold(),
        )
        return tuple(Waynet.load_zen(path) for path in paths)
    return tuple(
        (
            waynet
            if isinstance(waynet, Waynet)
            else Waynet.load_zen(waynet)
            if Path(waynet).suffix.casefold() == ".zen"
            else Waynet.load(waynet)
        )
        for waynet in waynets
    )

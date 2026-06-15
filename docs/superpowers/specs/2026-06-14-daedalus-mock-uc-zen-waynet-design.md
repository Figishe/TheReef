# DaedalusMock: Direct `_UC.ZEN` Waynet Loading

## Goal

DaedalusMock must use the current uncompiled world files as the primary
waynet source. A scenario for `REEFCOAST` should read
`Gothic/_work/data/Worlds/TheReef/REEFCOAST_UC.ZEN` automatically instead of
depending on a manually synchronized JSON copy.

## Considered Approaches

1. Parse `_UC.ZEN` directly in DaedalusMock. This is the selected approach
   because tests and audits always observe the current world data.
2. Convert `_UC.ZEN` to JSON before running DaedalusMock. This keeps the
   runtime parser simple, but creates another generated artifact that can
   become stale.
3. Keep hand-maintained JSON fixtures. This is simple, but it does not satisfy
   the requirement that the tool follows world changes automatically.

## Supported Input

The loader supports ZenGin ASCII archives produced as uncompiled `_UC.ZEN`
files. It parses the `WayNet` object and extracts named `zCVobSpot` freepoints,
while ignoring other world data.

Inside `WayNet`, the loader reads:

- standalone `zCWaypoint` objects declared in `waypointN` entries;
- `zCWaypoint` objects declared in `waylN` and `wayrN` entries;
- waypoint object references used by later edges;
- `wpName`;
- `position`;
- each paired `waylN` and `wayrN` entry as an undirected edge.

Outside `WayNet`, the loader additionally reads:

- named `zCVobSpot` freepoints, using `vobName` and `trafoOSToWSPos`, as
  locations without graph edges.

The parser is case-insensitive where ZenGin field names are structural, but
preserves waypoint names exactly as stored in the archive.

## Public API And Integration

`Waynet.load_zen(path)` loads an ASCII `_UC.ZEN` file. Existing
`Waynet.load(path)` remains the explicit JSON loader for small isolated tests
and custom fixtures.

`TheReefGame.new_game("REEFCOAST")` resolves the default world file as
`Gothic/_work/data/Worlds/TheReef/REEFCOAST_UC.ZEN`. An explicitly supplied
waynet path is loaded by suffix: `.ZEN` uses `load_zen`, while `.json` uses the
existing loader.

The audit command discovers the repository's `*_UC.ZEN` files by default.
Explicit `Waynet` objects and JSON paths remain supported for unit tests.

## Validation And Errors

The loader raises `WaynetFormatError` when:

- the file cannot be read or is not a supported ASCII ZenGin archive;
- no `WayNet` section is present;
- a waypoint has no name or valid three-component position;
- an edge endpoint refers to an undefined waypoint object;
- an edge is incomplete;
- duplicate waypoint names contain conflicting objects.

Archive object references may point forward or backward. Resolution therefore
happens after the complete `WayNet` section has been scanned.

## Testing

Tests first define a minimal ASCII archive containing waypoint definitions,
object references, positions, and two connected edges. Separate failure tests
cover unresolved references and malformed waypoint data.

Integration tests verify that the real `REEFINTRO_UC.ZEN` and
`REEFCOAST_UC.ZEN` files load through the default scenario and audit paths.
The complete DaedalusMock test suite remains the final regression check.

## Non-Goals

- Parsing compiled or binary ZEN archives.
- Parsing vobs other than named `zCVobSpot` freepoints.
- Writing or modifying ZEN files.
- Replacing JSON fixtures where a small synthetic waynet is clearer for a
  focused unit test.

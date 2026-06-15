# DaedalusMock Daily Routines Design

## Goal

DaedalusMock should evaluate NPC `daily_routine` functions and apply the
routine entry active at the virtual world time.

This supports story tests that need to verify where an NPC is expected to be
before and after a time boundary.

## Source Of Truth

Routine definitions remain ordinary Daedalus functions such as
`Rtn_detour_camp_arrival_102`. DaedalusMock executes those functions with the
existing interpreter.

During routine evaluation, calls whose names start with `TA_` register schedule
entries instead of running Gothic AI behavior. Each entry contains:

- action name, for example `TA_Stand`;
- start hour and minute;
- end hour and minute;
- waypoint or freepoint name.

The common five-argument `TA_*` shape is supported. The existing six-argument
`TA_Min(self, start, end, state, waypoint)` form is also supported by taking
the final string argument as the location.

## Time Semantics

Routine intervals are half-open: the start is included and the end is
excluded. An entry from `16:33` to `23:00` becomes active exactly at `16:33`.

`24:00` is valid as an interval endpoint. Intervals whose end is earlier than
their start cross midnight.

Changing virtual time reevaluates every spawned NPC with a registered routine.
Changing one NPC's routine reevaluates that NPC immediately.

## Runtime Behavior

The initial routine comes from the NPC template's `daily_routine` function
when its active entry agrees with the waypoint used by `STARTUP_*` to insert
the NPC. This protects multi-world scripts from an eagerly initialized
template routine that belongs to a different world.
`Npc_ExchangeRoutine(npc, "name")` resolves the function using Gothic naming:
`Rtn_<name>_<npc id>`.

Applying an active entry:

- stores the normalized routine name;
- stores the action and interval;
- moves the NPC immediately when the entry location exists;
- otherwise stores the unresolved target location and preserves the previous
  coordinates, allowing story execution to continue while audit reports the
  world-data gap.

DaedalusMock does not execute the AI state, walk the NPC to the location, or
advance time automatically.

## Public API

```python
game.world.set_time(16, 32)
game.world.exchange_routine("NPC_Rigger", "detour_camp_arrival")

assert game.npc("NPC_Rigger").waypoint == "ROAD_ROCKSLIDE_RIGGER"

game.world.set_time(16, 34)

assert game.npc("NPC_Rigger").waypoint == "DETOUR_CAMP_RIGGER"
assert game.npc("NPC_Rigger").action == "TA_Stand"
```

`NpcSnapshot` exposes the current waypoint, action, and active interval in
addition to the existing routine and position.

## Errors

Routine evaluation raises a clear error when:

- time values are outside their valid ranges;
- a routine function cannot be resolved;
- a routine contains no entry active at the current time;
- a routine contains malformed time data or cannot be resolved.

## Testing

Synthetic unit tests cover interval boundaries, midnight crossing, routine
replacement, and time changes. An integration test uses the real Rigger
`detour_camp_arrival` routine from TheReef.

## Non-Goals

- AI queue execution or state-machine behavior.
- NPC travel time or pathfinding.
- Automatic clock progression.
- Overlap resolution beyond preserving source order and selecting the first
  active entry.

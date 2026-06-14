# DaedalusMock Daily Routines Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Evaluate Daedalus `Rtn_*` functions and apply the active `TA_*` entry at the virtual world time.

**Architecture:** Add routine schedule records to the world model and a coordinator that executes routine functions through the existing interpreter while `TA_*` builtins collect entries. Route time and routine changes through that coordinator, then expose active routine state in scenario snapshots.

**Tech Stack:** Python 3.12+, existing Daedalus interpreter and builtin registry, pytest.

---

### Task 1: Routine Schedule Model

**Files:**
- Modify: `Tools/DaedalusMock/src/daedalus_mock/world.py`
- Modify: `Tools/DaedalusMock/tests/unit/test_world.py`

- [ ] Write failing tests for half-open intervals and midnight crossing.
- [ ] Add immutable routine entry and active routine state records.
- [ ] Store an entity's current waypoint, action, and interval.
- [ ] Apply the first entry active at a supplied hour and minute.
- [ ] Run `test_world.py`.

### Task 2: Daedalus Routine Evaluation

**Files:**
- Modify: `Tools/DaedalusMock/src/daedalus_mock/builtins.py`
- Create: `Tools/DaedalusMock/src/daedalus_mock/routines.py`
- Modify: `Tools/DaedalusMock/src/daedalus_mock/scenario.py`
- Modify: `Tools/DaedalusMock/tests/fixtures/scenario/scripts/test.d`
- Modify: `Tools/DaedalusMock/tests/unit/test_scenario.py`

- [ ] Add a synthetic `daily_routine`, normal `TA_*`, and midnight routine.
- [ ] Write failing scenario tests for initial routine, time changes, and
  `Npc_ExchangeRoutine`.
- [ ] Register `TA_*` calls as routine-entry collectors.
- [ ] Resolve initial `daily_routine` symbols and Gothic
  `Rtn_<name>_<npc id>` exchange names.
- [ ] Add `game.world.set_time` and `game.world.exchange_routine`.
- [ ] Expose waypoint, action, and interval in `NpcSnapshot`.
- [ ] Run focused scenario and world tests.

### Task 3: TheReef Integration And Documentation

**Files:**
- Modify: `Tools/DaedalusMock/tests/integration/test_parse_thereef_mvp.py`
- Modify: `Tools/DaedalusMock/README.md`
- Modify: `Tools/DaedalusMock/IMPLEMENTATION_PLAN.md`

- [ ] Add a real Rigger `detour_camp_arrival` boundary test.
- [ ] Document daily routine checks and immediate-placement semantics.
- [ ] Mark ASCII ZEN import and daily routine backlog items complete.
- [ ] Run the full test suite and audit.
- [ ] Run `git diff --check`.
- [ ] Commit the feature.

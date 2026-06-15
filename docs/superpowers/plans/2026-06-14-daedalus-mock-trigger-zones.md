# DaedalusMock Trigger Zones Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Execute `oCTriggerScript` functions when PC or NPC waypoint movement enters their `_UC.ZEN` bounding boxes.

**Architecture:** Extend the ASCII ZEN world model with script triggers, add a trigger coordinator over the existing World movement callbacks and Interpreter, and expose immutable trigger snapshots through `TheReefGame`.

**Tech Stack:** Python 3.12+, existing ZEN reader, world model, interpreter, pytest.

---

### Task 1: Parse Trigger Zones

**Files:**
- Modify: `Tools/DaedalusMock/src/daedalus_mock/waynet.py`
- Modify: `Tools/DaedalusMock/tests/unit/test_waynet.py`

- [ ] Add a failing ASCII ZEN test containing nested visual/AI blocks and an
  `oCTriggerScript`.
- [ ] Parse the complete object scope and extract bbox, script function, filter
  flags, and activation limit.
- [ ] Add real-world assertions for current REEFCOAST triggers.
- [ ] Run waynet tests.

### Task 2: Execute Entry Triggers

**Files:**
- Modify: `Tools/DaedalusMock/src/daedalus_mock/world.py`
- Create: `Tools/DaedalusMock/src/daedalus_mock/triggers.py`
- Modify: `Tools/DaedalusMock/src/daedalus_mock/scenario.py`
- Modify: `Tools/DaedalusMock/tests/fixtures/scenario/scripts/test.d`
- Modify: `Tools/DaedalusMock/tests/unit/test_scenario.py`

- [ ] Add synthetic script functions and trigger-enabled world data.
- [ ] Write failing tests for PC/NPC filters, outside-to-inside behavior, exit
  and reentry, and finite activation limits.
- [ ] Add post-startup movement notifications to World.
- [ ] Execute trigger functions with the entering entity bound as `self`.
- [ ] Expose `game.trigger(name)` snapshots.
- [ ] Run focused scenario tests.

### Task 3: Real Trigger Integration And Documentation

**Files:**
- Create: `Tools/DaedalusMock/tests/integration/test_trigger_zones.py`
- Modify: `Tools/DaedalusMock/README.md`
- Modify: `Tools/DaedalusMock/IMPLEMENTATION_PLAN.md`

- [ ] Find and assert a current waypoint inside a real REEFCOAST trigger bbox.
- [ ] Verify moving the correct entity runs the real Daedalus trigger function.
- [ ] Document supported trigger fields and limitations.
- [ ] Mark AI queue and save/load backlog items intentionally skipped, and
  trigger zones implemented.
- [ ] Run the full suite, audit, and `git diff --check`.
- [ ] Commit the feature.

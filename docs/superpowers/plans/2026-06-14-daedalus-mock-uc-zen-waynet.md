# Direct `_UC.ZEN` Waynet Loading Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Load DaedalusMock waynets directly from TheReef ASCII `_UC.ZEN` world files.

**Architecture:** Add a focused ZenGin ASCII parser behind `Waynet.load_zen` for WayNet data and named `zCVobSpot` freepoints. Keep JSON loading as an explicit fixture API, and route scenario/audit defaults to repository world files.

**Tech Stack:** Python 3.11+, pathlib, regular expressions, pytest.

---

### Task 1: Parse ASCII ZenGin WayNet Data

**Files:**
- Modify: `Tools/DaedalusMock/tests/unit/test_waynet.py`
- Modify: `Tools/DaedalusMock/src/daedalus_mock/waynet.py`

- [ ] **Step 1: Write a failing test for definitions and object references**

Add a minimal ASCII ZenGin archive with points `START`, `MIDDLE`, and `END`.
Define `MIDDLE` once and reference its object id in the second edge. Assert exact
positions and edges after `Waynet.load_zen(path)`.

- [ ] **Step 2: Run the focused test and verify RED**

Run:
`Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\unit\test_waynet.py -q -k load_zen`

Expected: failure because `Waynet.load_zen` does not exist.

- [ ] **Step 3: Implement the minimal parser**

Read the file as cp1251-compatible text, require an ASCII ZenGin header, scan
only the `WayNet` section, collect `waylN`/`wayrN` object ids, parse
`zCWaypoint` names and positions, resolve references after scanning, and
construct `Waynet`.

- [ ] **Step 4: Add malformed input tests**

Assert `WaynetFormatError` for an unresolved object reference and a malformed
waypoint position.

- [ ] **Step 5: Run the waynet unit tests**

Run:
`Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\unit\test_waynet.py -q`

Expected: all tests pass.

### Task 2: Route Scenarios And Audit To `_UC.ZEN`

**Files:**
- Modify: `Tools/DaedalusMock/tests/unit/test_waynet.py`
- Modify: `Tools/DaedalusMock/tests/unit/test_scenario.py`
- Modify: `Tools/DaedalusMock/tests/unit/test_audit.py`
- Modify: `Tools/DaedalusMock/src/daedalus_mock/scenario.py`
- Modify: `Tools/DaedalusMock/src/daedalus_mock/audit.py`

- [ ] **Step 1: Write failing integration-path tests**

Load real `REEFINTRO_UC.ZEN` and `REEFCOAST_UC.ZEN`, assert they are non-empty,
and assert an explicit `.ZEN` scenario path uses the new loader. Keep explicit
JSON fixture coverage.

- [ ] **Step 2: Run focused tests and verify RED**

Run:
`Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\unit\test_waynet.py Tools\DaedalusMock\tests\unit\test_scenario.py Tools\DaedalusMock\tests\unit\test_audit.py -q`

Expected: failures while defaults still point to JSON fixtures.

- [ ] **Step 3: Implement path dispatch and repository defaults**

Dispatch `.zen` paths to `Waynet.load_zen`, resolve scenario defaults under
`Gothic/_work/data/Worlds/TheReef/{WORLD}_UC.ZEN`, and make audit discover
`*_UC.ZEN` in the same directory.

- [ ] **Step 4: Update expected live-world audit results**

Run the audit against current world files and set assertions to the actual
missing waypoint list produced by the live `_UC.ZEN` data.

- [ ] **Step 5: Run focused tests**

Run the same focused command and expect all tests to pass.

### Task 3: Document And Verify

**Files:**
- Modify: `Tools/DaedalusMock/README.md`

- [ ] **Step 1: Update README behavior**

Document automatic `_UC.ZEN` loading, explicit JSON fixture support, parsed
WayNet fields, and the continued lack of binary/compiled ZEN support.

- [ ] **Step 2: Run the full suite**

Run:
`Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests -q`

Expected: all tests pass.

- [ ] **Step 3: Run repository hygiene checks**

Run `git diff --check` and inspect `git status --short`.

- [ ] **Step 4: Commit the completed feature**

Stage only the plan, tests, implementation, and README changes. Commit with a
message describing direct `_UC.ZEN` waynet loading.

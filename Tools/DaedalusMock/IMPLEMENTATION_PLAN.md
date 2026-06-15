# Daedalus Mock Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` (recommended) or `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Status:** MVP complete. Post-MVP backlog items 1 and 2 are implemented.

**Goal:** Build a deterministic Python interpreter and Gothic runtime mock that can execute the story-relevant subset of TheReef Daedalus scripts and support pytest assertions over dialogue knowledge, NPC positions, inventory, and story flags.

**Architecture:** Parse selected Win-1251 `.d` files into a typed AST with Lark, link them into a case-insensitive symbol table, and execute them in an interpreter with explicit Daedalus semantics. Engine functions are provided through a builtin registry: stateful builtins modify a virtual world, intentionally ignored cinematic calls are recorded as events, and unknown calls return a neutral value with a warning by default.

**Tech Stack:** Python 3.12+, Lark, pytest, standard-library `dataclasses`, `enum`, `pathlib`, `tomllib`, `json`, `logging`, and `warnings`.

---

## 1. Repository Findings

The MVP scope below is based on the current story corpus:

- `Story/Missions`: 7 files.
- `Story/Dialogues`: 4 files.
- `Story/NPC`: 7 files.
- 52 `C_INFO` instances in missions and dialogue files.
- 43 calls to `Npc_KnowsInfo`.
- 19 calls each to `Info_AddChoice` and `Info_ClearChoices`.
- 19 calls to `Npc_GetDistToWP` and 10 calls to `Npc_GetDistToNpc`.
- 52 calls to `Npc_ExchangeRoutine`.
- 42 calls to `AI_Teleport`.
- Inventory and equipment conditions use `CreateInvItem(s)`, `Npc_HasItems`,
  `B_GiveInvItems`, `EquipItem`, `Npc_GetEquippedArmor`, and `Hlp_IsItem`.
- Hunt conditions use spawned NPC instances, `Hlp_GetNpc`, `Hlp_IsValidNpc`,
  and `Npc_IsDead`.

The implementation must read `.d` and `.src` files as Windows-1251. It must not
run GMBT or rebuild OutputUnits.

## 2. MVP Boundary

### Included

1. A source-level interpreter for the subset used by current missions,
   dialogues, NPC definitions, globals, and startup functions.
2. Case-insensitive constants, globals, functions, classes, prototypes, and
   instances.
3. Persistent function-local variables, matching the requested Daedalus model:
   a local declaration is stored in a static slot keyed by function and variable,
   not recreated as a normal Python local on every call.
4. A virtual world with waypoints, NPC/item entities, positions, routines,
   inventory, equipment, alive/dead state, and event history.
5. A dialogue runner for conditions, important infos, known infos, permanent
   infos, normal options, and dynamic choices.
6. A scenario API for `new_game`, `goto_wp`, `talk_to`, and dialogue selection.
7. pytest-friendly state queries and assertions.
8. Configurable fallback stubs for unimplemented engine functions.

### Explicitly excluded from MVP

1. Parsing compiled `.DAT` files.
2. Importing waynets directly from binary/compiled `.ZEN`.
3. Full ZenGin AI queues, animations, combat, perception, time progression,
   pathfinding, routine scheduling, Ikarus memory access, or LeGo internals.
4. Exact OutputUnits, voice, camera, video, rendering, or sound behavior.
5. Full compatibility with every Unified Snowball script.
6. Recursion and re-entrant execution of functions with persistent local slots.
7. Automatic simulation of NPC movement after `Npc_ExchangeRoutine`.

For MVP, waypoints come from a small JSON fixture. NPC movement caused by
`AI_GotoWP`, `AI_GotoNpc`, and `AI_Teleport` is immediate and deterministic.

## 3. Chosen Approach

### Recommended: AST interpreter with an explicit host runtime

Use Lark to produce an AST, then interpret it against a Daedalus runtime.

Advantages:

- Daedalus-specific behavior is explicit and testable.
- Source locations survive into diagnostics.
- `self`, `other`, `hero`, function references, instance references, and static
  local slots do not need to be translated into Python semantics.
- Builtins and warning stubs have one controlled dispatch point.
- No Python `eval` or generated code is required.

### Rejected for MVP: transpile Daedalus to Python

This is initially shorter, but Python scope, truthiness, mutation, class
initialization, and function-reference semantics would leak into tests. It also
makes source-level errors and persistent local behavior harder to diagnose.

### Rejected for MVP: interpret compiled Gothic bytecode

This would be closer to the engine, but it would require a build step, make unit
tests depend on generated `.DAT`, and conflict with the repository rule that
agents do not run GMBT/OutputUnits by default.

## 4. Proposed File Layout

```text
Tools/DaedalusMock/
  IMPLEMENTATION_PLAN.md
  README.md
  pyproject.toml
  config/
    thereef_mvp.toml
    external_symbols.toml
  fixtures/
    reefintro_waynet.json
    reefcoast_waynet.json
  src/daedalus_mock/
    __init__.py
    ast.py
    diagnostics.py
    grammar.lark
    parser.py
    source_loader.py
    symbols.py
    values.py
    linker.py
    interpreter.py
    builtins.py
    events.py
    waynet.py
    world.py
    dialogue.py
    scenario.py
    audit.py
    cli.py
  tests/
    unit/
      test_source_loader.py
      test_parser_declarations.py
      test_parser_statements.py
      test_linker.py
      test_interpreter_expressions.py
      test_interpreter_variables.py
      test_instances.py
      test_builtin_dispatch.py
      test_waynet.py
      test_world.py
      test_dialogue.py
      test_scenario.py
    integration/
      test_parse_thereef_mvp.py
      test_arrival_flow.py
      test_destroyed_bridge_flow.py
      test_hunt_conditions.py
```

Each module has one responsibility. In particular, `world.py` must not know how
to parse Daedalus, and `interpreter.py` must call engine behavior only through
`builtins.py`.

## 5. Public Python API Target

```python
from daedalus_mock import TheReefGame

game = TheReefGame.new_game(world="REEFCOAST")

game.goto_wp("ARRIVAL_BARON")
game.talk_to("NPC_Baron")  # Runs the available important arrival info.
game.talk_to("NPC_Rigger")  # Starts the arrival mission.

assert game.knows_info("DIA_Baron_ArrivalBoat")

dialogue = game.talk_to("NPC_Baron")
dialogue.select_info("DIA_Baron_ArrivalWreck")

assert game.at_waypoint("hero", "ARRIVAL_BARON")
assert game.script.int("MIS_Arrival_status") == game.script.int("MIS_ACTIVE")
assert game.npc("NPC_Rigger").routine == "to_bridge"
```

The API should also expose lower-level setup methods for focused tests:

```python
game.script.set_int("MIS_Arrival_status", 1)
game.world.place_npc("NPC_Baron", "BRIDGE_OBSERVE_BARON")
game.world.give_item("hero", "ItFoMoleratMeatRaw", 2)
game.world.kill("Molerat_Hunt_1")
```

## 6. Required Daedalus Language Subset

### Source and declarations

- Case-insensitive identifiers while preserving original spelling for messages.
- `//` and `/* ... */` comments.
- Win-1251 source loading.
- `.src` ordered includes, relative paths, and `*` wildcards.
- `const`, `var`, `class`, `prototype`, `instance`, and `func`.
- Types: `void`, `int`, `float`, `string`, `func`, and class references.
- Multiple fields in one class declaration, for example `var int guild, level;`.
- Fixed arrays and indexed access.
- Instance/prototype inheritance and initializer bodies.
- Function references assigned without calling them.

### Statements

- Variable declaration and assignment.
- Member and indexed assignment.
- `if`, `else if`, and `else`.
- Daedalus forms both with and without parentheses after `if`.
- `return` with or without a value.
- Function calls and ignored return values.
- Compound assignment required by the current corpus, especially `+=`.
- Trailing semicolons after blocks.

### Expressions

- Integer, float, string, `TRUE`, `FALSE`, and `NULL` literals.
- Unary `!`, unary `-`, and unary `+`.
- Arithmetic `+`, `-`, `*`, `/`, and `%`.
- Comparison `==`, `!=`, `<`, `<=`, `>`, and `>=`.
- Logical `&&` and `||` with short-circuit behavior.
- Integer bitwise `|`, `&`, and `^`.
- Parenthesized expressions.
- Variable, member, array, function, prototype, and instance references.

### Runtime semantics

- Global variables receive type-default values.
- Function-local declarations use persistent static slots.
- Function parameters use a call frame and shadow static/global names.
- `self` and `other` are dynamically bound for dialogue and instance execution.
- `hero` is a stable reference to the player entity.
- `int` truth is zero/non-zero.
- Division is integer division for integer operands.
- Symbols and function lookup are case-insensitive.
- Unknown data symbols are linker errors unless declared in
  `external_symbols.toml`.
- Unknown callable symbols become warning stubs unless strict mode is enabled.

## 7. Virtual Runtime Model

### Waynet

`reefcoast_waynet.json` contains only waypoints needed by story tests:

```json
{
  "waypoints": {
    "ARRIVAL_BARON": {"position": [0, 0, 0]},
    "ARRIVAL_RIGGER": {"position": [250, 0, 0]},
    "BRIDGE_OBSERVE_BARON": {"position": [5000, 0, 0]}
  },
  "edges": [
    ["ARRIVAL_BARON", "ARRIVAL_RIGGER"]
  ]
}
```

Distance functions use Euclidean coordinates in Gothic-like centimeters.
Edges are stored for future pathfinding but are not used by MVP movement.

### Instance templates and spawned entities

- An `instance` definition is a template.
- `Wld_InsertNpc(instance, waypoint)` creates a spawned entity.
- Repeated insertion of a monster instance creates multiple entities.
- `Hlp_GetNpc(instance)` returns the first live spawned entity for that template,
  or a null NPC reference.
- Unique story NPCs can be addressed by instance name.
- Item instances are symbolic item templates; inventory stores template plus
  count.

### Event history

Every builtin call that matters for diagnostics creates a structured event:

```python
Event(
    kind="ai_output",
    actor="NPC_Baron",
    target="hero",
    payload={"output": "DIA_BARON_ARRIVAL_WRECK_01_10"},
    source="Story/Missions/MIS_Arrival.d:41",
)
```

Tests may assert events, but story state remains the primary contract.

## 8. Builtin API Matrix

### Tier A: stateful and required for MVP

| Area | Functions | Mock behavior |
|---|---|---|
| Position | `Npc_GetDistToWP`, `Npc_GetDistToNpc` | Euclidean distance; missing position returns a large sentinel and a diagnostic |
| Movement | `AI_Teleport`, `AI_GotoWP`, `AI_GotoNpc` | Immediate position update |
| Spawning | `Wld_InsertNpc` | Create entity from instance template at waypoint |
| Lookup | `Hlp_GetNpc`, `Hlp_IsValidNpc`, `Hlp_GetInstanceID` | Resolve template/entity identity |
| Death | `Npc_IsDead` | Read entity alive/dead state |
| Routine | `Npc_ExchangeRoutine` | Store normalized routine name; do not schedule movement |
| Dialogue knowledge | `Npc_KnowsInfo`, `Npc_CheckInfo` | Query known/available infos |
| Dialogue choices | `Info_AddChoice`, `Info_ClearChoices` | Mutate choices for the current `C_INFO` |
| Dialogue control | `AI_StopProcessInfos`, `AI_ProcessInfos` | End or start a dialogue session |
| Inventory | `CreateInvItem`, `CreateInvItems`, `Npc_HasItems`, `Npc_RemoveInvItems`, `Npc_GiveItem`, `B_GiveInvItems` | Update item counts |
| Equipment | `EquipItem`, `Npc_GetEquippedArmor`, `Hlp_IsItem` | Store/query equipped item template |
| Debug helper | `MIS_Debug_SetKnowsInfo` | Directly set dialogue knowledge without interpreting Ikarus memory code |
| Time | `Wld_SetTime`, `Wld_IsTime` | Store/query a deterministic clock only |

### Tier B: recorded no-op, implemented deliberately

These calls create events and return a neutral value without an
"unimplemented" warning:

- `AI_Output`, `AI_OutputSVM_Overlay`
- `AI_Wait`, `AI_WaitTillEnd`
- `AI_TurnToNpc`
- `AI_StandUp`, `AI_StandUpQuick`
- `AI_PlayAni`, `AI_UseItemToState`, `AI_SetWalkmode`
- `Npc_ClearAIQueue`, `AI_ContinueRoutine`, `AI_StartState`
- `Wld_SendTrigger`
- `PlayVideo`, `PrintScreen`, `PrintDebug`, `LogOnscreen`
- `Mdl_SetVisual`, `Mdl_SetVisualBody`, `Mdl_ApplyOverlayMds`
- `Npc_SetTalentSkill`, `Npc_SetTalentValue`
- `TRIA_Invite`, `TRIA_Start`, `TRIA_Next`, `TRIA_Finish`

### Tier C: generic fallback

Any callable that is linked but has no builtin implementation:

1. Emits `UnimplementedBuiltinWarning` once per symbol per game instance.
2. Records name, source location, and normalized arguments.
3. Returns the registered type default, or integer `0` if no signature exists.
4. Raises `UnimplementedBuiltinError` in strict mode.

Fallbacks must not silently create unknown data symbols. A misspelled global,
instance, member, or constant is a compile/link error.

## 9. Dialogue Semantics

1. `talk_to(npc)` binds `self` to the target and `other` to `hero`.
2. The target and hero must both exist and be within a configurable talk
   distance.
3. Candidate `C_INFO` instances are filtered by `npc`, condition result,
   permanent/known state, and source order.
4. Available important infos execute automatically in `(nr, source_order)`
   order, with a loop guard.
5. Selecting an info executes its `information` function and then marks the info
   as known.
6. A non-permanent known info is hidden on later conversations.
7. A permanent info may remain selectable after it is known.
8. `Info_AddChoice` creates choices attached to the current info.
9. Selecting a dynamic choice executes its callback without creating a new
   known-info entry.
10. `AI_StopProcessInfos` ends the session immediately.
11. The session exposes output events, available infos, dynamic choices, and
    ended/active state.

## 10. Implementation Tasks

Unless a path starts with `Tools/DaedalusMock/`, it is relative to
`Tools/DaedalusMock/`.

### Task 1: Bootstrap the Python package

**Files:**

- Create: `Tools/DaedalusMock/pyproject.toml`
- Create: `Tools/DaedalusMock/src/daedalus_mock/__init__.py`
- Create: `Tools/DaedalusMock/tests/unit/`

- [ ] Add package metadata, `lark` runtime dependency, and `pytest` dev dependency.
- [ ] Configure pytest with `testpaths = ["tests"]`.
- [ ] Add a smoke test that imports `daedalus_mock`.
- [ ] Run:

```powershell
python -m pytest Tools/DaedalusMock/tests/unit -q
```

Expected: one passing smoke test.

### Task 2: Implement source loading and the MVP manifest

**Files:**

- Create: `src/daedalus_mock/source_loader.py`
- Create: `config/thereef_mvp.toml`
- Test: `tests/unit/test_source_loader.py`

- [ ] Write failing tests for Win-1251 decoding, case-insensitive paths, ordered
  `.src` entries, wildcard expansion, and duplicate suppression.
- [ ] Define the manifest with `_intern/Constants.d`, `_intern/Classes.d`,
  `AI/AI_Intern/AI_Constants.d`, story globals, NPC globals, selected NPC files,
  all current mission/dialogue files, and `Story/Startup.d`.
- [ ] Keep Ikarus, LeGo, generic ZS files, and full item/monster libraries out of
  the MVP manifest.
- [ ] Preserve source path, line, and column metadata.
- [ ] Run the source-loader tests and commit when green.

### Task 3: Build lexer, grammar, and AST

**Files:**

- Create: `src/daedalus_mock/grammar.lark`
- Create: `src/daedalus_mock/ast.py`
- Create: `src/daedalus_mock/parser.py`
- Test: `tests/unit/test_parser_declarations.py`
- Test: `tests/unit/test_parser_statements.py`

- [ ] Add failing parser tests for every construct in section 6.
- [ ] Implement declaration parsing before statement parsing.
- [ ] Add precedence tests for arithmetic, comparisons, bitwise operators, and
  short-circuit operators.
- [ ] Add regression cases copied as small snippets from:
  `MIS_Arrival.d`, `MIS_DestroyedBridge.d`, `MIS_Hunt.d`, and `MIS_Detour.d`.
- [ ] Verify parser errors include file, line, column, and nearby source text.
- [ ] Parse all files in `thereef_mvp.toml` without executing them.

Expected: zero syntax errors for the configured corpus.

### Task 4: Implement symbols, values, and linker

**Files:**

- Create: `src/daedalus_mock/symbols.py`
- Create: `src/daedalus_mock/values.py`
- Create: `src/daedalus_mock/linker.py`
- Create: `config/external_symbols.toml`
- Test: `tests/unit/test_linker.py`

- [ ] Add case-insensitive declaration and lookup tests.
- [ ] Detect duplicate declarations that differ only by case.
- [ ] Resolve constants, class fields, function references, inheritance, and
  instance references.
- [ ] Define explicit external item, monster, function, and engine symbols used
  by the MVP source set.
- [ ] Reject unresolved data symbols.
- [ ] Convert unresolved callable symbols into typed fallback declarations.
- [ ] Produce a stable audit report grouped by source file and symbol kind.

Expected: the current corpus links with zero unresolved data symbols.

### Task 5: Implement expression and statement execution

**Files:**

- Create: `src/daedalus_mock/interpreter.py`
- Test: `tests/unit/test_interpreter_expressions.py`
- Test: `tests/unit/test_interpreter_variables.py`

- [ ] Write failing tests for default values, assignment, member/index access,
  `if/else`, return propagation, operator precedence, and short-circuiting.
- [ ] Implement call frames for parameters and dynamic bindings.
- [ ] Implement persistent local slots keyed by `(function_symbol, local_name)`.
- [ ] Add a regression test proving a function-local integer retains its value
  between calls.
- [ ] Add a recursion guard that raises a clear error when a function with
  persistent locals is re-entered.
- [ ] Add a deterministic maximum instruction count per top-level command.

### Task 6: Implement classes, prototypes, and instances

**Files:**

- Modify: `src/daedalus_mock/interpreter.py`
- Modify: `src/daedalus_mock/values.py`
- Test: `tests/unit/test_instances.py`

- [ ] Build class layouts with inherited fields and fixed arrays.
- [ ] Execute prototype initializers before instance initializers.
- [ ] Bind `self` to the instance during initialization.
- [ ] Support `C_NPC`, `C_ITEM`, and `C_INFO` fields used by current scripts.
- [ ] Store function-valued fields as callable references.
- [ ] Verify all 53 current `C_INFO` instances materialize with `npc`,
  `condition`, and `information` references.

### Task 7: Add builtin dispatch, diagnostics, and fallback warnings

**Files:**

- Create: `src/daedalus_mock/builtins.py`
- Create: `src/daedalus_mock/diagnostics.py`
- Create: `src/daedalus_mock/events.py`
- Test: `tests/unit/test_builtin_dispatch.py`

- [ ] Register builtins by case-insensitive symbol name.
- [ ] Separate stateful, recorded no-op, and unimplemented fallback handlers.
- [ ] Warn once per fallback symbol while preserving every call in diagnostics.
- [ ] Add strict mode for CI tests that choose to reject fallback calls.
- [ ] Add tests for neutral return values by declared return type.
- [ ] Include source location and argument summaries in warnings.

### Task 8: Implement waynet and world state

**Files:**

- Create: `src/daedalus_mock/waynet.py`
- Create: `src/daedalus_mock/world.py`
- Create: `fixtures/reefintro_waynet.json`
- Create: `fixtures/reefcoast_waynet.json`
- Test: `tests/unit/test_waynet.py`
- Test: `tests/unit/test_world.py`

- [ ] Load and validate waypoint JSON with case-insensitive names.
- [ ] Implement distance calculations.
- [ ] Separate instance templates from spawned entity IDs.
- [ ] Implement insertion, lookup, placement, immediate movement, routines, and
  alive/dead state.
- [ ] Implement inventory counts and equipped armor.
- [ ] Fail clearly when tests reference a waypoint missing from the fixture.
- [ ] Add a fixture audit listing all waypoint strings referenced by the MVP
  source corpus but missing from JSON.

### Task 9: Implement the required stateful Gothic builtins

**Files:**

- Modify: `src/daedalus_mock/builtins.py`
- Test: `tests/unit/test_world.py`

- [ ] Implement every Tier A builtin from section 8.
- [ ] Use template identity rather than display names for NPC/item comparison.
- [ ] Ensure repeated `Wld_InsertNpc` calls create separate monster entities.
- [ ] Ensure story NPC lookup remains deterministic.
- [ ] Implement `MIS_Debug_SetKnowsInfo` as a host override.
- [ ] Verify Tier A calls produce no unimplemented warnings.

### Task 10: Implement dialogue discovery and execution

**Files:**

- Create: `src/daedalus_mock/dialogue.py`
- Test: `tests/unit/test_dialogue.py`

- [ ] Write synthetic tests for normal, important, permanent, and known infos.
- [ ] Test condition evaluation with `self`, `other`, and `hero`.
- [ ] Test automatic important-info execution and loop protection.
- [ ] Test `Info_AddChoice`, `Info_ClearChoices`, and choice callbacks.
- [ ] Test `AI_StopProcessInfos`.
- [ ] Test unavailable-info selection errors with a list of current options.
- [ ] Expose dialogue snapshots suitable for pytest assertions.

### Task 11: Implement virtual new game and command API

**Files:**

- Create: `src/daedalus_mock/scenario.py`
- Modify: `src/daedalus_mock/__init__.py`
- Test: `tests/unit/test_scenario.py`

- [ ] `TheReefGame.new_game(world)` creates a fresh interpreter and world.
- [ ] Materialize globals, prototypes, instances, and the hero.
- [ ] Execute `STARTUP_<WORLD>` and then `INIT_<WORLD>`.
- [ ] Bind global NPC handles through `B_InitNpcGlobals` when available.
- [ ] Implement `goto_wp`, `talk_to`, info selection, choice selection, direct
  flag access, NPC lookup, item setup, and death setup.
- [ ] Return immutable snapshots from query methods where practical.
- [ ] Ensure two game instances cannot leak globals, locals, knowledge, or world
  state into each other.

### Task 12: Add TheReef integration tests

**Files:**

- Create: `tests/integration/test_parse_thereef_mvp.py`
- Create: `tests/integration/test_arrival_flow.py`
- Create: `tests/integration/test_destroyed_bridge_flow.py`
- Create: `tests/integration/test_hunt_conditions.py`

- [ ] Parse and link the current MVP manifest.
- [ ] Start `REEFCOAST` and assert initial NPC positions and startup distance
  constants.
- [ ] Execute the arrival important infos and assert knowledge, mission status,
  party flags, and routine changes.
- [ ] Place actors at the destroyed bridge, execute the condition and dynamic
  choice flow, and assert `MIS_DestroyedBridge_status`.
- [ ] Seed hunt NPC deaths and inventory, then assert the corresponding dialogue
  conditions become available.
- [ ] Assert no Tier A builtin falls through to the generic warning stub.
- [ ] Keep recorded cinematic calls out of behavioral assertions unless the
  story specifically depends on their order.

### Task 13: Add audit CLI and documentation

**Files:**

- Create: `src/daedalus_mock/audit.py`
- Create: `src/daedalus_mock/cli.py`
- Create: `Tools/DaedalusMock/README.md`
- Modify: `Tools/DaedalusMock/pyproject.toml`

- [ ] Add `daedalus-mock audit` to report parse failures, unresolved symbols,
  fallback calls, missing waypoints, and builtin coverage.
- [ ] Add `daedalus-mock run <scenario>` only after the Python API is stable.
- [ ] Document the supported language subset and explicit non-goals.
- [ ] Document how to add a builtin and how to add waypoint fixture data.
- [ ] Document pytest examples for flags, knowledge, positions, inventory,
  routines, and event assertions.
- [ ] State explicitly that this tool does not run GMBT or build OutputUnits.

## 11. Verification Commands

Run from the repository root:

```powershell
python -m pytest Tools/DaedalusMock/tests/unit -q
python -m pytest Tools/DaedalusMock/tests/integration -q
python -m pytest Tools/DaedalusMock/tests -q
python -m daedalus_mock.cli audit --config Tools/DaedalusMock/config/thereef_mvp.toml
```

The final implementation should also pass:

```powershell
git diff --check -- Tools/DaedalusMock
```

No GMBT, Spacer, GothicStarter, or OutputUnits command is part of verification.

## 12. MVP Definition of Done

- [ ] Every source in `thereef_mvp.toml` parses and links.
- [ ] Unknown data symbols fail during linking.
- [ ] Unknown functions warn and return neutral values by default.
- [ ] Strict mode can turn fallback calls into test failures.
- [ ] Constants, globals, parameters, arrays, object members, function
  references, and persistent local variables have regression tests.
- [ ] `new_game`, `goto_wp`, `talk_to`, info selection, and choice selection work.
- [ ] Tests can assert story flags, known infos, NPC waypoints, routines,
  inventory, equipment, and death state.
- [ ] Arrival and destroyed-bridge flows execute against the real repository
  scripts.
- [ ] Hunt condition tests cover inventory and dead-NPC queries.
- [ ] Test runs are deterministic and isolated.
- [ ] Audit output clearly identifies unsupported engine behavior.

## 13. Post-MVP Backlog

1. ~~Import waypoint positions from ASCII or compiled `.ZEN`.~~ Implemented for
   ASCII `_UC.ZEN`, including WayNet and named `zCVobSpot` freepoints.
2. ~~Evaluate daily routines and time ranges.~~ Implemented with `TA_*`
   interval collection, virtual time changes, immediate placement, midnight
   ranges, and unresolved-location reporting.
3. Deterministic AI queue stepping is intentionally out of scope for the
   current tool.
4. Save/load snapshots and scenario replay are intentionally out of scope.
5. ~~Add trigger-zone commands and scripted world events.~~ Implemented for
   `oCTriggerScript`: ASCII `_UC.ZEN` bbox parsing, PC/NPC filters, activation
   limits, waypoint entry detection, Daedalus `scriptFunc` execution, and
   trigger-state assertions.
6. Expand grammar coverage to the rest of Unified Snowball.
7. Model quest log functions if TheReef starts using them.
8. Add property-based parser/interpreter tests.
9. Compare selected mock traces against a captured in-engine reference trace.
10. Consider compiled `.DAT` execution only if source-level compatibility becomes
    insufficient.

## 14. Review Questions

These decisions should be confirmed before implementation:

1. Is a curated waypoint JSON fixture acceptable for MVP, or must the first
   version import the actual `REEFINTRO`/`REEFCOAST` waynet?
2. Should important infos auto-run on `talk_to`, or should tests select every
   info explicitly?
3. Should persistent function-local variables retain values exactly as requested,
   even where engine behavior is uncertain, or should this be verified against
   Gothic before implementation?
4. Should fallback warnings be enabled once per symbol by default, with strict
   mode opt-in, or should integration tests run strict by default?

## References

- [Lark documentation](https://lark-parser.readthedocs.io/en/latest/)
- [Lark source repository](https://github.com/lark-parser/lark)

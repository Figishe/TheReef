# DaedalusMock

DaedalusMock runs TheReef story scripts in Python without starting Gothic.

It is intended for fast, repeatable checks of mission and dialogue logic. A
test can prepare a specific situation, talk to an NPC, select a dialogue
option, and then verify the resulting quest flags, routines, inventory, or
character state.

DaedalusMock does not emulate the whole game. It provides only the parts of the
Gothic runtime that story scripts need for deterministic automated tests.

## What It Is Useful For

DaedalusMock is suitable for checking questions such as:

- Does a mission start after the expected dialogue?
- Is a dialogue available only when its condition is true?
- Does an important dialogue run automatically?
- Does selecting an answer change the correct flags?
- Are items removed from the hero and given to the correct NPC?
- Does an NPC change routine after a story event?
- Does a condition react to dead or living NPCs?
- Does entering a world trigger zone run the expected script function?
- Does a script reference a waypoint or freepoint missing from the world?
- Can all configured Daedalus files be parsed and linked together?
- Which Gothic engine functions are still handled only approximately?

These checks run in seconds and are useful while changing missions, dialogues,
NPC initialization, and world locations.

An in-engine test is still required for movement, animations, timing, cameras,
combat, perception, sound, and the final player experience.

## How A Test Works

Creating a game:

```python
from daedalus_mock import TheReefProject

project = TheReefProject.load()
game = project.new_game("REEFCOAST")
```

Loading the project performs the following work once:

1. Loads the cp1251 Daedalus files from `config/thereef_mvp.toml`.
2. Parses declarations, functions, statements, and expressions.
3. Links script symbols and configured Gothic externals.

Each `project.new_game(...)` call then:

4. Reads locations directly from
   `Gothic/_work/data/Worlds/TheReef/REEFCOAST_UC.ZEN`.
5. Creates a clean virtual world with the hero, NPCs, items, and dialogue state.
6. Executes the configured startup and world initialization functions.

Every `new_game` call creates an independent interpreter and world state.
Changes made in one test do not leak into another test. The linked script
program is safe to reuse while the source files remain unchanged.

`TheReefGame.new_game(...)` remains available as a convenience API. It loads a
project and creates one game in a single call.

## Quick Example

This test checks the beginning of the Arrival mission:

```python
from daedalus_mock import TheReefGame


def test_arrival_starts_after_talking_to_rigger():
    game = TheReefGame.new_game("REEFCOAST")

    game.goto_wp("ARRIVAL_BARON")
    game.talk_to("NPC_Baron")

    assert game.knows_info("DIA_Baron_ArrivalBoat")

    game.goto_wp("ARRIVAL_RIGGER")
    dialogue = game.talk_to("NPC_Rigger").snapshot()

    assert dialogue.ended
    assert game.knows_info("DIA_Rigger_ArrivalRigger")
    assert game.script.int("MIS_Arrival_status") == game.script.int("MIS_ACTIVE")
    assert game.npc("NPC_Baron").routine == "to_bridge"
    assert game.npc("NPC_Rigger").routine == "to_bridge"
```

This does not click through the Gothic UI. It calls the same Daedalus
conditions and information functions directly and checks their observable
results.

## Convenient Checks

### Mission State

```python
assert game.script.int("MIS_Hunt_status") == game.script.int("MIS_ACTIVE")

game.script.set_int("MIS_Hunt_status", game.script.int("MIS_COMPLETED"))

assert game.script.int("MIS_Hunt_status") == game.script.int("MIS_COMPLETED")
```

`game.script.int(...)` reads both mutable globals and constants such as
`MIS_ACTIVE`.

### Available Dialogues

```python
dialogue = game.talk_to("NPC_Baron").snapshot()
available = {info.name for info in dialogue.infos}

assert "DIA_Baron_HuntFinallyMeat" in available
```

The returned snapshot shows which non-important dialogue infos currently pass
their conditions.

### Important Dialogues

Important infos are executed automatically when a conversation starts:

```python
game.goto_wp("ARRIVAL_BARON")
dialogue = game.talk_to("NPC_Baron").snapshot()

assert game.knows_info("DIA_Baron_ArrivalBoat")
```

### Dialogue Choices

```python
game.talk_to("NPC_Baron")
game.select_info("DIA_Baron_Test")

choices = game.dialogue.snapshot().choices
assert {choice.text for choice in choices} == {"Continue"}

game.select_choice("Continue")
```

A choice may be selected by its text or numeric index.

### Known Information

```python
assert not game.knows_info("DIA_Baron_HuntFinallyMeat")

game.talk_to("NPC_Baron")
game.select_info("DIA_Baron_HuntFinallyMeat")

assert game.knows_info("DIA_Baron_HuntFinallyMeat")
```

This is useful for testing `Npc_KnowsInfo` gates and dialogue progression.

### Inventory Transfer

```python
game.world.give_item("hero", "ItFoMoleratMeatRaw", 6)

assert game.world.item_count("hero", "ItFoMoleratMeatRaw") == 6

# Run the dialogue after preparing its mission prerequisites.
game.talk_to("NPC_Baron")

assert game.world.item_count("hero", "ItFoMoleratMeatRaw") == 0
assert game.world.item_count("NPC_Baron", "ItFoMoleratMeatRaw") == 6
```

The complete prerequisite setup for this example is covered by
`tests/integration/test_hunt_conditions.py`.

### NPC Placement And Distance Conditions

```python
game.world.place_npc("NPC_Baron", "HUNT_MOLERAT_HOLE")
game.goto_wp("HUNT_MOLERAT_HOLE")

assert game.at_waypoint("hero", "HUNT_MOLERAT_HOLE")
assert game.npc("NPC_Baron").position == game.hero.position
```

Waypoint and freepoint coordinates come from the current `_UC.ZEN`, so world
changes are visible to tests without regenerating JSON fixtures.

### Death Conditions

```python
game.world.place_npc("Molerat_Hunt_1", "FP_ROAM_HUNT_MOLERAT1")
game.world.kill("Molerat_Hunt_1")

assert not game.npc("Molerat_Hunt_1").alive
```

This can drive mission conditions that use `Npc_IsDead`.

### NPC Routines

```python
assert game.npc("NPC_Rigger").routine == "to_bridge"
```

Daily routine functions are evaluated against the virtual world time:

```python
game.world.set_time(16, 32)
game.world.exchange_routine("NPC_Rigger", "detour_camp_arrival")

rigger = game.npc("NPC_Rigger")
assert rigger.waypoint == "ROAD_ROCKSLIDE_RIGGER"
assert rigger.action == "TA_Stand"
assert rigger.routine_interval == ((0, 0), (16, 33))

game.world.set_time(16, 33)

rigger = game.npc("NPC_Rigger")
assert rigger.waypoint == "DETOUR_CAMP_RIGGER"
```

`TA_*` intervals include their start and exclude their end. Intervals crossing
midnight are supported. Changing time reevaluates all currently registered
routines.

If a routine references a location absent from `_UC.ZEN`, the target name is
still visible but coordinates are left unchanged:

```python
assert not game.npc("NPC_Rigger").routine_location_resolved
```

The audit command lists the same missing location. This allows mission logic to
continue while keeping the world-data problem visible.

Routine changes and placement are immediate. DaedalusMock does not simulate an
NPC walking to the selected location or executing the real AI state.

### Trigger Zones

DaedalusMock reads `oCTriggerScript` objects directly from the current
`_UC.ZEN`. Moving the hero or an NPC to a waypoint inside the trigger's
`bbox3DWS` runs its `scriptFunc`:

```python
assert game.script.int("Arrival_DeadFishObserved") == 0

game.goto_wp("ARRIVAL_BEACH_09")

assert game.script.int("Arrival_DeadFishObserved") == 1
assert game.trigger("TRIGGER_DEAD_FISH").activation_count == 1
```

The mock respects `reactToPC`, `reactToNPC`, and `numCanBeActivated` as encoded
in the trigger's `filterFlags` and activation limit. A trigger fires only when
an entity enters the box from outside. Remaining at another waypoint inside
the same box does not fire it again; leaving and entering again can.

NPC placement uses the same mechanism:

```python
game.world.place_npc("NPC_Rigger", "WAYPOINT_INSIDE_NPC_TRIGGER")
```

This is useful for checking exploration events, observation flags, scripted
dialogue starts, and mission transitions attached to world locations.

It does not simulate continuous walking or collision along the path. Only the
destination waypoint is checked. Trigger chains, delays, damage activation,
and arbitrary non-script trigger effects are not modeled.

### Recorded Story Events

Calls that affect presentation rather than deterministic story state are
recorded as events:

```python
outputs = [
    event
    for event in game.dialogue.snapshot().events
    if event.name == "AI_Output"
]

assert outputs
```

Prefer checking quest flags, known infos, inventory, routines, positions, and
death state. Check recorded calls only when their presence or order is itself a
story requirement.

## Preparing A Specific Situation

Tests do not have to replay the story from the beginning. They can directly
prepare the state needed for one condition:

```python
game.script.set_int("MIS_Hunt_status", game.script.int("MIS_ACTIVE"))
game.world.place_npc("Molerat_Hunt_1", "FP_ROAM_HUNT_MOLERAT1")
game.world.place_npc("Molerat_Hunt_2", "FP_ROAM_HUNT_MOLERAT2")
game.world.give_item("hero", "ItFoMoleratMeatRaw", 6)
```

This makes focused regression tests practical. A test should prepare only the
facts relevant to the behavior it verifies.

For lower-level checks, the interpreter can call a Daedalus function directly:

```python
result = game.interpreter.call(
    "DIA_Baron_MoleratsDead_Condition",
    bindings={
        "self": game.entity("NPC_Baron").template,
        "other": game.entity("hero").template,
        "hero": game.entity("hero").template,
    },
)

assert result == 1
```

Use the higher-level scenario API when possible. Direct interpreter calls are
mainly useful for isolated condition functions.

## Audit Command

The audit command checks the configured scripts without running a story:

```powershell
$env:PYTHONPATH = "Tools\DaedalusMock\src"
Tools\DaedalusMock\.venv\Scripts\python.exe -m daedalus_mock.cli audit `
  --config Tools\DaedalusMock\config\thereef_mvp.toml
```

After installing the package in editable mode, the shorter command is:

```powershell
Tools\DaedalusMock\.venv\Scripts\daedalus-mock.exe audit `
  --config Tools\DaedalusMock\config\thereef_mvp.toml
```

The report answers:

- Did every configured source file parse?
- Did declarations and references link correctly?
- Are required Gothic functions registered?
- Which script locations are absent from the current `_UC.ZEN` worlds?
- Which engine calls are fully simulated, only recorded, or handled by a
  generic fallback?

Missing locations are reported for review but do not make the command fail.
Parse errors, link errors, unresolved symbols, and missing required functions
do make it fail.

## Running A Python Scenario

A standalone file may define `run(game)`:

```python
def run(game):
    game.goto_wp("ARRIVAL_BARON")
    game.talk_to("NPC_Baron")
    return game.dialogue.snapshot()
```

Run it with:

```powershell
Tools\DaedalusMock\.venv\Scripts\daedalus-mock.exe run scenario.py `
  --world REEFCOAST
```

Pytest is preferable for permanent regression checks. Standalone scenarios are
convenient for exploration and debugging.

## Setup

On macOS, open the repository in VS Code and choose **Tasks: Run Test Task →
test-daedalus-mock**. For integration tests only, choose **Tasks: Run Task →
test-thereef-story**. Both tasks use `python3` (3.12 or newer) to create
`Tools/DaedalusMock/.macos.venv` and install dependencies on the first run.
Later runs reuse that environment. To run the same suite from a macOS terminal
at the repository root:

```sh
/bin/sh Tools/DaedalusMock/run-tests-macos.sh Tools/DaedalusMock/tests -q
```

On Windows, set up the environment from `Tools/DaedalusMock`:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -e ".[dev]"
```

Run tests from the repository root:

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\unit -q
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\integration -q
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests -q
```

Parsed script ASTs are cached in `src/daedalus_mock/__pycache__/daedalus_ast`.
The cache is refreshed when script content, parser, grammar, AST definitions,
or Python version changes. The first run rebuilds missing entries; subsequent
runs reuse them. Deleting this directory is safe. Linked symbols and game state
are rebuilt for each load. Parsed ZEN data is reused only within a process,
by file content, with a separate Waynet object for every game.

On Windows in VS Code, `Ctrl+Shift+B` runs the TheReef integration tests and
then builds Output Units. If an integration test fails, the Output Units task
is not started. Use `Tasks: Run Test Task` to run the complete
`test-daedalus-mock` suite, including parser, linker, interpreter, and runtime
unit tests.

## What Is Simulated

Engine functions are handled in three practical ways. These are internal
DaedalusMock categories, not standard Gothic terminology.

### Functions With Real Mock Behavior

These functions update the virtual world and can be checked through assertions.
Examples include:

- inventory creation, removal, and transfer;
- NPC insertion and death checks;
- waypoint distance checks and teleports;
- routine changes;
- dialogue knowledge and choices;
- selected world and NPC state operations.

In source code these functions are listed in `TIER_A_BUILTINS`. The name is
kept for internal compatibility, but documentation and audit output should be
read as "functions with implemented behavior."

### Functions That Are Only Recorded

Some calls matter for presentation but do not need a full simulation for story
tests. DaedalusMock records the call and its arguments without reproducing the
engine effect.

Typical examples are dialogue output and selected AI or presentation actions.
In source code these are listed in `TIER_B_RECORDED_NOOPS`.

### Functions Using A Generic Fallback

A linked engine or mod function that has no dedicated implementation is
recorded, emits a warning once, and returns a neutral value appropriate for its
declared type.

This keeps unrelated story code executable while making unsupported behavior
visible in warnings and the audit report. A test must not rely on a fallback
call producing a real Gothic side effect.

The audit currently labels these internal groups as Tier A, Tier B, and
fallback/Tier C. Those labels are project-specific shorthand, not an
industry-wide notation.

## Supported Daedalus Language

The parser and interpreter support the subset used by the current TheReef
manifest:

- cp1251 `.d` source loading;
- ordered `.src` includes and wildcard includes;
- case-insensitive identifiers;
- `const`, `var`, `class`, `prototype`, `instance`, and `func`;
- integer, float, string, function, object, member, and array values;
- assignments, calls, returns, `if`/`else`, loops, and the expression operators
  used by the current scripts;
- prototype inheritance and instance initialization;
- persistent function-local variables;
- startup and world initialization;
- NPC globals, dialogue conditions, important infos, choices, and known-info
  state.

The linker rejects a direct call to a script function declared later in the
ordered source list, matching the engine-sensitive case seen in TheReef.
Function values may still refer forward when used as callbacks, for example in
`C_INFO.condition`, `C_INFO.information`, or `AI_Function`.

This is not a complete implementation of every valid Daedalus construct.
Support is expanded according to the needs of TheReef scripts.

## World Data

`TheReefGame.new_game("REEFCOAST")` automatically reads:

```text
Gothic/_work/data/Worlds/TheReef/REEFCOAST_UC.ZEN
```

The ASCII ZenGin reader loads:

- standalone `waypointN` objects;
- waypoints embedded in `waylN` and `wayrN` edge pairs;
- waypoint object references;
- waypoint names and positions;
- WayNet graph edges;
- named `zCVobSpot` freepoints and their positions;
- `oCTriggerScript` bounding boxes, script functions, PC/NPC filters, and
  activation limits.

Other world objects are ignored.

An explicit ASCII ZEN may be supplied:

```python
game = TheReefGame.new_game(
    "MYWORLD",
    waynet="Gothic/_work/data/Worlds/MyMod/MYWORLD_UC.ZEN",
)
```

Small isolated unit tests may still use explicit UTF-8 JSON waynets. JSON files
are not used by the default TheReef scenario or audit flow.

## Adding Support For An Engine Function

1. Decide whether the function needs real state changes or only event
   recording.
2. Add a focused unit test that describes the required behavior.
3. Add stateful functions to `TIER_A_BUILTINS`, or recorded calls to
   `TIER_B_RECORDED_NOOPS`, in `src/daedalus_mock/builtins.py`.
4. Register stateful behavior in `_register_tier_a`.
5. Run the full test suite and audit.

The internal constant names retain the original Tier terminology. They should
not be treated as a general classification outside DaedalusMock.

## Limitations

DaedalusMock does not:

- parse compiled DAT files or compiled/binary ZEN files;
- parse world vobs other than named `zCVobSpot` freepoints;
- simulate real pathfinding or NPC travel time;
- simulate full AI queues, combat, perception, or AI-state execution;
- reproduce animation timing, rendering, sound, cameras, or voice playback;
- emulate Ikarus memory or LeGo internals;
- run GMBT;
- build or validate OutputUnits;
- prove that a scene looks, sounds, or feels correct in Gothic.

Movement helpers are immediate. Routine changes update stored state but do not
move an NPC. Recorded and fallback functions do not perform their real engine
effects.

Use DaedalusMock for fast story-logic verification, then use Gothic for the
final integration and presentation test.

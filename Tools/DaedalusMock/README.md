# DaedalusMock

DaedalusMock is a deterministic Python interpreter and Gothic runtime mock for
testing TheReef story scripts without launching the game.

It loads the cp1251 Daedalus sources listed in
`config/thereef_mvp.toml`, links them against
`config/external_symbols.toml`, and executes story logic against JSON waynet
fixtures.

## Setup

From `Tools/DaedalusMock`:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -e ".[dev]"
```

Run the test suites from the repository root:

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\unit -q
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests\integration -q
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\DaedalusMock\tests -q
```

## Audit CLI

```powershell
Tools\DaedalusMock\.venv\Scripts\daedalus-mock.exe audit `
  --config Tools\DaedalusMock\config\thereef_mvp.toml
```

The report includes:

- source and parse failures;
- link failures and unresolved data symbols;
- referenced waypoints absent from the current JSON fixtures;
- Tier A and Tier B builtin coverage;
- Tier C fallback call references grouped by symbol and source file.

Known missing waypoint fixture entries are reported but do not make the audit
command fail. Parse, link, unresolved-symbol, and required-builtin failures do.

The equivalent module command is:

```powershell
$env:PYTHONPATH = "Tools\DaedalusMock\src"
Tools\DaedalusMock\.venv\Scripts\python.exe -m daedalus_mock.cli audit `
  --config Tools\DaedalusMock\config\thereef_mvp.toml
```

## Scenario API

```python
from daedalus_mock import TheReefGame

game = TheReefGame.new_game("REEFCOAST")
game.goto_wp("ARRIVAL_BARON")
game.talk_to("NPC_Baron")

assert game.knows_info("DIA_Baron_ArrivalBoat")
assert game.at_waypoint("hero", "ARRIVAL_BARON")
```

Focused setup methods are available for story tests:

```python
game.script.set_int("MIS_Arrival_status", 1)
game.world.place_npc("NPC_Baron", "BRIDGE_OBSERVE_BARON")
game.world.give_item("hero", "ItFoMoleratMeatRaw", 2)
game.world.kill("Molerat_Hunt_1")
```

A local Python scenario file may define `run(game)`:

```python
def run(game):
    game.goto_wp("ARRIVAL_BARON")
    game.talk_to("NPC_Baron")
    return game.dialogue.snapshot()
```

Run it with:

```powershell
Tools\DaedalusMock\.venv\Scripts\daedalus-mock.exe run scenario.py --world REEFCOAST
```

## Pytest Assertions

```python
game = TheReefGame.new_game("REEFCOAST")

# Flags and constants
assert game.script.int("MIS_Arrival_status") == game.script.int("MIS_INACTIVE")

# Dialogue knowledge
game.goto_wp("ARRIVAL_BARON")
game.talk_to("NPC_Baron")
assert game.knows_info("DIA_Baron_ArrivalBoat")

# Positions and routines
assert game.at_waypoint("hero", "ARRIVAL_BARON")
assert game.npc("NPC_Baron").routine is None

# Inventory
game.world.give_item("hero", "ItFoMoleratMeatRaw", 2)
assert game.world.item_count("hero", "ItFoMoleratMeatRaw") == 2

# Recorded cinematic/AI calls
outputs = [
    event
    for event in game.dialogue.snapshot().events
    if event.name == "AI_Output"
]
assert outputs
```

Prefer flags, knowledge, positions, routines, inventory, equipment, and death
state as behavioral contracts. Assert recorded cinematic calls only when their
order is itself story behavior.

## Supported Daedalus Subset

- cp1251 source loading, ordered `.src` includes, and wildcard includes;
- case-insensitive identifiers;
- `const`, `var`, `class`, `prototype`, `instance`, and `func`;
- integer, float, string, function, object, member, and array values;
- assignments, calls, returns, `if`/`else`, loops, and expression operators used
  by the MVP manifest;
- prototype inheritance and instance initialization;
- persistent function-local slots;
- startup/init execution, NPC globals, dialogue conditions, important infos,
  choices, and known-info state.

Tier A builtins mutate deterministic world state. Tier B builtins are recorded
no-ops. Other linked calls use the Tier C fallback, which records diagnostics,
warns once per symbol, and returns a neutral value.

## Adding A Builtin

1. Add stateful functions to `TIER_A_BUILTINS` in
   `src/daedalus_mock/builtins.py`, or recorded no-ops to
   `TIER_B_RECORDED_NOOPS`.
2. Register Tier A behavior in `_register_tier_a`.
3. Add a focused unit test in `tests/unit/test_world.py` or
   `tests/unit/test_builtin_dispatch.py`.
4. Run the audit and verify the symbol no longer appears under fallback calls.

## Adding Waypoint Data

Waynet fixtures are UTF-8 JSON files in `fixtures/`:

```json
{
  "waypoints": {
    "WP_NAME": {"position": [0.0, 0.0, 0.0]}
  },
  "edges": []
}
```

Use names and coordinates extracted from the matching world baseline. Do not
invent coordinates merely to silence the audit. Add or update a fixture test in
`tests/unit/test_waynet.py`.

## Non-Goals

DaedalusMock does not:

- parse compiled DAT files or binary ZEN files;
- simulate full ZenGin AI queues, combat, perception, pathfinding, routines,
  animation timing, rendering, sound, cameras, Ikarus memory, or LeGo internals;
- reproduce OutputUnits or voice behavior;
- run GMBT;
- build or validate OutputUnits;
- replace an in-engine Gothic test pass.

Movement builtins are immediate, routine changes do not schedule movement, and
waypoints come only from explicit JSON fixtures.

# TheReef Balancer

Deterministic audit of permanent-stat items and weapons placed in an ASCII
Gothic ZEN.

Stable design decisions, balance goals, accepted exceptions, and unresolved
breakpoints are recorded in
[`Obsidian/Tech/Баланс прогрессии и оружия.md`](../../Obsidian/Tech/Баланс%20прогрессии%20и%20оружия.md).

The tool reads direct `oCItem` VOBs and items listed in `oCMobContainer.contains`,
plus direct `EquipItem(self, ...)` weapons from explicitly configured lootable
NPCs, assigns them to the nearest configured story anchor (with an optional
story-stage override for enemies whose loot is not realistically obtainable on
first contact), and builds:

- an item-level pandas DataFrame with coordinates, boosts, nearest world
  waypoint, nearest anchor, sector, and chapter;
- a cumulative stage report for `rusher` (q10), `median` (q50), and
  `explorer` (q90), including permanent protection gains;
- a weapon-level DataFrame with live Daedalus damage and stat requirements,
  plus entry/exit requirement gaps against all three player profiles.
- a monster durability report sourced from the `Mst_*` files used by
  `Story/Startup.d` and `TheReef/Spawn.d`, plus Harpy and both Black Goblin
  variants;
- configurable normal/critical hits-to-kill presets and the best damage power
  currently reachable by each progression profile at every stage exit.
- observed attack cadence and expected DPS: combat presets show DPS after the
  target's matching protection; player power shows raw DPS before protection.
- a player-survival table that combines cumulative permanent protection with
  each armor found in the ZEN and reports Wolf, Black Goblin, Snapper, and
  Harpy hits to kill the player.

Weapon definitions are evaluated directly from the cp1251 Daedalus sources
through `Tools/DaedalusMock`. There is no generated item-stat registry to
refresh after weapon balancing changes. The focused source list lives in
`config/item_sources.toml` and includes the standard melee, ranged, and named
weapon files plus `ReefItems.d`, `ReefMeleeWeapons.d`, and
`ReefRangedWeapons.d`. A secondary `cond_atr[1] = ATR_DEXTERITY` requirement
is shown alongside the main requirement and must also be met before `power`
considers a weapon usable.

The quantiles use an exact discrete distribution. There is no random sampling,
so the same world and config always produce the same report.

From the repository root in PowerShell, create the dedicated Python 3.12
environment for Balancer and install both local tools into it once:

```powershell
py -3.12 -m venv Tools/Balancer/.venv
Tools\Balancer\.venv\Scripts\python.exe -m pip install -e Tools/DaedalusMock -e Tools/Balancer
```

Then run from the repository root:

```powershell
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py items
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py progression
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py weapons
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py monsters
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py combat
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py power
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py survival
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py all
```

Optional arguments:

```powershell
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py items --world path/to/WORLD.ZEN --config path/to/config.toml
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py items --csv tmp/balance-items.csv
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py progression --md tmp/balance-progression.md
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py weapons --csv tmp/balance-weapons.csv
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py all --markdown tmp/balance-report.md
```

`--markdown` (короткая форма `--md`) записывает выбранный отчёт в UTF-8
Markdown вместо вывода таблиц в консоль. Для режима `all` все таблицы попадают
в один файл. Родительская директория создаётся автоматически. У координат и
дистанций в Markdown отбрасывается дробная часть для читаемости; CSV сохраняет
полную точность. В секции `Placed weapons` Markdown-строки сгруппированы в
отдельные таблицы по `weapon_type`.

Configured stages are linear by-design progression gates. Sectors assigned to
the same stage are equivalent: their display order does not imply that one was
explored before another. The current chapter-one sequence begins with:

```text
arrival -> planks (barn, cape, rock_above_arrival) -> forest
```

Progression contains both the player state on entry to a stage and the state
after its loot distribution. Every weapon profile therefore has signed
`entry_gap` and `exit_gap` values:

```text
gap = required_value - player_stat
positive = ahead
zero     = on_curve
negative = behind
```

The derived stage status is `available_on_entry`, `unlocked_during_stage`, or
`ahead_after_stage`.

## Monsters and damage power

The monster report scans `Wld_InsertNpc(...)` calls in `Story/Startup.d` and
`TheReef/Spawn.d`, selects the `AI/Monster/MST_*.d` files that declare those
instances, and materializes their final `C_NPC` values through DaedalusMock.
`Harpie`, `BlackGobboMace`, and `BlackGobboWarrior` are included even when only
a mission-specific derivative or no copy is inserted at startup.

Combat presets live in `config/reefcoast.toml`. Their power follows the Gothic
1 model used by this project:

```text
normal melee power   = strength + weapon damage
critical melee power = strength + 2 * weapon damage
normal ranged power  = weapon damage
critical ranged power = 2 * weapon damage
effective damage     = max(power - matching protection, 0)
hits to kill         = ceil(hitpoints / effective damage)
```

`blocked` means that protection completely absorbs the selected preset.
Critical hits in this report mean an all-critical comparison, not an average
that includes the character's critical chance.

The `power` report takes the stage-exit STR/DEX of each
`rusher`/`median`/`explorer` profile and selects the strongest already placed
weapon whose requirement that profile satisfies. It reports the best melee
(edge or blunt) and point power separately. Its primary value is mathematical expected power at
the configured critical chance:

```text
expected power = normal power * (1 - critical chance)
               + critical power * critical chance
```

The current hero baseline is 10% for melee and 0% for ranged. Normal and
all-critical power remain in the report as diagnostic extremes. This is an
optimistic arsenal ceiling: weapon discovery probability is not yet modelled.

Observed uninterrupted attacks per minute are configured under `attack_rates`
in `config/reefcoast.toml` (bow 52, two-handed 73, standard one-handed 88,
light one-handed 123). A one-handed item is classified as light when its live
Daedalus `TEXT[1]` equals `NAME_OneHandedLight`. Its equip callback must also
grant the intended talent; the marker alone only classifies it for this report.
The `power` report now selects the highest raw expected DPS among usable weapons.
For an enemy, expected DPS is
`(normal effective damage * (1 - critical chance) + critical effective damage * critical chance) * attacks per minute / 60`.
Cadence assumes continuous successful attacks; animations, misses, spacing,
stagger, and ammunition pressure still require playtesting.

## Interpretation boundaries

The report is a deterministic comparison model, not a simulation of a complete
playthrough. Keep these boundaries visible when using its numbers:

- player progression currently includes configured permanent boosts found in
  the ZEN; learning points, trainers, scripted quest rewards, temporary
  effects, and consumable healing are not included;
- the `power` report assumes that every usable weapon placed in an already
  reached stage is available to the player; it does not apply item discovery
  probabilities, model a deliberately skipped equivalent sector, or verify
  that a configured lootable NPC can actually be killed in the current state;
- combat presets are named snapshots for comparison, not a second source of
  weapon truth. Update them when the representative live weapons change;
- `critical_hits` is the artificial case where every strike is critical. It
  does not use the hero's weapon talent or calculate expected hits;
- zero or negative post-protection damage is reported as `blocked`. The model
  does not apply an engine minimum-damage floor;
- startup spawn counts describe `Startup.d`, not every monster that can be
  created later by missions or other scripts.
- the survival report treats placed armors as explicit equipment alternatives;
  it does not add their protection together or assign armor-discovery quantiles.
  Incoming power and damage type come from the live monster definitions; the
  model does not apply an unverified engine minimum-damage floor.

For balance decisions, use `weapons` to judge whether a find is ahead of the
player curve, `power` to see the best reachable arsenal at a gate, and
`combat` to inspect concrete enemy breakpoints. Do not treat any one of these
reports as sufficient on its own.

Extend `config/reefcoast.toml` to register more permanent items, define linear
stages, or add sectors and anchor waypoints. Sector `order` controls display
only; progression uses the assigned stage and its order. Item instance and
waypoint matching is case-insensitive. Missing configured anchors fail the run
deliberately so a renamed waypoint cannot silently move items to the wrong
story sector.

`Signet_Ring` is counted as an available equipment boost, not as a consumed
permanent bonus. Its container position is used for geographical assignment.

If a weapon is declared in a new Daedalus file outside the standard item
sources, add that source file to `config/item_sources.toml` in the same order as
`Gothic/_work/data/Scripts/Content/Reef.src`. This is source selection only;
weapon characteristics continue to come from the evaluated `C_ITEM`.

## TheReef weapon ownership

Weapons whose progression is controlled by TheReef use project-owned
instances:

```text
ItMw_1H_Sword_Long_01 -> ItMwRf_1H_Sword_Long_01
ItRw_Bow_Small_05     -> ItRwRf_Bow_Small_05
```

Keep melee mechanics in `Items/ReefMeleeWeapons.d`, ranged mechanics in
`Items/ReefRangedWeapons.d`, and localized `*_NAME` constants in
`TheReef/ReefText.d`. Do not rebalance the corresponding vanilla instance:
language builds are allowed to supply their own original `Melee_Weapons.d` and
`Ranged_Weapons.d`.

When adding a new TheReef weapon:

1. Copy the relevant mechanical and visual fields into a new `ItMwRf_*` or
   `ItRwRf_*` instance.
2. Replace the literal `name` with an instance-specific `*_NAME` constant from
   `ReefText.d`.
3. Replace every project-owned ZEN or script reference with the new instance.
4. Run the Balancer weapon report and the focused DaedalusMock parse test.

`scripts/migrate_reef_weapons.py` contains the checked old-to-new mapping for
the initial `REEFCOAST_UC.ZEN` migration. It is idempotent so it can also repair
a world re-exported from the pre-migration ZEN.

Run deterministic tests:

```powershell
Tools\Balancer\.venv\Scripts\python.exe -m unittest discover -s Tools/Balancer/tests -v
```

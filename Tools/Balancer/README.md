# TheReef Balancer

Deterministic progression and combat audit. Reads the ASCII ZEN and evaluates
live cp1251 Daedalus items/NPCs through `Tools/DaedalusMock`.

Run from the repository root using the dedicated environment. Setup on Windows:

```powershell
py -3.12 -m venv Tools/Balancer/.venv
Tools\Balancer\.venv\Scripts\python.exe -m pip install -e Tools/DaedalusMock -e Tools/Balancer
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py all --markdown tmp/balance-report.md
Tools\Balancer\.venv\Scripts\python.exe -m unittest discover -s Tools/Balancer/tests -v
```

On macOS, use `Tools/Balancer/.venv/bin/python` instead.
Reports: `items`, `progression`, `weapons`, `monsters`, `combat`, `power`,
`survival`, `final-battle`, `all`. Use `--help` for input overrides.
`--markdown` / `--md` writes Markdown; `--csv` requires a single report.

Configuration is in `config/reefcoast.toml`. Item probabilities apply per physical
copy. Armor uses the same registry; protection comes from its live item instance:

```toml
[[items]]
instance = "RF_ARMOR_CAMP"
category = "armor"
discovery_probability = 1.0
```

Armor availability starts at its ZEN-assigned stage. Each profile uses the
quantile of the best discovered armor's matching protection. Armor is equipped,
never added to permanent boosts or stacked with other armor. Unconfigured armor
has zero discovery probability but remains an explicit survival alternative.

Stages are sequential gates; sectors within a stage are equivalent directions.
Objects use the nearest configured waypoint anchor. Missing anchors fail the run.
`lootable_npcs` adds direct `EquipItem` weapons; `stage` can delay loot availability.
`Signet_Ring` is an equipment STR bonus, not a consumable.

Progression uses exact cumulative weighted-Bernoulli quantiles, not fixed routes.
Do not add stage quantiles. Weapon gaps are `requirement - player stat`.
`power` selects usable weapons by expected raw DPS; `final-battle` selects by DPS
after Baron's protection. Weapon discovery and NPC killability are not modelled.

Combat formulas:

```text
normal power   = weapon damage + strength (melee only)
critical power = 2 * weapon damage + strength (melee only)
damage         = max(power - matching protection, 0)
hits to kill   = ceil(HP / damage)
expected DPS   = ((1 - crit chance) * normal damage + crit chance * critical damage) * attacks/minute / 60
```

`blocked` means zero modelled damage; no engine minimum damage is assumed.
Normal/critical counts are extremes. Final-duel expected counts use independent
critical rolls and include the lethal hit. Baron starts at full HP or 75% HP in
the greedy Rigger branch. The outro initializer equips Baron's crossbow when
`MIS_Crossbow_status != MIS_FAILED`. The report models both equipment scenarios.

`attack_rates` stores observed uninterrupted cadence. Light 1H classification
uses `TEXT[1] == NAME_OneHandedLight`; its equip callback must grant the talent.
Monster counts cover Startup/Spawn sources, not every mission spawn.
Quest rewards (including exclusive `MIS_Hunt` branches), trainers, temporary
effects, healing, companions, misses, spacing and animation safety are excluded.

After adding an item source, update `config/item_sources.toml` in `Reef.src`
order. Keep TheReef weapon mechanics in `ReefMeleeWeapons.d` / `ReefRangedWeapons.d`
and names in `ReefText.d`; leave vanilla instances unchanged. Update named combat
presets when their representative weapon changes, then rerun the report and tests.

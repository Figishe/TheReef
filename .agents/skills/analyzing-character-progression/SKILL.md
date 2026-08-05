---
name: analyzing-character-progression
description: Analyze TheReef character progression and combat balance from the current repository state. Use for questions about hero stats, permanent boosts, progression routes or stages, rusher/median/explorer profiles, weapon requirements and availability, damage power, enemy hits-to-kill, reward pacing, item placement, progression breakpoints, or proposed balance changes. Generate a fresh deterministic Tools/Balancer report and interpret it against the Obsidian progression design notes.
---

# Analyze Character Progression

Base every numeric conclusion on a fresh Balancer run from the current worktree. Use Obsidian for design intent and live Daedalus/ZEN/config inputs for current facts. Never substitute an old report, memory, or hand-maintained table for the current run.

## Establish the contract

1. Work from the repository root.
2. Read `Tools/Balancer/README.md` for the current CLI contract and interpretation boundaries.
3. Read both progression notes before judging results:
   - `Obsidian/Gameplay/Баланс боя и прогрессии.md` for goals, encounter expectations, and playtest approach;
   - `Obsidian/Tech/Баланс прогрессии и оружия.md` for accepted technical decisions, exceptions, and open breakpoints.
4. Inspect relevant uncommitted changes. State when the report reflects modified ZEN, scripts, configuration, or Obsidian notes rather than `HEAD`.
5. Treat evaluated Daedalus instances, the configured ZEN, and Balancer configuration as numeric truth. Treat Obsidian as design truth. If they disagree, report the mismatch instead of silently choosing one.

## Generate the current report

Use only the dedicated Balancer interpreter:

```powershell
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py all --markdown tmp/balance-report.md
```

Require a successful exit and read the newly written report before answering. Do not use system Python or another tool's environment. If the dedicated environment is missing or broken, report that blocker; do not present cached numbers as current.

Use a narrower report or CSV only when detailed rows are needed after the fresh `all` run:

```powershell
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py progression --csv tmp/balance-progression.csv
Tools\Balancer\.venv\Scripts\python.exe Tools/Balancer/balance.py weapons --csv tmp/balance-weapons.csv
```

## Interpret the model

- Read `rusher`, `median`, and `explorer` as q10, q50, and q90 probability quantiles of the cumulative exact weighted-Bernoulli distribution. They are not fixed item counts, named routes, or completionist guarantees.
- Use the median as the main curve and q10/q90 as the risk corridor. Do not balance mandatory encounters only for the explorer profile.
- Treat sectors inside one stage as equivalent optional directions. Row order does not imply exploration order; add a stage only for a meaningful story or gameplay gate.
- Use `progression` for cumulative STR/DEX/mana/HP entry and exit states.
- Use `weapons` for requirement gaps and unlock timing. Positive gap means ahead/locked, zero means on-curve, and negative means behind/already available.
- Use `power` for the best statistically usable weapon already placed by a reached stage. Call it an optimistic arsenal ceiling because weapon discovery is not modelled.
- Use `combat` for named enemy and weapon snapshots and concrete protection/TTK breakpoints. Verify that a preset still represents a live weapon before relying on it.
- Use `items` to diagnose placement, clustering, sector assignment, and anchor mistakes. Count a clustered cache as one discovery opportunity when reasoning about variance.
- Use `monsters` as a Startup-derived durability audit, not an exhaustive list of mission-spawned enemies.

Never add per-stage quantiles to reconstruct a whole-playthrough quantile. Use the cumulative values emitted by Balancer.

## Preserve model boundaries

Call out material omissions for the question at hand. Current progression does not automatically model learning points, trainers, scripted quest rewards, mutually exclusive discrete rewards, temporary effects, healing economy, or actual discovery of each weapon. `MIS_Hunt` rewards must be analysed as explicit mutually exclusive branches rather than folded into the random plant pool.

The mathematical report also does not validate minimum-damage engine behavior, animation safety, attack cadence, geometry, aggro, companions, ammunition pressure, encounter resets, or player execution. Mark claims about those as playtest hypotheses.

## Evaluate a proposed change

1. State the intended player experience or encounter target from the notes.
2. Show the current q10/q50/q90 gate and the relevant weapon gap, expected power, protection, and hits-to-kill.
3. Identify whether the problem comes from placement probability, a story gate, requirements, weapon damage, permanent-stat supply, armor/protection, or an outdated combat preset.
4. Prefer the smallest lever that preserves exploration rewards and route choice. Do not automatically inflate enemy HP or scale enemies to the hero.
5. Model mutually exclusive quest branches separately and distinguish guaranteed story rewards from optional finds.
6. After any implementation, rerun the fresh `all` report and compare the affected rows before and after.

For live validation, recommend representative q10/q50/q90 saves or checkpoints. Record at encounter entry: stage/route, STR, DEX, HP, armor, weapon, relevant permanent finds, hits received, healing consumed, and completion time. Do not claim the calculation proves live Gothic difficulty.

## Verify implementation work

Do not edit files when the user only asks for analysis. When implementation is requested:

- preserve Win-1251 and nearby conventions for `.d` files;
- keep TheReef-owned weapon mechanics in `ReefMeleeWeapons.d` or `ReefRangedWeapons.d`, names in `ReefText.d`, and source order aligned with `Reef.src` and `config/item_sources.toml`;
- update named combat presets when their representative live weapon changes;
- run the deterministic Balancer suite:

```powershell
Tools\Balancer\.venv\Scripts\python.exe -m unittest discover -s Tools/Balancer/tests -v
```

- run focused DaedalusMock coverage appropriate to changed scripts;
- do not run GMBT or OutputUnits unless explicitly requested.

## Present the answer

Lead with the decision or finding, then provide:

1. current report evidence;
2. alignment or conflict with Obsidian intent;
3. interpretation and risk across q10/q50/q90;
4. recommended change or next measurement;
5. validation boundary and any tests run.

Clearly label repository facts, model-derived conclusions, design judgments, and live-playtest hypotheses. Include the report command and relevant inputs so the result can be reproduced.

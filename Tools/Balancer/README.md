# TheReef Balancer

Deterministic audit of permanent-stat items placed in an ASCII Gothic ZEN.

The tool reads direct `oCItem` VOBs and items listed in `oCMobContainer.contains`,
assigns each configured item to the nearest configured story anchor, and builds:

- an item-level pandas DataFrame with coordinates, boosts, nearest world
  waypoint, nearest anchor, sector, and chapter;
- a cumulative sector report for `rusher` (q25), `median` (q50), and
  `explorer` (q75).

The quantiles use an exact discrete distribution. There is no random sampling,
so the same world and config always produce the same report.

Install the tool into the active Python environment once:

```powershell
python -m pip install -e Tools/Balancer
```

Then run from the repository root:

```powershell
python Tools/Balancer/balance.py items
python Tools/Balancer/balance.py progression
python Tools/Balancer/balance.py all
```

The existing `Tools/TTS/.venv` already contains pandas, so it can also run the
tool without installing anything into the system Python:

```powershell
Tools\TTS\.venv\Scripts\python.exe Tools/Balancer/balance.py progression
```

Optional arguments:

```powershell
python Tools/Balancer/balance.py items --world path/to/WORLD.ZEN --config path/to/config.toml
python Tools/Balancer/balance.py items --csv tmp/balance-items.csv
python Tools/Balancer/balance.py progression --md tmp/balance-progression.md
python Tools/Balancer/balance.py all --markdown tmp/balance-report.md
```

`--markdown` (короткая форма `--md`) записывает выбранный отчёт в UTF-8
Markdown вместо вывода таблиц в консоль. Для режима `all` обе таблицы попадают
в один файл. Родительская директория создаётся автоматически. У координат и
дистанций в Markdown отбрасывается дробная часть для читаемости; CSV сохраняет
полную точность.

Extend `config/reefcoast.toml` to register more permanent items or to add and
reorder sectors and anchor waypoints. Item instance and waypoint matching is
case-insensitive. Missing configured anchors fail the run deliberately so a
renamed waypoint cannot silently move items to the wrong story sector.

`Signet_Ring` is counted as an available equipment boost, not as a consumed
permanent bonus. Its container position is used for geographical assignment.

Run deterministic tests:

```powershell
python -m unittest discover -s Tools/Balancer/tests -v
```

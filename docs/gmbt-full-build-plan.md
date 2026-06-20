# План перехода TheReef на полноценную GMBT-сборку

Дата: 2026-06-20

## Зачем это нужно

Сейчас TheReef работает как репозиторий-источник, который вручную подкладывается в установленную Gothic через junction/symlink. Это удобно для Spacer и быстрых правок, но плохо стыкуется с полноценной моделью GMBT: GMBT ожидает чистую установку игры и сам мерджит asset-директории проекта в `Gothic/_work/Data`, после чего компилирует, запускает тест или пакует `.mod`.

Текущие GMBT-настройки в проекте не нужно считать архитектурной базой. Они появились как локальный хак для отдельной сборки OutputUnits и сейчас обходят нормальный GMBT-пайплайн.

## Что подразумевает официальный GMBT-пайплайн

По официальному README `Szmyk/gmbt`:

- GMBT задуман как build system, который автоматизирует ручные шаги Gothic-моддинга: мердж ассетов, компиляцию текстур/мешей/анимаций, reparse скриптов, обновление диалоговых субтитров, запуск игры и упаковку `.mod`.
- Авторы рекомендуют чистую установку Gothic/Gothic 2 без модов и texture packs.
- После перехода на GMBT установленную копию игры предполагается запускать через GMBT; Spacer можно использовать, но после full test/compile, потому что Spacer нужны уже собранные `GOTHIC.DAT`, `CAMERA.DAT` и прочие результаты.
- В конфиге `modFiles.assets` перечисляются директории-источники. Каждая такая директория должна иметь структуру как `_work/Data`: например `Anims`, `Meshes`, `Scripts`, `Textures`, `Worlds`.
- Пример авторов делит ассеты на слои: `mdk`, `mdk-overrides`, `thirdparty`, `mod`. Идея такая: оригинальная база отдельно, переопределения оригинала отдельно, новые модовые ассеты отдельно.
- Относительные пути в `.gmbt.yml` считаются нормой, чтобы новый участник мог получить рабочую сборку из Git без ручной настройки абсолютных путей.
- Для быстрых итераций предусмотрен `--merge=scripts` или `--merge=scripts,worlds`; полный режим `-F` собирает и конвертирует все.

Источники:

- https://github.com/Szmyk/gmbt
- https://github.com/PhoenixTales/gothic-devkit

## Что сейчас есть в TheReef

Текущая схема в `.vscode/tasks.json`:

- `Link Gothic Data (PS)` создает junction в Steam-установку Gothic:
  - весь `Scripts` указывает на `Gothic/_work/data/Scripts` в репозитории;
  - `Meshes/TheReef`, `Textures/TheReef`, `Worlds/TheReef`, `Anims/TheReef` указывают на соответствующие папки в репозитории.
- `copy-ini` вручную копирует `TheReef.ini` в `Gothic/system`.
- `copy-gmbt-config` копирует `Gothic/_work/data/gmbt.yml` в установленную Gothic.
- `fake-src-for-gmbt` копирует `Reef.src` в `Gothic.src`, чтобы GMBT/игровая обвязка увидела ожидаемое имя.
- `build-OU` запускает `gmbt test --merge=scripts --noreparse --world=WORLD.ZEN --config=gmbt.yml` из установленной `Gothic/_work/DATA`.

Текущий `Gothic/_work/data/gmbt.yml`:

- лежит внутри дерева, которое само выглядит как `_work/Data`;
- имеет `modFiles.assets: []`;
- полагается на то, что данные уже подложены в установленную Gothic через junction;
- исключает `_work\Data\*` из `modVdf`;
- больше похож на конфиг для локального OU-хака, чем на полноценный GMBT-проект.

## Где конфликт

Главный конфликт: GMBT должен писать результаты мерджа в установленную `Gothic/_work/Data`, а текущие junction делают часть этой директории прямой ссылкой обратно в репозиторий.

Это опасно по нескольким причинам:

- Если GMBT начнет мерджить `Scripts`, он будет писать в `Gothic/_work/Data/Scripts`, но этот путь сейчас может быть junction на `Gothic/_work/data/Scripts` внутри репозитория.
- Build output и source tree начинают совпадать. Это повышает риск загрязнить репозиторий результатами компиляции, временными файлами или чужими merged assets.
- `--merge=all` или full build может попытаться обновить те же деревья, которые сейчас служат source of truth.
- Подключение GMDK прямыми ссылками внутрь установленной `_work/Data` усилит проблему: станет непонятно, где источник, где build output, а где ванильная база.
- Схема с `fake-src-for-gmbt` маскирует несовпадение текущей структуры скриптов с тем, что ожидает стандартный Gothic/GMBT pipeline.

Вывод: для полноценной GMBT-сборки надо разорвать связь "установленная Gothic `_work/Data` ссылается на repo source". В установленной Gothic должен быть build output, а не исходники проекта. Подтвержденный Spacer workflow позволяет обойтись без junction внутри `_work/Data`: один project-root junction размещает все редактируемые asset layers под `Gothic/_work/TheReef`.

## Целевая модель

Целевая модель:

```text
TheReef/
  Gothic/
    .gmbt.yml
    assets/
      mdk/
        Anims/
        Meshes/
        Worlds/
      mdk-overrides/
        ...
      thirdparty/
        Scripts/Content/Ikarus/
        Scripts/Content/LeGo/
      mod/
        Anims/TheReef/
        Meshes/TheReef/
        Scripts/
        Textures/TheReef/
        Worlds/TheReef/
    External/
      gothic-devkit/
  Tools/
  Obsidian/
  docs/
```

GMBT config then lists asset layers in deterministic order:

```yaml
projectName: TheReef
minimalVersion: v0.22
gothicRoot: ..\..

modFiles:
  assets:
    - assets\mdk
    - assets\mdk-overrides
    - assets\thirdparty
    - assets\mod
  defaultWorld: REEFINTRO.ZEN

modVdf:
  output: ..\..\Data\ModVDF\TheReef.mod
  comment: The Reef
  exclude:
    - _work\Data\*\_compiled\*
```

Пример выше концептуальный. Точный `gothicRoot` зависит от выбранного расположения проекта.

## Где должен лежать репозиторий

Есть два практичных варианта.

Вариант A, ближе к философии GMBT: репозиторий расположен внутри установленной игры:

```text
C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\TheReef
```

Тогда `.gmbt.yml` в корне проекта может использовать:

```yaml
gothicRoot: ..\..
```

Это соответствует примеру авторов GMBT. Минус: репозиторий живет внутри `Program Files`, что может быть неудобно из-за прав доступа и инструментов.

Вариант B, рекомендуемый для текущего проекта: репозиторий остается в `C:\Users\Figishe\Projects\TheReef`, а установленная Gothic получает один junction только на Gothic-поддерево репозитория:

```text
C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\TheReef
  -> C:\Users\Figishe\Projects\TheReef\Gothic
```

Тогда GMBT запускается из установленного `Gothic/_work/TheReef`, но исходники физически остаются в удобном месте. Junction универсально покрывает `mdk`, `mdk-overrides`, `thirdparty`, `mod`, GMDK и редактирование ZEN. При этом `Tools`, `Obsidian`, `docs` и прочие части основного репозитория не появляются внутри установленной Gothic.

`.gmbt.yml` должен лежать в `TheReef/Gothic`, то есть в корне target junction. Все пути, необходимые GMBT, должны находиться внутри этого поддерева, потому что переход `..` из junction-пути ведет по родителям установленной Gothic, а не по родителям физического target.

Критичное правило: GMBT и Spacer запускаются только из junction-пути установленной Gothic. Запуск того же конфига из физического `C:\Users\Figishe\Projects\TheReef\Gothic` даст другой смысл относительному `gothicRoot: ..\..` и другой process working directory.

Вариант C, минимальный переход: `.gmbt.yml` в корне репозитория содержит абсолютный `gothicRoot`. Это проще всего для одного рабочего места, но хуже для переносимости.

Рекомендуемый путь: вариант B как постоянная схема. Он сохраняет официальный GMBT layout с точки зрения ZenGin, но не требует переносить весь Git-репозиторий под `Program Files`.

## Как подключать GMDK/gothic-devkit

`PhoenixTales/gothic-devkit` удобно подключить как submodule внутри Gothic project root:

```text
Gothic/External/gothic-devkit
```

Не стоит добавлять весь `Gothic/External/gothic-devkit/gothic/_work/data` в `modFiles.assets`. Там есть не только нужные `ASC_MOBSI`, но и широкая ванильная база: `Scripts`, `Meshes`, `Worlds`, `Textures`, `Anims`. Для TheReef это риск конфликтов с Unified Snowball scripts и текущей вычищенной структурой NPC/диалогов/квестов.

Вместо этого нужен curated `assets/mdk`:

- класть туда только те ванильные исходники, которые реально нужны сборке;
- начать с `Anims/ASC_MOBSI` и соседних `.MDS/.MMS/.ASC`, если GMBT/ZenGin требуют их при компиляции новых мобси-анимаций;
- не редактировать файлы внутри `Gothic/External/gothic-devkit`;
- модифицированные версии ванильных файлов класть в `assets/mdk-overrides`;
- новые файлы TheReef класть в `assets/mod`.

Для наполнения `assets/mdk` есть два варианта:

- generated copy: скрипт копирует выбранные файлы из `Gothic/External/gothic-devkit/gothic/_work/data` в `Gothic/assets/mdk`; директория `Gothic/assets/mdk` может быть gitignored, если файлы GMDK не должны попадать в репозиторий;
- internal junctions: `Gothic/assets/mdk/Anims/ASC_MOBSI` указывает на `Gothic/External/gothic-devkit/gothic/_work/data/Anims/ASC_MOBSI`.

Предпочтение: generated copy или curated committed subset. Junction допустим только внутри source asset tree, не в установленную `_work/Data`.

## Spacer и редактирование ZEN

Команда `gmbt spacer` не выполняет merge или compile перед каждым запуском. Она проверяет, что GMBT-проект уже установлен посредством full test/compile, и запускает Spacer с параметрами проекта, включая `-vdfs:physicalfirst`. Поэтому базовый цикл выглядит так:

```text
первичная установка или изменение asset-конфига
  -> gmbt test -F
  -> gmbt spacer

изменение только скриптов
  -> gmbt compile --merge=scripts
  -> gmbt spacer

изменение meshes/anims или состава GMDK
  -> gmbt compile с merge всех нужных assets
  -> gmbt spacer
```

После merge исходные ассеты остаются в обычной структуре `_work/Data`, а `_compiled` содержит результат компиляции. В Spacer visual выбирается по привычному source-пути, например `Meshes/Mobs/Nature/TREE_*.3DS`; вручную искать соответствующий `.MRM` в `Meshes/_compiled` не нужно. Чтобы ванильные visual были доступны в браузере Spacer, GMDK-слой должен предоставлять нужное дерево `Meshes`, а не только `Anims/ASC_MOBSI`.

### Как это решено в публичном GMBT

Исходники GMBT показывают неочевидную, но логичную схему работы с относительными путями Spacer:

- официальный layout хранит репозиторий в `Gothic/_work/<Project>` и перечисляет `mdk`, `thirdparty`, `mod` как отдельные source layers;
- после чтения `.gmbt.yml` `Program.cs` меняет current working directory на каталог конфига, то есть на корень проекта;
- `Spacer.cs` запускает `Spacer.exe`, но не задает ему отдельный `WorkingDirectory`, поэтому Spacer наследует корень проекта;
- для сравнения, обычный запуск Gothic в `Gothic.cs` явно задает `WorkingDirectory` равным `Gothic/System`;
- следовательно, относительный Save из Spacer направляется в `assets/mod/Worlds/...` прямо внутри project root, без обратного копирования из `_work/Data`;
- `Merge` затем рекурсивно копирует source layers в установленную `_work/Data` через `File.Copy(..., overwrite: true)` для игры, компиляции и упаковки.

Это не сформулировано явно в README, но подтверждено кодом и двумя практическими тестами. При внешнем working directory Spacer разрешил относительный Save именно относительно него, но zFILE вернул `ENOENT`, потому что путь находился вне корня Gothic. При working directory внутри `Gothic/_work` тот же относительный Save успешно создал ZEN.

Следовательно, для Spacer важны оба условия:

- process working directory должен быть корнем project source layer;
- этот project root должен физически или логически находиться внутри корня Gothic, как в официальном layout `Gothic/_work/<Project>`.

Это объясняет, почему авторы требуют клонировать проект именно в `_work/<Project>`, а не в произвольную внешнюю директорию.

Конфликт source/build решается самим layout:

```text
Gothic/_work/TheReef/assets/mod/Worlds/TheReef/*.ZEN  # редактируемый source
Gothic/_work/Data/Worlds/TheReef/*.ZEN         # merged build workspace
```

В таком режиме junction `Gothic/_work/Data/Worlds/TheReef -> repo` не нужен. Spacer сохраняет source относительно project root, а GMBT односторонне мерджит его в build workspace.

Для текущего расположения TheReef подходит один junction на весь project root:

```text
C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\TheReef
  -> C:\Users\Figishe\Projects\TheReef\Gothic
```

GMBT и Spacer надо запускать из junction-пути `Gothic/_work/TheReef`, а не из физического `C:/Users/.../TheReef`. Тогда inherited working directory остается внутри Gothic с точки зрения zFILE, но запись через junction попадает в внешний Git-репозиторий.

Исходники, подтверждающие поведение:

- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Merge.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Spacer.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Program.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Gothic.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Install.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Build.cs
- https://github.com/Szmyk/gmbt-example-mod/blob/master/G1/.gmbt.yml

С ZEN есть обратное направление данных: Spacer сохраняет по относительному пути, тогда как source of truth должен находиться в репозитории. Проверка подтвердила, что относительный путь считается от process working directory, а zFILE разрешает Save, когда этот directory находится внутри `Gothic/_work`. Поэтому штатный GMBT-layout работает, когда project root доступен как `Gothic/_work/<Project>` — физически либо через junction.

Основное решение — запускать Spacer из `Gothic/_work/TheReef` и сохранять в source layer:

```text
assets/mod/Worlds/TheReef/REEFCOAST_UC.ZEN
```

Один project-root junction покрывает все категории ассетов и одновременно сохраняет разделение:

```text
Gothic/_work/TheReef/assets/mod/...  # source через junction в repo/Gothic
Gothic/_work/Data/...                # физический build output GMBT
```

Старые junction для `Data/Scripts`, `Data/Worlds/TheReef`, `Data/Meshes/TheReef`, `Data/Anims/TheReef` и `Data/Textures/TheReef` после миграции не нужны и должны быть удалены. GMBT получает source только через `modFiles.assets`, а Spacer сохраняет ZEN через project-root working directory.

## План миграции

### Этап 1. Зафиксировать legacy-режим

- Переименовать текущие VS Code задачи так, чтобы было видно, что они legacy/local:
  - `Link Gothic Data (PS)` -> `legacy-link-gothic-data`;
  - `build-OU` -> `legacy-build-ou-with-gmbt-hack`.
- В README явно написать, что текущий GMBT flow собирает только OutputUnits и не является полноценной сборкой.
- Не добавлять новые GMDK-ссылки в установленную `Gothic/_work/Data`.

### Этап 2. Выбрать рабочее расположение GMBT-проекта

- Использовать вариант B: один junction из установленной `Gothic/_work/TheReef` на `repo/Gothic`.
- Поместить `.gmbt.yml` и все asset layers внутрь `repo/Gothic`.
- Убедиться, что установленная `Gothic/_work/Data` больше не содержит junction на репозиторий.

### Этап 3. Развести source assets и build output

- Создать структуру `Gothic/assets/mdk`, `Gothic/assets/mdk-overrides`, `Gothic/assets/thirdparty`, `Gothic/assets/mod`.
- Перенести текущие модовые данные из `Gothic/_work/data` в `Gothic/assets/mod` или временно подключить `Gothic/_work/data` как asset layer.
- Удалить локальные `_compiled` из source asset tree и держать их только в установленной Gothic как результат сборки.
- Решить судьбу `Gothic/_work/data/Scripts/Content/Reef.src`: либо переименовать/дублировать в ожидаемый `Gothic.src` внутри `Gothic/assets/mod`, либо использовать GMBT hook для генерации, но лучше убрать `fake-src-for-gmbt`.

### Этап 4. Подключить GMDK как источник

- Добавить `Gothic/External/gothic-devkit` submodule, чтобы он был доступен через project-root junction.
- Создать скрипт `Tools/setup-gmbt-assets.ps1`, который наполняет `Gothic/assets/mdk` только нужными GMDK-исходниками.
- Начальный набор: `Anims/ASC_MOBSI` и связанные файлы, которые нужны для компиляции мобси-анимаций.
- Проверить, что `Gothic/assets/mdk` не содержит ванильные `Scripts`, если они не нужны напрямую.

### Этап 5. Написать нормальный `.gmbt.yml`

- Перенести GMBT config в `Gothic/.gmbt.yml`, который через junction виден как `Gothic/_work/TheReef/.gmbt.yml` в установленной игре.
- Заполнить `modFiles.assets` слоями.
- Перенести копирование `TheReef.ini` в `install`, если GMBT корректно покрывает этот кейс.
- Добавить `gothicIniOverrides` для dev-friendly настроек, например отключение логотипов.
- Добавить `predefined` команды для частых миров:
  - `intro`: `--world=REEFINTRO.ZEN`;
  - `coast`: `--world=REEFCOAST.ZEN`;
  - `scripts`: `--merge=scripts`.

### Этап 6. Заменить VS Code tasks

- Новые задачи должны запускать GMBT только из junction-пути установленной `Gothic/_work/TheReef`.
- Минимальный набор:
  - `gmbt-quick-test-scripts`: `gmbt test --merge=scripts --windowed --noaudio`;
  - `gmbt-quick-test-world`: `gmbt test --merge=scripts,worlds --windowed --noaudio`;
  - `gmbt-full-test`: `gmbt test -F --windowed`;
  - `gmbt-build-mod`: `gmbt build`;
  - `gmbt-spacer`: `gmbt spacer`.
- Legacy symlink tasks оставить временно, но убрать их из default build.
- Заменить `Link Gothic Data (PS)` одной setup-задачей, создающей и валидирующей junction `installed Gothic/_work/TheReef -> repo/Gothic`.
- Не создавать junction внутри `installed Gothic/_work/Data`.

### Этап 7. Проверить переход

- Начать с чистой установленной Gothic.
- Перед первым GMBT запуском проверить, что ни один asset-каталог внутри `Gothic/_work/Data` не является junction на source tree.
- Проверить, что `Gothic/_work/TheReef` является junction именно на ожидаемый `repo/Gothic`.
- Запустить `gmbt spacer` из junction-пути и подтвердить Save в `assets/mod/Worlds/TheReef`.
- Запустить быстрый сценарий только для скриптов.
- Проверить, что GMBT пишет merged output в установленную `_work/Data`, а исходники в репозитории не меняются.
- Затем проверить full test, чтобы GMBT собрал ассеты и OutputUnits.
- Только после этого запускать build `.mod`.

## Открытые вопросы

- Нужно ли хранить curated GMDK subset в Git или генерировать из submodule при setup?
- Должен ли `Gothic/assets/mod/Scripts/Content` иметь canonical `Gothic.src`, или лучше сохранить `Reef.src` и автоматизировать копию?
- Насколько болезненно переносить текущий `Gothic/_work/data` в `Gothic/assets/mod` прямо сейчас?
- Какие именно файлы из GMDK нужны для `ASC_MOBSI`: только папка `ASC_MOBSI` или еще общие skeleton/MDS зависимости?
- Нужно ли сохранять legacy Spacer workflow параллельно, или после full GMBT test Spacer должен запускаться только через `gmbt spacer`?

## Короткий вывод

Единственная постоянная ссылка должна быть на корень Gothic-проекта: `installed Gothic/_work/TheReef -> repo/Gothic`. Она универсально покрывает GMBT asset layers и относительный Save ZEN из Spacer, не выставляя в Gothic остальную часть репозитория. Установленная `_work/Data` остается физическим build output без junction. GMDK подключается внутри `repo/Gothic` и подается через curated `assets/mdk`, а модовые файлы TheReef хранятся в `assets/mod`. Текущий OU-хак стоит сохранить как legacy до тех пор, пока новая GMBT-схема не соберет скрипты, ассеты, OutputUnits и `.mod` без ручного подкладывания файлов.

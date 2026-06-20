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

Вывод: для полноценной GMBT-сборки надо разорвать общую связь "установленная Gothic `_work/Data` ссылается на repo source". В установленной Gothic должен быть build output, а не исходники проекта. Возможное исключение — управляемый junction `Worlds/TheReef` на время работы в Spacer; перед full merge/build его надо снимать.

## Целевая модель

Целевая модель:

```text
TheReef/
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

Вариант B, мягче для текущего проекта: репозиторий остается в `C:\Users\Figishe\Projects\TheReef`, а в `Gothic/_work` создается один junction на корень проекта:

```text
Gothic/_work/TheReef -> C:\Users\Figishe\Projects\TheReef
```

Тогда GMBT запускается из `Gothic/_work/TheReef`, но исходники физически остаются в удобном месте. Это все еще symlink, но один, вне `_work/Data`, и он не смешивает source tree с build output.

Вариант C, минимальный переход: `.gmbt.yml` в корне репозитория содержит абсолютный `gothicRoot`. Это проще всего для одного рабочего места, но хуже для переносимости.

Рекомендуемый путь: вариант B на переходный период, затем при желании вариант A.

## Как подключать GMDK/gothic-devkit

`PhoenixTales/gothic-devkit` удобно подключить как submodule:

```text
External/gothic-devkit
```

Не стоит добавлять весь `External/gothic-devkit/gothic/_work/data` в `modFiles.assets`. Там есть не только нужные `ASC_MOBSI`, но и широкая ванильная база: `Scripts`, `Meshes`, `Worlds`, `Textures`, `Anims`. Для TheReef это риск конфликтов с Unified Snowball scripts и текущей вычищенной структурой NPC/диалогов/квестов.

Вместо этого нужен curated `assets/mdk`:

- класть туда только те ванильные исходники, которые реально нужны сборке;
- начать с `Anims/ASC_MOBSI` и соседних `.MDS/.MMS/.ASC`, если GMBT/ZenGin требуют их при компиляции новых мобси-анимаций;
- не редактировать файлы внутри `External/gothic-devkit`;
- модифицированные версии ванильных файлов класть в `assets/mdk-overrides`;
- новые файлы TheReef класть в `assets/mod`.

Для наполнения `assets/mdk` есть два варианта:

- generated copy: скрипт копирует выбранные файлы из `External/gothic-devkit/gothic/_work/data` в `assets/mdk`; директория `assets/mdk` может быть gitignored, если файлы GMDK не должны попадать в репозиторий;
- internal junctions: `assets/mdk/Anims/ASC_MOBSI` указывает на `External/gothic-devkit/gothic/_work/data/Anims/ASC_MOBSI`.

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

### Как это, вероятно, решено в публичном GMBT

Исходники GMBT показывают неочевидную, но логичную схему работы с относительными путями Spacer:

- официальный layout хранит репозиторий в `Gothic/_work/<Project>` и перечисляет `mdk`, `thirdparty`, `mod` как отдельные source layers;
- после чтения `.gmbt.yml` `Program.cs` меняет current working directory на каталог конфига, то есть на корень проекта;
- `Spacer.cs` запускает `Spacer.exe`, но не задает ему отдельный `WorkingDirectory`, поэтому Spacer наследует корень проекта;
- для сравнения, обычный запуск Gothic в `Gothic.cs` явно задает `WorkingDirectory` равным `Gothic/System`;
- следовательно, относительный Save из Spacer потенциально может быть направлен в `mod/Worlds/...` прямо внутри репозитория, без обратного копирования из `_work/Data`;
- `Merge` затем рекурсивно копирует source layers в установленную `_work/Data` через `File.Copy(..., overwrite: true)` для игры, компиляции и упаковки.

Это вывод из кода, а не прямо сформулированная инструкция README. Его надо проверить именно при запуске через `gmbt spacer`: прямой запуск `Spacer.exe` имеет другой working directory и не проверяет эту схему. Проверка должна сохранить тестовый мир по относительному пути `mod/Worlds/TheReef/TEST.ZEN` и подтвердить, что файл появился внутри project root.

Если проверка подтвердится, конфликт source/build решается самим layout:

```text
Gothic/_work/TheReef/mod/Worlds/TheReef/*.ZEN  # редактируемый source
Gothic/_work/Data/Worlds/TheReef/*.ZEN         # merged build workspace
```

В таком режиме junction `Gothic/_work/Data/Worlds/TheReef -> repo` не нужен. Spacer сохраняет source относительно project root, а GMBT односторонне мерджит его в build workspace.

Исходники, подтверждающие поведение:

- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Merge.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Spacer.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Program.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Gothic.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Install.cs
- https://github.com/Szmyk/gmbt/blob/master/src/gmbt/src/Build.cs
- https://github.com/Szmyk/gmbt-example-mod/blob/master/G1/.gmbt.yml

С ZEN есть обратное направление данных: Spacer сохраняет по относительному пути, тогда как source of truth должен находиться в репозитории. Проверка при прямом запуске Gothic 1 Spacer подтвердила, что произвольный абсолютный Save вне директории Gothic не работает. Однако это не опровергает GMBT-layout: `gmbt spacer` запускает редактор с project root в качестве унаследованного current working directory.

Первым решением надо проверить штатный относительный Save в source layer:

```text
mod/Worlds/TheReef/REEFCOAST_UC.ZEN
```

Если используемая версия Spacer все равно перенаправляет этот путь в `_work/Data`, запасное решение — сохранить текущий точечный junction:

```text
installed Gothic/_work/Data/Worlds/TheReef
  -> junction на repo source Worlds/TheReef
```

Так Save из Spacer пишет по ожидаемому относительному пути, но фактически сразу обновляет ZEN в репозитории. Этот junction является fallback authoring-исключением и не должен превращаться обратно в общую систему ссылок для `Scripts`, `Meshes`, `Anims` и `Textures`.

Junction `Worlds/TheReef` конфликтует с командами GMBT, которые переустанавливают проект или мерджат worlds/all. Особенно опасен `gmbt build`: он всегда выполняет install-подготовку, которая может удалить всю `_work/Data`. Если оставить junction активным, GMBT может писать через target обратно в source tree, попытаться заменить ссылку или затронуть ее при очистке рабочего дерева. Поэтому нужны два явных режима:

- **Authoring mode:** junction `Worlds/TheReef` включен; разрешены `gmbt spacer` и быстрые операции, которые гарантированно не переустанавливают проект и не мерджат worlds.
- **Build mode:** junction предварительно снят без удаления target в репозитории; GMBT получает обычную физическую `_work/Data/Worlds/TheReef`, выполняет full test/build, после чего authoring junction можно восстановить. Этот режим обязателен для `gmbt build`, первого full test, `--reinstall` и любого merge `worlds`/`all`.

Для переключения нужен один идемпотентный PowerShell-скрипт, например `Tools/set-gmbt-world-mode.ps1`:

```powershell
Tools/set-gmbt-world-mode.ps1 -Mode Authoring
Tools/set-gmbt-world-mode.ps1 -Mode Build
```

Скрипт обязан проверять, что удаляемый путь действительно является junction с ожидаемым target. Он не должен рекурсивно удалять содержимое source-директории. Задачи full test/build должны автоматически включать `Build` mode до запуска GMBT; отдельная Spacer-задача должна включать `Authoring` mode перед `gmbt spacer`.

Если переключатель окажется хрупким, более надежный запасной вариант — две установки Gothic: authoring-копия с junction для Spacer и чистая build-копия для GMBT. Для текущего проекта это избыточно, поэтому первым вариантом остается управляемый junction.

## План миграции

### Этап 1. Зафиксировать legacy-режим

- Переименовать текущие VS Code задачи так, чтобы было видно, что они legacy/local:
  - `Link Gothic Data (PS)` -> `legacy-link-gothic-data`;
  - `build-OU` -> `legacy-build-ou-with-gmbt-hack`.
- В README явно написать, что текущий GMBT flow собирает только OutputUnits и не является полноценной сборкой.
- Не добавлять новые GMDK-ссылки в установленную `Gothic/_work/Data`.

### Этап 2. Выбрать рабочее расположение GMBT-проекта

- Принять решение между вариантом A, B или C.
- Для переносимого командного workflow предпочесть вариант B: один junction из установленной `Gothic/_work/TheReef` на репозиторий.
- Убедиться, что установленная `Gothic/_work/Data` больше не содержит общих junction на репозиторий. Разрешенное исключение — `Worlds/TheReef` в явно включенном authoring mode.

### Этап 3. Развести source assets и build output

- Создать структуру `assets/mdk`, `assets/mdk-overrides`, `assets/thirdparty`, `assets/mod`.
- Перенести текущие модовые данные из `Gothic/_work/data` в `assets/mod` или временно подключить `Gothic/_work/data` как asset layer.
- Удалить локальные `_compiled` из source asset tree и держать их только в установленной Gothic как результат сборки.
- Решить судьбу `Gothic/_work/data/Scripts/Content/Reef.src`: либо переименовать/дублировать в ожидаемый `Gothic.src` внутри `assets/mod`, либо использовать GMBT hook для генерации, но лучше убрать `fake-src-for-gmbt`.

### Этап 4. Подключить GMDK как источник

- Добавить `External/gothic-devkit` submodule.
- Создать скрипт `Tools/setup-gmbt-assets.ps1`, который наполняет `assets/mdk` только нужными GMDK-исходниками.
- Начальный набор: `Anims/ASC_MOBSI` и связанные файлы, которые нужны для компиляции мобси-анимаций.
- Проверить, что `assets/mdk` не содержит ванильные `Scripts`, если они не нужны напрямую.

### Этап 5. Написать нормальный `.gmbt.yml`

- Перенести GMBT config в корень GMBT-проекта.
- Заполнить `modFiles.assets` слоями.
- Перенести копирование `TheReef.ini` в `install`, если GMBT корректно покрывает этот кейс.
- Добавить `gothicIniOverrides` для dev-friendly настроек, например отключение логотипов.
- Добавить `predefined` команды для частых миров:
  - `intro`: `--world=REEFINTRO.ZEN`;
  - `coast`: `--world=REEFCOAST.ZEN`;
  - `scripts`: `--merge=scripts`.

### Этап 6. Заменить VS Code tasks

- Новые задачи должны запускать GMBT из корня проекта или из junction-пути `Gothic/_work/TheReef`.
- Минимальный набор:
  - `gmbt-quick-test-scripts`: `gmbt test --merge=scripts --windowed --noaudio`;
  - `gmbt-quick-test-world`: `gmbt test --merge=scripts,worlds --windowed --noaudio`;
  - `gmbt-full-test`: `gmbt test -F --windowed`;
  - `gmbt-build-mod`: `gmbt build`;
  - `gmbt-spacer`: `gmbt spacer`.
- Legacy symlink tasks оставить временно, но убрать их из default build.
- Добавить задачи переключения `Worlds/TheReef`:
  - `gmbt-world-mode-authoring` перед `gmbt spacer`;
  - `gmbt-world-mode-build` перед full test/build и любым merge `worlds`/`all`.
- Проверить относительный Save в `mod/Worlds/...` именно через `gmbt spacer`. Прямой запуск Spacer для этой проверки нерепрезентативен из-за другого working directory.
- Считать authoring junction постоянной частью workflow только если Save через `gmbt spacer` не попадает в project source layer.

### Этап 7. Проверить переход

- Начать с чистой установленной Gothic.
- Перед первым GMBT запуском проверить, что `Gothic/_work/Data/Scripts` не является junction.
- Перед full test/build проверить, что `Gothic/_work/Data/Worlds/TheReef` переведен в build mode и не является junction на source tree.
- Запустить быстрый сценарий только для скриптов.
- Проверить, что GMBT пишет merged output в установленную `_work/Data`, а исходники в репозитории не меняются.
- Затем проверить full test, чтобы GMBT собрал ассеты и OutputUnits.
- Только после этого запускать build `.mod`.

## Открытые вопросы

- Нужно ли хранить curated GMDK subset в Git или генерировать из submodule при setup?
- Должен ли `assets/mod/Scripts/Content` иметь canonical `Gothic.src`, или лучше сохранить `Reef.src` и автоматизировать копию?
- Насколько болезненно переносить текущий `Gothic/_work/data` в `assets/mod` прямо сейчас?
- Какие именно файлы из GMDK нужны для `ASC_MOBSI`: только папка `ASC_MOBSI` или еще общие skeleton/MDS зависимости?
- Нужно ли сохранять legacy Spacer workflow параллельно, или после full GMBT test Spacer должен запускаться только через `gmbt spacer`?
- Достаточно ли переключателя authoring/build для `Worlds/TheReef`, или отдельная чистая Gothic-копия для GMBT окажется надежнее?

## Короткий вывод

Не надо добавлять больше общих ссылок в установленную `Gothic/_work/Data`. Для GMBT эта папка должна быть результатом сборки. Точечный `Worlds/TheReef` можно сохранить для Spacer как управляемое authoring-исключение, которое снимается перед full merge/build. GMDK лучше подключить как submodule и подавать в GMBT через отдельный curated asset layer `assets/mdk`, а модовые файлы TheReef держать в `assets/mod`. Текущий OU-хак стоит сохранить как legacy до тех пор, пока новая GMBT-схема не соберет скрипты, ассеты, OutputUnits и `.mod` без ручного подкладывания файлов.

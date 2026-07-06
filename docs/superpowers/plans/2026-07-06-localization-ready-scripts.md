# TheReef Localization-Ready Scripts Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Подготовить TheReef к русской и польской локализациям с двумя небольшими текстовыми файлами, двумя корневыми SRC и отдельными комплектами OutputUnits, не создавая копии всего скриптового проекта.

**Architecture:** Весь общий код компилируется через `ReefCommon.src`. `ReefRU.src` и `ReefPL.src` сначала подключают соответствующий `ReefText_*.d`, затем общий manifest; для каждого языка получается отдельный полный Game DAT. Реплики живут в отдельных парах `OU_RU.CSL/BIN` и `OU_PL.CSL/BIN` с одинаковыми OutputUnit ID.

**Tech Stack:** Gothic 1 ZenGin/Daedalus, SRC/DAT, Spacer OutputUnits, GMBT, Unified Gothic 1 Classic Scripts, Windows-1251 для русского и Windows-1250 для польского.

---

## Принятые решения

### Один Game DAT на язык

Vanilla `.ini` предоставляет по одному значению для `game`, `fightai`, `menu`, `camera`, `music`, `soundeffects`, `particleseffects`, `visualeffects` и `outputunits`. Имя каждого DAT можно менять, но второй DAT той же категории подключить нельзя:

- [официальное описание `.ini` GMDK](https://mdk.gothicarchive.org/docs/mod/gothic_mod_ini.htm);
- [официальное описание компиляции SRC в DAT](https://mdk.gothicarchive.org/docs/mod/gothic_mod.htm);
- OpenGothic также читает одно значение `[FILES] GAME`: [gothic.cpp](https://github.com/Try/OpenGothic/blob/master/game/gothic.cpp#L194-L234).

Поэтому релиз содержит `REEFRU.DAT` и `REEFPL.DAT`. Это две сборки одних исходников, а не две копии source tree.

### SFX.dat не используется как хранилище текста

SFX загружается другим экземпляром parser/VM и имеет отдельную symbol table: [sounddefinitions.cpp](https://github.com/Try/OpenGothic/blob/master/game/game/definitions/sounddefinitions.cpp#L8-L18). Символ из SFX не разрешается при компиляции `ReefRU.src` или `ReefPL.src`.

В используемой проектом версии Ikarus поиск символов привязан к `ContentParserAddress`, а переключение parser удалено: [Ikarus.d](https://github.com/Lehona/Ikarus/blob/637e33725cf5951ceb8d7ffa28129e177e43989e/Ikarus.d#L517-L548).

### Общий код видит только один ReefText

Текущий `Reef.src` уже включает:

```text
THEREEF\ReefText.d
```

Его нельзя целиком подключить после `ReefText_RU.d` или `ReefText_PL.d`: возникнут повторные объявления. Нужен общий manifest без текстового файла.

Целевая схема:

```text
Gothic/_work/data/Scripts/Content/
  ReefCommon.src
  ReefRU.src
  ReefPL.src

  TheReef/
    ReefText_RU.d
    ReefText_PL.d

  Cutscene/
    OU_RU.CSL
    OU_RU.BIN
    OU_PL.CSL
    OU_PL.BIN
```

`ReefRU.src`:

```text
THEREEF\ReefText_RU.d
ReefCommon.src
```

`ReefPL.src`:

```text
THEREEF\ReefText_PL.d
ReefCommon.src
```

Оба текстовых файла обязаны объявлять одинаковые символы в одинаковом порядке:

```d
// ReefText_RU.d, CP1251
const string TXT_REEF_CHAPTER_1_NAME = "Акт 1";
const string TXT_REEF_NPC_BARON_NAME = "Барон";
```

```d
// ReefText_PL.d, CP1250
const string TXT_REEF_CHAPTER_1_NAME = "Akt 1";
const string TXT_REEF_NPC_BARON_NAME = "Baron";
```

Порядок работает для Daedalus: константы объявляются до файлов, которые их используют, и сами не зависят от других script symbols.

### OutputUnits хранятся отдельно

Локальный `OU.CSL` — текстовый `zCArchiverGeneric`. Внутри блока можно менять только `text=string:...`:

```text
[% zCCSBlock 0 988]
    blockName=string:DIA_BARON_HERBS_STILL_NEEDED_00_10
    numOfBlocks=int:1
    subBlock0=float:0
    [% zCCSAtomicBlock 0 989]
        [% oCMsgConversation:oCNpcMessage:zCEventMessage 0 990]
            subType=enum:0
            text=string:Черт... Дай мне посидеть спокойно.
            name=string:DIA_BARON_HERBS_STILL_NEEDED_00_10.WAV
```

Изменение длины `text=string` не меняет object count или структуру текстового архива. Нельзя переводить:

- `blockName`;
- `name`;
- WAV stem;
- номера объектов;
- `numOfBlocks` и `subBlock0`.

Runtime использует скомпилированный `OU.BIN`; редактирования одного CSL недостаточно. После перевода CSL надо сохранить/скомпилировать согласованный BIN. В Gothic 1 комплект называется `OU.BIN` + `OU.CSL`, не `OU.DAT`.

Польскую пару нельзя обновлять обычным `OU window -> Update` из общих `.d`: текущие `AI_Output` comments русские и перезапишут польский текст. Для перевода используется редактирование польского CSL и сохранение без Update.

### Vanilla-тексты остаются отдельной задачей build layer

Два root SRC выбирают только `ReefText_*.d`. Они не подменяют автоматически `Story/Text.d`, `Items/*.d`, `SVM.d` и другие vanilla-файлы.

Для сборки выбирается соответствующая unified-база:

- Russian Snowball unified;
- Polish unified;
- одна и та же upstream revision.

Новые файлы TheReef и изменения логики лежат в общем mod layer. Полную русскую копию измененного vanilla-файла нельзя класть поверх польской базы. Если vanilla-файл пришлось изменить, изменение либо выносится в новый TheReef helper, либо применяется одинаковым patch к обеим базам.

## Первичная инвентаризация

Эвристический скан модовых путей нашел:

| Область | OutputUnit text | Script literals |
|---|---:|---:|
| `Story/Missions` | 543 | 72 |
| `Story/Dialogues` | 83 | 11 |
| `Items/ReefItems.d` | 0 | 49 |
| `Story/NPC` | 0 | 13 |
| `TheReef/ReefText.d` | 0 | 7 |
| **Итого** | **626** | **152** |

626 реплик остаются в OutputUnits. Остальные пользовательские строки надо перенести в `ReefText_RU.d`/`ReefText_PL.d`.

Типичные места:

```d
name = "Барон";
description = "Я нашёл приказ о грузе.";
Info_AddChoice(info, "Что за книга? Дай посмотреть.", fn);
TEXT[0] = "Этот доспех я нашел в тайнике сквозного грота";
Doc_PrintLines(doc, 0, "Сквозной грот на мысе - идеальное укрытие...");
PrintScreen("Обучен удалению крыльев", -1, -1, "FONT_OLD_20_WHITE.TGA", 2);
```

Не переводятся identifiers, waypoints, routines, visuals, font names, OutputUnit ID и WAV stems.

## Task 1: Разделить source manifests

**Files:**
- Rename: `Gothic/_work/data/Scripts/Content/Reef.src` → `Gothic/_work/data/Scripts/Content/ReefCommon.src`
- Create: `Gothic/_work/data/Scripts/Content/ReefRU.src`
- Create: `Gothic/_work/data/Scripts/Content/ReefPL.src`
- Rename: `Gothic/_work/data/Scripts/Content/TheReef/ReefText.d` → `Gothic/_work/data/Scripts/Content/TheReef/ReefText_RU.d`
- Create: `Gothic/_work/data/Scripts/Content/TheReef/ReefText_PL.d`
- Create: `Tools/DaedalusMock/tests/integration/test_localization_manifests.py`

- [ ] **Step 1: Зафиксировать manifest contract**

Тест читает SRC как CP1251/ASCII и проверяет:

```python
assert ru_lines == ["THEREEF\\ReefText_RU.d", "ReefCommon.src"]
assert pl_lines == ["THEREEF\\ReefText_PL.d", "ReefCommon.src"]
assert "ReefText" not in common_text
```

- [ ] **Step 2: Запустить RED**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest `
  Tools\DaedalusMock\tests\integration\test_localization_manifests.py `
  -q -p no:cacheprovider
```

Expected: fail because locale manifests do not exist.

- [ ] **Step 3: Создать manifests**

Перенести все содержимое текущего `Reef.src`, кроме `THEREEF\ReefText.d`, в `ReefCommon.src`. Создать два двухстрочных root SRC, показанных выше.

- [ ] **Step 4: Создать одинаковую text symbol surface**

Скопировать текущие объявления в оба locale-файла. На первом этапе польские значения могут совпадать с русскими только для еще не переведенных строк, но файл должен быть CP1250-совместим; поэтому непереведенные кириллические значения блокируют польскую сборку и заменяются переводом до первого compile.

- [ ] **Step 5: Запустить GREEN**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest `
  Tools\DaedalusMock\tests\integration\test_localization_manifests.py `
  Tools\DaedalusMock\tests\integration\test_parse_thereef_mvp.py `
  -q -p no:cacheprovider
```

Expected: manifests pass; RU source parses without unresolved symbols. Конфигурацию `thereef_mvp.toml` временно направить на `ReefRU.src`, если она перечисляет root source явно.

- [ ] **Step 6: Commit**

```powershell
git add Gothic/_work/data/Scripts/Content Tools/DaedalusMock/tests/integration/test_localization_manifests.py
git commit -m "[codex] Split locale script manifests"
```

## Task 2: Централизовать недиалоговый текст

**Files:**
- Modify: `Gothic/_work/data/Scripts/Content/TheReef/ReefText_RU.d`
- Modify: `Gothic/_work/data/Scripts/Content/TheReef/ReefText_PL.d`
- Modify: `Gothic/_work/data/Scripts/Content/Story/NPC/*.d`
- Modify: `Gothic/_work/data/Scripts/Content/Story/Dialogues/*.d`
- Modify: `Gothic/_work/data/Scripts/Content/Story/Missions/MIS_*.d`
- Modify: `Gothic/_work/data/Scripts/Content/Items/ReefItems.d`
- Modify: `Tools/DaedalusMock/tests/integration/test_localization_manifests.py`

### Соглашение для предметов и документов

Константы предметов именуются от Daedalus instance:

- `<INSTANCE>_NAME` соответствует полю `name`;
- `<INSTANCE>_DESC` используется только для поля `description`, если оно не равно `name`;
- `<INSTANCE>_TEXT0` ... `<INSTANCE>_TEXT5` соответствуют элементам массива `TEXT`;
- `<INSTANCE>_HEADER`, `<INSTANCE>_BODY` описывают смысловые части односекционного документа;
- для нескольких секций используются `<INSTANCE>_HEADER1`, `<INSTANCE>_BODY1`, `<INSTANCE>_HEADER2`, `<INSTANCE>_BODY2` и так далее;
- несколько абзацев одной секции обозначаются `<INSTANCE>_BODY3_1`, `<INSTANCE>_BODY3_2`.

Не использовать `_DESC` как общее имя для `TEXT[0]`: явный суффикс сохраняет связь константы с полем скриптового класса.

В `ReefItems.d` переносятся естественные русские строки. Пути ресурсов, `scemeName`, пустые строки и языконезависимое декоративное содержимое остаются в исходном файле. `UseMagicFoliant` пока не локализуется: его текст не финальный.

Локализация `C_INFO.description`, включая совпадение выбора с первой репликой героя из OutputUnits, вынесена в отдельное решение. В рамках этой задачи диалоговые `description` не изменяются.

- [ ] **Step 1: Добавить проверку одинаковых declarations**

Прочитать RU как CP1251, PL как CP1250, извлечь из обоих файлов строки `const string <NAME> = ...;` и проверить:

```python
assert ru_constant_names == pl_constant_names
assert len(ru_constant_names) == len(set(ru_constant_names))
```

Сравнивать ordered lists, а не sets: symbol order должен совпадать.

- [ ] **Step 2: Добавить проверку прямых пользовательских literals**

Тест разрешает:

- определения внутри `ReefText_*.d`;
- `AI_Output(...); //source text`;
- технические пути, waypoints, routines, visuals, WAV и font names;
- явно перечисленные debug-only строки.

Остальные кириллические string literals в модовых файлах выводятся как `path:line` и проваливают тест.

- [ ] **Step 3: Перенести строки**

Использовать целые фразы и стабильные имена, соответствующие полям instance:

```d
const string NPC_Baron_NAME = "Барон";
const string RF_ARMOR_GROTTO_NAME = "Доспех из грота";
const string RF_ARMOR_GROTTO_DESC = "Этот доспех я нашел в тайнике сквозного грота";
const string Signet_Ring_TEXT0 = "Дорогой перстень с печатью.";
const string ItWrPirateDiary_HEADER1 = "День 1";
const string ItWrPirateDiary_BODY1 = "Сквозной грот на мысе - идеальное укрытие...";
```

Не собирать предложение из грамматических фрагментов. Польскому должен соответствовать один полный перевод той же фразы.

- [ ] **Step 4: Проверить оба файла**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest `
  Tools\DaedalusMock\tests\integration\test_localization_manifests.py `
  Tools\DaedalusMock\tests\integration\test_parse_thereef_mvp.py `
  -q -p no:cacheprovider
```

Expected: declaration order совпадает; прямых пользовательских literals вне разрешенных мест нет; RU parse проходит.

- [ ] **Step 5: Commit**

```powershell
git add Gothic/_work/data/Scripts/Content Tools/DaedalusMock/tests/integration/test_localization_manifests.py
git commit -m "[codex] Centralize localized script text"
```

## Task 3: Разделить OutputUnits

**Files:**
- Rename: `Gothic/_work/data/Scripts/Content/Cutscene/OU.CSL` → `Gothic/_work/data/Scripts/Content/Cutscene/OU_RU.CSL`
- Rename: `Gothic/_work/data/Scripts/Content/Cutscene/OU.BIN` → `Gothic/_work/data/Scripts/Content/Cutscene/OU_RU.BIN`
- Create: `Gothic/_work/data/Scripts/Content/Cutscene/OU_PL.CSL`
- Create: `Gothic/_work/data/Scripts/Content/Cutscene/OU_PL.BIN`
- Extend: `Tools/DaedalusMock/tests/integration/test_localization_manifests.py`

- [ ] **Step 1: Зафиксировать CSL invariants**

Read-only тест разбирает только:

```text
blockName=string:<ID>
text=string:<subtitle>
name=string:<ID>.WAV
```

И проверяет:

```python
assert ru_ids == pl_ids
assert len(ru_ids) == len(set(ru_ids))
assert all(wav == f"{block}.WAV" for block, wav in ru_wavs.items())
assert all(wav == f"{block}.WAV" for block, wav in pl_wavs.items())
```

- [ ] **Step 2: Проверить безопасный CSL → BIN workflow**

В отдельной копии, не в tracked files:

1. Скопировать `OU_RU.CSL` как `OU_TEST.CSL`.
2. Изменить текст одной хорошо известной реплики, не меняя ID/WAV.
3. Создать временный INI с `outputunits=Content\Cutscene\OU_TEST`.
4. Открыть Spacer OU window и выполнить `Save` без `Update`.
5. Убедиться, что создан `OU_TEST.BIN`.
6. Запустить игру с временным INI и проверить измененный subtitle и исходный WAV.

Acceptance criterion: измененный текст виден в игре, WAV проигрывается, повторное открытие CSL сохраняет все block IDs/counts. Если Spacer не загружает CSL без BIN, остановить Task 3 и отдельно проверить конвертацию через GothicSourcer/Redefix; не создавать tracked `OU_PL.BIN`, пока round trip не доказан.

- [ ] **Step 3: Создать польскую пару**

Скопировать RU CSL, перевести только `text=string`, затем сохранить польский BIN подтвержденным workflow. Не использовать OU `Update` для польской пары.

- [ ] **Step 4: Запустить invariants**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest `
  Tools\DaedalusMock\tests\integration\test_localization_manifests.py `
  -q -p no:cacheprovider
```

Expected: RU/PL block IDs и WAV stems идентичны; subtitles могут различаться.

- [ ] **Step 5: Commit**

```powershell
git add Gothic/_work/data/Scripts/Content/Cutscene Tools/DaedalusMock/tests/integration/test_localization_manifests.py
git commit -m "[codex] Add language-specific OutputUnits"
```

## Task 4: Добавить language INI и обновить локальный workflow

**Files:**
- Modify: `Gothic/system/TheReef.ini`
- Create: `Gothic/system/TheReef_PL.ini`
- Modify: `.vscode/tasks.json`
- Modify: `.agents/skills/missions-and-dialogues/scripts/build-ou.bat`
- Modify: `README.md`

- [ ] **Step 1: Сделать текущий INI русским target**

Сохранить имя `TheReef.ini` для текущего dev workflow:

```ini
game=Content\ReefRU
outputunits=Content\Cutscene\OU_RU
```

Создать `TheReef_PL.ini`:

```ini
game=Content\ReefPL
outputunits=Content\Cutscene\OU_PL
```

Остальные настройки должны совпадать с русским INI, кроме `Title`, locale VDF и language-specific fonts при их появлении.

- [ ] **Step 2: Обновить fake SRC**

Текущий `fake-src-for-gmbt` копирует `Reef.src` в `Gothic.src`. Для default RU workflow он должен копировать:

```powershell
Copy-Item -Path 'ReefRU.src' -Destination 'Gothic.src' -Force
```

То же изменение внести в `build-ou.bat`. Не добавлять автоматический польский OU Update.

- [ ] **Step 3: Добавить copy обоих INI**

`copy-ini` должен копировать `TheReef.ini` и `TheReef_PL.ini` в Gothic `System`, не запуская игру или GMBT.

- [ ] **Step 4: Документировать ручной build**

README фиксирует:

- RU DAT собирается из `ReefRU.src`;
- PL DAT собирается из `ReefPL.src`;
- RU/PL OutputUnits имеют одинаковые ID;
- польский CSL сохраняется без `Update`;
- агенты не запускают GMBT без явного запроса;
- перед явным GMBT-run проверяется Scripts junction до и после.

- [ ] **Step 5: Проверить конфиги**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest `
  Tools\DaedalusMock\tests\integration\test_localization_manifests.py `
  -q -p no:cacheprovider
git diff --check
```

Expected: INI указывают на существующие SRC/OU basenames; task/helper используют `ReefRU.src`; whitespace clean.

- [ ] **Step 6: Commit**

```powershell
git add Gothic/system .vscode/tasks.json .agents/skills/missions-and-dialogues/scripts/build-ou.bat README.md Tools/DaedalusMock/tests/integration/test_localization_manifests.py
git commit -m "[codex] Add Russian and Polish launch targets"
```

## Task 5: Подключить русскую и польскую vanilla-базы

**Files:**
- Follow: `docs/gmbt-full-build-plan.md`
- Create or modify: locale-specific GMBT asset configuration selected during that migration
- Extend: `Tools/DaedalusMock/tests/integration/test_localization_manifests.py`

- [ ] **Step 1: Зафиксировать upstream**

Выбрать один commit `VaanaCZ/gothic-1-classic-scripts` и использовать соответствующие unified Russian Snowball и Polish trees.

- [ ] **Step 2: Разделить файлы по ownership**

Классифицировать каждый файл из `ReefCommon.src`:

- unchanged vanilla;
- new TheReef file;
- modified vanilla.

Unchanged vanilla приходит из выбранной locale base. New TheReef file общий. Modified vanilla сначала проверяется на возможность вынести изменение в отдельный TheReef file.

- [ ] **Step 3: Проверить language-specific vanilla code**

Сравнить как минимум:

- `G_CanNotUse.d`;
- `G_CanNotCast.d`;
- `B_Functions.d`;
- `Story/Text.d`;
- `SVM.d`.

Polish unified scripts меняют порядок некоторых конкатенаций. Эти изменения остаются в польской vanilla base, а не копируются в `ReefText_PL.d`.

- [ ] **Step 4: Проверить symbol compatibility**

После ручной сборки RU/PL DAT сравнить symbol names/types/order. Если они различаются, переключение языка на существующем save не объявляется поддерживаемым до устранения расхождения.

- [ ] **Step 5: Ручной smoke test**

Пользователь вручную проверяет обе сборки:

- new game;
- NPC и item names;
- dialogue subtitles и соответствующую озвучку;
- dialogue choices;
- документы;
- quest journal;
- chapter screen;
- save/load внутри того же языка.

Агент не запускает GMBT или OutputUnits без отдельного явного запроса.

## Правила дальнейшей разработки

- Новый недиалоговый пользовательский текст сразу добавлять в оба `ReefText_*.d`.
- Имена и порядок констант в RU/PL файлах держать идентичными.
- В константу помещать целую фразу, а не русские грамматические фрагменты.
- Реплика переводится в locale CSL; OutputUnit ID и WAV stem остаются общими.
- При добавлении/удалении реплики синхронно менять RU и PL CSL.
- Не выполнять OU `Update` для польской пары из русских source-comments.
- Не класть русскую полную копию vanilla-файла в общий mod layer.
- Каждый релизный patch собирает RU и PL DAT из одного общего commit.

## Минимальный полезный результат

Tasks 1–4 достаточны для модового текста:

- один общий code manifest;
- два небольших `ReefText`;
- две пары OutputUnits;
- два DAT/INI target;
- без POT, gettext, staging tree и генератора.

Task 5 добавляет корректную локализацию неизмененных vanilla-текстов после перехода на layered GMBT layout.

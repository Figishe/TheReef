# TheReef Localization-Ready Scripts Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Подготовить TheReef к русской и польской локализациям так, чтобы переводчики работали с изолированным каталогом, изменения игрового кода не копировались вручную между языками, а локализованные `DAT`, OutputUnits и озвучка собирались автоматически.

**Architecture:** Общий Daedalus-код остается единственным исходным проектом. Русский `ReefText.d` становится централизованным источником новых строк мода, а диалоги продолжают использовать стабильные OutputUnit ID; gettext-каталог извлекает оба типа текста и хранит польские переводы отдельно. Языковая сборка создает временное дерево исходников нужной кодировки и компилирует полноценный Game DAT и OutputUnits для каждого языка.

**Tech Stack:** Gothic 1 ZenGin/Daedalus, GMBT, Spacer OutputUnits, Unified Gothic 1 Classic Scripts, Python 3, gettext PO/POT, Windows-1251 для русского, Windows-1250 для польского.

---

## Зафиксированные технические выводы

### Vanilla ZenGin выбирает один Game DAT

В `.ini` мода есть отдельные одиночные поля `game`, `fightai`, `menu`, `camera`, `music`, `soundeffects`, `particleseffects`, `visualeffects` и `outputunits`. Официальная документация GMDK описывает `game` как один файл, содержащий Content scripts, а `outputunits` — как одну пару `OU.BIN`/`OU.CSL`:

- [официальное описание `.ini` GMDK](https://mdk.gothicarchive.org/docs/mod/gothic_mod_ini.htm#L149-L172);
- [официальное описание компиляции `.src` в `.dat`](https://mdk.gothicarchive.org/docs/mod/gothic_mod.htm).

Имя не фиксировано: текущий `Gothic/system/TheReef.ini` уже использует `game=Content\Reef`, поэтому загружается `REEF.DAT`, а не `GOTHIC.DAT`. Фиксирована категория и количество подключаемых файлов: у Game Parser одно поле `game`, а не список.

Совместимая реимплементация OpenGothic подтверждает ту же модель:

- из `[FILES] GAME` читается одно значение `gameDatDef`, к нему добавляется `.DAT`: [gothic.cpp](https://github.com/Try/OpenGothic/blob/master/game/gothic.cpp#L194-L234);
- один входной DAT создает один `DaedalusScript` и один `DaedalusVm`: [gothic.cpp](https://github.com/Try/OpenGothic/blob/master/game/gothic.cpp#L717-L747).

Следствие: `ReefTexts.dat` нельзя штатно добавить к `Reef.dat` как второй Game DAT. Для каждого языка нужен отдельный полный результат компиляции, например `REEF_RU.DAT` и `REEF_PL.DAT`. Это дублирование build artifacts, но не исходников.

### SFX.dat не делит namespace с Reef.dat

`SFX.DAT` относится к другому экземпляру парсера. OpenGothic создает для него отдельный VM, читает из него только экземпляры `C_SFX`, после чего хранит готовые sound definitions отдельно: [sounddefinitions.cpp](https://github.com/Try/OpenGothic/blob/master/game/game/definitions/sounddefinitions.cpp#L8-L18).

Game scripts, напротив, работают со своим членом `GameScript::vm`: [gamescript.cpp](https://github.com/Try/OpenGothic/blob/master/game/game/gamescript.cpp#L90-L105). В используемой проектом версии Ikarus функции поиска символов также явно привязаны к `ContentParserAddress`, а старый механизм переключения parser удален: [Ikarus.d](https://github.com/Lehona/Ikarus/blob/637e33725cf5951ceb8d7ffa28129e177e43989e/Ikarus.d#L517-L548).

Практические последствия:

- `const string TXT_REEF_ACT1 = "Akt 1";` может физически находиться в `SFX.DAT`;
- при компиляции `Reef.src` имя `TXT_REEF_ACT1` все равно будет неизвестно, потому что SFX symbol table не участвует в Game Parser;
- одноименная декларация в `Reef.src` создаст второй независимый символ, а не ссылку на SFX;
- получить значение из SFX parser теоретически можно только собственным engine/Union/Ikarus bridge, который найдет другой `zCParser` и скопирует строки во время выполнения;
- такой bridge добавляет память-зависимый runtime-код, не помогает compile-time `const string`, усложняет сохранения и не поддерживается OpenGothic.

Вывод: SFX-хак технически несостоятелен как простой общий namespace и не должен быть основой локализации.

### OutputUnits можно локализовать отдельно

Локальная проверка `Gothic/_work/data/Scripts/Content/Cutscene/OU.BIN` и `OU.CSL` показала, что оба файла содержат:

- стабильный OutputUnit ID, например `DIA_BARON_HERBS_STILL_NEEDED_00_10`;
- соответствующий текст `Черт... Дай мне посидеть спокойно.`.

`OU.BIN` — `zCArchiverBinSafe`, `OU.CSL` — текстовый `zCArchiverGeneric`. Простая побайтовая замена безопасна только при той же длине; строки переменной длины требуют корректной сериализации архива. Поэтому основной путь — не hex patch, а генерация локализованных `AI_Output`-комментариев во временном дереве и штатная пересборка OutputUnits. Прямой read/modify/write через ZenKit допустим только после отдельного round-trip прототипа.

OutputUnit ID и имя WAV не переводятся. Русский и польский voice pack используют одинаковые stems, поэтому код и привязки озвучки остаются общими.

### Кодировки являются частью build target

Unified Gothic 1 Classic Scripts предоставляют отдельные русскую и польскую unified-ветки. Проект явно указывает Windows-1251 для русского и Windows-1250 для польского, а также предупреждает об ошибке Spacer, обрезающей расширенные символы в конце OutputUnit: [gothic-1-classic-scripts README](https://github.com/VaanaCZ/gothic-1-classic-scripts#encoding).

Каталоги перевода должны храниться в UTF-8. Только сгенерированные `.d` и OutputUnits получают целевую кодировку.

## Рассмотренные архитектуры

### 1. Полная копия исходников на язык

Плюс: совместимо со всеми старыми инструментами.

Минусы: каждый патч требует merge между русским и польским деревом; локализатор вынужден работать с кодом; быстро появляется расхождение логики. Подход отклонен.

### 2. Строки в SFX.dat или другом системном DAT

Плюс: отдельный бинарный файл выглядит как независимый language pack.

Минусы: отдельные parser/VM и symbol tables; Game Parser не разрешает такие символы; нужен низкоуровневый runtime bridge. Подход отклонен.

### 3. Общий source tree, каталог перевода и полная сборка на язык

Плюсы:

- перевод изолирован от кода;
- патчи к логике вносятся один раз;
- любой язык пересобирается из общей ревизии;
- vanilla-тексты можно получать из соответствующей unified-базы;
- OutputUnit и WAV IDs остаются стабильными;
- сохраняется совместимость с vanilla engine.

Минус: `REEF_RU.DAT` и `REEF_PL.DAT` все равно являются отдельными полными файлами. Это приемлемое дублирование релизных артефактов.

Это целевая архитектура.

## Первичная инвентаризация русского текста

Эвристический скан модовых путей нашел 778 строк-кандидатов:

| Область | OutputUnit text | Script literals |
|---|---:|---:|
| `Story/Missions` | 543 | 72 |
| `Story/Dialogues` | 83 | 11 |
| `Items/ReefItems.d` | 0 | 49 |
| `Story/NPC` | 0 | 13 |
| `TheReef/ReefText.d` | 0 | 7 |

Это не финальное число переводимых сообщений: в выборку попадают повторения, тестовые строки и служебный текст, а quest journal пока используется не во всех миссиях.

Характерные категории:

```d
// Gothic/_work/data/Scripts/Content/TheReef/ReefText.d
const string Act1_Name = "Акт 1";
const string MOBNAME_CORPSE_SAILOR = "Тело матроса";

// Story/NPC/NPC_Baron.d
name = "Барон";

// Story/Dialogues/DIA_Baron.d
description = "Я нашёл приказ о грузе.";
AI_Output(self, other, "DIA_BARON_HERBS_STILL_NEEDED_00_10");
// Черт... Дай мне посидеть спокойно.

// Story/Missions/MIS_Ascent.d
Info_AddChoice(
    DIA_Rigger_AscentFoliantFound,
    "Что за книга? Дай посмотреть.",
    DIA_Rigger_AscentFoliantGive_Info
);

// Items/ReefItems.d
name = "Доспех из грота";
TEXT[0] = "Этот доспех я нашел в тайнике сквозного грота";
Doc_PrintLines(nDocID, 0, "Сквозной грот на мысе - идеальное укрытие...");

// Story/Missions/MIS_WindCatcher.d
PrintScreen("Обучен удалению крыльев", -1, -1, "FONT_OLD_20_WHITE.TGA", 2);
```

Отдельно должны аудироваться:

- названия и описания предметов;
- имена NPC и мобов;
- `C_INFO.description` и `Info_AddChoice`;
- главы и экранные сообщения;
- `Log_CreateTopic`/`Log_AddEntry` и будущие записи журнала;
- `Doc_PrintLine(s)` и игровые документы;
- SVM/ambient output text;
- menu/system text, если мод его меняет;
- текстуры с надписями, субтитры видео и launcher/INI metadata.

## Целевая структура

```text
Localization/
  messages.pot
  pl/
    LC_MESSAGES/
      thereef.po
  README.md

Tools/
  Localization/
    catalog.py
    extract.py
    render.py
    audit.py
    tests/

Gothic/
  system/
    TheReef_RU.ini
    TheReef_PL.ini
  assets/                         # после выполнения gmbt-full-build-plan.md
    vanilla-ru/
    vanilla-pl/
    mod/
    locale-ru/
    locale-pl/

output/                           # не отслеживается Git
  localization/
    ru/
    pl/
```

`ReefText.d` остается русским авторским source of truth для недиалоговых строк. `messages.pot` генерируется из:

- констант в `ReefText.d`, где `msgctxt` равен имени Daedalus-константы;
- `AI_Output` по OutputUnit ID;
- временно оставшихся пользовательских литералов с контекстом `path:line`, пока они не вынесены в константы.

Польский `thereef.po` содержит только переводы. Переводчик не редактирует `.d`.

## Task 1: Зафиксировать контракт каталога и инвентаризатор

**Files:**
- Create: `Localization/README.md`
- Create: `Tools/Localization/__init__.py`
- Create: `Tools/Localization/catalog.py`
- Create: `Tools/Localization/extract.py`
- Create: `Tools/Localization/tests/test_extract.py`

- [ ] **Step 1: Создать тесты извлечения**

Проверить три формы:

```python
assert messages["script:Act1_Name"].source == "Акт 1"
assert messages["ou:DIA_BARON_HERBS_STILL_NEEDED_00_10"].source == (
    "Черт... Дай мне посидеть спокойно."
)
assert messages["literal:Story/NPC/NPC_Baron.d:4"].source == "Барон"
```

Тест должен читать fixtures как CP1251, отвергать дублирующийся OutputUnit ID с разным текстом и сортировать сообщения по `msgctxt`.

- [ ] **Step 2: Запустить RED**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\Localization\tests\test_extract.py -q -p no:cacheprovider
```

Expected: import `Tools.Localization.extract` fails.

- [ ] **Step 3: Реализовать extractor**

Контракт сообщения:

```python
@dataclass(frozen=True)
class Message:
    context: str
    source: str
    source_path: str
    source_line: int
    kind: Literal["script", "ou", "literal"]
```

Extractor читает `.d` как CP1251, распознает `const string`, `AI_Output(...); //text` и оставшиеся пользовательские литералы. Он не считает переводимыми waypoint names, routine names, visual names, WAV names, font names и OutputUnit IDs.

- [ ] **Step 4: Сгенерировать и проверить POT**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m Tools.Localization.extract `
  --scripts-root Gothic\_work\data\Scripts\Content `
  --output Localization\messages.pot
```

Expected: POT содержит стабильные `script:*` и `ou:*` contexts; повторный запуск не меняет файл.

- [ ] **Step 5: Commit**

```powershell
git add Localization Tools/Localization
git commit -m "[codex] Add localization string inventory"
```

## Task 2: Вынести модовые script literals в ReefText.d

**Files:**
- Modify: `Gothic/_work/data/Scripts/Content/TheReef/ReefText.d`
- Modify: `Gothic/_work/data/Scripts/Content/Story/NPC/*.d`
- Modify: `Gothic/_work/data/Scripts/Content/Story/Dialogues/*.d`
- Modify: `Gothic/_work/data/Scripts/Content/Story/Missions/MIS_*.d`
- Modify: `Gothic/_work/data/Scripts/Content/Items/ReefItems.d`
- Create: `Tools/Localization/tests/test_no_mod_literals.py`

- [ ] **Step 1: Добавить аудит прямых пользовательских строк**

Тест разрешает:

- `AI_Output` ID и русский source-comment;
- технические пути, visuals, waypoints, routine names и debug-only allowlist;
- определения строк внутри `ReefText.d`.

Все остальные русские literals в модовых файлах должны завершать тест с путем и строкой.

- [ ] **Step 2: Перенести строки по доменным префиксам**

Использовать стабильные имена:

```d
const string TXT_REEF_CHAPTER_1_NAME = "Акт 1";
const string TXT_REEF_NPC_BARON_NAME = "Барон";
const string TXT_REEF_INFO_SECRECY_ORDER = "Я нашёл приказ о грузе.";
const string TXT_REEF_ITEM_GROTTO_ARMOR_NAME = "Доспех из грота";
const string TXT_REEF_DOC_HIDEOUT_DAY_1 = "День 1";
const string TXT_REEF_SKILL_REMOVE_WINGS = "Обучен удалению крыльев";
```

Не объединять фразы из частей, если польский может потребовать другой порядок слов или падеж. Целое пользовательское предложение должно иметь один ключ.

- [ ] **Step 3: Проверить parse/link без GMBT**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest `
  Tools\Localization\tests\test_no_mod_literals.py `
  Tools\DaedalusMock\tests\integration\test_parse_thereef_mvp.py `
  -q -p no:cacheprovider
```

Expected: no unresolved text constants and no non-allowlisted Russian literals outside `ReefText.d`/OutputUnit comments.

- [ ] **Step 4: Commit**

```powershell
git add Gothic/_work/data/Scripts/Content Tools/Localization/tests/test_no_mod_literals.py
git commit -m "[codex] Centralize TheReef script text"
```

## Task 3: Создать польский каталог и renderer

**Files:**
- Create: `Localization/pl/LC_MESSAGES/thereef.po`
- Create: `Tools/Localization/render.py`
- Create: `Tools/Localization/tests/test_render.py`
- Modify: `.gitignore`

- [ ] **Step 1: Тестировать замену без изменения кода**

Renderer должен:

```python
rendered = render_file(source_cp1251, catalog_pl, encoding="cp1250")
assert 'const string TXT_REEF_CHAPTER_1_NAME = "Akt 1";' in decoded_cp1250(rendered)
assert '"DIA_BARON_HERBS_STILL_NEEDED_00_10"' in decoded_cp1250(rendered)
assert "// Cholera... Daj mi spokojnie posiedzieć." in decoded_cp1250(rendered)
```

Также проверить, что функция, условия, instance names и OutputUnit IDs остаются byte-equivalent после нормализации строк и комментариев.

- [ ] **Step 2: Реализовать staging render**

Команда:

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m Tools.Localization.render `
  --lang pl `
  --source Gothic\_work\data `
  --output output\localization\pl
```

Алгоритм:

1. Копировать только файлы, которым нужны языковые изменения.
2. Декодировать русский source как CP1251.
3. Заменять `ReefText.d` по имени константы.
4. Заменять только trailing text конкретного `AI_Output` по его ID.
5. Удалять из генерируемой польской копии остальные не-ASCII source-comments, чтобы файл целиком кодировался CP1250.
6. Кодировать польские `.d` как CP1250 с CRLF.
7. Не менять общий source tree.

- [ ] **Step 3: Добавить строгие ошибки**

Сборка останавливается, если:

- отсутствует польский перевод;
- перевод не кодируется CP1250;
- найден неизвестный или дублирующийся context;
- изменился OutputUnit ID;
- строка OutputUnit заканчивается польской расширенной буквой вместо ASCII `.`, `!`, `?`, `,`;
- в польском staging остался пользовательский русский literal.

- [ ] **Step 4: Игнорировать staging**

Добавить `output/localization/` в `.gitignore`.

- [ ] **Step 5: Commit**

```powershell
git add Localization/pl Tools/Localization/render.py Tools/Localization/tests/test_render.py .gitignore
git commit -m "[codex] Generate localized Daedalus staging trees"
```

## Task 4: Разделить vanilla base и mod layer

**Files:**
- Follow: `docs/gmbt-full-build-plan.md`
- Create: `Gothic/.gmbt.ru.yml`
- Create: `Gothic/.gmbt.pl.yml`
- Create: `Tools/Localization/audit_vanilla_layers.py`
- Create: `Tools/Localization/tests/test_vanilla_layers.py`

- [ ] **Step 1: Зафиксировать одну upstream revision**

Обе unified-базы должны происходить из одной версии `VaanaCZ/gothic-1-classic-scripts`: Russian Snowball unified для RU и Polish unified для PL. Записать commit SHA в оба build config, не использовать плавающий branch tip.

- [ ] **Step 2: Классифицировать текущие файлы**

Для каждого файла из `Reef.src` определить:

- unchanged vanilla — брать напрямую из locale base;
- mod-new — хранить в общем `assets/mod`;
- vanilla-modified — по возможности заменить новым TheReef helper/file;
- language-sensitive vanilla override — держать как маленький patch, применяемый автоматически к обеим locale base.

Нельзя хранить русскую полную копию измененного vanilla-файла поверх польской базы.

- [ ] **Step 3: Сравнить grammar-sensitive differences**

Особенно проверить `G_CanNotUse.d`, `G_CanNotCast.d`, `B_Functions.d` и NPC text helpers: unified Polish меняет порядок конкатенации для польской грамматики. Если нужен различный function body, обе локали должны объявлять одинаковый набор символов в одинаковом порядке.

- [ ] **Step 4: Проверить source manifests**

`Reef.src`, `Reef_RU.src` и `Reef_PL.src` должны различаться только именем build target или генерироваться из одного template. Порядок mod symbols обязан совпадать.

- [ ] **Step 5: Commit**

```powershell
git add Gothic/.gmbt.ru.yml Gothic/.gmbt.pl.yml Tools/Localization
git commit -m "[codex] Split vanilla locale and shared mod layers"
```

## Task 5: Собирать отдельные DAT и INI

**Files:**
- Create: `Gothic/system/TheReef_RU.ini`
- Create: `Gothic/system/TheReef_PL.ini`
- Create: `Tools/Localization/build.py`
- Create: `Tools/Localization/tests/test_build_manifest.py`

- [ ] **Step 1: Определить явные artifacts**

Русский:

```ini
game=Content\Reef_RU
outputunits=Content\Cutscene\OU_RU
```

Польский:

```ini
game=Content\Reef_PL
outputunits=Content\Cutscene\OU_PL
```

Оба INI используют одинаковые world/player и общий core VDF, но разные locale VDF.

- [ ] **Step 2: Собрать matrix**

`build.py --lang ru|pl` должен выбрать:

- locale-specific unified base;
- общий mod layer;
- locale staging overlay;
- нужный `.src` target;
- OutputUnits basename;
- fontmap;
- speech package.

- [ ] **Step 3: Проверить DAT symbol compatibility**

После компиляции сравнить `REEF_RU.DAT` и `REEF_PL.DAT`:

- одинаковое количество символов;
- одинаковые symbol names, types и indices;
- различаться могут string contents и function bytecode только в явно разрешенных grammar hooks.

При несовпадении запретить обещание переключения языка на существующем save. До прохождения этого теста считать RU и PL saves несовместимыми.

- [ ] **Step 4: Выполнить ручную GMBT/Spacer проверку**

Из-за правил безопасности репозитория агент не запускает GMBT без отдельного запроса. Пользователь вручную собирает RU и PL, проверяет запуск новой игры, загрузку save, предметы, NPC names, journal, документы и chapter screens.

- [ ] **Step 5: Commit**

```powershell
git add Gothic/system Tools/Localization/build.py Tools/Localization/tests/test_build_manifest.py
git commit -m "[codex] Add Russian and Polish build targets"
```

## Task 6: Локализовать OutputUnits и voice packs

**Files:**
- Modify: `Tools/Localization/build.py`
- Create: `Tools/Localization/audit_output_units.py`
- Create: `Tools/Localization/tests/test_output_units.py`
- Modify: `Localization/README.md`

- [ ] **Step 1: Зафиксировать OutputUnit invariants**

Для RU и PL множества ID должны быть идентичны. Любое добавление, удаление или rename ID является code/content change, а не переводом.

- [ ] **Step 2: Собирать OU из staged comments**

Польская сборка использует CP1250-копии mission/dialogue files. После штатной OU-компиляции проверить, что польский текст присутствует и в `OU_PL.BIN`, и в `OU_PL.CSL`.

- [ ] **Step 3: Валидировать voice assets**

Для каждого OutputUnit:

- RU pack содержит `<ID>.wav` с русской озвучкой;
- PL pack содержит `<ID>.wav` с польской озвучкой;
- отсутствие WAV допускается только для явно отмеченной subtitle-only реплики;
- лишние WAV без OutputUnit сообщаются как ошибка.

- [ ] **Step 4: Прототипировать прямую OU-подмену отдельно**

Если ZenKit writer дает byte-stable round trip:

1. прочитать `OU_RU.BIN`;
2. заменить texts по ID;
3. записать `OU_PL.BIN`;
4. повторно прочитать и сравнить structure/IDs/counts;
5. проверить в Gothic 1.

Пока round trip не доказан, build path остается Spacer/GMBT reparse, а не binary patch.

- [ ] **Step 5: Commit**

```powershell
git add Tools/Localization Localization/README.md
git commit -m "[codex] Validate localized OutputUnits and voice packs"
```

## Task 7: Добавить localization gate

**Files:**
- Create: `Tools/Localization/audit.py`
- Create: `Tools/Localization/tests/test_audit.py`
- Modify: `.vscode/tasks.json`
- Modify: `README.md`

- [ ] **Step 1: Реализовать read-only audit**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m Tools.Localization.audit --all
```

Проверки:

- POT соответствует русскому source;
- польский PO не содержит missing/fuzzy entries;
- все польские строки кодируются CP1250;
- пользовательские literals не расползлись из `ReefText.d`;
- OutputUnit IDs уникальны и покрыты переводом;
- RU/PL voice stems соответствуют ID;
- locale manifests используют одну shared mod revision;
- генерируемые файлы не отслеживаются Git.

- [ ] **Step 2: Добавить быстрые задачи**

Отдельные VS Code tasks:

- `localization-audit`;
- `localization-render-ru`;
- `localization-render-pl`.

Они не должны автоматически запускать GMBT или менять junction.

- [ ] **Step 3: Финальная проверка**

```powershell
Tools\DaedalusMock\.venv\Scripts\python.exe -m pytest Tools\Localization\tests -q -p no:cacheprovider
Tools\DaedalusMock\.venv\Scripts\python.exe -m Tools.Localization.audit --all
git diff --check
git status --short
```

Expected: tests/audit pass; staging остается untracked/ignored; unrelated user changes не staged.

- [ ] **Step 4: Commit**

```powershell
git add Tools/Localization .vscode/tasks.json README.md
git commit -m "[codex] Enforce localization build invariants"
```

## Порядок внедрения

1. Task 1 дает точный отчет без изменения runtime.
2. Task 2 централизует новые строки и немедленно снижает стоимость будущего перевода.
3. Task 3 создает польский перевод без копии script project.
4. Task 4 выполняется вместе с переходом на layered GMBT layout.
5. Tasks 5–6 создают релизные RU/PL artifacts.
6. Task 7 не дает архитектуре деградировать после следующих патчей.

Первый полезный milestone — Tasks 1–3: переводчик уже работает только с `thereef.po`, хотя ручная упаковка еще может использовать текущий workflow. Полная автоматизация релиза появляется после Tasks 4–7.

## Правила для дальнейшей разработки

- Новый пользовательский literal сразу добавлять в `ReefText.d`; исключение — source text после `AI_Output`.
- Не переводить identifiers, OutputUnit IDs, WAV stems, waypoints, routines, visuals и function names.
- Не собирать фразы из русских грамматических фрагментов.
- Изменение русского source text должно обновлять POT и помечать старый польский перевод fuzzy.
- Новая реплика получает один и тот же OutputUnit ID во всех языках.
- Vanilla-файл нельзя копировать из RU layer в общий mod layer только ради code change.
- Language-specific code допускается только для грамматики и при одинаковом symbol layout.
- Любой релизный patch собирает все поддерживаемые locale targets из одного commit.

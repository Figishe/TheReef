# LeGo Trialoge — систематизированная памятка

Источник: https://auronen.cokoliv.eu/gmc/zengin/scripts/extenders/lego/applications/trialoge/  
Раздел документации: Gothic Modding Community → ZenGin (G1/G2) → Scripts → Extenders → LeGo → Applications → Trialoge  
Дата подготовки файла: 2026-06-15

## 1. Что это

`Trialoge` — пакет LeGo для Gothic, который позволяет делать диалоги с произвольным количеством NPC, а также управлять камерой во время диалога.

Обычный диалог Gothic завязан на пару `self` / `other`. `Trialoge` расширяет этот сценарий: можно подключить дополнительных участников, переключать активного говорящего NPC через `TRIA_Next`, синхронизировать участников и запускать/останавливать камерные пролёты.

## 2. Зависимости и реализация

| Сущность | Значение |
|---|---|
| Зависимость | `AI_Function` |
| Реализация | `Trialoge.d` в репозитории LeGo |
| Инициализация | флаг `LeGo_Trialoge` |
| Типичное применение | многосторонние диалоги, постановочные сцены, диалоги с управляемой камерой |

## 3. Инициализация

Подключается через флаг `LeGo_Trialoge` при инициализации LeGo:

```dae
LeGo_Init(LeGo_Trialoge);
```

Если в проекте уже есть другие флаги LeGo, этот флаг нужно добавить к общей инициализации согласно используемому в проекте стилю подключения LeGo.

## 4. Базовая схема использования

Типичный порядок работы:

1. Игрок начинает обычный `C_INFO`-диалог с владельцем диалога.
2. Дополнительные NPC заранее добавляются через `TRIA_Invite(...)`.
3. Запускается многосторонний диалог через `TRIA_Start()`.
4. Активный собеседник переключается через `TRIA_Next(npc)`.
5. При необходимости используются синхронизация, жесты и камера.
6. В конце обязательно вызывается `TRIA_Finish()`.

Минимальный каркас:

```dae
func void Some_Info()
{
    var C_NPC NpcA; NpcA = Hlp_GetNpc(SOME_NPC_A);
    var C_NPC NpcB; NpcB = Hlp_GetNpc(SOME_NPC_B);

    TRIA_Invite(NpcA);
    TRIA_Invite(NpcB);
    TRIA_Start();

    TRIA_Next(NpcA);
    AI_Output(self, other, "DIA_LINE_00");

    TRIA_Next(NpcB);
    AI_Output(self, other, "DIA_LINE_01");

    TRIA_Finish();
};
```

В примере из документации герой и владелец исходного диалога не приглашаются через `TRIA_Invite`, потому что они уже находятся в диалоге.

## 5. Основные функции

### 5.1 Управление оружием и экипировкой

| Функция | Сигнатура | Назначение |
|---|---|---|
| `EquipWeapon` | `func void EquipWeapon(var C_NPC slf, var int ItemInstance)` | Заставляет NPC экипировать оружие. Функция Sektenspinner. |
| `Npc_GetArmor` | `func int Npc_GetArmor(var C_NPC slf)` | Возвращает инстанс брони, надетой на NPC. |
| `Npc_GetMeleeWeapon` | `func int Npc_GetMeleeWeapon(var C_NPC slf)` | Возвращает instance ID экипированного ближнего оружия NPC. |
| `Npc_GetRangedWeapon` | `func int Npc_GetRangedWeapon(var C_NPC slf)` | Возвращает instance ID экипированного дальнего оружия NPC. |
| `Npc_TradeItem` | `func void Npc_TradeItem(var c_npc slf, var int itm0, var int itm1)` | Удаляет один предмет у NPC и создаёт/экипирует другой. |

#### `EquipWeapon_TogglesEquip`

Константа:

```dae
const int EquipWeapon_TogglesEquip = 1;
```

Она управляет поведением `EquipWeapon`, когда вызывается попытка экипировать уже экипированное оружие:

| Значение | Поведение |
|---:|---|
| `0` | `EquipWeapon` ничего не делает. |
| `1` | `EquipWeapon` снимает это оружие. |

### 5.2 Управление диалоговой камерой

| Функция | Сигнатура | Назначение |
|---|---|---|
| `DiaCAM_Update` | `func void DiaCAM_Update()` | Обновляет диалоговую камеру. Используется внутренне. Функция Sektenspinner. |
| `DiaCAM_Disable` | `func void DiaCAM_Disable()` | Полностью отключает диалоговые камеры. |
| `DiaCAM_Enable` | `func void DiaCAM_Enable()` | Возвращает диалоговые камеры к настройкам по умолчанию. |

### 5.3 Управление trialogue-сценой

| Функция | Сигнатура | Назначение |
|---|---|---|
| `TRIA_Wait` | `func void TRIA_Wait()` | Заставляет `self` и `other` ждать друг друга. Полезно для синхронизации, например после `AI_GotoWP`. |
| `TRIA_Invite` | `func void TRIA_Invite(var C_NPC slf)` | Добавляет NPC в разговор. Должна вызываться до `TRIA_Start()`. |
| `TRIA_Start` | `func void TRIA_Start()` | Запускает trialogue после приглашения всех дополнительных NPC. |
| `TRIA_Barrier` | `func void TRIA_Barrier()` | Аналог `TRIA_Wait`, но применяется ко всем NPC-участникам. |
| `TRIA_Next` | `func void TRIA_Next(var C_NPC n0)` | Делает переданного NPC текущим `self`. |
| `TRIA_Cam` | `func void TRIA_Cam(var string evt)` | Запускает камерный пролёт / tracking shot по имени события из Spacer. Пустая строка останавливает текущий пролёт. |
| `TRIA_Finish` | `func void TRIA_Finish()` | Завершает текущий trialogue. Обязательно вызывать в конце, иначе новые trialogue-диалоги не смогут стартовать. |

## 6. Назначение ключевых функций в сценарии

### `TRIA_Invite`

Используется для подключения дополнительных NPC к разговору. Вызывается до старта:

```dae
TRIA_Invite(Horka);
TRIA_Invite(Squelto);
TRIA_Start();
```

### `TRIA_Start`

Открывает trialogue-режим после того, как все нужные NPC добавлены.

### `TRIA_Next`

Переключает активного говорящего NPC. После вызова переданный NPC становится `self`, а герой обычно остаётся `other`.

```dae
TRIA_Next(Arto);
AI_Output(self, other, "TRIA_TEST_00");

TRIA_Next(Horka);
AI_Output(other, self, "TRIA_TEST_01");
```

Важно следить за направлением реплики:

| Вызов | Кто говорит |
|---|---|
| `AI_Output(self, other, ...)` | текущий NPC говорит герою |
| `AI_Output(other, self, ...)` | герой говорит текущему NPC |

### `TRIA_Cam`

Запускает или останавливает камерный пролёт:

```dae
TRIA_Cam("CAMERASTART"); // старт tracking shot
TRIA_Cam("");            // остановка текущего tracking shot
```

Имя события должно соответствовать tracking shot / camera event, созданному в Spacer.

### `TRIA_Finish`

Завершает многосторонний диалог. Это не просто формальность: документация подчёркивает, что без вызова `TRIA_Finish()` дальнейшие trialogue-диалоги не смогут стартовать.

## 7. Пример из документации — логика сцены

Документация приводит сцену с четырьмя участниками:

| Участник | Роль в сцене |
|---|---|
| Hero | игрок / герой |
| Arto | владелец исходного `C_INFO`-диалога |
| Horka | дополнительный NPC |
| Squelto | дополнительный NPC |

Последовательность реплик:

1. Arto говорит герою, что тот не может пройти.
2. Hero спрашивает почему.
3. Horka объясняет, что город закрыт.
4. Hero пытается предложить золото.
5. Squelto отказывается от взятки.
6. Hero переспрашивает.
7. Arto требует уйти.
8. Hero отвечает финальной короткой репликой.

Ключевая структура примера:

```dae
func void TRIA_Test_info()
{
    var C_NPC Arto;    Arto    = Hlp_GetNpc(PAL_100_Friend);
    var C_NPC Horka;   Horka   = Hlp_GetNpc(PAL_101_Horka);
    var C_NPC Squelto; Squelto = Hlp_GetNpc(PAL_102_Squelto);

    TRIA_Invite(Horka);
    TRIA_Invite(Squelto);
    TRIA_Start();

    TRIA_Next(Arto);
    DIAG_Reset();
    AI_Output(self, other, "TRIA_TEST_00");

    TRIA_Next(Horka);
    AI_Output(other, self, "TRIA_TEST_01");
    AI_GotoNpc(self, other);
    AI_TurnToNpc(other, self);
    AI_Output(self, other, "TRIA_TEST_02");

    DIAG("Nervous", 1, 2);
    AI_Output(other, self, "TRIA_TEST_03");
    DIAG_Reset();

    TRIA_Cam("CAMERASTART");

    TRIA_Next(Squelto);
    AI_TurnToNpc(other, self);
    DIAG("No", 0, 1);
    AI_Output(self, other, "TRIA_TEST_04");

    TRIA_Next(Arto);
    DIAG("NotSure", 0, 1);
    AI_Output(other, self, "TRIA_TEST_05");
    AI_TurnToNpc(other, self);

    TRIA_Cam("");

    DIAG("Angry", 0, 4);
    AI_Output(self, other, "TRIA_TEST_06");

    DIAG_Reset();
    AI_Output(other, self, "TRIA_TEST_07");

    TRIA_Finish();
};
```

В этом примере дополнительно используются функции из `Dialoggestures`: `DIAG(...)` и `DIAG_Reset()`.

## 8. Практические замечания

### Обязательный порядок

Правильный порядок:

```dae
TRIA_Invite(...);
TRIA_Invite(...);
TRIA_Start();
TRIA_Next(...);
// AI_Output / AI_* / DIAG / camera
TRIA_Finish();
```

Неправильно:

```dae
TRIA_Start();
TRIA_Invite(...); // слишком поздно
```

### Кого нужно приглашать

Дополнительных NPC нужно приглашать через `TRIA_Invite`. Героя и владельца исходного `C_INFO`-диалога приглашать не нужно: они уже участвуют в обычном диалоге.

### Управление `self` / `other`

Главный источник ошибок — забыть, кто сейчас `self`. После `TRIA_Next(NpcX)` именно `NpcX` становится `self`. Поэтому перед каждой репликой лучше явно держать в голове направление:

```dae
AI_Output(self, other, ...); // NPC -> Hero
AI_Output(other, self, ...); // Hero -> NPC
```

### Также обнаружено, что

В используемой проектом реализации LeGo `TRIA_Next(NpcX)` не делает именованную ссылку `NpcX` полностью взаимозаменяемой с `self`. Переключение ставится в AI-очередь, а внутренняя `_TRIA_CopyNpc(...)` физически меняет данные выбранного NPC с исходным слотом `self`. Поэтому внутри активного триалога прямой вызов:

```dae
TRIA_Next(Rigger);
AI_Output(Rigger, hero, "DIA_LINE");
```

может дать неверного говорящего, пропавшие субтитры или side phrase внизу экрана. Надёжный паттерн:

```dae
TRIA_Next(Rigger);
AI_Output(self, other, "DIA_LINE");
```

Для реплики героя текущему участнику используется:

```dae
AI_Output(other, self, "DIA_HERO_LINE");
```

В `AI_Output` следует сохранять `self` / `other`, чтобы реплика оставалась частью обычного диалогового процесса и показывалась в верхнем диалоговом окне. Если по смыслу NPC обращается к другому NPC, визуального адресата задают отдельно через `AI_TurnToNpc`, а вторым аргументом `AI_Output` всё равно оставляют `other`:

```dae
AI_TurnToNpc(Rigger, Baron);
AI_TurnToNpc(Baron, Rigger);
TRIA_Next(Rigger);
AI_Output(self, other, "DIA_RIGGER_TO_BARON");
```

Повороты между именованными NPC безопаснее поставить в очередь до соответствующего `TRIA_Next`, пока LeGo ещё не обменял их данные со слотом `self`.

### Завершение

`TRIA_Finish()` должен быть вызван всегда. Если завершение зависит от ветвления, нужно убедиться, что каждая ветка выхода вызывает `TRIA_Finish()`.

### Камера

`TRIA_Cam("EVENT")` запускает tracking shot, заданный в Spacer. `TRIA_Cam("")` останавливает текущий tracking shot.

### Синхронизация

Для синхронизации двух участников используется `TRIA_Wait()`. Для синхронизации всех участников — `TRIA_Barrier()`.

## 9. Короткий чеклист перед внедрением

- [ ] Подключён `LeGo_Trialoge`.
- [ ] Подключена зависимость `AI_Function`.
- [ ] Все дополнительные NPC получены через `Hlp_GetNpc(...)`.
- [ ] Все дополнительные NPC вызваны через `TRIA_Invite(...)` до `TRIA_Start()`.
- [ ] После каждого `TRIA_Next(...)` проверено, кто сейчас `self`, а кто `other`.
- [ ] Все камерные события существуют в Spacer.
- [ ] Все ветки диалога завершаются через `TRIA_Finish()`.
- [ ] Если используются `DIAG(...)` / `DIAG_Reset()`, подключены `Dialoggestures`.

## 10. Быстрый справочник

| Задача | Функция |
|---|---|
| Добавить NPC в разговор | `TRIA_Invite(npc)` |
| Начать многосторонний диалог | `TRIA_Start()` |
| Сделать NPC текущим говорящим | `TRIA_Next(npc)` |
| Синхронизировать `self` и `other` | `TRIA_Wait()` |
| Синхронизировать всех участников | `TRIA_Barrier()` |
| Запустить камерный пролёт | `TRIA_Cam("EVENT_NAME")` |
| Остановить камерный пролёт | `TRIA_Cam("")` |
| Завершить trialogue | `TRIA_Finish()` |
| Отключить диалоговые камеры | `DiaCAM_Disable()` |
| Включить стандартные диалоговые камеры | `DiaCAM_Enable()` |
| Обновить диалоговую камеру | `DiaCAM_Update()` |
| Экипировать NPC оружием | `EquipWeapon(npc, itemInstance)` |
| Получить броню NPC | `Npc_GetArmor(npc)` |
| Получить ближнее оружие NPC | `Npc_GetMeleeWeapon(npc)` |
| Получить дальнее оружие NPC | `Npc_GetRangedWeapon(npc)` |
| Заменить экипированный предмет | `Npc_TradeItem(npc, oldItem, newItem)` |

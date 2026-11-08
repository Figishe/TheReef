---
name: ingame-diary
description: Implement or review Gothic 1 Daedalus journal topics, entries, and quest status transitions using Log_CreateTopic, Log_SetTopicStatus, Log_AddEntry, and B_LogEntry. Use for TheReef quest journals and general information such as traders or teachers.
---

# Ingame Diary

## API Gothic 1

| Вызов | Что делает |
| --- | --- |
| `Log_CreateTopic(title, LOG_MISSION)` | Создаёт тему квеста. |
| `Log_CreateTopic(title, LOG_NOTE)` | Создаёт тему в разделе «Общая информация». |
| `Log_SetTopicStatus(title, status)` | Меняет статус темы `LOG_MISSION`. `LOG_RUNNING` показывает её в текущих миссиях, `LOG_SUCCESS` в завершённых, `LOG_FAILED` в проваленных. |
| `Log_AddEntry(title, text)` | Добавляет текст в существующую тему без экранного уведомления. |
| `B_LogEntry(title, text)` | Вызывает `Log_AddEntry`, показывает уведомление и проигрывает звук `LogEntry`. |

`title` одновременно служит ключом и видимым заголовком. Объяви один `const string` на тему и используй его во всех вызовах. Заголовок должен быть уникален во всём дневнике. Повторный `Log_CreateTopic` с тем же заголовком сохраняет существующую тему. При правке заголовка учти сохранения, где тема уже записана под прежней строкой.

Ванильные объявления находятся в `Content/AI/AI_Intern/Externals.d`, обёртка в соседнем `B_Functions.d`, константы в `Content/_intern/Constants.d`, названия списков в `System/Menu/Menu_Log.d`. В константах также есть `LOG_OBSOLETE` для утративших актуальность заданий. Явный провал записывай через `LOG_FAILED`.

## Открыть квест

При принятии квеста создай тему, установи `LOG_RUNNING` и добавь запись с целью. Выполняй это в обработчике перехода в активное состояние. Ванильный пример «Крыша для Фиска» использует этот порядок в `Stt_311_Fisk_MordragKO_Relax`. [DIA_STT_311_Fisk.d, строки 212–222][fisk-start]

Учебный пример ниже использует одну и ту же тему во всех квестовых фрагментах.

```daedalus
const string TOPIC_MissingCrate = "Пропавший ящик";

// В обработчике принятия задания.
Log_CreateTopic(TOPIC_MissingCrate, LOG_MISSION);
Log_SetTopicStatus(TOPIC_MissingCrate, LOG_RUNNING);
B_LogEntry(TOPIC_MissingCrate, "Нужно найти ящик, пропавший с пристани.");
```

## Создать тему общих знаний

Используй `LOG_NOTE` при первом обнаружении сведений. Статусы заданий применяются только к `LOG_MISSION`. Несколько диалогов могут вызвать `Log_CreateTopic` с одним заголовком и пополнить общую тему. Например, Фиск и Декстер добавляют сведения в `GE_TraderOC` («Торговцы в Старом Лагере»), а Торрез пополняет и `GE_TraderOC`, и `GE_TeacherOC` («Учителя в Старом Лагере»). У Декстера флаг `Dexter_Traded` ограничивает запись первым открытием торговли. [Log_Constants.d][topics], [Фиск][fisk-note], [Декстер][dexter], [Торрез][torrez]

```daedalus
const string TOPIC_HarborTeachers = "Учителя в гавани";

// Когда герой впервые узнаёт об этом учителе.
Log_CreateTopic(TOPIC_HarborTeachers, LOG_NOTE);
B_LogEntry(TOPIC_HarborTeachers, "Старый боцман учит владеть одноручным оружием.");
```

## Добавить квестовую запись

Вызывай `B_LogEntry` в событии, где герой узнаёт новый факт или достигает этапа. Тема к этому моменту уже должна существовать. В `Info_Thorus_MordragKo_Where` ответ Торуса о местонахождении Мордрага дополняет существующую тему `CH1_MordragKO`. [DIA_GRD_200_Thorus.d, строки 269–274][thorus-clue]

```daedalus
// При первом обнаружении следов во время активного задания.
B_LogEntry(TOPIC_MissingCrate, "Следы от ящика ведут к складу.");
```

Для повторяемого диалога или триггера привяжи запись к одноразовому переходу, известности диалога или сохранённому флагу. Уведомление в `B_LogEntry` вызывается при каждом запуске обёртки, даже если дневник отбросил повтор записи. [B_Functions.d, строки 497–505][wrapper]

## Завершить или провалить квест

На взаимоисключающих переходах из активного состояния обнови состояние миссии и статус той же темы. Движок показывает её вместе со всеми накопленными записями в новом списке. Добавь итоговую запись, если игроку нужно объяснить результат. У Фиска `Stt_311_Fisk_HehlerSuccess_Info` выставляет `LOG_SUCCESS`. У Торуса `Info_Thorus_MordragFailed_Info` выставляет `LOG_FAILED` и добавляет причину провала после разглашения его имени. [Успех у Фиска][fisk-end], [провал у Торуса][thorus-fail]

```daedalus
// В ветке успеха после возврата ящика.
Log_SetTopicStatus(TOPIC_MissingCrate, LOG_SUCCESS);
B_LogEntry(TOPIC_MissingCrate, "Я вернул ящик владельцу.");

// В отдельной ветке провала после уничтожения ящика.
Log_SetTopicStatus(TOPIC_MissingCrate, LOG_FAILED);
B_LogEntry(TOPIC_MissingCrate, "Ящик уничтожен. Вернуть его уже не получится.");
```

`Log_SetTopicStatus` меняет дневник. Условия диалогов и выдача награды должны опираться на состояние миссии в Daedalus. Например, Торус отдельно хранит `Thorus_MordragKo` и проверяет его перед обсуждением результата. [Условие диалога Торуса][thorus-state]

## Применение в TheReef

Перед добавлением новых записей изучи контекст:
- актуальные скрипты миссий в MIS_*.d
- дизайн-заметки по сюжету в Obsidian (`Story Intentions.md`, `Сюжет.md`, `Story canvas.canvas`)

Константы тем объявляются в `ReefText.d`. Топики в дневнике не обязаны 1-1 совпадать с MIS_*.d файлами и статусами TheReefStoryGlobals.d, тк скрипты отчасти решают и проблему связности кода, а игроку это не важно. Опирайся на уже существующие TOPIC_* константы, а если их недостаточно - уточняй у пользователя, не заводи новые без явного approve.

Сам текст записей в дневника составляется как прямая речь безымянного героя, адресованная к самому себе. Помимо сухих фактов, она может содержать догадки, в тои числе намеренно ложные, путающие игрока - дневник это by design ещё один "ненадежный рассказчик".

Для записей в дневник заведена проектная обертка `AI_LogToDiary(var C_NPC speaker, var string topic, var string msg)` - она полезна, чтобы филигранно выставить момент появления надписи "новая запись в дневнике" посреди диалога, поставив эту запись в AI-очередь героя.

При правке `.d` сохраняй CP1251 и исходные переводы строк.

В Gothic проверку делает игрок.


## References

[topics]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/Story/Log_Constants.d#L26-L46
[fisk-start]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/Story/Missions/DIA_STT_311_Fisk.d#L212-L222
[fisk-note]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/Story/Missions/DIA_STT_311_Fisk.d#L39-L49
[dexter]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/Story/Missions/DIA_STT_329_Dexter.d#L104-L110
[torrez]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/Story/Missions/DIA_KDF_405_Torrez.d#L303-L313
[thorus-clue]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/Story/Missions/DIA_GRD_200_Thorus.d#L269-L274
[wrapper]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/AI/AI_Intern/B_Functions.d#L497-L505
[fisk-end]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/Story/Missions/DIA_STT_311_Fisk.d#L262-L276
[thorus-fail]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/Story/Missions/DIA_GRD_200_Thorus.d#L383-L393
[thorus-state]: https://github.com/VaanaCZ/gothic-1-classic-scripts/blob/Unified-RU-Snowball/_work/Data/Scripts/Content/Story/Missions/DIA_GRD_200_Thorus.d#L307-L313

const string Act1_Name		= "Акт 1";
const string Act1_Text		= "Поиски корабля";
const string Act2_Name		= "Акт 2";
const string Act2_Text		= "Корабль на рифе";
const string Act3_Name		= "Акт 3";
const string Act3_Text		= "Тайна груза";

const string NPC_Guard_NAME     = "Стражник";
const string NPC_Baron_NAME     = "Барон";
const string NPC_Rigger_NAME    = "Канат";
const string NPC_Hermit_NAME    = "Отшельник";
const string NPC_Vagrant_NAME   = "Бродяга";
const string NPC_Vagrant_Disguised_NAME   = "Охотник";

// Diary topics

const string TOPIC_GLOBAL			= "Тайная миссия"; // from intro to outro (stores main story milestones)
const string TOPIC_HUNT				= "Жрать охота"; // from hunt start to cooked meat received, or fail
const string TOPIC_SEARCH_SHIP		= "Поиски корабля"; // from arrival to detour shipwreck scene
const string TOPIC_DESTROYED_BRIDGE	= "Разрушенный мост"; // from bridge discovery to rope bridge passed (same as MIS_DestroyedBridge)
const string TOPIC_HEADACHE			= "Голова раскалывается"; // same as MIS_Headache
const string TOPIC_ASCENT			= "Восхождение"; // same as MIS_Ascent
const string TOPIC_RIVALS			= "Конкуренты"; // same as MIS_Rivals
const string TOPIC_CROSSBOW			= "Украденный арбалет"; // same as MIS_Crossbow
const string TOPIC_WINGS			= "Крылья"; // MIS_WindCatcher, till wings delivered and firewaran killed
const string TOPIC_FOLIANT			= "Магический фолиант"; // part of MIS_Ascent related to Foliant
const string TOPIC_CARGO			= "Поиски груза"; // same as MIS_Cargo

// ---


const string NAME_OneHandedLight		= "Легкое одноручное оружие";
const string NAME_Bonus_Crit    		= "Бонус к шансу крита:";

const string MOBNAME_CORPSE_SAILOR	= "Тело матроса";
const string MOBNAME_CORPSE_RICH	= "Тело";
const string WINCH_REPAIRED_TEXT = "Лебедка починена";

const string RF_ARMOR_GROTTO_NAME = "Доспех из грота";
const string RF_ARMOR_GROTTO_DESC = "Этот доспех я нашел в тайнике сквозного грота";

const string RF_ARMOR_CAMP_NAME = "Доспех из аванпоста";
const string RF_ARMOR_CAMP_DESC = "Этот доспех я нашел в здании старого аванпоста";

const string REEF_ARMOR_BARON_NAME = "Тяжелые доспехи Барона";

const string RF_ARMOR_BARN_NAME = "Рабочие штаны";
const string RF_ARMOR_BARN_DESC = "Прочные штаны хотя бы защитят от укуса";
const string RF_ARMOR_RIGGER_NAME = "Одежда Каната";
const string RF_ARMOR_HERMIT_NAME = "Накидка отшельника";


const string ItFoMoleratMeatRaw_NAME = "Сырое мясо кротокрыса";
const string ItFoMoleratMeatRaw_DESC = "Жирное сырое мясо";

const string ItFoShadowbeastMeatRaw_NAME = "Сырое мясо мракориса";
const string ItFoShadowbeastMeatRaw_DESC = "Cырое мясо благородного зверя";

const string ItFoMoleratMeatRoasted_NAME = "Жареное мясо кротокрыса";
const string ItFoMoleratMeatRoasted_DESC = "Жирное жареное мясо с корочкой";

const string ItFoShadowbeastMeatRoasted_NAME = "Жареное мясо мракориса";
const string ItFoShadowbeastMeatRoasted_DESC = "Жареное мясо благородного зверя";

const string ItFoBoostIngredient_DESC = "Ингредиент для зелий";
const string ItFoDexBoost_NAME = "Огневая колючка";
const string ItFoStrBoost_NAME = "Горный мох";
const string ItFoProtBoost_NAME = "Каменный корень";
const string ItFoAlchemySeed_NAME = "Семя бука";
const string ItFoAlchemySeed_DESC = "Алхимический катализатор";
const string ItFoMeatbugHealthySnack_NAME = "Мясо жука";

const string ItPl_HeadacheHerb_NAME = "Целебные травы";

const string ItMwRf_1H_Sword_Baron_NAME = "Меч Барона";
const string ItRw_Crossbow_Baron_NAME = "Aрбалет Барона";

const string ItWrMagicFoliant_NAME = "Магический фолиант";

const string ItWrPirateDiary_NAME = "Дневник";
const string ItWrPirateDiary_TEXT0 = "Старые страницы";
const string ItWrPirateDiary_TEXT1 = "От влажности часть страниц слиплась";
const string ItWrPirateDiary_HEADER1 = "День 1";
const string ItWrPirateDiary_BODY1_1 = "Сквозной грот на мысе - идеальное укрытие. Ветер воет здесь так, что заглушает любые звуки, а с утеса отлично видно море и берег.";
const string ItWrPirateDiary_BODY1_2 = "Если королевские ищейки сунутся сюда, я замечу их первым.";
const string ItWrPirateDiary_HEADER2 = "День 12";
const string ItWrPirateDiary_BODY2_1 = "Сегодня на мыс забрел разведчик. Вынюхивал что-то у скал. Пришлось перерезать ему глотку, пока он не поднял тревогу.";
const string ItWrPirateDiary_BODY2_2 = "Его доспех я снял и бросил в сундук. Отличная легкая броня, но мне она ни к чему - в ней меня примут за одного из этих армейских псов. Пусть полежит.";
const string ItWrPirateDiary_HEADER3 = "День 15";
const string ItWrPirateDiary_BODY3_1 = "Из-за этого проклятого сквозняка мне постоянно кажется, что в пещере кто-то шепчется. Прошлой ночью я слышал собачий лай. Разведчика точно ищут.";
const string ItWrPirateDiary_BODY3_2 = "Нужно уходить, пока они не прочесали весь мыс. Заберу золото, а сундук с броней оставлю в тайнике. Слишком тяжело тащить его по скалам в темноте.";
const string ItWrPirateDiary_BODY3_3 = "Если выживу - вернусь за ним. А если нет... что ж, пусть мой тайник достанется тому, кто окажется удачливее меня.";

const string ItWrReefSecrecyOrder_NAME = "Приказ о неразглашении";
const string ItWrReefSecrecyOrder_TEXT0 = "Лист с приказом";
const string ItWrReefSecrecyOrder_HEADER = "Капитану судна.";
const string ItWrReefSecrecyOrder_BODY = "Особый груз в общую ведомость не вносить. Команде его назначение и конечное место доставки не сообщать. Все распоряжения по грузу передавать только через капитана. За разглашение сведений о грузе виновные отвечают по законам военного времени.";

const string ItWrReefNavigatorWeatherLog_NAME = "Запись штурмана о погоде";
const string ItWrReefNavigatorWeatherLog_TEXT0 = "Вырванный лист";
const string ItWrReefNavigatorWeatherLog_BODY = "Ветер крепчает с полудня. У рифов вода отступила дальше обычного, птицы ушли к берегу. Просил капитана взять западнее и переждать. Он ответил, что приказ не позволяет потерять еще один день. Если к ночи не отвернем, обратного пути может уже не быть.";

const string ItWrReefSailorLetter_NAME = "Неотправленное письмо";
const string ItWrReefSailorLetter_TEXT0 = "Черновик письма";
const string ItWrReefSailorLetter_BODY = "Скоро вернусь. Рейс обещали короткий, а за молчание капитан положил каждому лишнюю долю. Что везем - не говорят, да мне и без разницы. Если не проиграю все по дороге, наконец починю крышу. Скажи малому, что привезу ему настоящий морской нож.";

const string ItWrReefWinchFaultReport_NAME = "Ведомость неисправности лебедки";
const string ItWrReefWinchFaultReport_TEXT0 = "Корабельная ведомость";
const string ItWrReefWinchFaultReport_BODY = "При полной нагрузке лебедку клинит, цепь срывается с зубьев. До ремонта лебедки груз не поднять. Капитану доложено.";

const string ItWrReefCaptainChainLog_NAME = "Запись капитана о цепи";
const string ItWrReefCaptainChainLog_TEXT0 = "Страница из журнала";
const string ItWrReefCaptainChainLog_BODY = "Маг снова требует оставить груз за бортом, под водой. Цепь тянет корму и бьет по корпусу. Если ветер усилится, прикажу поднять груз на палубу, что бы он там ни говорил. За судно отвечаю я.";

const string Signet_Ring_NAME = "Перстень с печатью";
const string Signet_Ring_TEXT0 = "Дорогой перстень с печатью.";
const string Signet_Ring_TEXT1 = "Такие носят знатные купцы.";

const string Necklace_NAME = "Ожерелье";
const string Necklace_TEXT0 = "Драгоценное перламутровое ожерелье";
const string Necklace_TEXT1 = "из настоящего жемчуга.";

// TheReef weapons
const string ItMwRf_1H_Axe_Rigger_NAME = "Топор Каната";
const string ItMwRf_1H_Sword_Short_01_NAME = "Короткий меч";
const string ItMwRf_1H_Sword_Short_04_NAME = "Ранящий шип";
const string ItMwRf_1H_Sword_Short_03_NAME = "Укус шныги";
const string ItMwRf_1H_Sword_Short_05_NAME = "Наказанье рудокопа";
const string ItMwRf_2H_Staff_03_NAME = "Посох священника";
const string ItMwRf_1H_Mace_01_NAME = "Булава";
const string ItMwRf_1H_Mace_02_NAME = "Жалящая булава";
const string ItMwRf_1H_Sword_Old_01_NAME = "Ржавый меч";
const string ItMwRf_1H_Sword_01_NAME = "Простой меч";
const string ItMwRf_1H_Sword_Long_01_NAME = "Длинный меч";
const string ItMwRf_1H_Sword_Long_02_NAME = "Меч бастарда";
const string ItMwRf_2H_Sword_Old_01_NAME = "Ржавый двуручник";
const string ItRwRf_Bow_Small_02_NAME = "Лук для конника";
const string ItRwRf_Bow_Small_05_NAME = "Костяной лук";
const string ItRwRf_Bow_Long_02_NAME = "Осиновый лук";
const string ItRwRf_Bow_Long_04_NAME = "Тисовый лук";
const string ItMwRf_1H_Warhammer_03_NAME = "Тяжелый молот";
const string ItMwRf_1H_Axe_03_NAME = "Тяжелый топор";
const string ItMwRf_1H_Sword_Bastard_02_NAME = "Полуторный меч";
const string ItMwRf_2H_Axe_Old_01_NAME = "Старый двуручный топор";
const string ItMwRf_2H_Sword_Light_02_NAME = "Легкий двуручник";
const string ItMwRf_2H_Axe_Light_01_NAME = "Двуручный боевой топор";
const string ItRwRf_Bow_Long_03_NAME = "Ивовый лук";

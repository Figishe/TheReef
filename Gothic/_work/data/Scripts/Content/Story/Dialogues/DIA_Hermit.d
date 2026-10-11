// ************************************************************
// 			  				   EXIT 
// ************************************************************

INSTANCE DIA_Hermit_EXIT (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 999;
	condition	= DIA_Hermit_EXIT_Condition;
	information	= DIA_Hermit_EXIT_Info;
	permanent	= 1;
	description = DIALOG_ENDE;
};                       

FUNC INT DIA_Hermit_EXIT_Condition()
{
	return 1;
};

FUNC VOID DIA_Hermit_EXIT_Info()
{	
	AI_StopProcessInfos	(self);
};


// ************************************************************
// 						Intro
// ************************************************************

instance DIA_Hermit_HermitIntro (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_HermitIntro_Condition;
	information	= DIA_Hermit_HermitIntro_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Hermit_HermitIntro_Condition()
{
	return true;
};

func void DIA_Hermit_HermitIntro_Info()
{
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_00_04"); //Гости тут нечасто у меня.
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_01_04"); //Слышал? Слышал, как волна бьет?
	AI_Output(hero, self, "DIA_HERMIT_HERMIT_INTRO_02_15"); //Слышал, сильно бьет. Шторм был.
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_03_04"); //Был, был! Тут много чего было!
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_04_04"); //А ты - зачем пришел? Надо что?
};

instance DIA_Hermit_LiveAlone (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 2;
	condition	= DIA_Hermit_LiveAlone_Condition;
	information	= DIA_Hermit_LiveAlone_Info;
	permanent	= false;
	important	= false;
	description = "Ты живешь тут один?";
};

func int DIA_Hermit_LiveAlone_Condition()
{
	return true;
};

func void DIA_Hermit_LiveAlone_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_LIVE_ALONE_00_15"); //Ты живешь тут один?
	AI_Output(self, other, "DIA_HERMIT_LIVE_ALONE_01_04"); //Один, давно один. А ты вот не один пришел!
	AI_Output(hero, self, "DIA_HERMIT_LIVE_ALONE_02_15"); //Откуда ты знаешь?
	AI_Output(self, other, "DIA_HERMIT_LIVE_ALONE_03_04"); //Смотреть надо на все, да издалека!
};


instance DIA_Hermit_SeenShipwreck (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_SeenShipwreck_Condition;
	information	= DIA_Hermit_SeenShipwreck_Info;
	permanent	= false;
	important	= false;
	description = "Ты видел крушение?";
};

func int DIA_Hermit_SeenShipwreck_Condition()
{
	return true;
};

func void DIA_Hermit_SeenShipwreck_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_SEEN_SHIPWRECK_00_15"); //Ты видел крушение?
	AI_Output(self, other, "DIA_HERMIT_SEEN_SHIPWRECK_01_04"); //Я много чего видел! А что тебе мои глаза?
	AI_Output(hero, self, "DIA_HERMIT_SEEN_SHIPWRECK_02_15"); //Просто хочу узнать, что тут произошло.
	AI_Output(self, other, "DIA_HERMIT_SEEN_SHIPWRECK_03_04"); //А как узнаешь, если тебя тут не было?
	AI_Output(hero, self, "DIA_HERMIT_SEEN_SHIPWRECK_04_15"); //Поэтому я и спрашиваю тебя.
	AI_Output(self, other, "DIA_HERMIT_SEEN_SHIPWRECK_05_04"); //А я тут был. Не там, не на корабле.
	AI_Output(self, other, "DIA_HERMIT_SEEN_SHIPWRECK_06_04"); //О корабле мертвецов теперь спрашивай!
	HermitMutterTheme = MUTTER_SHIPWRECK;
};


instance DIA_Hermit_AsceticStory (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 2;
	condition	= DIA_Hermit_AsceticStory_Condition;
	information	= DIA_Hermit_AsceticStory_Info;
	permanent	= false;
	important	= false;
	description = "Расскажи, как ты живешь здесь.";
};

func int DIA_Hermit_AsceticStory_Condition()
{
	return Npc_KnowsInfo(other, DIA_Hermit_LiveAlone);
};

func void DIA_Hermit_AsceticStory_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_00_15"); //Расскажи, как ты живешь здесь.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_01_04"); //Как живу, как живу. Потихоньку.
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_02_15"); //Ты всегда тут жил?
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_03_04"); //Не всегда. И в городе жил. Магию там изучал.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_04_04"); //Да вот люди-то жадные до магии!
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_05_15"); //Жадные до магии?
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_06_04"); //Только о корысти и думают. Им знание - лишь инструмент.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_07_04"); //Любой маг ведь королю подчиняется.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_08_04"); //Кому-то и нормально. Решать не своей головой. А платить своей.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_09_04"); //А у меня голова своя, мне своей достаточно. С ней бы совладать.
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_10_15"); //Так ты ушел из города?
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_11_04"); //Ушел я, ушел, ушел. Давно ушел. Отстроил тут хозяйство.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_12_04"); //Тогда еще по дороге тут караваны ходили. Торговали.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_13_04"); //Потом землю трясло, трясло. Камни, волны.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_14_04"); //И все. Перестали по ней ходить.
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_15_15"); //И ты тут живешь совсем один?
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_16_04"); //А мне и так хорошо.
};

// Alchemy: each recipe consumes one batch and produces one extract.
const string ALCHEMY_STR_RECIPE = "Зелье силы +5 (3x Горный мох, 3x Семя бука)";
const string ALCHEMY_DEX_RECIPE = "Зелье ловкости +5 (3x Огневая колючка, 3x Семя бука)";
const string ALCHEMY_UNAVAILABLE = "(X) ";

func int DIA_Hermit_Alchemy_IsAvailable()
{
    return !Npc_KnowsInfo(other, DIA_Hermit_HerbsStolen)
        || Npc_KnowsInfo(other, DIA_Hermit_WindcatcherDeliverWings);
};

instance DIA_Hermit_AlchemyAsk (C_INFO)
{
	npc = NPC_Hermit;
	nr = 3;
	condition = DIA_Hermit_AlchemyAsk_Condition;
	information = DIA_Hermit_AlchemyAsk_Info;
	permanent = false;
	important = false;
	description = "Ты разбираешься в алхимии?";
};

func int DIA_Hermit_AlchemyAsk_Condition()
{
	return DIA_Hermit_Alchemy_IsAvailable();
};

func void DIA_Hermit_AlchemyAsk_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_ALCHEMY_ASK_00_15"); //Ты разбираешься в алхимии?
	AI_Output(self, other, "DIA_HERMIT_ALCHEMY_ASK_01_04"); //Ну а как иначе?
	AI_Output(self, other, "DIA_HERMIT_ALCHEMY_ASK_02_04"); //Земля меня кормит и лечит, и сил дает. И тебе могу настойку сварить.
	AI_Output(self, other, "DIA_HERMIT_ALCHEMY_ASK_03_04"); //Ты семена бука пройдись, поищи. Они любой экстракт усилят!
	AI_Output(self, other, "DIA_HERMIT_ALCHEMY_ASK_04_04"); //Можно, конечно, и сырой мох жевать - если нравится.
};

instance DIA_Hermit_Alchemy (C_INFO)
{
    npc = NPC_Hermit;
    nr = 4;
    condition = DIA_Hermit_Alchemy_Condition;
    information = DIA_Hermit_Alchemy_Info;
    permanent = true;
    description = "Свари мне...";
};

func int DIA_Hermit_Alchemy_Condition()
{
    return DIA_Hermit_Alchemy_IsAvailable()
        && Npc_KnowsInfo(other, DIA_Hermit_AlchemyAsk);
};

const int ALCHEMY_MISSING_NONE = 0;
const int ALCHEMY_MISSING_BASE = 1;
const int ALCHEMY_MISSING_SEEDS = 2;

func int DIA_Hermit_Alchemy_GetMissingStr()
{
    if (Npc_HasItems(other, ItFoStrBoost) < 3)
    {
        return ALCHEMY_MISSING_BASE;
    };

    if (Npc_HasItems(other, ItFoAlchemySeed) < 3)
    {
        return ALCHEMY_MISSING_SEEDS;
    };

    return ALCHEMY_MISSING_NONE;
};

func int DIA_Hermit_Alchemy_GetMissingDex()
{
    if (Npc_HasItems(other, ItFoDexBoost) < 3)
    {
        return ALCHEMY_MISSING_BASE;
    };

    if (Npc_HasItems(other, ItFoAlchemySeed) < 3)
    {
        return ALCHEMY_MISSING_SEEDS;
    };

    return ALCHEMY_MISSING_NONE;
};

func void DIA_Hermit_Alchemy_AddOptions()
{
	Info_ClearChoices(DIA_Hermit_Alchemy);
	Info_AddChoice(DIA_Hermit_Alchemy, STR_INFO_TRADE_EXIT, DIA_Hermit_Alchemy_Back);

	if (DIA_Hermit_Alchemy_GetMissingDex() == ALCHEMY_MISSING_NONE)
    {
        Info_AddChoice(DIA_Hermit_Alchemy, ALCHEMY_DEX_RECIPE, DIA_Hermit_Alchemy_CookDex);
    }
    else
    {
        Info_AddChoice(DIA_Hermit_Alchemy, ConcatStrings(ALCHEMY_UNAVAILABLE, ALCHEMY_DEX_RECIPE), DIA_Hermit_Alchemy_CookDex);
    };

    if (DIA_Hermit_Alchemy_GetMissingStr() == ALCHEMY_MISSING_NONE)
    {
        Info_AddChoice(DIA_Hermit_Alchemy, ALCHEMY_STR_RECIPE, DIA_Hermit_Alchemy_CookStr);
    }
    else
    {
        Info_AddChoice(DIA_Hermit_Alchemy, ConcatStrings(ALCHEMY_UNAVAILABLE, ALCHEMY_STR_RECIPE), DIA_Hermit_Alchemy_CookStr);
    };
};

func void DIA_Hermit_Alchemy_Info()
{
    AI_Output(hero, self, "DIA_HERMIT_ALCHEMY_COOK_ME_00_15"); //Свари мне...
	DIA_Hermit_Alchemy_AddOptions();
};

func void DIA_Hermit_Alchemy_Back()
{
	Info_ClearChoices(DIA_Hermit_Alchemy);
};

func void DIA_Hermit_Alchemy_CookStr()
{
    var int missingIngredient;
    AI_Output(hero, self, "DIA_HERMIT_ALCHEMY_COOK_STR_00_15"); //Зелье силы

    missingIngredient = DIA_Hermit_Alchemy_GetMissingStr();
    if (missingIngredient == ALCHEMY_MISSING_NONE)
    {
        Npc_RemoveInvItems(other, ItFoStrBoost, 3);
        Npc_RemoveInvItems(other, ItFoAlchemySeed, 3);
        CreateInvItems(other, ItFo_Potion_Strength_02, 1);
		Snd_Play("PIPE_BUBBLES");
    }
    else
    {
        AI_Output(self, other, "DIA_HERMIT_ALCHEMY_NOT_ENOUGH_INGREDIENTS_00_04"); //Тут не хватает ингредиентов!

        if (missingIngredient == ALCHEMY_MISSING_BASE)
        {
            AI_Output(self, other, "DIA_HERMIT_ALCHEMY_SEEK_MOSS_00_04"); //Мха еще набери!
        }
        else
        {
            AI_Output(self, other, "DIA_HERMIT_ALCHEMY_SEEK_SEEDS_00_04"); //Семена бука нужны.
        };
    };

	DIA_Hermit_Alchemy_AddOptions();
};

func void DIA_Hermit_Alchemy_CookDex()
{
    var int missingIngredient;
    AI_Output(hero, self, "DIA_HERMIT_ALCHEMY_COOK_DEX_00_15"); //Зелье ловкости

    missingIngredient = DIA_Hermit_Alchemy_GetMissingDex();
    if (missingIngredient == ALCHEMY_MISSING_NONE)
    {
        Npc_RemoveInvItems(other, ItFoDexBoost, 3);
        Npc_RemoveInvItems(other, ItFoAlchemySeed, 3);
        CreateInvItems(other, ItFo_Potion_Dex_02, 1);
		Snd_Play("PIPE_BUBBLES");
    }
    else
    {
        AI_Output(self, other, "DIA_HERMIT_ALCHEMY_NOT_ENOUGH_INGREDIENTS_00_04"); //Тут не хватает ингредиентов!

        if (missingIngredient == ALCHEMY_MISSING_BASE)
        {
            AI_Output(self, other, "DIA_HERMIT_ALCHEMY_SEEK_BERRY_00_04"); //Ягод надо больше набрать!
        }
        else
        {
            AI_Output(self, other, "DIA_HERMIT_ALCHEMY_SEEK_SEEDS_00_04"); //Семена бука нужны.
        };
    };

	DIA_Hermit_Alchemy_AddOptions();
};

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
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_00_04"); //Rzadko mam tu goœci.
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_01_04"); //S³ysza³eœ? S³ysza³eœ, jak fala bije?
	AI_Output(hero, self, "DIA_HERMIT_HERMIT_INTRO_02_15"); //S³ysza³em, mocno bije. By³ sztorm.
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_03_04"); //By³, by³! Co tu siê nie dzia³o!
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_04_04"); //A ty po co przyszed³eœ? Czegoœ ci trzeba?
};

instance DIA_Hermit_LiveAlone (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 2;
	condition	= DIA_Hermit_LiveAlone_Condition;
	information	= DIA_Hermit_LiveAlone_Info;
	permanent	= false;
	important	= false;
	description = "Mieszkasz tu sam?";
};

func int DIA_Hermit_LiveAlone_Condition()
{
	return true;
};

func void DIA_Hermit_LiveAlone_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_LIVE_ALONE_00_15"); //Mieszkasz tu sam?
	AI_Output(self, other, "DIA_HERMIT_LIVE_ALONE_01_04"); //Sam, od dawna sam. A tyœ nie przyszed³ sam!
	AI_Output(hero, self, "DIA_HERMIT_LIVE_ALONE_02_15"); //Sk¹d wiesz?
	AI_Output(self, other, "DIA_HERMIT_LIVE_ALONE_03_04"); //Trzeba siê wszystkiemu przygl¹daæ. Z daleka!
};


instance DIA_Hermit_SeenShipwreck (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_SeenShipwreck_Condition;
	information	= DIA_Hermit_SeenShipwreck_Info;
	permanent	= false;
	important	= false;
	description = "Widzia³eœ, jak statek siê rozbi³?";
};

func int DIA_Hermit_SeenShipwreck_Condition()
{
	return true;
};

func void DIA_Hermit_SeenShipwreck_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_SEEN_SHIPWRECK_00_15"); //Widzia³eœ, jak statek siê rozbi³?
	AI_Output(self, other, "DIA_HERMIT_SEEN_SHIPWRECK_01_04"); //Wiele widzia³em! A co ci po moich oczach?
	AI_Output(hero, self, "DIA_HERMIT_SEEN_SHIPWRECK_02_15"); //Chcê tylko wiedzieæ, co siê tu sta³o.
	AI_Output(self, other, "DIA_HERMIT_SEEN_SHIPWRECK_03_04"); //A sk¹d masz wiedzieæ, skoro ciê tu nie by³o?
	AI_Output(hero, self, "DIA_HERMIT_SEEN_SHIPWRECK_04_15"); //Dlatego ciê pytam.
	AI_Output(self, other, "DIA_HERMIT_SEEN_SHIPWRECK_05_04"); //A ja tu by³em. Nie tam, nie na statku.
	AI_Output(self, other, "DIA_HERMIT_SEEN_SHIPWRECK_06_04"); //O statek to teraz wypytuj umar³ych!
	AI_LogToDiary(TOPIC_GLOBAL, "Spotka³em pustelnika, który mieszka niedaleko. Chyba widzia³, jak statek siê rozbi³, ale nie kwapi siê, by o tym mówiæ. Radzi pytaæ o statek umar³ych.");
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
	description = "Opowiedz, jak ci siê tu ¿yje.";
};

func int DIA_Hermit_AsceticStory_Condition()
{
	return Npc_KnowsInfo(other, DIA_Hermit_LiveAlone);
};

func void DIA_Hermit_AsceticStory_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_00_15"); //Opowiedz, jak ci siê tu ¿yje.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_01_04"); //Jak mi siê ¿yje, jak mi siê ¿yje. Poma³u.
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_02_15"); //Zawsze tu mieszka³eœ?
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_03_04"); //Nie zawsze. Mieszka³em te¿ w mieœcie. Zg³êbia³em tam magiê.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_04_04"); //Tylko ¿e ludzie s¹ ³asi na magiê!
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_05_15"); //£asi na magiê?
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_06_04"); //Myœl¹ tylko o zysku. Wiedza to dla nich tylko narzêdzie.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_07_04"); //Ka¿dy mag przecie¿ podlega królowi.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_08_04"); //Niektórym to pasuje. Ktoœ za nich decyduje, a p³ac¹ w³asn¹ g³ow¹.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_09_04"); //A ja mam swoj¹ g³owê i starczy mi tej jednej. Byle nad ni¹ zapanowaæ.
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_10_15"); //Wiêc odszed³eœ z miasta?
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_11_04"); //Odszed³em, odszed³em, odszed³em. Dawno temu. Urz¹dzi³em siê tutaj.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_12_04"); //Jeszcze wtedy t¹ drog¹ jeŸdzi³y karawany. Handlowa³y.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_13_04"); //Potem ziemia siê trzês³a i trzês³a. Kamienie, fale.
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_14_04"); //I tyle. Przestali têdy jeŸdziæ.
	AI_Output(hero, self, "DIA_HERMIT_ASCETIC_STORY_15_15"); //I mieszkasz tu zupe³nie sam?
	AI_Output(self, other, "DIA_HERMIT_ASCETIC_STORY_16_04"); //A mnie tak dobrze.
};

// Alchemy: each recipe consumes one batch and produces one extract.
const string ALCHEMY_STR_RECIPE = "Mikstura si³y +5 (3x Górski mech, 3x Nasienie czerwonego buka)";
const string ALCHEMY_DEX_RECIPE = "Mikstura zrêcznoœci +5 (3x Ogniocierñ, 3x Nasienie czerwonego buka)";
const string ALCHEMY_UNAVAILABLE = "(X) ";

instance DIA_Hermit_AlchemyAsk (C_INFO)
{
	npc = NPC_Hermit;
	nr = 3;
	condition = DIA_Hermit_AlchemyAsk_Condition;
	information = DIA_Hermit_AlchemyAsk_Info;
	permanent = false;
	important = false;
	description = "Znasz siê na alchemii?";
};

func int DIA_Hermit_AlchemyAsk_Condition()
{
	return Npc_KnowsInfo(other, DIA_Hermit_WindcatcherDeliverWings);
};

func void DIA_Hermit_AlchemyAsk_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_ALCHEMY_ASK_00_15"); //Znasz siê na alchemii?
	AI_Output(self, other, "DIA_HERMIT_ALCHEMY_ASK_01_04"); //A jak¿e by inaczej?
	AI_Output(self, other, "DIA_HERMIT_ALCHEMY_ASK_02_04"); //Ziemia mnie ¿ywi, leczy i daje mi si³ê. Tobie te¿ mogê uwarzyæ miksturê.
	AI_Output(self, other, "DIA_HERMIT_ALCHEMY_ASK_03_04"); //Rozejrzyj siê za nasionami czerwonego buka. Wzmocni¹ ka¿dy wyci¹g!
	AI_Output(self, other, "DIA_HERMIT_ALCHEMY_ASK_04_04"); //Mo¿na te¿ ¿uæ surowy mech, jak kto lubi.
};

instance DIA_Hermit_Alchemy (C_INFO)
{
    npc = NPC_Hermit;
    nr = 4;
    condition = DIA_Hermit_Alchemy_Condition;
    information = DIA_Hermit_Alchemy_Info;
    permanent = true;
    description = "Uwarz mi...";
};

func int DIA_Hermit_Alchemy_Condition()
{
    return Npc_KnowsInfo(other, DIA_Hermit_AlchemyAsk);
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
    AI_Output(hero, self, "DIA_HERMIT_ALCHEMY_COOK_ME_00_15"); //Uwarz mi...
	DIA_Hermit_Alchemy_AddOptions();
};

func void DIA_Hermit_Alchemy_Back()
{
	Info_ClearChoices(DIA_Hermit_Alchemy);
};

func void DIA_Hermit_Alchemy_CookStr()
{
    var int missingIngredient;
    AI_Output(hero, self, "DIA_HERMIT_ALCHEMY_COOK_STR_00_15"); //Miksturê si³y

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
        AI_Output(self, other, "DIA_HERMIT_ALCHEMY_NOT_ENOUGH_INGREDIENTS_00_04"); //Brakuje sk³adników!

        if (missingIngredient == ALCHEMY_MISSING_BASE)
        {
            AI_Output(self, other, "DIA_HERMIT_ALCHEMY_SEEK_MOSS_00_04"); //Nazbieraj jeszcze mchu!
        }
        else
        {
            AI_Output(self, other, "DIA_HERMIT_ALCHEMY_SEEK_SEEDS_00_04"); //Potrzeba nasion czerwonego buka.
        };
    };

	DIA_Hermit_Alchemy_AddOptions();
};

func void DIA_Hermit_Alchemy_CookDex()
{
    var int missingIngredient;
    AI_Output(hero, self, "DIA_HERMIT_ALCHEMY_COOK_DEX_00_15"); //Miksturê zrêcznoœci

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
        AI_Output(self, other, "DIA_HERMIT_ALCHEMY_NOT_ENOUGH_INGREDIENTS_00_04"); //Brakuje sk³adników!

        if (missingIngredient == ALCHEMY_MISSING_BASE)
        {
            AI_Output(self, other, "DIA_HERMIT_ALCHEMY_SEEK_BERRY_00_04"); //Trzeba wiêcej jagód!
        }
        else
        {
            AI_Output(self, other, "DIA_HERMIT_ALCHEMY_SEEK_SEEDS_00_04"); //Potrzeba nasion czerwonego buka.
        };
    };

	DIA_Hermit_Alchemy_AddOptions();
};

instance DIA_Rigger_AscentBaseCargo (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentBaseCargo_Condition;
	information	= DIA_Rigger_AscentBaseCargo_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_AscentBaseCargo_Condition()
{
    if (MIS_Ascent_status != MIS_ACTIVE) { return FALSE; };
    if (AscentLevel > 0) { return FALSE; };
	return Npc_GetDistToWP(Rigger, "REEF_LEVEL0_RIGGER") <= Dist_WaypointMid;
};

func void DIA_Rigger_AscentBaseCargo_Info()
{
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_00_05"); //Смотри, как грузы раскидало.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_01_05"); //Видишь, сколько ящиков? Может, все ценное в них, и далеко лезть не придется?
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_BASE_CARGO_02_15"); //Думаешь, все золото тебе под ноги насыпало?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_03_05"); //Думаю, надо осмотреть то, до чего можем дотянуться сразу.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_04_05"); //Ладно, все равно лезть придется. А тут так, может, пару монет прикарманим.
    AI_StopProcessInfos(self);
};


instance DIA_Rigger_AscentStatusBaseRigger (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentStatusBaseRigger_Condition;
	information	= DIA_Rigger_AscentStatusBaseRigger_Info;
	permanent	= true;
	important	= false;
	description = "Ну что?";
};

func int DIA_Rigger_AscentStatusBaseRigger_Condition()
{
	return (MIS_Ascent_status == MIS_ACTIVE) && (AscentLevel == 0);
};

func void DIA_Rigger_AscentStatusBaseRigger_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //Ну что?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_00_05"); //Да вот, думаю, как бы тут пролезть.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_01_05"); //Под дождем на мачте привычно, а вот по скалам я так еще не лазал.
};


instance DIA_Baron_AscentStatusMiddleBaron (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_AscentStatusMiddleBaron_Condition;
	information	= DIA_Baron_AscentStatusMiddleBaron_Info;
	permanent	= true;
	important	= false;
	description = "Каков план?";
};

func int DIA_Baron_AscentStatusMiddleBaron_Condition()
{
	return (MIS_Ascent_status == MIS_ACTIVE) && (AscentLevel == 1) && (MIS_Headache_status != MIS_ACTIVE);
};

func void DIA_Baron_AscentStatusMiddleBaron_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	AI_Output(self, other, "DIA_BARON_ASCENT_STATUS_MIDDLE_BARON_00_10"); //Спроси у своего приятеля - он же там с веревками возится.
    if (MIS_Crossbow_status == MIS_ACTIVE)
    {
        DIA_Baron_CrossbowStatus_Info();
    };

	if (Npc_KnowsInfo(self, DIA_Baron_HerbsDelivered))
	{
		AI_Output(self, other, "DIA_BARON_ASCENT_STATUS_MIDDLE_BARON_01_10"); //И спасибо, что принес травы.
	};
};


instance DIA_Rigger_AscentFoliantFound (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentFoliantFound_Condition;
	information	= DIA_Rigger_AscentFoliantFound_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_AscentFoliantFound_Condition()
{
	return Npc_GetDistToWP(self, "REEF_LEVEL1_RIGGER") <= Dist_WaypointMid;
};

func void DIA_Rigger_AscentFoliantFound_Info()
{
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_FOUND_00_05"); //Слушай, веревки-то я сам прокину, не проблема. Я просто с тобой поговорить хотел наедине.
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_FOUND_01_15"); //Что такое?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_FOUND_02_05"); //Видишь, тут тоже грузы с корабля? Я, когда залез сюда, осмотрел их.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_FOUND_03_05"); //И нашел вот эту книгу!

	Info_ClearChoices(DIA_Rigger_AscentFoliantFound);
	Info_AddChoice(DIA_Rigger_AscentFoliantFound, "Что за книга? Дай посмотреть.", DIA_Rigger_AscentFoliantGive_Info);
};

var int AscentWhyFoliantScaryAsked;
var int AscentIsRiggerScaredAsked;

func void DIA_Rigger_AscentFoliantFound_AddChoices()
{
	Info_ClearChoices(DIA_Rigger_AscentFoliantFound);

	Info_AddChoice(DIA_Rigger_AscentFoliantFound, "(КОНЕЦ) Я разузнаю, что это за книга.", DIA_Rigger_AscentFoliantResearchAgree_Info);

	if !(AscentIsRiggerScaredAsked)
	{
		Info_AddChoice(DIA_Rigger_AscentFoliantFound, "А ты боишься?", DIA_Rigger_AscentIsRiggerScared_Info);
	};

	if !(AscentWhyFoliantScaryAsked)
	{
		Info_AddChoice(DIA_Rigger_AscentFoliantFound, "Что такого в этой книге?", DIA_Rigger_AscentWhyFoliantScary_Info);
	};
	
};

func void DIA_Rigger_AscentFoliantGive_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_00_15"); //Что за книга? Дай посмотреть.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_01_05"); //Держи.
	B_GiveInvItems(self, other, ItWrMagicFoliant, 1);
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_02_05"); //Не хочу разводить панику, но у меня мурашки от этих рун.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_03_05"); //Я в магии ничего не смыслю. И всегда ее обходил стороной.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_04_05"); //А тут - прямо посреди грузов - эта книга!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_05_05"); //И что мне об этом думать? Вот что ТЫ думаешь?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_06_05"); //Можешь сходить, узнать у Барона, что это значит?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_07_05"); //Я сам спрашивать не хочу на эмоциях. Подумает еще, что я боюсь.

	DIA_Rigger_AscentFoliantFound_AddChoices();
};

func void DIA_Rigger_AscentWhyFoliantScary_Info()
{
	AscentWhyFoliantScaryAsked = true;
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_00_15"); //Что такого в этой книге?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_01_05"); //Вот именно - а что такого в этой книге? Я не знаю, ты не знаешь. Магические письмена!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_02_05"); //Барон тоже не дурак. Он будто знает, что ситуация под его полным контролем.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_03_05"); //Что, если на корабле магический капкан? Что, если только заклинание из книги позволит пройти?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_04_05"); //Мы не знаем, что там наверху. А Барон явно знает. И без него туда соваться опасно!
	DIA_Rigger_AscentFoliantFound_AddChoices();
};

func void DIA_Rigger_AscentIsRiggerScared_Info()
{
	AscentIsRiggerScaredAsked = true;
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_00_15"); //А ты боишься?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_01_05"); //Да не боюсь я! Просто я видал, на что маги способны.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_02_05"); //Может, какой-то маг этот корабль и погубил. Специально, чтобы никто не добрался до груза!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_03_05"); //А мы лезем, как дураки, сами не знаем, куда и зачем!
	DIA_Rigger_AscentFoliantFound_AddChoices();
};

func void DIA_Rigger_AscentFoliantResearchAgree_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_RESEARCH_AGREE_00_15"); //Я разузнаю, что это за книга.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_RESEARCH_AGREE_01_05"); //Спасибо тебе. Не хочу я об этом думать сам.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_RESEARCH_AGREE_02_05"); //Как чего узнаешь - возвращайся.
	AI_StopProcessInfos(self);
};


//   ---------------------- Baron comments Foliant ---------------------------

instance DIA_Baron_FoliantBaronComment (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_FoliantBaronComment_Condition;
	information	= DIA_Baron_FoliantBaronComment_Info;
	permanent	= true;
	important	= false;
	description = "Мы нашли эту книгу на скале.";
};

func int DIA_Baron_FoliantBaronComment_Condition()
{
	return Npc_HasItems(other, ItWrMagicFoliant);
};

var int FoliantBaronComment_MageAlive;
var int FoliantBaronComment_MagicTrap;
var int FoliantBaronComment_MagicCargo;

func void DIA_Baron_FoliantBaronComment_AddChoices()
{
	if (FoliantBaronComment_MageAlive && FoliantBaronComment_MagicCargo && FoliantBaronComment_MagicTrap)
	{
		return;	
	};

	Info_ClearChoices(DIA_Baron_FoliantBaronComment);

	if !(FoliantBaronComment_MagicTrap)
	{
		Info_AddChoice(DIA_Baron_FoliantBaronComment, "Там, на корабле, магическая ловушка?", DIA_Baron_FoliantMagicTrap_Info);
	};
	if !(FoliantBaronComment_MagicCargo)
	{
		Info_AddChoice(DIA_Baron_FoliantBaronComment, "Мы ищем магический груз?", DIA_Baron_FoliantMagicCargo_Info);
	};
	if !(FoliantBaronComment_MageAlive)
	{
		Info_AddChoice(DIA_Baron_FoliantBaronComment, "Маг выжил?", DIA_Baron_FoliantMageAlive_Info);
	};
};


func void DIA_Baron_FoliantBaronComment_Info()
{
	AI_Output(hero, self, "DIA_BARON_FOLIANT_BARON_COMMENT_00_15"); //Мы нашли эту книгу на скале.
	if DIA_Baron_TryAbortIfHeadache() { return; };

	B_GiveInvItems(other, self, ItWrMagicFoliant, 1);
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_01_10"); //Дай сюда.
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_02_10"); //Эта книга принадлежит магу и должна быть возвращена в замок.
	AI_Output(hero, self, "DIA_BARON_FOLIANT_BARON_COMMENT_03_15"); //Магу? На корабле был маг?
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_04_10"); //Да, на корабле был маг. Если хочешь знать, только он и спасся при крушении.
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_05_10"); //По его же наводке мы и нашли место крушения.
	DIA_Baron_FoliantBaronComment_AddChoices();
};

func void DIA_Baron_FoliantMageAlive_Info()
{
	FoliantBaronComment_MageAlive = true;
	AI_Output(hero, self, "DIA_BARON_FOLIANT_MAGE_ALIVE_00_15"); //Маг выжил?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGE_ALIVE_01_10"); //Маг выжил. Но его состояние тяжелое.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGE_ALIVE_02_10"); //Думаешь, телепортация - это как щелчок пальцами?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGE_ALIVE_03_10"); //Он полностью истощен.
	DIA_Baron_FoliantBaronComment_AddChoices();
};

func void DIA_Baron_FoliantMagicTrap_Info()
{
	FoliantBaronComment_MagicTrap = true;
	AI_Output(hero, self, "DIA_BARON_FOLIANT_MAGIC_TRAP_00_15"); //Там, на корабле, магическая ловушка?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_TRAP_01_10"); //Не пори чепухи.
	AI_Output(hero, self, "DIA_BARON_FOLIANT_MAGIC_TRAP_02_15"); //Ну, может, он наложил печать, чтобы груз не попал не в те руки.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_TRAP_03_10"); //Ты не знаешь, о чем говоришь.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_TRAP_04_10"); //Маг указал мне координаты. Если бы он наложил печать, то я бы знал об этом.
	DIA_Baron_FoliantBaronComment_AddChoices();
};

func void DIA_Baron_FoliantMagicCargo_Info()
{
	FoliantBaronComment_MagicCargo = true;
	AI_Output(hero, self, "DIA_BARON_FOLIANT_MAGIC_CARGO_00_15"); //Мы ищем магический груз?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_CARGO_01_10"); //Мы ищем груз, который застрял на корабле.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_CARGO_02_10"); //Большего я вам сказать не могу - это военная тайна.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_CARGO_03_10"); //Магический он или нет - никак не влияет на нашу миссию.
	DIA_Baron_FoliantBaronComment_AddChoices();
};


//   ---------------------- Hermit comments Foliant ---------------------------


instance DIA_Hermit_FoliantHermitComment (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_FoliantHermitComment_Condition;
	information	= DIA_Hermit_FoliantHermitComment_Info;
	permanent	= false;
	important	= false;
	description = "Можешь прочитать, что написано в этой книге?";
};

func int DIA_Hermit_FoliantHermitComment_Condition()
{
	return Npc_HasItems(other, ItWrMagicFoliant);
};

var int FoliantHermitComment_Chicken;
var int FoliantHermitComment_Chains;

func void DIA_Hermit_FoliantHermitComment_AddOptions()
{
	Info_ClearChoices(DIA_Hermit_FoliantHermitComment);

	Info_AddChoice(DIA_Hermit_FoliantHermitComment, "Ясно, ничего вразумительного.", DIA_Hermit_FoliantAbsurd_Info);

	if !(FoliantHermitComment_Chains)
	{
		Info_AddChoice(DIA_Hermit_FoliantHermitComment, "В цепи заковать?", DIA_Hermit_FoliantChains_Info);
	};
	if !(FoliantHermitComment_Chicken)
	{
		Info_AddChoice(DIA_Hermit_FoliantHermitComment, "Достать из моря?", DIA_Hermit_FoliantChicken_Info);
	};

};

func void DIA_Hermit_FoliantHermitComment_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_00_15"); //Можешь прочитать, что написано в этой книге?
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_01_15"); //Мы нашли ее в месте крушения.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_02_04"); //Книги, книги, книги.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_03_04"); //Много историй, да все вьются вокруг да около.
	HermitMutterTheme = MUTTER_FOLIANT;

	AI_StandUp(self);

	CreateInvItem (self, Fakescroll);
    AI_UseItemToState (self, Fakescroll, 1);
    AI_Wait (self, 1);
    AI_UseItemToState (self, Fakescroll, -1);

	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_04_15"); //Ну что там?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_05_04"); //Маги написали, маги.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_06_04"); //Тут из моря достать, там вернуть... В цепи заковать!
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_07_04"); //То ли правда, то ли одна лишь соль морская.

	DIA_Hermit_FoliantHermitComment_AddOptions();
};

func void DIA_Hermit_FoliantChicken_Info()
{
	FoliantHermitComment_Chicken = true;
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_CHICKEN_00_15"); //Достать из моря?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHICKEN_01_04"); //Поднять! Спустить! Украсть!
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHICKEN_02_04"); //Не знаю. Непонятно. Они и сами не знали?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHICKEN_03_04"); //Будто курочка снесла. Ко-ко-ко.
	DIA_Hermit_FoliantHermitComment_AddOptions();
};

func void DIA_Hermit_FoliantChains_Info()
{
	FoliantHermitComment_Chains = true;
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_CHAINS_00_15"); //В цепи заковать?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHAINS_01_04"); //В цепи, в цепи! Как узника!
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_CHAINS_02_15"); //В книге говорится про живое существо?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHAINS_03_04"); //Живое, неживое - это как посмотреть.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHAINS_04_04"); //Снаружи ли, изнутри ли?
	DIA_Hermit_FoliantHermitComment_AddOptions();
};

func void DIA_Hermit_FoliantAbsurd_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_ABSURD_00_15"); //Ясно, ничего вразумительного.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_01_04"); //А кто кого вразумить пытается?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_02_04"); //Ты книгу принес мне. И что она мне говорит?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_03_04"); //Чужие мысли, чужие попытки понять.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_04_04"); //Причем тут я? Мое дело - быт вести.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_05_04"); //Мое дело - наблюдать издалека. Устал я.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_06_04"); //Забирай книгу. Пусть она другим языком рассказывает.
	AI_StopProcessInfos(self);
};
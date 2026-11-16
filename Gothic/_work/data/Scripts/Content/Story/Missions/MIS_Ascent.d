instance Harpie_Ship_1 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_2 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_3 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_4 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_5 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_6 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_7 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_8 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_9 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_10 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};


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
	if Kapitel < 2 { return false; };
    if (MIS_Ascent_status != MIS_ACTIVE) { return FALSE; };
    if (MIS_Ascent_Level > 0) { return FALSE; };
	return Npc_GetDistToWP(Rigger, "REEF_LEVEL0_RIGGER") <= Dist_WaypointMid;
};

func void DIA_Rigger_AscentBaseCargo_Info()
{
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_00_05"); //Смотри, как грузы раскидало.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_01_05"); //Видишь, сколько ящиков? Может, все ценное в них, и далеко лезть не придется?
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_BASE_CARGO_02_15"); //Думаешь, все золото тебе под ноги насыпало?
	AI_RiggerMoral_AddGreed(self, 10); // chapter 2: ascent start
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_03_05"); //Думаю, надо осмотреть то, до чего можем дотянуться сразу.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_04_05"); //Ладно, все равно лезть придется. А тут так, может, пару монет прикарманим.
	AI_LogToDiary(TOPIC_ASCENT, "У подножия полно ящиков с корабля. Канат предлагает оглядеться, пока есть случай. За тем, что ищет Барон, похоже, все равно придется лезть.");
    AI_StopProcessInfos(self);
};


instance DIA_Rigger_AscentStatusRigger (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentStatusRigger_Condition;
	information	= DIA_Rigger_AscentStatusRigger_Info;
	permanent	= true;
	important	= false;
	description = "Ну что?";
};

func int DIA_Rigger_AscentStatusRigger_Condition()
{
	return (MIS_Ascent_status == MIS_ACTIVE);
};

func void DIA_Rigger_AscentStatusRigger_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //Ну что?

	if MIS_Ascent_Level == 0
	{ 
		AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_00_05"); //Да вот, думаю, как бы тут пролезть.
		AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_01_05"); //Под дождем на мачте привычно, а вот по скалам я так еще не лазал.
	}
	else if Npc_KnowsInfo(other, DIA_Rigger_AscentLevel2RopesReady)
	{
		AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_06_05"); //Собирайтесь. И пусть Барон тащит сюда свою задницу!
	}
	else if Npc_KnowsInfo(hero, DIA_Rigger_AscentFoliantFound)
	{
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_FOOL_02_05"); //Понимаешь, эта книга очень меня беспокоит...
		AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_06_05"); //Можешь сходить, узнать у Барона, что это значит?
	}
	else 
	{
		AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_00_05"); //Да вот, думаю, как бы тут пролезть.
	};
};


instance DIA_Baron_AscentStatusMiddleBaron (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_AscentStatusMiddleBaron_Condition;
	information	= DIA_Baron_AscentStatusMiddleBaron_Info;
	permanent	= true;
	important	= false;
	description = "Каков план?";
};

func int DIA_Baron_AscentStatusMiddleBaron_Condition()
{
	return (MIS_Ascent_status == MIS_ACTIVE) && (MIS_Ascent_Level == 1) && (MIS_Headache_status != MIS_ACTIVE);
};

func void DIA_Baron_AscentStatusMiddleBaron_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	AI_Output(self, other, "DIA_BARON_ASCENT_STATUS_MIDDLE_BARON_00_10"); //Спроси у своего приятеля - он же там с веревками возится.
    if (MIS_Crossbow_status == MIS_ACTIVE)
    {
        DIA_Baron_CrossbowStatus_Info();
    };

	if (MIS_Headache_status == MIS_COMPLETED) 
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
	return Npc_GetDistToWP(self, "REEF_LEVEL1_RIGGER_FOLIANT") <= Dist_WaypointMid;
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
var int AscentDontWorryAsked;

func void DIA_Rigger_AscentFoliantFound_AddChoices()
{
	Info_ClearChoices(DIA_Rigger_AscentFoliantFound);

	Info_AddChoice(DIA_Rigger_AscentFoliantFound, "(КОНЕЦ) Я разузнаю, что это за книга.", DIA_Rigger_AscentFoliantResearchAgree_Info);

	if !(AscentDontWorryAsked)
	{
		Info_AddChoice(DIA_Rigger_AscentFoliantFound, "Канат, это всего лишь какая-то ученая книга.", DIA_Rigger_AscentDontWorry_Info);
	};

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
	MIS_Rivals_MoveToSpy();
	AI_RiggerMoral_AddFear(self, 35); // chapter 2: foliant found
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_02_05"); //Не хочу разводить панику, но у меня мурашки от этих рун.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_03_05"); //Я в магии ничего не смыслю. И всегда ее обходил стороной.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_04_05"); //А тут - прямо посреди грузов - эта книга!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_05_05"); //И что мне об этом думать? Вот что ТЫ думаешь?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_06_05"); //Можешь сходить, узнать у Барона, что это значит?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_07_05"); //Я сам спрашивать не хочу на эмоциях. Подумает еще, что я боюсь.
	Log_CreateTopic(TOPIC_FOLIANT, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_FOLIANT, LOG_RUNNING);
	AI_LogToDiary(TOPIC_FOLIANT, "Среди грузов Канат нашел книгу с рунами. Она его здорово встревожила. Надо бы его успокоить, разузнать, что это за книга.");

	DIA_Rigger_AscentFoliantFound_AddChoices();
};

func void DIA_Rigger_AscentWhyFoliantScary_Info()
{
	AscentWhyFoliantScaryAsked = true;
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_00_15"); //Что такого в этой книге?
	AI_RiggerMoral_AddFear(self, 5); // chapter 2: optional fear bite
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_01_05"); //Вот именно - а что такого в этой книге? Я не знаю, ты не знаешь. Магические письмена!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_02_05"); //Барон тоже не дурак. Он будто знает, что ситуация под его полным контролем.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_03_05"); //Что, если на корабле магический капкан? Что, если только заклинание из книги позволит пройти?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_04_05"); //Мы не знаем, что там наверху. А Барон явно знает. И без него туда соваться опасно!
	DIA_Rigger_AscentFoliantFound_AddChoices();
};

func void DIA_Rigger_AscentDontWorry_Info()
{
	AscentDontWorryAsked = true;
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_00_15"); //Канат, это всего лишь какая-то ученая книга.
	AI_WaitTillEnd(self, hero);
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_01_15"); //Мало ли что там в ящиках еще возили. Корабль же не из-за книги разбился.
	AI_RiggerMoral_AddFear(self, -15); // chapter 2: foliant calm down
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_02_05"); //Думаешь, обычная книга?
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_03_15"); //Ну, не обычная, конечно. Маги что-то там написали. Но это не повод волноваться.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_04_05"); //Хочется в это верить.
};

func void DIA_Rigger_AscentIsRiggerScared_Info()
{
	AscentIsRiggerScaredAsked = true;
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_00_15"); //А ты боишься?
	AI_RiggerMoral_AddFear(self, 5); // chapter 2: foliant - fear bite
	AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_01_05"); //Да не боюсь я! Просто я видал, на что маги способны.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_02_05"); //Может, какой-то маг этот корабль и погубил. Специально, чтобы никто не добрался до груза!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_03_05"); //А мы лезем, как дураки, сами не знаем, куда и зачем!
	
	if Npc_KnowsInfo(other, DIA_Rigger_MetHermit)
	{
		AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_04_05"); //Кстати, ты же говорил что тот отшельник - он был магом.
		AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_05_05"); //А что, если это его книга? А что, если это он погубил корабль?
		AI_LogToDiary(TOPIC_FOLIANT, "Канат подозревает, что отшельник, живущий неподалеку, может быть связан с этой книгой. Тот же сам рассказал, что был магом.");
	};

	DIA_Rigger_AscentFoliantFound_AddChoices();
};

func void DIA_Rigger_AscentFoliantResearchAgree_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_RESEARCH_AGREE_00_15"); //Я разузнаю, что это за книга.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_RESEARCH_AGREE_01_05"); //Спасибо тебе. Не хочу я об этом думать сам.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_RESEARCH_AGREE_02_05"); //Как чего узнаешь - возвращайся.
	AI_StopProcessInfos(self);
	Npc_ExchangeRoutine(self, "reef_level1");
	MIS_Hunt_BaronCooksMeat();
};

//   ---------------------- Rigger prepares ropes ---------------------------

var int Ascent_Level2RopesShown;

func void MIS_Ascent_ShowLevel2Ropes()
{
	if Ascent_Level2RopesShown { return; };
	Wld_SendTrigger("MOVER_ROPES_LEVEL2_SHOW");
	Ascent_Level2RopesShown = true;
};

func void MIS_Ascent_HideLevel2Ropes()
{
	if !Ascent_Level2RopesShown { return; };
	Wld_SendTrigger("MOVER_LEVEL2_ROPES");
	Ascent_Level2RopesShown = false;
};

//   ---------------------- Baron comments Foliant ---------------------------

instance DIA_Baron_FoliantBaronComment (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_FoliantBaronComment_Condition;
	information	= DIA_Baron_FoliantBaronComment_Info;
	permanent	= false;
	important	= false;
	description = "Мы нашли эту книгу на скале.";
};

func int DIA_Baron_FoliantBaronComment_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	if Final_GrottoTrialogueFinished { return false; };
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

	if (MIS_Ascent_status == MIS_COMPLETED) { return; }; // only one MageAlive option was autoselected 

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

func void DIA_Baron_FoliantMageAlive_Info()
{
	FoliantBaronComment_MageAlive = true;
	AI_Output(hero, self, "DIA_BARON_FOLIANT_MAGE_ALIVE_00_15"); //Маг выжил?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGE_ALIVE_01_10"); //Маг выжил. Но его состояние тяжелое.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGE_ALIVE_02_10"); //Думаешь, телепортация - это как щелчок пальцами?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGE_ALIVE_03_10"); //Он полностью истощен.
	AI_LogToDiary(TOPIC_FOLIANT, "Барон говорит, что маг выжил, но полностью исчерпал свои силы на телепортацию с корабля. Вот почему его нет с нами. По крайней мере, если верить Барону.");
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

func void DIA_Baron_FoliantBaronComment_Info()
{
	MIS_Ascent_ShowLevel2Ropes();

	AI_Output(hero, self, "DIA_BARON_FOLIANT_BARON_COMMENT_00_15"); //Мы нашли эту книгу на скале.
	if DIA_Baron_TryAbortIfHeadache() { return; };

	B_GiveInvItems(other, self, ItWrMagicFoliant, 1);
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_01_10"); //Дай сюда.
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_02_10"); //Эта книга принадлежит магу и должна быть возвращена в замок.
	AI_Output(hero, self, "DIA_BARON_FOLIANT_BARON_COMMENT_03_15"); //Магу? На корабле был маг?
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_04_10"); //Да, на корабле был маг. Если хочешь знать, только он и спасся при крушении.
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_05_10"); //По его же наводке мы и нашли место крушения.
	AI_LogToDiary(TOPIC_FOLIANT, "Барон сразу же забрал у меня фолиант. По его словам, книга принадлежит магу. Тот - единственный, кто пережил крушение. Он же и указал Барону место. Что ж, это объясняет, откуда Барон вообще знал, где искать корабль. Надо успокоить Каната.");
	
	if MIS_Ascent_status != MIS_COMPLETED {
		DIA_Baron_FoliantBaronComment_AddChoices(); // ship not yet reached: more questions
	} else {
		DIA_Baron_FoliantMageAlive_Info(); // only mage question valid since ship is already reached
	};
	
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
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_HasItems(other, ItWrMagicFoliant)
		&& Npc_KnowsInfo(other, DIA_Hermit_AsceticStory);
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
	MIS_Ascent_ShowLevel2Ropes();

	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_00_15"); //Можешь прочитать, что написано в этой книге?
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_01_15"); //Мы нашли ее в месте крушения.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_02_04"); //Книги, книги, книги.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_03_04"); //Много историй, да все вьются вокруг да около.
	HermitMutterTheme = MUTTER_FOLIANT;

	AI_ReadFakeBook(self, 1);

	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_04_15"); //Ну что там?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_05_04"); //Маги написали, маги.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_06_04"); //Тут из моря достать, там вернуть... В цепи заковать!
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_07_04"); //То ли правда, то ли одна лишь соль морская.
	AI_LogToDiary(TOPIC_FOLIANT, "Отшельник увидел в книге что-то о море и цепях. Будто что-то достали из воды, заковали, а потом хотели вернуть. То ли и правда в книге про это написано, то ли он бредит.");

	DIA_Hermit_FoliantHermitComment_AddOptions();
};

func void DIA_Hermit_FoliantChicken_Info()
{
	FoliantHermitComment_Chicken = true;
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_CHICKEN_00_15"); //Достать из моря?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHICKEN_01_04"); //Поднять! Спустить! Украсть!
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHICKEN_02_04"); //Не знаю. Непонятно. Они и сами не знали?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHICKEN_03_04"); //Будто курочка снесла. Ко-ко-ко.
	AI_LogToDiary(TOPIC_FOLIANT, "Отшельник использовал слово 'украсть'. Будто что-то украли у моря. Тогда неудивительно, что море отомстило. А если украли тот самый 'груз', который мы ищем, то...");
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
	AI_LogToDiary(TOPIC_FOLIANT, "Отшельник говорит, кого-то заковали в цепи словно узника. Или что-то. Так оно живое или нет? Это, говорит он, как посмотреть: снаружи или изнутри.");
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
	AI_LogToDiary(TOPIC_FOLIANT, "Что-то внятное про книгу от отшельника услышать сложно - одни загадки. Может, Барон объяснит лучше? Или, может, Канат поймет слова отшельника лучше меня?");
	AI_StopProcessInfos(self);
};


// ---------------------- Foliant Quotes -------------------------------


instance DIA_Rigger_FoliantQuoteBaron (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 2;
	condition	= DIA_Rigger_FoliantQuoteBaron_Condition;
	information	= DIA_Rigger_FoliantQuoteBaron_Info;
	permanent	= false;
	important	= false;
	description = "Я спросил Барона о фолианте."; 
};

func int DIA_Rigger_FoliantQuoteBaron_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_KnowsInfo(hero, DIA_Baron_FoliantBaronComment)
		|| (Npc_HasItems(Baron, ItWrMagicFoliant) > 0);
};

func void DIA_Rigger_FoliantQuoteBaron_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_00_15"); //Я спросил Барона о фолианте.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_01_05"); //И что он сказал? Ничего?
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_02_15"); //Ну, он забрал его у меня. Говорит, это собственность мага.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_03_05"); //Почему-то я и не сомневался, что так будет. А что за маг?
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_04_15"); //Маг, который был на корабле и которому удалось спастись в последний момент.
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_05_15"); //Барон говорит, маг ему и указал на место крушения.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_06_05"); //Может, оно и так. Иначе непонятно, откуда вообще Барон знал про крушение.
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_07_15"); //По крайней мере, Барон успокоил меня насчет магических капканов.
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_08_15"); //Маг подчиняется ему. Он указал место крушения, и, очевидно, он бы предупредил о магических капканах, которые сам расставил.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_09_05"); //Что же этот маг тогда сам не пошел с нами сюда?
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_10_15"); //Он выжил, но он истощен. Телепортация дорого ему стоила.
	AI_RiggerMoral_AddFear(self, -20); // chapter 2: Baron's Foliant explanation
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_11_05"); //Ладно, если маг подчиняется Барону, то все не так плохо.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_12_05"); //Это лучше, чем неизвестный маг в истории про странное кораблекрушение.
};


instance DIA_Rigger_FoliantQuoteHermit (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_FoliantQuoteHermit_Condition;
	information	= DIA_Rigger_FoliantQuoteHermit_Info;
	permanent	= false;
	important	= false;
	description = "Я спросил отшельника о фолианте."; 
};

func int DIA_Rigger_FoliantQuoteHermit_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Kapitel >= 2
		&& Npc_KnowsInfo(other, DIA_Hermit_FoliantHermitComment)
		&& Npc_KnowsInfo(other, DIA_Rigger_MetHermit)
		&& C_RiggerFarEnoughFromBaronForPrivate();
};

func void DIA_Rigger_FoliantInterpretTreasureChest_Info()
{
	RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_TREASURE;
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_00_05"); //Тут ведь в этих водах много лет назад затонул торговый корабль.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_01_05"); //Тогда все говорили, что он был гружен сокровищами.
	AI_RiggerMoral_AddGreed(self, 45); // Chapter 2, Foliant: Greed theory
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_02_05"); //Помнишь, все еще облизывались в кабаке? Думали, вот бы занырнуть к нему да вытащить все это золото.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_03_05"); //Ну да, только никто на такую глубину не занырнет!
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_04_05"); //Может, они смогли достать эти сокровища с помощью магии?
	
	if (Npc_KnowsInfo(other, DIA_Rigger_GreedNecklaceFound) || Npc_KnowsInfo(other, DIA_Rigger_GreedNecklaceEquipped))
	{
		AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_05_05"); //И вот например то ожерелье - лишь малая часть?
	};
	
	if (Npc_KnowsInfo(other, DIA_Rigger_GreedRingFound) || Npc_KnowsInfo(other, DIA_Rigger_GreedRingEquipped))
	{
		AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_06_05"); //И вот например тот перстень - он же купеческий!
		AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_07_05"); //Наверняка купцы с магами сговорились да достали сундуки со дна!
	};

	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_08_05"); //Но вот неудача - разбились! Да только корабль теперь не на дне, а вполне досягаем!
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_09_05"); //Ты только представь, сколько там золота тогда!
	AI_LogToDiary(TOPIC_GLOBAL, "Канат решил, что маги подняли сокровища с затонувшего купеческого корабля. Тогда наверху может лежать целое состояние!");
};

func void DIA_Rigger_FoliantInterpretChainedBeast_Info()
{
	RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_BEAST;
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_00_05"); //Сам подумай - маги, цепи, крушение. Что-то недоброе.
	AI_RiggerMoral_AddFear(self, 30); // Chapter 2, Foliant: Fear theory
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_01_05"); //Они что, пытались заковать в цепи морскую бестию?
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_02_05"); //Непонятно, правда, как они собирались утаить ТАКОЙ груз.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_03_05"); //Разве что они поймали детеныша бестии.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_04_05"); //Тогда понятно, как корабль закинуло так высоко. Взрослая тварь и не на такое способна.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_05_05"); //Интересно, на что надеется Барон? На то что детеныш так и остался на корабле? И что мы его сами дотащим в замок?
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_06_05"); //К черту, что толку гадать. Он ведь все равно ничего не скажет прямо.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_07_05"); //Все у него тайна, тайна. Пока сами не залезем - не узнаем!
	AI_LogToDiary(TOPIC_GLOBAL, "Канат решил, что маги заковали детеныша морской твари, а крушение устроила взрослая особь. Это вполне объясняет положение корабля!");
};

func void DIA_Rigger_FoliantQuoteHermit_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_00_15"); //Я спросил отшельника о фолианте.
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_01_15"); //Он посмотрел, что там написано.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_02_05"); //И что он сказал?
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_03_15"); //Честно говоря, его ответы сложно понять.
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_04_15"); //Он сказал, что там описано, как что-то достали из моря и заковали в цепи.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_05_05"); //Достали из моря?
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_06_05"); //Слушай, я начинаю понимать!
	AI_LogToDiary(TOPIC_FOLIANT, "Похоже, Каната устроило прочтение фолианта отшельником. Видимо, любая версия лучше неизвестности.");

	if (!RiggerMoral_IsScared())
	{
		DIA_Rigger_FoliantInterpretTreasureChest_Info();
	}
	else
	{
		DIA_Rigger_FoliantInterpretChainedBeast_Info();
	};
	
};

// ------------------------- Level II: Ropes ready -----------------------------

instance DIA_Rigger_AscentLevel2RopesReady (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentLevel2RopesReady_Condition;
	information	= DIA_Rigger_AscentLevel2RopesReady_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_AscentLevel2RopesReady_Condition()
{
	// Chapter III transition: Rigger's concerns about Magic Foliant are addressed
	// Hero should be able to quote all characters before ascending,
	// Still only Baron's words are enough for Rigger to proceed

	return Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteBaron) || Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit);
};

func void DIA_Rigger_AscentLevel2RopesReady_Info()
{
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_00_05"); //У меня тут все готово, чтобы подниматься на риф.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_01_05"); //Только вот лестницу там закрепить не получится, будем подниматься на веревках. Придется вас подтянуть наверх.
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_02_15"); //Подтянуть? Не самый удобный способ.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_03_05"); //Времени делать еще одну лестницу нет, темнеет. Да, придется вас тянуть.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_04_05"); //Так что перед этим соберите все необходимое вам на вершине!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_05_05"); //По десять раз я не собираюсь вас тягать туда-сюда!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_06_05"); //Собирайтесь. И пусть Барон тащит сюда свою задницу!
	Log_SetTopicStatus(TOPIC_FOLIANT, LOG_SUCCESS);
	Log_AddEntry(TOPIC_FOLIANT, "Что бы ни было в той книге, дальше придется смотреть своими глазами.");
	AI_LogToDiary(TOPIC_ASCENT, "Канат проложил путь к кораблю. Лестницу там не закрепить, так что он подтянет нас на веревках. Скажу Барону, что все готово для восхождения.");
	MIS_Rivals_PrepareNegotiation();
};


instance DIA_Baron_AscentLevel2LetsGo (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_AscentLevel2LetsGo_Condition;
	information	= DIA_Baron_AscentLevel2LetsGo_Info;
	permanent	= false;
	important	= false;
	description = "(СЦЕНА) Канат проложил путь наверх."; 
};

func int DIA_Baron_AscentLevel2LetsGo_Condition()
{
	return Npc_KnowsInfo(other, DIA_Rigger_AscentLevel2RopesReady);
};

func void DIA_Baron_AscentLevel2LetsGo_Info()
{
	AI_Output(hero, self, "DIA_BARON_ASCENT_LEVEL2_LETS_GO_00_15"); //Канат проложил путь наверх.
	AI_Output(hero, self, "DIA_BARON_ASCENT_LEVEL2_LETS_GO_01_15"); //Он готов закинуть нас туда на веревках.
	AI_WaitTillEnd(self, hero);
	AI_StandUp(self);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_LETS_GO_02_10"); //Тогда что же мы медлим? Вперед!
	if (MIS_Crossbow_status == MIS_ACTIVE)
	{
		AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_LETS_GO_03_10"); //Жаль, конечно, что арбалета я лишился. Но что уж теперь об этом.
		MIS_Crossbow_status = MIS_FAILED;
		Log_SetTopicStatus(TOPIC_CROSSBOW, LOG_FAILED);
		AI_LogToDiary(TOPIC_CROSSBOW, "Мы лезем наверх, к кораблю. Барону придется обойтись без своего арбалета.");
	};
	
	AI_Wait(self, 0.3);
	AI_StopProcessInfos(Baron);
	AI_Function(self, Ascent2Pre);
};

func void Ascent2Pre()
{
	MIS_Ascent_status = MIS_COMPLETED;
	MIS_Ascent_Level = 2;

	Npc_ClearAIQueue(Rigger);
	Npc_ClearAIQueue(Baron);
	AI_Teleport(Rigger, "REEF_LEVEL2_RIGGER");
	AI_Teleport(Baron, "REEF_LEVEL2_BARON");
	
	Npc_ExchangeRoutine(Rigger, "reef_level2");
	Npc_ExchangeRoutine(Baron, "reef_level2");

	SetWorldTimeFrozen(TIME_CH2_END_H, TIME_CH2_END_M);

	Rigger.aivar[AIV_INVINCIBLE] = false;
	Baron.aivar[AIV_INVINCIBLE] = false;
	hero.aivar[AIV_INVINCIBLE] = false;

	Rigger.senses_range = 400; // @HACK: Rigger prioritizes Harpie perception otherwise

	AI_Function(hero, Ascent2Post);
};

func void Ascent2Post()
{
	PlayVideo("ascent.bik");
	AI_Teleport(hero, "REEF_LEVEL2_HERO");
	Log_SetTopicStatus(TOPIC_ASCENT, LOG_SUCCESS);
	Log_AddEntry(TOPIC_ASCENT, "Канат поднял нас на риф на веревках. Это был последний рубеж.");
	AI_LogToDiary(TOPIC_GLOBAL, "Канат поднял нас на риф. Корабль теперь прямо перед нами. Значит, и конец миссии близок.");
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Ascent()
{
	MIS_Ascent_status = MIS_INACTIVE;
	MIS_Ascent_Level = 0;
	AscentWhyFoliantScaryAsked = FALSE;
	AscentIsRiggerScaredAsked = FALSE;
	AscentDontWorryAsked = false;
	FoliantBaronComment_MageAlive = FALSE;
	FoliantBaronComment_MagicTrap = FALSE;
	FoliantBaronComment_MagicCargo = FALSE;
	FoliantHermitComment_Chicken = FALSE;
	FoliantHermitComment_Chains = FALSE;
	RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_NONE;
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentBaseCargo, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentFoliantFound, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_FoliantBaronComment, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_FoliantHermitComment, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteBaron, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteHermit, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentLevel2RopesReady, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_AscentLevel2LetsGo, FALSE);
	MIS_Ascent_HideLevel2Ropes();
};

func void MIS_Debug_Enter_Foliant()
{
	MIS_Debug_Clear_Ascent();
	if (Npc_HasItems(hero, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(hero, ItWrMagicFoliant, Npc_HasItems(hero, ItWrMagicFoliant));
	};
	if (Npc_HasItems(Baron, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(Baron, ItWrMagicFoliant, Npc_HasItems(Baron, ItWrMagicFoliant));
	};
	if (Npc_HasItems(NPC_Hermit, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(NPC_Hermit, ItWrMagicFoliant, Npc_HasItems(NPC_Hermit, ItWrMagicFoliant));
	};
	if (Npc_HasItems(Rigger, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(Rigger, ItWrMagicFoliant, Npc_HasItems(Rigger, ItWrMagicFoliant));
	};
	CreateInvItems(Rigger, ItWrMagicFoliant, 1);
	MIS_Ascent_status = MIS_ACTIVE;
	MIS_Ascent_Level = 1;
	MIS_Debug_PrepareActors();
	Npc_ExchangeRoutine(Baron, "camp_observe");
	Npc_ExchangeRoutine(Rigger, "reef_level1_show_foliant");
	SetWorldTimeFrozen(TIME_RAIN_END_H, TIME_RAIN_END_M);
	AI_Teleport(hero, "REEF_LEVEL1_RIGGER_FOLIANT");
	AI_Teleport(Rigger, "REEF_LEVEL1_RIGGER_FOLIANT");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
};

func void MIS_Debug_Ascent_ApplyFoliantTheory()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteHermit, TRUE);

	if Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit)
	{
		if (!RiggerMoral_IsScared())
		{
			RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_TREASURE;
		}
		else
		{
			RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_BEAST;
		};
	}
	else
	{
		RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_NONE;
	};
};

func void MIS_Debug_Enter_Ascent2()
{
	MIS_Debug_Clear_Ascent();

	if (Npc_HasItems(hero, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(hero, ItWrMagicFoliant, Npc_HasItems(hero, ItWrMagicFoliant));
	};
	if (Npc_HasItems(Baron, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(Baron, ItWrMagicFoliant, Npc_HasItems(Baron, ItWrMagicFoliant));
	};
	if (Npc_HasItems(NPC_Hermit, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(NPC_Hermit, ItWrMagicFoliant, Npc_HasItems(NPC_Hermit, ItWrMagicFoliant));
	};
	if (Npc_HasItems(Rigger, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(Rigger, ItWrMagicFoliant, Npc_HasItems(Rigger, ItWrMagicFoliant));
	};
	CreateInvItems(Baron, ItWrMagicFoliant, 1);
	MIS_Debug_Ascent_ApplyFoliantTheory();

	MIS_Ascent_status = MIS_ACTIVE;
	MIS_Ascent_Level = 1;
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentBaseCargo, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentFoliantFound, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_FoliantBaronComment, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteBaron, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_DutyProposal, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentLevel2RopesReady, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_AscentLevel2LetsGo, FALSE);
	MIS_Ascent_ShowLevel2Ropes();

	MIS_Debug_PrepareActors();
	PrepareDetourCamp();
	Mdl_ApplyOverlayMds(Baron, "Humans_Militia.mds");
	Npc_ExchangeRoutine(Baron, "camp_observe");
	Npc_ExchangeRoutine(Rigger, "reef_level1");
	SetWorldTimeFrozen(TIME_RAIN_END_H, TIME_RAIN_END_M);
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "REEF_LEVEL1_RIGGER");
};

func void MIS_Debug_Finish_Ascent()
{
	MIS_Ascent_status = MIS_COMPLETED;
	MIS_Ascent_Level = 2;

	MIS_Debug_Ascent_ApplyFoliantTheory();

	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentFoliantFound, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_FoliantBaronComment, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteBaron, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentLevel2RopesReady, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_AscentLevel2LetsGo, TRUE);
};

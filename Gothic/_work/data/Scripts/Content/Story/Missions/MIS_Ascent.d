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
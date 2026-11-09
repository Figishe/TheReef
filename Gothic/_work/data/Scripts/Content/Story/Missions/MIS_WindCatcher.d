// ************************************************************
// 						Windcatcher
// ************************************************************

instance DIA_Hermit_WindcatcherWhatWings (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_WindcatcherWhatWings_Condition;
	information	= DIA_Hermit_WindcatcherWhatWings_Info;
	permanent	= false;
	important 	= false;
	description	= "О каких крыльях ты говоришь?";
};

func int DIA_Hermit_WindcatcherWhatWings_Condition()
{
	return WindCatcherHeardMutter;
};

func void LearnHowToGetBFWings()
{
	Wld_InsertNpc(Bloodfly, "WINDCATCHER_BLOODFLY_01");
	Wld_InsertNpc(Bloodfly, "WINDCATCHER_BLOODFLY_02");
	Wld_InsertNpc(Bloodfly, "WINDCATCHER_BLOODFLY_03");
	PrintScreen	("Обучен удалению крыльев", -1,-1,"FONT_OLD_20_WHITE.TGA",2);	
};

func void DIA_Hermit_WindcatcherWhatWings_Info()
{
	MIS_WindCatcher_LogHerbsAndWingsRelation();

	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_00_15"); //О каких крыльях ты говоришь?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_01_04"); //Ловец ветра! Он из крыльев.
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_02_15"); //Ловец ветра?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_03_04"); //Да, да, показывает ветер! Но нужны крылья.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_04_04"); //Старый истрепался. Никуда не годится.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_05_04"); //А шершни опасные! Яд сильный!
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_06_15"); //Ты делаешь эти штуки из крыльев шершней?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_07_04"); //Да, из них! Берешь да вырываешь крылья! Они тонкие, прочные.
	AI_LogToDiary(TOPIC_WINGS, "Он делает ловцы ветра из крыльев шершней. Хочет сделать новый - на это ему и нужны крылья.");
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_08_15"); //Никогда бы не подумал, что их крылья кому-то полезны.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_09_04"); //Все полезно, что в рот полезло.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_10_04"); //У озера шершней полно. Прям вот рой!
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_11_04"); //Но там паскудный ящер поселился. Проходу не дает. Изжарит до костей.
	AI_LogToDiary(TOPIC_WINGS, "Шершни водятся у озера. Сам отшельник не может подойти к озеру из-за огненного ящера.");

	HermitMutterTheme = MUTTER_WINGS;
	Knows_GetBFWings = TRUE;
	AI_Function(other, LearnHowToGetBFWings);
};

func void DIA_Hermit_RewardTelekinesis()
{
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_00_04"); //А я вот свиток написал. Телекинез. Держи, твоим будет.
	B_GiveInvItems(self, other, ItArScrollTelekinesis, 1);
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_01_04"); //Если что силой не возьмется - так хитростью достанется!
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_02_04"); //Думал шершня так тянуть - а тот рыпается, вырывается.
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_03_15"); //Благодарю. Может и пригодится мне.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_04_04"); //Только не надо вот с ним носиться как безумец!
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_05_15"); //Да я и подумать не мог...
};

func void DIA_Hermit_RewardPermHealthPotion()
{
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_05_04"); //Вот, держи, поправь здоровье.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_06_04"); //Пей, пей, я плохого не предлагаю!
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_07_04"); //Из местных трав отвар.
	B_GiveInvItems(self, other, ItFo_Potion_Health_Perma_02, 1);
};

instance DIA_Hermit_WindcatcherFirewaranDead (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_WindcatcherFirewaranDead_Condition;
	information	= DIA_Hermit_WindcatcherFirewaranDead_Info;
	permanent	= false;
	important	= false;
	description	= "Ящер больше тебя не побеспокоит.";
};

func int DIA_Hermit_WindcatcherFirewaranDead_Condition()
{
	return Npc_KnowsInfo(other, DIA_Hermit_WindcatcherWhatWings)
		&& Npc_IsDead(Firewaran_WindCatcher);
};

func void DIA_Hermit_WindcatcherFirewaranDead_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_00_15"); //Ящер больше тебя не побеспокоит.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_01_04"); //А ты что, забил его? Забил?
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_02_15"); //Забил.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_03_04"); //А я бы не посмел. Опасные же твари.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_04_04"); //Выручил меня. К озеру ведь подход нужен. Благодарен я тебе.
	if !Npc_KnowsInfo(hero, DIA_Hermit_WindcatcherDeliverWings)
	{
		AI_LogToDiary(TOPIC_WINGS, "Огненного ящера больше нет. Осталось принести отшельнику крылья шершня.");
	}
	else
	{
		Log_SetTopicStatus(TOPIC_WINGS, LOG_SUCCESS);
		MIS_WindCatcher_status = MIS_COMPLETED;
		AI_LogToDiary(TOPIC_WINGS, "Огненный ящер убит. Теперь отшельник может спокойно ходить к озеру.");
	};

	DIA_Hermit_RewardTelekinesis();
};


instance DIA_Hermit_WindcatcherDeliverWings (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_WindcatcherDeliverWings_Condition;
	information	= DIA_Hermit_WindcatcherDeliverWings_Info;
	permanent	= false;
	important	= false;
	description = "Я принес тебе крылья шершней.";
};

func int DIA_Hermit_WindcatcherDeliverWings_Condition()
{
	return (MIS_WindCatcher_status == MIS_ACTIVE) && (Npc_HasItems(other, ItAt_Bloodfly_01) >= 2);
};

func void DIA_Hermit_WindcatcherDeliverWings_Info()
{
	B_GiveInvItems(other, self, ItAt_Bloodfly_01, 2);
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_DELIVER_WINGS_00_15"); //Я принес тебе крылья шершней.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_DELIVER_WINGS_01_04"); //Крылья? Да, да, крылья! Давай сюда!
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_DELIVER_WINGS_02_04"); //Будет новый ловец. Старый-то истрепался.

	if !Npc_KnowsInfo(hero, DIA_Hermit_WindcatcherFirewaranDead)
	{
		AI_LogToDiary(TOPIC_WINGS, "Крылья у отшельника. Теперь осталось разобраться с ящером у озера.");
	}
	else
	{
		Log_SetTopicStatus(TOPIC_WINGS, LOG_SUCCESS);
		MIS_WindCatcher_status = MIS_COMPLETED;
		AI_LogToDiary(TOPIC_WINGS, "Я отдал отшельнику два крыла шершня. Он говорит, из них получится новый ловец ветра.");
	};

	if Npc_KnowsInfo(other, DIA_Hermit_HerbsStolen)
	{
		AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_HERBS_TOLERATED_00_04"); //Там взял, тут принес. Равновесие, благодать.
	};

	DIA_Hermit_RewardPermHealthPotion();

	HermitMutterTheme = MUTTER_SHIPWRECK;
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_WindCatcher()
{
	MIS_WindCatcher_status = MIS_INACTIVE;
	WindCatcherHeardMutter = FALSE;
	Knows_GetBFWings = FALSE;
	HermitMutterTheme = MUTTER_SHIPWRECK;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherWhatWings, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherDeliverWings, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherFirewaranDead, FALSE);
};

func void MIS_Debug_Finish_WindCatcher()
{
	MIS_WindCatcher_status = MIS_COMPLETED;
	WindCatcherHeardMutter = TRUE;
	Knows_GetBFWings = TRUE;
	HermitMutterTheme = MUTTER_SHIPWRECK;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherWhatWings, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherDeliverWings, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherFirewaranDead, TRUE);
};

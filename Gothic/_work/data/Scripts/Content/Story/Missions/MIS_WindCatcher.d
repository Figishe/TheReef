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
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_00_15"); //О каких крыльях ты говоришь?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_01_04"); //Ловец ветра! Он из крыльев.
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_02_15"); //Ловец ветра?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_03_04"); //Да, да, показывает ветер! Но нужны крылья.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_04_04"); //Старый истрепался. Никуда не годится.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_05_04"); //А шершни опасные! Яд сильный!
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_06_15"); //Ты делаешь эти штуки из крыльев шершней?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_07_04"); //Да, из них! Берешь да вырываешь крылья! Они тонкие, прочные.
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_08_15"); //Никогда бы не подумал, что их крылья кому-то полезны.
	HermitMutterTheme = MUTTER_WINGS;
	Knows_GetBFWings = TRUE;
	AI_Function(other, LearnHowToGetBFWings);
};


instance DIA_Hermit_WindcatcherDeliverWings (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_WindcatcherDeliverWings_Condition;
	information	= DIA_Hermit_WindcatcherDeliverWings_Info;
	permanent	= false;
	important	= false;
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

	if Npc_KnowsInfo(other, DIA_Hermit_HerbsStolen)
	{
		AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_HERBS_TOLERATED_00_04"); //Там взял, тут принес. Равновесие, благодать.
	}
	else
	{
		AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_REWARD_ASK_00_04"); //И что ты хочешь взамен? Не просто так ведь помог?
	};

	
	MIS_WindCatcher_status = MIS_COMPLETED;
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
};

func void MIS_Debug_Finish_WindCatcher()
{
	MIS_WindCatcher_status = MIS_COMPLETED;
	WindCatcherHeardMutter = TRUE;
	Knows_GetBFWings = TRUE;
	HermitMutterTheme = MUTTER_SHIPWRECK;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherWhatWings, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherDeliverWings, TRUE);
};

func void MIS_Debug_Enter_WindCatcher()
{
	MIS_Debug_PrepareActors();
	MIS_WindCatcher_status = MIS_ACTIVE;
	WindCatcherHeardMutter = TRUE;
	Npc_ExchangeRoutine(Baron, "headache_camp");
	Npc_ExchangeRoutine(Rigger, "reef_level0");
	AI_Teleport(hero, "HERMIT_BENCH");
	AI_Teleport(Hermit, "HERMIT_BENCH");
};

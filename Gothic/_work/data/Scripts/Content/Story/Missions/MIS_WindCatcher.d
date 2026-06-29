// ************************************************************
// 						Windcatcher
// ************************************************************

INSTANCE DIA_Hermit_WindcatcherWhatWings (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_WindcatcherWhatWings_Condition;
	information	= DIA_Hermit_WindcatcherWhatWings_Info;
	permanent	= 0;
	description	= "О каких крыльях ты говоришь?";
};

FUNC INT DIA_Hermit_WindcatcherWhatWings_Condition()
{
	if (MIS_WindCatcher_status != MIS_ACTIVE)
	{
		return FALSE;
	};

	if (!WindCatcherHeardMutter)
	{
		return FALSE;
	};

	return TRUE;
};

func void LearnHowToGetBFWings()
{
	Knows_GetBFWings = TRUE;
	PrintScreen	("Обучен удалению крыльев", -1,-1,"FONT_OLD_20_WHITE.TGA",2);
	Wld_InsertNpc(Bloodfly, "WINDCATCHER_BLOODFLY_01");
	Wld_InsertNpc(Bloodfly, "WINDCATCHER_BLOODFLY_02");
	Wld_InsertNpc(Bloodfly, "WINDCATCHER_BLOODFLY_03");
};

FUNC VOID DIA_Hermit_WindcatcherWhatWings_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_00_15"); //О каких крыльях ты говоришь?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_01_04"); //Ловец ветра! Он из крыльев.
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_02_15"); //Ловец ветра?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_03_04"); //Да, да, показывает ветер! Но нужны крылья.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_04_04"); //Старый истрепался. Никуда не годится.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_05_04"); //А шершни опасные! Яд сильный!
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_06_15"); //Ты делаешь эти штуки из крыльев шершней?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_07_04"); //Да, из них! Берешь да вырываешь крылья! Они тонкие, прочные.
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_08_15"); //Никогда бы не подумал, что их крылья кому-то полезны.
	AI_Function(hero, LearnHowToGetBFWings);
};


// ------------------ Debug -------------------

func void MIS_Debug_Clear_WindCatcher()
{
	MIS_WindCatcher_status = MIS_INACTIVE;
	WindCatcherHeardMutter = FALSE;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherWhatWings, FALSE);
};

func void MIS_Debug_Finish_WindCatcher()
{
	MIS_Debug_Finish_Headache();
	MIS_WindCatcher_status = MIS_COMPLETED;
	WindCatcherHeardMutter = TRUE;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherWhatWings, TRUE);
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

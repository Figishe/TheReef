// ************************************************************
// 						Headache herbs
// ************************************************************

func void MIS_WindCatcher_LogHerbsAndWingsRelation()
{
	if !Knows_GetBFWings { 
		// @HACK: can't reference DIA_Hermit_WindcatcherWhatWings from here so check the global bool modified in same dia
		return; 
	};

	if Npc_KnowsInfo(hero, DIA_Hermit_HerbsAsk) {
		Log_AddEntry(TOPIC_WINGS, "Я мог бы принести отшельнику крылья шершня в благодарность за травы.");
	} else if Npc_KnowsInfo(hero, DIA_Hermit_HerbsStolen) {
		Log_AddEntry(TOPIC_WINGS, "Может, если принесу отшельнику крылья шершня, он перестанет твердить про должок.");
	};
};

instance DIA_Hermit_HerbsAsk (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_HerbsAsk_Condition;
	information	= DIA_Hermit_HerbsAsk_Info;
	permanent	= 0;
	description	= "Есть у тебя трава, чтобы успокоить головную боль?";
};

func int DIA_Hermit_HerbsAsk_Condition()
{
	if (MIS_Headache_status != MIS_ACTIVE)
	{
		return FALSE;
	};

	if (Npc_HasItems(hero, ItPl_HeadacheHerb) > 0)
	{
		return FALSE;
	};

	return TRUE;
};

func void DIA_Hermit_HerbsAsk_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_HERBS_ASK_00_15"); //Есть у тебя трава, чтобы успокоить головную боль?
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_01_04"); //Есть, есть травушки. На грядке погляди! Мне пары листьев не жалко.
	AI_LogToDiary(TOPIC_HEADACHE, "Отшельник разрешил сорвать пару целебных растений у него на грядке. Отнесу их Барону.");
	AI_StopProcessInfos(self);
	MIS_WindCatcher_LogHerbsAndWingsRelation();
};

instance DIA_Hermit_HerbsStolen (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 2;
	condition	= DIA_Hermit_HerbsStolen_Condition;
	information	= DIA_Hermit_HerbsStolen_Info;
	permanent	= FALSE;
	important   = TRUE;
};

func int DIA_Hermit_HerbsStolen_Condition()
{
	if (MIS_Headache_status != MIS_ACTIVE)
	{
		return FALSE;
	};

	if (Npc_KnowsInfo(hero, DIA_Hermit_HerbsAsk))
	{
		return FALSE;
	};

	return (Npc_HasItems(hero, ItPl_HeadacheHerb) > 0);
};

func void DIA_Hermit_HerbsStolen_Info()
{
	AI_Output(self, other, "DIA_HERMIT_HERBS_STOLEN_00_04"); //Взял... сорвал, не спросив. Должок, должок...
	AI_Output(hero, self, "DIA_HERMIT_HERBS_STOLEN_01_15"); //Чего? Ты о траве?
	AI_Output(self, other, "DIA_HERMIT_HERBS_STOLEN_02_04"); //Должок! Должок...
	AI_LogToDiary(TOPIC_HEADACHE, "Отшельник твердит про должок. Видимо, не понравилось, что я сорвал пару листьев с его грядки.");
	HermitMutterTheme = MUTTER_HERBS_STOLEN;
	AI_StopProcessInfos(self);
	MIS_WindCatcher_LogHerbsAndWingsRelation();
};


instance DIA_Baron_HeadacheStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 99;
	condition	= DIA_Baron_HeadacheStatus_Condition;
	information	= DIA_Baron_HeadacheStatus_Info;
	permanent	= true;
	important	= false;
	description = "Каков план?";
};

func int DIA_Baron_HeadacheStatus_Condition()
{
	return (MIS_Headache_status == MIS_ACTIVE);
};

func void DIA_Baron_HeadacheStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Jaki jest plan?
	DIA_Baron_TryAbortIfHeadache();
};



// ------------------ Debug -------------------

func void MIS_Debug_Clear_Headache()
{
	MIS_Headache_status = MIS_INACTIVE;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsStolen, FALSE);
	Wld_SendTrigger("MOVER_HEADACHE_HERBS_HIDE");
};

func void MIS_Debug_Finish_Headache()
{
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsStolen, FALSE);
	MIS_Headache_status = MIS_COMPLETED;
};

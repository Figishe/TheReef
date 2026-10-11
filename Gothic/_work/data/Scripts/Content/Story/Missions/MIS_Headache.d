// ************************************************************
// 						Headache herbs
// ************************************************************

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
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_01_04"); //Есть, есть травушки. На грядке погляди!
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_02_04"); //Может, отвар тебе сварить из них?
	AI_Output(hero, self, "DIA_HERMIT_HERBS_ASK_03_15"); //Спасибо, мне бы просто пару листьев.
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_04_04"); //Так пару листьев и возьми - мне не жалко.
	AI_StopProcessInfos(self);

	if (MIS_WindCatcher_status == MIS_INACTIVE)
	{
		MIS_WindCatcher_status = MIS_ACTIVE;
	};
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
	HermitMutterTheme = MUTTER_HERBS_STOLEN;
	AI_StopProcessInfos(self);

	if (MIS_WindCatcher_status == MIS_INACTIVE)
	{
		MIS_WindCatcher_status = MIS_ACTIVE;
	};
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
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	DIA_Baron_TryAbortIfHeadache();
};



// ------------------ Debug -------------------

func void MIS_Debug_Clear_Headache()
{
		MIS_Headache_status = MIS_INACTIVE;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsStolen, FALSE);
};

func void MIS_Debug_Finish_Headache()
{
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsStolen, FALSE);
	MIS_Headache_status = MIS_COMPLETED;
};

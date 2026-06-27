// ************************************************************
// 						Headache herbs
// ************************************************************

INSTANCE DIA_Hermit_HerbsAsk (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_HerbsAsk_Condition;
	information	= DIA_Hermit_HerbsAsk_Info;
	permanent	= 0;
	description	= "Есть у тебя трава, чтобы успокоить головную боль?";
};

FUNC INT DIA_Hermit_HerbsAsk_Condition()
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

FUNC VOID DIA_Hermit_HerbsAsk_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_HERBS_ASK_00_15"); //Есть у тебя трава, чтобы успокоить головную боль?
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_01_04"); //Есть, есть травушки. На грядке погляди!
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_02_04"); //Бери, бери, чего ждешь?
	AI_StopProcessInfos(self);

	if (MIS_WindCatcher_status == MIS_INACTIVE)
	{
		MIS_WindCatcher_status = MIS_ACTIVE;
	};
};


INSTANCE DIA_Hermit_HerbsStolen (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 2;
	condition	= DIA_Hermit_HerbsStolen_Condition;
	information	= DIA_Hermit_HerbsStolen_Info;
	permanent	= FALSE;
	important   = TRUE;
};

FUNC INT DIA_Hermit_HerbsStolen_Condition()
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

FUNC VOID DIA_Hermit_HerbsStolen_Info()
{
	AI_Output(self, other, "DIA_HERMIT_HERBS_STOLEN_00_04"); //Взял... сорвал, не спросив. Должок, должок...
	AI_Output(hero, self, "DIA_HERMIT_HERBS_STOLEN_01_15"); //Чего? Ты о траве?
	AI_Output(self, other, "DIA_HERMIT_HERBS_STOLEN_02_04"); //Должок! Должок...
	AI_StopProcessInfos(self);

	if (MIS_WindCatcher_status == MIS_INACTIVE)
	{
		MIS_WindCatcher_status = MIS_ACTIVE;
	};
};


INSTANCE DIA_Baron_HeadacheStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 99;
	condition	= DIA_Baron_HeadacheStatus_Condition;
	information	= DIA_Baron_HeadacheStatus_Info;
	permanent	= true;
	important	= false;
	description = "Каков план?";
};

FUNC INT DIA_Baron_HeadacheStatus_Condition()
{
	return (MIS_Headache_status == MIS_ACTIVE);
};

FUNC VOID DIA_Baron_HeadacheStatus_Info()
{
	// TODO: auto-react to any other dialogue instead; see vanilla guild greetings as a reference
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	AI_Output(self, other, "DIA_BARON_HERBS_STILL_NEEDED_00_10"); //Черт... Дай мне посидеть спокойно.
	AI_StopProcessInfos(self);
};


INSTANCE DIA_Baron_HerbsDelivered (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_HerbsDelivered_Condition;
	information	= DIA_Baron_HerbsDelivered_Info;
	permanent	= false;
	important	= false;
	description = "Я принес тебе целебных трав.";
};

FUNC INT DIA_Baron_HerbsDelivered_Condition()
{
	if (MIS_Headache_status != MIS_ACTIVE)
	{
		return FALSE;
	};

	return (Npc_HasItems(hero, ItPl_HeadacheHerb) > 0);
};

FUNC VOID DIA_Baron_HerbsDelivered_Info()
{
	AI_Output(hero, self, "DIA_BARON_HERBS_DELIVERED_00_15"); //Я принес тебе целебных трав.
	AI_Output(self, other, "DIA_BARON_HERBS_DELIVERED_01_10"); //Ну наконец! Давай сюда.
	B_GiveInvItems(other, self, ItPl_HeadacheHerb, 1);
	AI_StandUp(self);
	AI_UseItem(self, ItPl_HeadacheHerb);
	Mdl_ApplyOverlayMds	(self,"Humans_Militia.mds");
	MIS_Headache_status = MIS_COMPLETED;
	AI_StopProcessInfos(self);
};


// ------------------ Debug -------------------

func void MIS_Debug_Clear_Headache()
{
	MIS_Headache_status = MIS_INACTIVE;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsStolen, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_HerbsDelivered, FALSE);
};

func void MIS_Debug_Finish_Headache()
{
	MIS_Debug_Finish_Detour();
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, TRUE);
	MIS_WindCatcher_status = MIS_ACTIVE;
	MIS_Headache_status = MIS_COMPLETED;
};

func void MIS_Debug_Enter_Headache()
{
	MIS_Debug_PrepareActors();
	Npc_ExchangeRoutine(Baron, "headache_camp");
	Npc_ExchangeRoutine(Rigger, "reef_level0");
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "REEF_LEVEL0_RIGGER");
};

// ************************************************************
// 						Herbs: ask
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
	if ((MIS_Headache_status == MIS_ACTIVE) && (Npc_KnowsInfo(hero, DIA_Hermit_Hello)))
	{
		return TRUE;
	};

	return FALSE;
};

FUNC VOID DIA_Hermit_HerbsAsk_Info()
{	
	AI_Output(other, self, "DIA_HERMIT_HERBS_ASK_00_15"); //Есть у тебя трава, чтобы успокоить головную боль?
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_01_03"); //Есть, есть такие. На грядке-то погляди!
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_02_03"); //Бери, бери, чего ждешь?
};


// ------------------ Debug -------------------

func void MIS_Debug_Clear_Headache()
{
	MIS_Headache_status = MIS_INACTIVE;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, FALSE);
};

func void MIS_Debug_Finish_Headache()
{
	MIS_Debug_Finish_Detour();
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, TRUE);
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

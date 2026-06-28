// ************************************************************
// 			  				   EXIT 
// ************************************************************

INSTANCE DIA_Baron_EXIT (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 999;
	condition	= DIA_Baron_EXIT_Condition;
	information	= DIA_Baron_EXIT_Info;
	permanent	= 1;
	description = DIALOG_ENDE;
};                       

FUNC INT DIA_Baron_EXIT_Condition()
{
	return 1;
};

FUNC VOID DIA_Baron_EXIT_Info()
{	
	AI_StopProcessInfos	(self);
};


func int DIA_Baron_TryAbortIfHeadache()
{
	if (MIS_Headache_status == MIS_ACTIVE) 
	{ 
		AI_Output(self, other, "DIA_BARON_HERBS_STILL_NEEDED_00_10"); //Черт... Дай мне посидеть спокойно.
		AI_StopProcessInfos(self);
		return true; 
	};

	return false;
};
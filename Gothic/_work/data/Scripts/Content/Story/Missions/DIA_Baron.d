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
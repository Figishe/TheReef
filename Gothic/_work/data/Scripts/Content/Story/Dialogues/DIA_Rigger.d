// ************************************************************
// 			  				   EXIT 
// ************************************************************

INSTANCE DIA_Rigger_EXIT (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 999;
	condition	= DIA_Rigger_EXIT_Condition;
	information	= DIA_Rigger_EXIT_Info;
	permanent	= 1;
	description = DIALOG_ENDE;
};                       

FUNC INT DIA_Rigger_EXIT_Condition()
{
	return 1;
};

FUNC VOID DIA_Rigger_EXIT_Info()
{	
	AI_StopProcessInfos	(self);
};
// ************************************************************
// 			  				   EXIT 
// ************************************************************

INSTANCE DIA_Hermit_EXIT (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 999;
	condition	= DIA_Hermit_EXIT_Condition;
	information	= DIA_Hermit_EXIT_Info;
	permanent	= 1;
	description = DIALOG_ENDE;
};                       

FUNC INT DIA_Hermit_EXIT_Condition()
{
	return 1;
};

FUNC VOID DIA_Hermit_EXIT_Info()
{	
	AI_StopProcessInfos	(self);
};


// ************************************************************
// 						Intro
// ************************************************************

instance DIA_Hermit_HermitIntro (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_HermitIntro_Condition;
	information	= DIA_Hermit_HermitIntro_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Hermit_HermitIntro_Condition()
{
	return TRUE;
};

func void DIA_Hermit_HermitIntro_Info()
{
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_00_04"); //Гости тут нечасто у меня.
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_01_04"); //Слышал? Слышал, как волна бьет?
	AI_Output(hero, self, "DIA_HERMIT_HERMIT_INTRO_02_15"); //Слышал, сильно бьет. Шторм был.
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_03_04"); //Был, был! Тут много чего было!
	AI_Output(self, other, "DIA_HERMIT_HERMIT_INTRO_04_04"); //А ты - зачем пришел? Надо что?
};
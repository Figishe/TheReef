// ************************************************************
// 			  				   EXIT 
// ************************************************************

instance DIA_Baron_EXIT (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 999;
	condition	= DIA_Baron_EXIT_Condition;
	information	= DIA_Baron_EXIT_Info;
	permanent	= true;
	description = DIALOG_ENDE;
};                       

func int DIA_Baron_EXIT_Condition()
{
	if (Final_GrottoTrialogueStarted && !Final_GrottoTrialogueFinished) || (Final_EggDecision != EGG_STILL_HANGING) { 
		// final dialogues are implemented as separate C_INFO, 
		// but they should not be ignored and act like Options.
		// Removing EXIT in this case forces 'option' behaviour.
		return false; 
	};

	return true;
};

func void DIA_Baron_EXIT_Info()
{	
	AI_StopProcessInfos	(self);
};


func int DIA_Baron_TryAbortIfHeadache()
{
	if (MIS_Headache_status == MIS_ACTIVE) 
	{ 
		AI_Output(self, other, "DIA_BARON_HERBS_STILL_NEEDED_00_10"); //Cholera... Daj mi posiedzieæ w spokoju.
		AI_StopProcessInfos(self);
		return true; 
	};

	return false;
};

func void DIA_Baron_ReceiveHeadacheHerbs()
{
	var int remainingHerbs;

	B_GiveInvItems(other, self, ItPl_HeadacheHerb, 1);

	remainingHerbs = Npc_HasItems(other, ItPl_HeadacheHerb);
	if (remainingHerbs > 0)
	{
		Npc_RemoveInvItems(other, ItPl_HeadacheHerb, remainingHerbs);
		CreateInvItems(other, ItFo_Plants_Herb_03, remainingHerbs);
	};

	Npc_RemoveInvItems(self, ItPl_HeadacheHerb, 1);
	CreateInvItems(self, ItFo_Plants_Herb_03, 1);
	AI_StandUp(self);
	AI_UseItem(self, ItFo_Plants_Herb_03);
	Mdl_ApplyOverlayMds(self, "Humans_Militia.mds");
	Npc_ExchangeRoutine(Baron, "camp_observe");
	MIS_Headache_status = MIS_COMPLETED;
	Log_SetTopicStatus(TOPIC_HEADACHE, LOG_SUCCESS);
	AI_LogToDiary(TOPIC_HEADACHE, "Przynios³em Baronowi lecznicze zio³a. Mo¿e teraz uda siê z nim spokojnie porozmawiaæ.");
};

// ----------------------------- Written note comments -------------------------------

instance DIA_Baron_CommentSecrecyOrder (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 5;
	condition	= DIA_Baron_CommentSecrecyOrder_Condition;
	information	= DIA_Baron_CommentSecrecyOrder_Info;
	permanent	= false;
	important	= false;
	description = "Znalaz³em rozkaz w sprawie ³adunku.";
};

func int DIA_Baron_CommentSecrecyOrder_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	if Final_GrottoTrialogueFinished { return false; };
	return Read_SecrecyOrder;
};

func void DIA_Baron_CommentSecrecyOrder_Info()
{
	AI_Output(hero, self, "DIA_BARON_COMMENT_SECRECY_ORDER_00_15"); //Znalaz³em rozkaz w sprawie ³adunku.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_01_10"); //I co z tego?
	AI_Output(hero, self, "DIA_BARON_COMMENT_SECRECY_ORDER_02_15"); //Tu napisali, ¿e ³adunek to tajemnica wojskowa.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_03_10"); //Widocznie tak jest.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_04_10"); //Mam powody, ¿eby nie mówiæ wam o szczegó³ach.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_05_10"); //Zrozum, to nic osobistego. Nie p³ac¹ nam za zadawanie pytañ.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_06_10"); //Gdyby wszyscy rozpowiadali o tym transporcie, piraci roznieœliby statek, zanim wpad³ na te ska³y.
};


instance DIA_Baron_CommentWeatherReport (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 6;
	condition	= DIA_Baron_CommentWeatherReport_Condition;
	information	= DIA_Baron_CommentWeatherReport_Info;
	permanent	= false;
	important	= false;
	description = "Znalaz³em notatkê nawigatora.";
};

func int DIA_Baron_CommentWeatherReport_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	if Final_GrottoTrialogueFinished { return false; };
	return Read_NavigatorWeatherLog;
};

func void DIA_Baron_CommentWeatherReport_Info()
{
	AI_Output(hero, self, "DIA_BARON_COMMENT_WEATHER_REPORT_00_15"); //Znalaz³em notatkê nawigatora.
	AI_Output(self, other, "DIA_BARON_COMMENT_WEATHER_REPORT_01_10"); //I?
	AI_Output(hero, self, "DIA_BARON_COMMENT_WEATHER_REPORT_02_15"); //Wynika z niej, ¿e gdyby kapitan pos³ucha³ jego ostrze¿eñ...
	AI_Output(self, other, "DIA_BARON_COMMENT_WEATHER_REPORT_03_10"); //Po fakcie ka¿dy jest m¹dry!
	AI_Output(self, other, "DIA_BARON_COMMENT_WEATHER_REPORT_04_10"); //Nie szargaj imienia kapitana. To by³ porz¹dny cz³owiek.
	AI_Output(self, other, "DIA_BARON_COMMENT_WEATHER_REPORT_05_10"); //Szkoda, ¿e tu zgin¹³.
};

// ************************************************************
// 			  				   EXIT 
// ************************************************************

instance DIA_Rigger_EXIT (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 999;
	condition	= DIA_Rigger_EXIT_Condition;
	information	= DIA_Rigger_EXIT_Info;
	permanent	= true;
	description = DIALOG_ENDE;
};                       

func int DIA_Rigger_EXIT_Condition()
{
	return 1;
};

func void DIA_Rigger_EXIT_Info()
{	
	AI_StopProcessInfos	(self);
};


// -----------------------------------------------------------------------------------

instance DIA_Rigger_MetHermit (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_MetHermit_Condition;
	information	= DIA_Rigger_MetHermit_Info;
	permanent	= false;
	important	= false;
	description = "Spotka³em pustelnika.";
};

func int DIA_Rigger_MetHermit_Condition()
{
	return Npc_KnowsInfo(other, DIA_Hermit_AsceticStory);
};

func void DIA_Rigger_MetHermit_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_MET_HERMIT_00_15"); //Spotka³em pustelnika.
	AI_Output(hero, self, "DIA_RIGGER_MET_HERMIT_01_15"); //Mieszka tu niedaleko.
	AI_Output(self, other, "DIA_RIGGER_MET_HERMIT_02_05"); //Oby nie roœci³ sobie praw do ³adunku ze statku.
	AI_Output(hero, self, "DIA_RIGGER_MET_HERMIT_03_15"); //Chyba mu nie zale¿y na zysku. Staruch postrada³ zmys³y.
	AI_Output(hero, self, "DIA_RIGGER_MET_HERMIT_04_15"); //Ci¹gle coœ mamrocze. Jakby nie móg³ siê otrz¹sn¹æ po katastrofie.
	AI_Output(self, other, "DIA_RIGGER_MET_HERMIT_05_05"); //Mo¿e widzia³, co siê sta³o ze statkiem.
	AI_Output(hero, self, "DIA_RIGGER_HERMIT_WAS_A_MAGE_00_15"); //Pustelnik by³ kiedyœ magiem.
	AI_Output(self, other, "DIA_RIGGER_HERMIT_WAS_A_MAGE_01_05"); //Jak to „by³”?
	AI_Output(hero, self, "DIA_RIGGER_HERMIT_WAS_A_MAGE_02_15"); //Kiedyœ zg³êbia³ magiê, a potem zaszy³ siê na odludziu.
	if Npc_HasItems(other, ItWrMagicFoliant)
	{
		AI_Output(self, other, "DIA_RIGGER_HERMIT_WAS_A_MAGE_03_05"); //To mo¿e ON wyjaœni, o czym jest ta cholerna ksiêga?
	};
};


// ----------------------------- Written note comments -------------------------------

instance DIA_Rigger_CommentSecrecyOrder (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 4;
	condition	= DIA_Rigger_CommentSecrecyOrder_Condition;
	information	= DIA_Rigger_CommentSecrecyOrder_Info;
	permanent	= false;
	important	= false;
	description = "Znalaz³em rozkaz w sprawie ³adunku.";
};

func int DIA_Rigger_CommentSecrecyOrder_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Kapitel >= 2 && Npc_HasItems(other, ItWrReefSecrecyOrder) && Read_SecrecyOrder;
};

func void DIA_Rigger_CommentSecrecyOrder_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_SECRECY_ORDER_00_15"); //Znalaz³em rozkaz w sprawie ³adunku.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_01_05"); //Czyli transport by³ tajny.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_02_05"); //Mi³o wiedzieæ, ¿e ukrywali to przed wszystkimi. A nie tylko przed nami dwoma.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_03_05"); //Czyli Baron ma swoje „powody”, ¿eby robiæ z nas durniów.
	AI_RiggerMoral_AddGreed(self, 20); // MIS_Ascent loot (written notes)
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_04_05"); //To musi byæ coœ cholernie tajnego i cennego. Rêkê sobie dam uci¹æ!
};


instance DIA_Rigger_CommentWeatherReport (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 5;
	condition	= DIA_Rigger_CommentWeatherReport_Condition;
	information	= DIA_Rigger_CommentWeatherReport_Info;
	permanent	= false;
	important	= false;
	description = "Znalaz³em notatkê nawigatora.";
};

func int DIA_Rigger_CommentWeatherReport_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_HasItems(other, ItWrReefNavigatorWeatherLog) && Read_NavigatorWeatherLog;
};

func void DIA_Rigger_CommentWeatherReport_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_WEATHER_REPORT_00_15"); //Znalaz³em notatkê nawigatora.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_01_05"); //Jak morze cofa siê od brzegu, szykuj siê na wielk¹ falê.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_02_05"); //Widzia³em takie na prawie dziesiêæ metrów.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_03_05"); //Tak, prawie dziesiêæ. Potê¿ne fale!
	AI_RiggerMoral_AddFear(self, 5); // MIS_Ascent loot (written notes)
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_04_05"); //A ten statek wyrzuci³o jeszcze wy¿ej. A¿ strach pomyœleæ, jaka to musia³a byæ fala.
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_WEATHER_REPORT_05_15"); //Im bli¿ej brzegu, tym wy¿sze takie fale. Gdyby wyszli dalej w morze, mieliby szansê.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_06_05"); //Ale kapitan uzna³, ¿e rozkaz wa¿niejszy od ¿ycia za³ogi. Jak zawsze.
};


instance DIA_Rigger_CommentSailorLetter (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 6;
	condition	= DIA_Rigger_CommentSailorLetter_Condition;
	information	= DIA_Rigger_CommentSailorLetter_Info;
	permanent	= false;
	important	= false;
	description = "Znalaz³em list marynarza.";
};

func int DIA_Rigger_CommentSailorLetter_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_HasItems(other, ItWrReefSailorLetter) && Read_SailorLetter;
};

func void DIA_Rigger_CommentSailorLetter_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_SAILOR_LETTER_00_15"); //Znalaz³em list marynarza.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SAILOR_LETTER_01_05"); //Myœlisz, ¿e wypada go czytaæ?
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SAILOR_LETTER_02_05"); //A zreszt¹, teraz ju¿ wszystko jedno. Dawaj.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SAILOR_LETTER_03_05"); //Szkoda ch³opa. Co tu wiêcej gadaæ.
};


instance DIA_Rigger_CommentWinchReport (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 7;
	condition	= DIA_Rigger_CommentWinchReport_Condition;
	information	= DIA_Rigger_CommentWinchReport_Info;
	permanent	= false;
	important	= false;
	description = "Znalaz³em raport o awarii wci¹garki.";
};

func int DIA_Rigger_CommentWinchReport_Condition()
{
	if Cargo_WinchDeckReached { return false; };
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_HasItems(other, ItWrReefWinchFaultReport)
		&& Read_WinchFaultReport
		&& !Npc_KnowsInfo(other, DIA_Rigger_Egg);
};

func void DIA_Rigger_CommentWinchReportNoCargo_Info()
{
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_00_05"); //I co to ma znaczyæ? ¯e na pok³adzie nie ma ³adunku?
	AI_PlayAni(self, "R_SCRATCHHEAD");
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_01_05"); //To po co my siê tam pchamy?
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_02_05"); //E, nie. To by³oby zbyt g³upie.
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_03_15"); //Gdyby nie zdo³ali wci¹gn¹æ ³adunku na pok³ad, nie wyszliby w morze.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_04_05"); //No tak, musieli to naprawiæ. Skoro ³adunek jest a¿ tak wa¿ny.
};

func void DIA_Rigger_CommentWinchReportFearTheory_Info()
{
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_FEAR_THEORY_00_05"); //Jeœli mam racjê, ³owili morsk¹ bestiê.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_FEAR_THEORY_01_05"); //A ³añcuch robi³ za wêdkê?
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_FEAR_THEORY_02_05"); //Nic dziwnego, ¿e siê zaciê³o.
};

func void DIA_Rigger_CommentWinchReportGreedTheory_Info()
{
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_GREED_THEORY_00_05"); //Jeœli jednak mam racjê, próbowali wci¹gn¹æ skrzynie ze z³otem.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_GREED_THEORY_01_05"); //Serio nie dali rady?
};

func void DIA_Rigger_CommentWinchReport_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_WINCH_REPORT_00_15"); //Znalaz³em raport o awarii wci¹garki.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_01_05"); //Dopóki nie naprawimy wci¹garki, ³adunku nie podniesiemy...

	if (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_NONE)
	{
		DIA_Rigger_CommentWinchReportNoCargo_Info();
	}
	else if (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_BEAST)
	{
		DIA_Rigger_CommentWinchReportFearTheory_Info();
	}
	else if (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_TREASURE)
	{
		DIA_Rigger_CommentWinchReportGreedTheory_Info();
	};
};


instance DIA_Rigger_CommentCaptainLog (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 8;
	condition	= DIA_Rigger_CommentCaptainLog_Condition;
	information	= DIA_Rigger_CommentCaptainLog_Info;
	permanent	= false;
	important	= false;
	description = "Znalaz³em notatkê kapitana.";
};

func int DIA_Rigger_CommentCaptainLog_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_HasItems(other, ItWrReefCaptainChainLog)
		&& Read_CaptainChainLog
		&& !Npc_KnowsInfo(other, DIA_Rigger_Egg);
};

func void DIA_Rigger_CommentCaptainLogGreedTheory_Info()
{
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_GREED_THEORY_00_05"); //Czemu mag nie chcia³ wci¹gn¹æ skarbów na pok³ad?
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_GREED_THEORY_01_15"); //Chyba coœ wiedzia³.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_GREED_THEORY_02_05"); //Co, skrzynie by³y przeklête?
};

func void DIA_Rigger_CommentCaptainLogFearTheory_Info()
{
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_FEAR_THEORY_00_05"); //Naprawdê ci¹gnêli morsk¹ bestiê na ³añcuchu?
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_FEAR_THEORY_01_05"); //Jeszcze pytanie, kto by kogo poci¹gn¹³!
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_FEAR_THEORY_02_15"); //Co tu pytaæ? Widzimy, jak siê skoñczy³o.
};

func void DIA_Rigger_CommentCaptainLog_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_00_15"); //Znalaz³em notatkê kapitana.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_01_05"); //Zostawiæ ³adunek za burt¹... £añcuch t³ucze o kad³ub...
	AI_PlayAni(self, "R_SCRATCHHEAD");
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_02_05"); //Nic z tego nie rozumiem.

	if (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_TREASURE)
	{
		DIA_Rigger_CommentCaptainLogGreedTheory_Info();
	}
	else if (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_BEAST)
	{
		DIA_Rigger_CommentCaptainLogFearTheory_Info();
	};
};

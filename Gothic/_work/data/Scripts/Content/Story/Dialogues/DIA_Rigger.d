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
	description = "Я встретил отшельника."; 
};

func int DIA_Rigger_MetHermit_Condition()
{
	return Npc_KnowsInfo(other, DIA_Hermit_AsceticStory);
};

func void DIA_Rigger_MetHermit_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_MET_HERMIT_00_15"); //Я встретил отшельника.
	AI_Output(hero, self, "DIA_RIGGER_MET_HERMIT_01_15"); //Он живет тут, неподалеку.
	AI_Output(self, other, "DIA_RIGGER_MET_HERMIT_02_05"); //Надеюсь, он не претендует на груз с корабля.
	AI_Output(hero, self, "DIA_RIGGER_MET_HERMIT_03_15"); //Кажется, ему нет дела до наживы. Старик выжил из ума.
	AI_Output(hero, self, "DIA_RIGGER_MET_HERMIT_04_15"); //Постоянно что-то бормочет. Будто взволнован крушением.
	AI_Output(self, other, "DIA_RIGGER_MET_HERMIT_05_05"); //Может, он видел, что произошло с кораблем.
	AI_Output(hero, self, "DIA_RIGGER_HERMIT_WAS_A_MAGE_00_15"); //Оказывается, отшельник был магом.
	AI_Output(self, other, "DIA_RIGGER_HERMIT_WAS_A_MAGE_01_05"); //Как это - "был"?
	AI_Output(hero, self, "DIA_RIGGER_HERMIT_WAS_A_MAGE_02_15"); //Раньше изучал магию, а потом решил уйти жить на отшибе.
	if Npc_HasItems(other, ItWrMagicFoliant)
	{
		AI_Output(self, other, "DIA_RIGGER_HERMIT_WAS_A_MAGE_03_05"); //Так может ОН объяснит, о чем эта чертова книга?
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
	description = "Я нашел приказ о грузе."; 
};

func int DIA_Rigger_CommentSecrecyOrder_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Kapitel >= 2 && Npc_HasItems(other, ItWrReefSecrecyOrder) && Read_SecrecyOrder;
};

func void DIA_Rigger_CommentSecrecyOrder_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_SECRECY_ORDER_00_15"); //Я нашел приказ о грузе.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_01_05"); //Значит, перевозка была секретной.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_02_05"); //Приятно узнать, что это было тайной для всех. А не только для нас двоих.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_03_05"); //Значит, Барон не просто так держит нас за дураков. У него есть "основания".
	AI_RiggerMoral_AddGreed(self, 20); // MIS_Ascent loot (written notes)
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_04_05"); //Там что-то крайне секретное и крайне ценное, зуб даю!
};


instance DIA_Rigger_CommentWeatherReport (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 5;
	condition	= DIA_Rigger_CommentWeatherReport_Condition;
	information	= DIA_Rigger_CommentWeatherReport_Info;
	permanent	= false;
	important	= false;
	description = "Я нашел записи штурмана."; 
};

func int DIA_Rigger_CommentWeatherReport_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_HasItems(other, ItWrReefNavigatorWeatherLog) && Read_NavigatorWeatherLog;
};

func void DIA_Rigger_CommentWeatherReport_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_WEATHER_REPORT_00_15"); //Я нашел записи штурмана.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_01_05"); //Когда вода отступает от берега - жди большую волну.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_02_05"); //Я видал такие волны под десять метров.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_03_05"); //Под десять. Они огромные!
	AI_RiggerMoral_AddFear(self, 5); // MIS_Ascent loot (written notes)
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_04_05"); //Но этот корабль закинуло сильно выше. Страшно подумать, что за волна такая.
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_WEATHER_REPORT_05_15"); //Такие волны чем ближе к берегу - тем выше. Если бы они отошли от берега - у них был бы шанс.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_06_05"); //Но капитан решил, что приказ важнее жизней команды. Так всегда и бывает.
};


instance DIA_Rigger_CommentSailorLetter (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 6;
	condition	= DIA_Rigger_CommentSailorLetter_Condition;
	information	= DIA_Rigger_CommentSailorLetter_Info;
	permanent	= false;
	important	= false;
	description = "Я нашел письмо матроса."; 
};

func int DIA_Rigger_CommentSailorLetter_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_HasItems(other, ItWrReefSailorLetter) && Read_SailorLetter;
};

func void DIA_Rigger_CommentSailorLetter_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_SAILOR_LETTER_00_15"); //Я нашел письмо матроса.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SAILOR_LETTER_01_05"); //Думаешь, можно прочесть?
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SAILOR_LETTER_02_05"); //А, впрочем, уже не важно. Давай.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SAILOR_LETTER_03_05"); //Жаль мужика. Что тут еще скажешь.
};


instance DIA_Rigger_CommentWinchReport (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 7;
	condition	= DIA_Rigger_CommentWinchReport_Condition;
	information	= DIA_Rigger_CommentWinchReport_Info;
	permanent	= false;
	important	= false;
	description = "Я нашел ведомость о лебедке.";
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
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_00_05"); //И что это значит? Что груза на борту нет?
	AI_PlayAni(self, "R_SCRATCHHEAD");
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_01_05"); //А зачем мы тогда лезем туда?
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_02_05"); //Да нет, это было бы слишком глупо.
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_03_15"); //Если бы они не смогли поднять груз на корабль, то и не вышли бы в море.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_NO_CARGO_04_05"); //Да, должно быть, починили. Раз уж этот груз так важен.
};

func void DIA_Rigger_CommentWinchReportFearTheory_Info()
{
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_FEAR_THEORY_00_05"); //Если я прав, то они ловили морскую бестию.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_FEAR_THEORY_01_05"); //А цепь у них что, была вместо удочки?
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_FEAR_THEORY_02_05"); //Неудивительно, что заклинило.
};

func void DIA_Rigger_CommentWinchReportGreedTheory_Info()
{
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_GREED_THEORY_00_05"); //Если я все же прав, то они пытались поднять сундуки с золотом.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_GREED_THEORY_01_05"); //Ну неужели не смогли?
};

func void DIA_Rigger_CommentWinchReport_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_WINCH_REPORT_00_15"); //Я нашел ведомость о лебедке.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WINCH_REPORT_01_05"); //До ремонта лебедки груз не поднять...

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
	description = "Я нашел записи капитана.";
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
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_GREED_THEORY_00_05"); //Почему маг не хотел поднимать сокровища на борт?
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_GREED_THEORY_01_15"); //Похоже, он что-то знал.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_GREED_THEORY_02_05"); //Сундуки что, были прокляты?
};

func void DIA_Rigger_CommentCaptainLogFearTheory_Info()
{
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_FEAR_THEORY_00_05"); //Неужели тварь морскую цепью тащили?
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_FEAR_THEORY_01_05"); //Хотя это еще как посмотреть, кто бы кого потащил!
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_FEAR_THEORY_02_15"); //А что тут смотреть? Итоги мы видим.
};

func void DIA_Rigger_CommentCaptainLog_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_00_15"); //Я нашел записи капитана.
	AI_ReadFakeScroll(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_01_05"); //Оставить груз за бортом... Цепь бьет по корпусу...
	AI_PlayAni(self, "R_SCRATCHHEAD");
	AI_Output(self, other, "DIA_RIGGER_COMMENT_CAPTAIN_LOG_02_05"); //Ничего не понимаю.

	if (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_TREASURE)
	{
		DIA_Rigger_CommentCaptainLogGreedTheory_Info();
	}
	else if (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_BEAST)
	{
		DIA_Rigger_CommentCaptainLogFearTheory_Info();
	};
};

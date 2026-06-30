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


// ----------------------------- Written note comments -------------------------------

instance DIA_Rigger_CommentSecrecyOrder (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 4;
	condition	= DIA_Rigger_CommentSecrecyOrder_Condition;
	information	= DIA_Rigger_CommentSecrecyOrder_Info;
	permanent	= false;
	important	= false;
	description = "Я нашёл приказ о грузе."; 
};

func int DIA_Rigger_CommentSecrecyOrder_Condition()
{
	return Npc_HasItems(other, ItWrReefSecrecyOrder) && Read_SecrecyOrder;
};

func void DIA_Rigger_CommentSecrecyOrder_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_SECRECY_ORDER_00_15"); //Я нашел приказ о грузе.
	AI_ReadFakeNote(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_01_05"); //Значит, перевозка была секретной.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_02_05"); //Приятно узнать, что это было тайной для всех. А не только для нас двоих.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SECRECY_ORDER_03_05"); //Значит, Барон не просто так держит нас за дураков. У него есть "основания".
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
	description = "Я нашёл записи штурмана."; 
};

func int DIA_Rigger_CommentWeatherReport_Condition()
{
	return Npc_HasItems(other, ItWrReefNavigatorWeatherLog) && Read_NavigatorWeatherLog;
};

func void DIA_Rigger_CommentWeatherReport_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_WEATHER_REPORT_00_15"); //Я нашел записи штурмана.
	AI_ReadFakeNote(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_01_05"); //Когда вода отступает от берега - жди большую волну.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_02_05"); //Я видал такие волны под десять метров.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_WEATHER_REPORT_03_05"); //Под десять. Они огромные!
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
	description = "Я нашёл письмо матроса."; 
};

func int DIA_Rigger_CommentSailorLetter_Condition()
{
	return Npc_HasItems(other, ItWrReefSailorLetter) && Read_SailorLetter;
};

func void DIA_Rigger_CommentSailorLetter_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_COMMENT_SAILOR_LETTER_00_15"); //Я нашел письмо матроса.
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SAILOR_LETTER_01_05"); //Думаешь, можно прочесть?
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SAILOR_LETTER_02_05"); //А, впрочем, уже не важно. Давай.
	AI_ReadFakeNote(self, 1);
	AI_Output(self, other, "DIA_RIGGER_COMMENT_SAILOR_LETTER_03_05"); //Жаль мужика. Что тут еще скажешь.
};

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
	return 1;
};

func void DIA_Baron_EXIT_Info()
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

// ----------------------------- Written note comments -------------------------------

instance DIA_Baron_CommentSecrecyOrder (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 5;
	condition	= DIA_Baron_CommentSecrecyOrder_Condition;
	information	= DIA_Baron_CommentSecrecyOrder_Info;
	permanent	= false;
	important	= false;
	description = "Я нашел приказ о грузе."; 
};

func int DIA_Baron_CommentSecrecyOrder_Condition()
{
	return Read_SecrecyOrder;
};

func void DIA_Baron_CommentSecrecyOrder_Info()
{
	AI_Output(hero, self, "DIA_BARON_COMMENT_SECRECY_ORDER_00_15"); //Я нашел приказ о грузе.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_01_10"); //И что?
	AI_Output(hero, self, "DIA_BARON_COMMENT_SECRECY_ORDER_02_15"); //Тут говорится, что груз - это военная тайна.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_03_10"); //Значит, так оно и есть.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_04_10"); //Я же не просто так вам не говорю подробностей о нем.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_05_10"); //Ты пойми, ничего личного. Тут платят не за лишние вопросы.
	AI_Output(self, other, "DIA_BARON_COMMENT_SECRECY_ORDER_06_10"); //Если бы все болтали об этой перевозке - пираты бы разгромили корабль еще раньше, чем он нарвался на эти скалы.
};


instance DIA_Baron_CommentWeatherReport (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 6;
	condition	= DIA_Baron_CommentWeatherReport_Condition;
	information	= DIA_Baron_CommentWeatherReport_Info;
	permanent	= false;
	important	= false;
	description = "Я нашел записи штурмана."; 
};

func int DIA_Baron_CommentWeatherReport_Condition()
{
	return Read_NavigatorWeatherLog;
};

func void DIA_Baron_CommentWeatherReport_Info()
{
	AI_Output(hero, self, "DIA_BARON_COMMENT_WEATHER_REPORT_00_15"); //Я нашел записи штурмана.
	AI_Output(self, other, "DIA_BARON_COMMENT_WEATHER_REPORT_01_10"); //И?
	AI_Output(hero, self, "DIA_BARON_COMMENT_WEATHER_REPORT_02_15"); //Из них ясно, что если бы капитан прислушался к его предупреждениям...
	AI_Output(self, other, "DIA_BARON_COMMENT_WEATHER_REPORT_03_10"); //Задним числом всем все ясно!
	AI_Output(self, other, "DIA_BARON_COMMENT_WEATHER_REPORT_04_10"); //Не надо очернять капитана. Он был достойным человеком.
	AI_Output(self, other, "DIA_BARON_COMMENT_WEATHER_REPORT_05_10"); //Жаль, что погиб тут.
};

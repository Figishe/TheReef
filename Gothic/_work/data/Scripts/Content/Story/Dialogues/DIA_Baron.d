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

instance DIA_Baron_Crossbow (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 3;
	condition	= DIA_Baron_Crossbow_Condition;
	information	= DIA_Baron_Crossbow_Info;
	permanent	= 0;
	important 	= 0;
	description = "Какой у тебя большой арбалет!";
};                       

func int DIA_Baron_Crossbow_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat);
};

func void DIA_Baron_Crossbow_Info()
{	
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_00_15"); //Какой у тебя большой арбалет!
	AI_Output(self, hero, "DIA_BARON_CROSSBOW_01_10"); //Люблю поохотиться. Это успокаивает. А потом можно с холодной головой делами заниматься.
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_02_15"); //Можешь научить меня стрелять из арбалета?
	AI_Output(self, hero, "DIA_BARON_CROSSBOW_03_10"); //Тебя? Не пойми неправильно, но ты еще вчера был под стражей. А с такой игрушкой можно наворотить дел.
};
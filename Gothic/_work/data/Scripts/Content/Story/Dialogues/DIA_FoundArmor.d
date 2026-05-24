instance DIA_Rigger_GrottoArmorFoundAlone (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GrottoArmorFoundAlone_Condition;
	information	= DIA_Rigger_GrottoArmorFoundAlone_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Rigger_GrottoArmorFoundAlone_Condition()
{
    if Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksOnCape) { return FALSE; };

	var C_ITEM armor;
	armor = Npc_GetEquippedArmor(hero);
	return Hlp_IsItem(armor, RF_ARMOR_GROTTO);
};

func void DIA_Rigger_GrottoArmorFoundAlone_Info()
{
	AI_Output(self, other, "DIA_RIGGER_GROTTO_ARMOR_FOUND_ALONE_00_05"); //Где ты успел найти доспех?
	AI_Output(hero, self, "DIA_RIGGER_GROTTO_ARMOR_FOUND_ALONE_01_15"); //Залез в грот под мысом. Там был чей-то тайник.
	AI_Output(self, other, "DIA_RIGGER_GROTTO_ARMOR_FOUND_ALONE_02_05"); //Уверен, что пиратский!
    AI_StopProcessInfos(self);
};

instance DIA_Baron_GrottoArmorStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_GrottoArmorStatus_Condition;
	information	= DIA_Baron_GrottoArmorStatus_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Baron_GrottoArmorStatus_Condition()
{
	var C_ITEM armor;
	armor = Npc_GetEquippedArmor(hero);
	return Hlp_IsItem(armor, RF_ARMOR_GROTTO);
};

func void DIA_Baron_GrottoArmorStatus_Info()
{
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_00_10"); //Этот доспех. Где ты нашел его?
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_01_10"); //Вы же искали доски. Кого вы там ограбили?
	AI_Output(hero, self, "DIA_BARON_GROTTO_ARMOR_STATUS_02_15"); //Я нашел пиратский тайник. И там в сундуке был этот доспех.
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_03_10"); //Неплохая находка, хотя тебе и не по статусу носить их. 
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_04_10"); //Впрочем, мы не в городе. Отложим формальности, сейчас важно другое.
	AI_StopProcessInfos(self);
};
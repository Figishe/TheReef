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

instance DIA_Baron_CampArmorStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CampArmorStatus_Condition;
	information	= DIA_Baron_CampArmorStatus_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Baron_CampArmorStatus_Condition()
{
	if Npc_KnowsInfo(hero, DIA_Baron_GrottoArmorStatus) { return false; };
	var C_ITEM armor;
	armor = Npc_GetEquippedArmor(hero);
	return Hlp_IsItem(armor, RF_ARMOR_CAMP);
};

func void DIA_Baron_CampArmorStatus_Info()
{
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_00_10"); //Этот доспех. Где ты нашел его?
	AI_Output(hero, self, "DIA_BARON_CAMP_ARMOR_STATUS_00_15"); //Он лежал в этой хижине.
	AI_Output(self, other, "DIA_BARON_CAMP_ARMOR_STATUS_01_10"); //Тут был старый аванпост. Поразительно, что его не разграбили.
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_03_10"); //Неплохая находка, хотя тебе и не по статусу носить их.
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_04_10"); //Впрочем, мы не в городе. Отложим формальности, сейчас важно другое.
	AI_StopProcessInfos(self);
};



instance DIA_Rigger_BarnArmorStatus (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_BarnArmorStatus_Condition;
	information	= DIA_Rigger_BarnArmorStatus_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Rigger_BarnArmorStatus_Condition()
{
	var C_ITEM armor;
	armor = Npc_GetEquippedArmor(hero);
	return Hlp_IsItem(armor, RF_ARMOR_BARN);
};

func void DIA_Rigger_BarnArmorStatus_Info()
{
	AI_Output(self, other, "DIA_RIGGER_BARN_ARMOR_STATUS_00_05"); //Вот это штаны! Ты времени даром не теряешь!
	Info_ClearChoices	(DIA_Rigger_BarnArmorStatus);
	Info_AddChoice		(DIA_Rigger_BarnArmorStatus,"Это лучшие штаны. Получше твоих!",DIA_Rigger_BarnArmorStatusBraggart);
	Info_AddChoice		(DIA_Rigger_BarnArmorStatus,"Штаны как штаны. Лучше, чем ничего.",DIA_Rigger_BarnArmorStatusHumble);
};


func void DIA_Rigger_BarnArmorStatusHumble()
{
	AI_Output(hero, self, "DIA_RIGGER_BARN_ARMOR_STATUS_HUMBLE_00_15"); //Штаны как штаны. Лучше, чем ничего.
	AI_Output(hero, self, "DIA_RIGGER_BARN_ARMOR_STATUS_HUMBLE_01_15"); //Вы же мне толком не дали времени подготовиться к этой авантюре.
	AI_Output(self, other, "DIA_RIGGER_BARN_ARMOR_STATUS_HUMBLE_02_05"); //Да, я тоже только веревки и успел взять. Суета.
	Info_ClearChoices	(DIA_Rigger_BarnArmorStatus);
	AI_StopProcessInfos(self);
};


func void DIA_Rigger_BarnArmorStatusBraggart()
{
	AI_Output(hero, self, "DIA_RIGGER_BARN_ARMOR_STATUS_BRAGGART_00_15"); //Это лучшие штаны. Получше твоих!
	AI_Output(self, other, "DIA_RIGGER_BARN_ARMOR_STATUS_BRAGGART_01_05"); //Ага, давай, не зазнавайся!
	Info_ClearChoices	(DIA_Rigger_BarnArmorStatus);
	AI_StopProcessInfos(self);
};

instance DIA_Rigger_CampArmorFound (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 5;
	condition	= DIA_Rigger_CampArmorFound_Condition;
	information	= DIA_Rigger_CampArmorFound_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_CampArmorFound_Condition()
{
	if Npc_KnowsInfo(hero, DIA_Rigger_GrottoArmorFoundAlone) 
	|| Npc_KnowsInfo(hero, DIA_Baron_GrottoArmorStatus) 
	{ 
		return false; 
	};
	var C_ITEM armor;
	armor = Npc_GetEquippedArmor(hero);
	return Hlp_IsItem(armor, RF_ARMOR_CAMP);
};

func void DIA_Rigger_CampArmorFound_Info()
{
	AI_Output(self, other, "DIA_RIGGER_CAMP_ARMOR_FOUND_00_05"); //Где ты успел найти доспех?
	AI_Output(hero, self, "DIA_RIGGER_CAMP_ARMOR_FOUND_01_15"); //Он лежал в хижине, где мы встали лагерем.
	AI_Output(self, other, "DIA_RIGGER_CAMP_ARMOR_FOUND_02_05"); //Неплохо ты обжился!
	AI_StopProcessInfos(self);
};

// ------------------ Debug -------------------

func void MIS_Debug_Finish_FoundArmorGrotto()
{
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GrottoArmorFoundAlone, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_GrottoArmorStatus, TRUE);
};

func void MIS_Debug_Finish_FoundArmorBarn()
{
    MIS_Debug_SetKnowsInfo(DIA_Rigger_BarnArmorStatus, TRUE);
};

func void MIS_Debug_Clear_FoundArmor()
{
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GrottoArmorFoundAlone, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_GrottoArmorStatus, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_BarnArmorStatus, FALSE);
};

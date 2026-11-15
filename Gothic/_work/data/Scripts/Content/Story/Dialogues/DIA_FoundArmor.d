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
	AI_Output(self, other, "DIA_RIGGER_GROTTO_ARMOR_FOUND_ALONE_00_05"); //Gdzieœ ty zd¹¿y³ znaleŸæ zbrojê?
	AI_Output(hero, self, "DIA_RIGGER_GROTTO_ARMOR_FOUND_ALONE_01_15"); //Wlaz³em do groty pod cyplem. Ktoœ mia³ tam skrytkê.
	AI_Output(self, other, "DIA_RIGGER_GROTTO_ARMOR_FOUND_ALONE_02_05"); //Na pewno piracka!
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
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_00_10"); //Ta zbroja. Gdzie j¹ znalaz³eœ?
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_01_10"); //Mieliœcie szukaæ desek. Kogoœcie tam obrabowali?
	AI_Output(hero, self, "DIA_BARON_GROTTO_ARMOR_STATUS_02_15"); //Znalaz³em pirack¹ skrytkê. Ta zbroja by³a w skrzyni.
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_03_10"); //Niez³e znalezisko, choæ taka zbroja nie przystoi komuœ o twojej pozycji.
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_04_10"); //Zreszt¹ nie jesteœmy w mieœcie. Od³ó¿my formalnoœci, mamy teraz wa¿niejsze sprawy.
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
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_00_10"); //Ta zbroja. Gdzie j¹ znalaz³eœ?
	AI_Output(hero, self, "DIA_BARON_CAMP_ARMOR_STATUS_00_15"); //Le¿a³a w tej chacie.
	AI_Output(self, other, "DIA_BARON_CAMP_ARMOR_STATUS_01_10"); //By³a tu kiedyœ stra¿nica. A¿ dziw, ¿e jej nie spl¹drowano.
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_03_10"); //Niez³e znalezisko, choæ taka zbroja nie przystoi komuœ o twojej pozycji.
	AI_Output(self, other, "DIA_BARON_GROTTO_ARMOR_STATUS_04_10"); //Zreszt¹ nie jesteœmy w mieœcie. Od³ó¿my formalnoœci, mamy teraz wa¿niejsze sprawy.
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
	AI_Output(self, other, "DIA_RIGGER_BARN_ARMOR_STATUS_00_05"); //Ale portki! Nie tracisz czasu!
	Info_ClearChoices	(DIA_Rigger_BarnArmorStatus);
	Info_AddChoice		(DIA_Rigger_BarnArmorStatus,"Najlepsze portki! Lepsze od twoich!",DIA_Rigger_BarnArmorStatusBraggart);
	Info_AddChoice		(DIA_Rigger_BarnArmorStatus,"Portki jak portki. Lepsze ni¿ nic.",DIA_Rigger_BarnArmorStatusHumble);
};


func void DIA_Rigger_BarnArmorStatusHumble()
{
	AI_Output(hero, self, "DIA_RIGGER_BARN_ARMOR_STATUS_HUMBLE_00_15"); //Portki jak portki. Lepsze ni¿ nic.
	AI_Output(hero, self, "DIA_RIGGER_BARN_ARMOR_STATUS_HUMBLE_01_15"); //Ledwo daliœcie mi chwilê, ¿eby siê przygotowaæ do tej awantury.
	AI_Output(self, other, "DIA_RIGGER_BARN_ARMOR_STATUS_HUMBLE_02_05"); //Ta, ja te¿ zd¹¿y³em tylko chwyciæ liny. Ale by³ m³yn.
	Info_ClearChoices	(DIA_Rigger_BarnArmorStatus);
	AI_StopProcessInfos(self);
};


func void DIA_Rigger_BarnArmorStatusBraggart()
{
	AI_Output(hero, self, "DIA_RIGGER_BARN_ARMOR_STATUS_BRAGGART_00_15"); //Najlepsze portki! Lepsze od twoich!
	AI_Output(self, other, "DIA_RIGGER_BARN_ARMOR_STATUS_BRAGGART_01_05"); //Ta, jasne. Tylko nie zadzieraj nosa!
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
	AI_Output(self, other, "DIA_RIGGER_CAMP_ARMOR_FOUND_00_05"); //Gdzieœ ty zd¹¿y³ znaleŸæ zbrojê?
	AI_Output(hero, self, "DIA_RIGGER_CAMP_ARMOR_FOUND_01_15"); //Le¿a³a w chacie, w której rozbiliœmy obóz.
	AI_Output(self, other, "DIA_RIGGER_CAMP_ARMOR_FOUND_02_05"); //NieŸle siê urz¹dzi³eœ!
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

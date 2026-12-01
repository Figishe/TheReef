// ************************************************************
// 						Headache herbs
// ************************************************************

func void MIS_WindCatcher_LogHerbsAndWingsRelation()
{
	if !Knows_GetBFWings { 
		// @HACK: can't reference DIA_Hermit_WindcatcherWhatWings from here so check the global bool modified in same dia
		return; 
	};

	if Npc_KnowsInfo(hero, DIA_Hermit_HerbsAsk) {
		Log_AddEntry(TOPIC_WINGS, "Móg³bym przynieœæ pustelnikowi skrzyd³a krwiopijcy w podziêce za zio³a.");
	} else if Npc_KnowsInfo(hero, DIA_Hermit_HerbsStolen) {
		Log_AddEntry(TOPIC_WINGS, "Mo¿e jeœli przyniosê pustelnikowi skrzyd³a krwiopijcy, przestanie glêdziæ o d³ugu.");
	};
};

instance DIA_Hermit_HerbsAsk (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_HerbsAsk_Condition;
	information	= DIA_Hermit_HerbsAsk_Info;
	permanent	= 0;
	description	= "Masz jakieœ zio³a na ból g³owy?";
};

func int DIA_Hermit_HerbsAsk_Condition()
{
	if (MIS_Headache_status != MIS_ACTIVE)
	{
		return FALSE;
	};

	if (Npc_HasItems(hero, ItPl_HeadacheHerb) > 0)
	{
		return FALSE;
	};

	return TRUE;
};

func void DIA_Hermit_HerbsAsk_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_HERBS_ASK_00_15"); //Masz jakieœ zio³a na ból g³owy?
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_01_04"); //Mam, mam zió³ka. Zajrzyj na grz¹dkê! Dwóch listków mi nie ¿al.
	AI_LogToDiary(TOPIC_HEADACHE, "Pustelnik pozwoli³ mi zerwaæ trochê zió³ uzdrawiaj¹cych ze swojej grz¹dki. Zaniosê je Baronowi.");
	AI_StopProcessInfos(self);
	MIS_WindCatcher_LogHerbsAndWingsRelation();
};

instance DIA_Hermit_HerbsStolen (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 2;
	condition	= DIA_Hermit_HerbsStolen_Condition;
	information	= DIA_Hermit_HerbsStolen_Info;
	permanent	= FALSE;
	important   = TRUE;
};

func int DIA_Hermit_HerbsStolen_Condition()
{
	if (MIS_Headache_status != MIS_ACTIVE)
	{
		return FALSE;
	};

	if (Npc_KnowsInfo(hero, DIA_Hermit_HerbsAsk))
	{
		return FALSE;
	};

	return (Npc_HasItems(hero, ItPl_HeadacheHerb) > 0);
};

func void DIA_Hermit_HerbsStolen_Info()
{
	AI_Output(self, other, "DIA_HERMIT_HERBS_STOLEN_00_04"); //Wzi¹³eœ... zerwa³eœ bez pytania. D³u¿ek, d³u¿ek...
	AI_Output(hero, self, "DIA_HERMIT_HERBS_STOLEN_01_15"); //Co? Mówisz o zio³ach?
	AI_Output(self, other, "DIA_HERMIT_HERBS_STOLEN_02_04"); //D³u¿ek! D³u¿ek...
	AI_LogToDiary(TOPIC_HEADACHE, "Pustelnik wci¹¿ mówi o d³ugu. Chyba nie spodoba³o mu siê, ¿e zerwa³em kilka liœci z jego grz¹dki.");
	HermitMutterTheme = MUTTER_HERBS_STOLEN;
	AI_StopProcessInfos(self);
	MIS_WindCatcher_LogHerbsAndWingsRelation();
};


instance DIA_Baron_HeadacheStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 998;
	condition	= DIA_Baron_HeadacheStatus_Condition;
	information	= DIA_Baron_HeadacheStatus_Info;
	permanent	= true;
	important	= false;
	description = "Jaki jest plan?";
};

func int DIA_Baron_HeadacheStatus_Condition()
{
	return (MIS_Headache_status == MIS_ACTIVE);
};

func void DIA_Baron_HeadacheStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Jaki jest plan?
	DIA_Baron_TryAbortIfHeadache();
};



// ------------------ Debug -------------------

func void MIS_Debug_Clear_Headache()
{
	MIS_Headache_status = MIS_INACTIVE;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsStolen, FALSE);
	Wld_SendTrigger("MOVER_HEADACHE_HERBS_HIDE");
};

func void MIS_Debug_Finish_Headache()
{
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsStolen, FALSE);
	MIS_Headache_status = MIS_COMPLETED;
};

var int HarpiesAttackedCamp;
var int HeroDefeatedHarpiesInFortEarlier;

instance Harpie_Fort_1 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Fort_2 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Fort_3 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Camp_1 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Camp_2 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

func void MIS_Crossbow_StartHarpieAttackMonitor()
{
    FF_ApplyOnceExt(TRIGGER_HARPIE_ATTACK, 5000, -1);
};

func void MIS_Crossbow_StopHarpieAttackMonitor()
{
    FF_RemoveAll(TRIGGER_HARPIE_ATTACK);
};

func void TRIGGER_HARPIE_ATTACK()
{
    if (MIS_Headache_status != MIS_ACTIVE || HarpiesAttackedCamp) { return; };
    if (Npc_HasItems(hero, ItPl_HeadacheHerb) <= 0) { return; };

    var C_NPC fortHarpie1; fortHarpie1 = Hlp_GetNpc(Harpie_Fort_1);
    var C_NPC fortHarpie2; fortHarpie2 = Hlp_GetNpc(Harpie_Fort_2);

    LogOnscreen("TRIGGER_HARPIE_ATTACK");
    HarpiesAttackedCamp = true;
    MIS_Crossbow_StopHarpieAttackMonitor();
    HeroDefeatedHarpiesInFortEarlier = Npc_IsDead(fortHarpie1) || Npc_IsDead(fortHarpie2);

    Wld_InsertNpc(Harpie_Camp_1, "CAMP_HARPIE_01");
    Wld_InsertNpc(Harpie_Camp_2, "CAMP_HARPIE_02");

    if !Npc_IsDead(fortHarpie1)
    {
        AI_Teleport(fortHarpie1, "CAMP_HARPIE_02");
    };

    if !Npc_IsDead(fortHarpie2)
    {
        AI_Teleport(fortHarpie2, "CAMP_HARPIE_03");
    };

    if !(HeroDefeatedHarpiesInFortEarlier)
    {
        Wld_InsertItem(ItRw_Crossbow_Baron, "NEST_CROSSBOW");
        Npc_RemoveInvItem(Baron, ItRw_Crossbow_Baron);
		Baron.fight_tactic	=	FAI_HUMAN_STRONG;
        MIS_Crossbow_status = MIS_ACTIVE;
    };

    Npc_ExchangeRoutine(Rigger, "camp_harpie_attack");

    RunWorldTimeUntilFrozen(TIME_RAIN_END_H, TIME_RAIN_END_M);
};

instance DIA_Baron_PrepareHarpieAttackHook (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 100;
	condition	= DIA_Baron_PrepareHarpieAttackHook_Condition;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_PrepareHarpieAttackHook_Condition()
{
    if (MIS_Headache_status != MIS_ACTIVE || HarpiesAttackedCamp) { return false; };
	LogOnscreen("StartHarpieAttackMonitor");
	MIS_Crossbow_StartHarpieAttackMonitor(); // HOOK: side effect!
	return false;
};

// part of Ascent mission, placed here for linking fix
func void DIA_Rigger_AscentToMiddle_Info()
{
    MIS_Ascent_Level = 1;
    TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_00_05"); //Ledwo skoñczy³em z drabin¹, s³yszê ha³as przy obozie.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_01_05"); //No to tu pogna³em!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_02_05"); //Dobra, pójdê wytyczyæ drogê wy¿ej.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_03_05"); //Tam ju¿ trzeba bêdzie zaczepiæ liny o sam¹ rafê.

    TRIA_Next(Baron);
    AI_TurnToNpc(self, Rigger);
    AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_04_10"); //Ruszaj. Musimy skoñczyæ przed zachodem s³oñca.

    TRIA_Next(Rigger);
    AI_TurnToNpc(self, hero);
    AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_05_05"); //Bosmanie, chodŸ ze mn¹, przyda siê pomoc.
    AI_LogToDiary(TOPIC_ASCENT, "Wêze³ zamocowa³ pierwsz¹ drabinê. Wy¿ej bêdzie trzeba zaczepiæ liny o sam¹ rafê. Prosi mnie o pomoc.");
    Wld_SendTrigger("LADDER_L0_L1_MOVER");
    Npc_ExchangeRoutine(Rigger, "reef_level1_show_foliant");

    TRIA_Finish();
    AI_StopProcessInfos(self);
};

func void DIA_Baron_CrossbowHeadache_Info()
{
	AI_Output(self, other, "DIA_BARON_CROSSBOW_HEADACHE_00_10"); //I tak mi g³owa pêka, a tu jeszcze te paskudy!
	AI_Output(self, other, "DIA_BARON_CROSSBOW_HEADACHE_01_10"); //Znalaz³eœ coœ na ból g³owy?
	AI_Output(hero, self, "DIA_BARON_HERBS_DELIVERED_00_15"); //Przynios³em ci zio³a uzdrawiaj¹ce.
	AI_Output(self, other, "DIA_BARON_HERBS_DELIVERED_01_10"); //Nareszcie! Dawaj je tutaj.
	DIA_Baron_ReceiveHeadacheHerbs();
};


instance DIA_Baron_CrossbowStolen (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CrossbowStolen_Condition;
	information	= DIA_Baron_CrossbowStolen_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CrossbowStolen_Condition()
{
    if !(HarpiesAttackedCamp && !HeroDefeatedHarpiesInFortEarlier) { return false; };

	return Npc_GetDistToWP(Baron, "CAMP_REACHED_BARON") < Dist_WaypointMid && Npc_GetDistToWP(Rigger, "CAMP_REACHED_RIGGER") < Dist_WaypointMid;
};

func void DIA_Baron_CrossbowStolen_Info()
{
    TRIA_Invite(Rigger);
    TRIA_Start();
    TRIA_Next(Baron);
    AI_GotoWP(Rigger, "CAMP_REACHED_RIGGER");
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_00_10"); //Co za bestie!
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_01_10"); //Moja kusza! Nim zd¹¿y³em zareagowaæ, ta paskuda j¹ porwa³a i odlecia³a!

    TRIA_Next(Rigger);
    AI_TurnToNpc(self, other);
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_02_05"); //Widzia³em! Us³ysza³em ha³as, przybieg³em i zobaczy³em, jak harpia leci z ni¹ gdzieœ na górê!
    
    TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_03_10"); //Tam, na ska³ach, s¹ ruiny starego fortu. Chyba siê tam gnie¿d¿¹.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_04_10"); //Na pewno tam j¹ zanios³y!
	Log_CreateTopic(TOPIC_CROSSBOW, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_CROSSBOW, LOG_RUNNING);
	AI_LogToDiary(TOPIC_CROSSBOW, "Harpia porwa³a kuszê Barona. Jego zdaniem harpie gnie¿d¿¹ siê w ruinach starego fortu nad obozem.");

    DIA_Baron_CrossbowHeadache_Info();
    DIA_Rigger_AscentToMiddle_Info();
};

func void DIA_Baron_CrossbowStatus_Info()
{
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STATUS_00_10"); //A jeœli nie masz nic do roboty, spróbuj odzyskaæ moj¹ kuszê.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STATUS_01_10"); //Sam jeszcze nie dam rady. Chocia¿ ju¿ mi lepiej.
};


instance DIA_Baron_CrossbowLucky (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CrossbowLucky_Condition;
	information	= DIA_Baron_CrossbowLucky_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CrossbowLucky_Condition()
{
    if !(HarpiesAttackedCamp && HeroDefeatedHarpiesInFortEarlier) { return false; };

	return Npc_GetDistToWP(Baron, "CAMP_REACHED_BARON") < Dist_WaypointMid && Npc_GetDistToWP(Rigger, "CAMP_REACHED_RIGGER") < Dist_WaypointMid;
};

func void DIA_Baron_CrossbowLucky_Info()
{
    TRIA_Invite(Rigger);
    TRIA_Start();
    
	AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_00_10"); //Co za bestie! O ma³o nie porwa³y mojej kuszy!

    TRIA_Next(Rigger);
    AI_TurnToNpc(self, Baron);
	AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_01_05"); //Pewnie zlecia³y siê po katastrofie. Harpie lubi¹ takie rzeczy.

    TRIA_Next(Baron);
    AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_02_10"); //Miejcie siê na bacznoœci! Nie wiemy, ile ich tu jeszcze jest.

    if (HeroDefeatedHarpiesInFortEarlier)
    {
        AI_Output(hero, self, "DIA_BARON_CROSSBOW_LUCKY_03_15"); //Te¿ ju¿ parê widzia³em. Uda³o mi siê je wykoñczyæ.
        TRIA_Next(Baron);
        AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_04_10"); //Tak ci siê spodoba³o polowanie?
        TRIA_Next(Rigger);
        AI_TurnToNpc(self, hero);
        AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_05_05"); //Polujcie sobie, na co chcecie, ale ja harpii na pewno jeœæ nie bêdê!
    };

    TRIA_Next(Baron);
    DIA_Baron_CrossbowHeadache_Info();
    DIA_Rigger_AscentToMiddle_Info();
};


instance DIA_Baron_CrossbowReturn (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_CrossbowReturn_Condition;
	information	= DIA_Baron_CrossbowReturn_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CrossbowReturn_Condition()
{
	return HarpiesAttackedCamp && Npc_HasItems(hero, ItRw_Crossbow_Baron) > 0 && Npc_KnowsInfo(hero, DIA_Baron_CrossbowStolen);
};

func void DIA_Baron_CrossbowReturn_Info()
{
	AI_Output(self, other, "DIA_BARON_CROSSBOW_RETURN_00_10"); //Moja kusza! Znalaz³eœ j¹!
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_RETURN_01_15"); //Tak, harpie zanios³y j¹ do starego fortu. Maj¹ tam gniazdo.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_RETURN_02_10"); //Odwa¿ny z ciebie ch³opak. Harpie to powa¿ni przeciwnicy.
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_RETURN_03_15"); //Trochê ju¿ w ¿yciu widzia³em. S¹ gorsze rzeczy ni¿ harpie.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_RETURN_04_10"); //Dziêkujê. Bez kuszy w takich miejscach ³atwo o k³opoty.
    B_GiveInvItems(other, self, ItRw_Crossbow_Baron, 1);
	Baron.fight_tactic	=	FAI_HUMAN_RANGED;
    MIS_Crossbow_status = MIS_COMPLETED;
    Log_SetTopicStatus(TOPIC_CROSSBOW, LOG_SUCCESS);
    AI_LogToDiary(TOPIC_CROSSBOW, "Znalaz³em kuszê w gnieŸdzie harpii. Baron jest znów uzbrojony. Drugi raz harpie nas nie zaskocz¹!");
    AI_EquipBestRangedWeapon(self);
    AI_StopProcessInfos(self);
};

instance DIA_Baron_DutyProposal (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_DutyProposal_Condition;
	information	= DIA_Baron_DutyProposal_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_DutyProposal_Condition()
{
	if (MIS_Ascent_status != MIS_ACTIVE) { return false; };
	return Npc_KnowsInfo(other, DIA_Baron_CrossbowReturn);
};

func void DIA_Baron_DutyProposal_Info()
{
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_00_10"); //S³uchaj, mo¿e chcia³byœ zaci¹gn¹æ siê na s³u¿bê w moim zamku?
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_01_10"); //Znalaz³bym ci zajêcie. I ¿o³du bym ci nie posk¹pi³.
	AI_Output(hero, self, "DIA_BARON_DUTY_PROPOSAL_02_15"); //Zastanowiê siê nad t¹ propozycj¹.
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_03_10"); //Zastanów siê, masz czas.
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_04_10"); //Ale powiem ci jedno: skoñcz z tymi podejrzanymi interesami w porcie.
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_05_10"); //Rozgarniêty z ciebie ch³opak, a marnujesz sobie ¿ycie. Wiesz, ¿e mogli ciê pos³aæ do Górniczej Doliny?
	AI_Output(hero, self, "DIA_BARON_DUTY_PROPOSAL_06_15"); //Wiem.
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_07_10"); //Dobrze, idŸ. SprawdŸ, jak idzie Wêz³owi.
	AI_StopProcessInfos(self);
};

instance DIA_Rigger_BaronUnarmedFact (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_BaronUnarmedFact_Condition;
	information	= DIA_Rigger_BaronUnarmedFact_Info;
	permanent	= false;
	important	= false;
	description = "Baron zosta³ bez kuszy.";
};

func int DIA_Rigger_BaronUnarmedFact_Condition()
{
	if Kapitel < 2 { return false; };
	if (MIS_Crossbow_status != MIS_ACTIVE) { return false; };
	if !Npc_KnowsInfo(other, DIA_Baron_CrossbowStolen) { return false; };
	if !Npc_KnowsInfo(other, DIA_Rigger_AscentFoliantFound) { return false; };
	return C_RiggerFarEnoughFromBaronForPrivate();
};

func void DIA_Rigger_BaronUnarmedFact_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_BARON_UNARMED_FACT_00_15"); //Baron zosta³ bez kuszy.
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_FACT_01_05"); //Zauwa¿y³em. I co o tym myœlisz?

	Info_ClearChoices(DIA_Rigger_BaronUnarmedFact);

	Info_AddChoice(DIA_Rigger_BaronUnarmedFact, "Jeœli harpie znowu zaatakuj¹, wszystkim nam bêdzie ciê¿ko.", DIA_Rigger_BaronUnarmedDangerous_Info);

	if RiggerFoolBaronPlayerAgreed
	{
		Info_AddChoice(DIA_Rigger_BaronUnarmedFact, "Teraz, kiedy os³ab³, mo¿emy narzuciæ mu swoje warunki!", DIA_Rigger_BaronUnarmedFool_Info);
	};
};

func void DIA_Rigger_BaronUnarmedSearchCrossbow_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_BARON_UNARMED_SEARCH_CROSSBOW_00_15"); //Myœlisz, ¿e warto poszukaæ jego kuszy?

	if RiggerMoral_IsScared()
	{
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_FEAR_00_05"); //Nie podoba mi siê Baron z kusz¹ za plecami. Ale stado harpii podoba mi siê jeszcze mniej.
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_FEAR_01_05"); //Cholera wie, co nas czeka na statku. Lepiej wejœæ tam z broni¹ w rêku.
		AI_LogToDiary(TOPIC_CROSSBOW, "Wêze³ uwa¿a, ¿e lepiej wejœæ na statek z broni¹ w rêku. W takim razie warto poszukaæ kuszy przed wspinaczk¹.");
	}
	else if (RiggerMoral_IsGreedy() && RiggerFoolBaronPlayerAgreed)
	{
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_GREED_00_05"); //Nie podoba mi siê Baron z kusz¹ za plecami. Bez kuszy trochê mniej mi przeszkadza.
		AI_RiggerMoral_AddGreed(self, 5); // chapter 2: increase greed on fool baron line
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_GREED_01_05"); //Z harpiami jakoœ sobie poradzimy. A potem sam pomyœl, s³aboœæ Barona mo¿e nam tylko wyjœæ na dobre!
		AI_LogToDiary(TOPIC_CROSSBOW, "Wêze³ uwa¿a, ¿e rozbrojenie Barona jest nam na rêkê. Rzeczywiœcie, mamy wiêksze szanse, jeœli postanowimy siê mu przeciwstawiæ.");
	}
	else
	{
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_NEUTRAL_00_05"); //Nie wiem. Trudno powiedzieæ, co gorsze: groŸne harpie czy Baron z kusz¹ za plecami.
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_NEUTRAL_01_05"); //I jeszcze ten cholerny folia³...
		AI_LogToDiary(TOPIC_CROSSBOW, "Zapyta³em Wêz³a, czy powinienem szukaæ kuszy, ale wygl¹da na to, ¿e na razie myœli tylko o znalezionym magicznym foliale.");
	};

	AI_StopProcessInfos(self);
};


func void DIA_Rigger_BaronUnarmedFool_Info()
{
	Info_ClearChoices(DIA_Rigger_BaronUnarmedFact);
	AI_Output(hero, self, "DIA_RIGGER_BARON_UNARMED_FOOL_00_15"); //Teraz, kiedy os³ab³, mo¿emy narzuciæ mu swoje warunki!
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_FOOL_01_05"); //Racja. Ale ja bym z tym zaczeka³.
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_FOOL_02_05"); //Wiesz, ten tom bardzo mnie niepokoi...
	DIA_Rigger_BaronUnarmedSearchCrossbow_Info();
};

func void DIA_Rigger_BaronUnarmedDangerous_Info()
{
	Info_ClearChoices(DIA_Rigger_BaronUnarmedFact);
	AI_Output(hero, self, "DIA_RIGGER_BARON_UNARMED_DANGEROUS_00_15"); //Jeœli harpie znowu zaatakuj¹, wszystkim nam bêdzie ciê¿ko.
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_DANGEROUS_01_05"); //Racja. Cholera wie, co jest na statku.
	AI_RiggerMoral_AddFear(self, 5); // Chapter 2, Crossbow: optional fear bite
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_DANGEROUS_02_05"); //Harpie na pewno siê ju¿ tam zadomowi³y. Rozszarpi¹ ka¿dego, kto siê zbli¿y.
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_DANGEROUS_03_05"); //Jak pomyœlê, ¿e mia³bym siê z nimi biæ wrêcz...
	DIA_Rigger_BaronUnarmedSearchCrossbow_Info();
};

// ------------------ Debug -------------------

func void MIS_Debug_Apply_CrossbowStolen()
{
	LogMessage("MIS_Debug_Apply_CrossbowStolen");
	MIS_Crossbow_StopHarpieAttackMonitor();
	HarpiesAttackedCamp = TRUE;
	HeroDefeatedHarpiesInFortEarlier = FALSE;
	MIS_Crossbow_status = MIS_ACTIVE;
	Baron.fight_tactic	=	FAI_HUMAN_STRONG;
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowStolen, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowLucky, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowReturn, FALSE);
	if Npc_HasItems(hero, ItRw_Crossbow_Baron)
	{
		Npc_RemoveInvItem(hero, ItRw_Crossbow_Baron);
	};
	if Npc_HasItems(Baron, ItRw_Crossbow_Baron)
	{
		Npc_RemoveInvItem(Baron, ItRw_Crossbow_Baron);
	};
	Wld_InsertItem(ItRw_Crossbow_Baron, "NEST_CROSSBOW");
};

func void MIS_Debug_Enter_Crossbow()
{
	MIS_Debug_Apply_CrossbowStolen();
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowStolen, false);
	MIS_Debug_PrepareActors();
	Npc_ExchangeRoutine(Baron, "camp_observe");
	Npc_ExchangeRoutine(Rigger, "camp_harpie_attack");
	SetWorldTimeFrozen(TIME_RAIN_END_H, TIME_RAIN_END_M);
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "CAMP_REACHED_RIGGER");
};

func void MIS_Debug_Finish_Crossbow()
{
	LogMessage("MIS_Debug_Finish_Crossbow");
	MIS_Crossbow_StopHarpieAttackMonitor();
	HarpiesAttackedCamp = TRUE;
	HeroDefeatedHarpiesInFortEarlier = FALSE;
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowStolen, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowLucky, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowReturn, TRUE);
	if Npc_HasItems(hero, ItRw_Crossbow_Baron)
	{
		Npc_RemoveInvItem(hero, ItRw_Crossbow_Baron);
	};
	if !Npc_HasItems(Baron, ItRw_Crossbow_Baron)
	{
		CreateInvItems(Baron, ItRw_Crossbow_Baron, 1);
	};
	EquipItem(Baron, ItRw_Crossbow_Baron);
	Baron.fight_tactic	=	FAI_HUMAN_RANGED;
	MIS_Crossbow_status = MIS_COMPLETED;
};

func void MIS_Debug_Fail_Crossbow()
{
	LogMessage("MIS_Debug_Fail_Crossbow");
	MIS_Debug_Apply_CrossbowStolen();
	MIS_Crossbow_status = MIS_FAILED;
};
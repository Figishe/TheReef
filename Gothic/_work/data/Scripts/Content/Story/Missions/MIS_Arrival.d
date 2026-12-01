instance DIA_Baron_ArrivalBoat (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ArrivalBoat_Condition;
	information	= DIA_Baron_ArrivalBoat_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Baron_ArrivalBoat_Condition()
{
	return ArrivedToReefCoast;
};

func void DIA_Baron_ArrivalBoat_Info()
{
	Log_CreateTopic(TOPIC_SEARCH_SHIP, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_SEARCH_SHIP, LOG_RUNNING);

	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_ARRIVAL_GOAL_00_15"); //Morzem dalej nie pop³yniemy. To samobójstwo.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger); // Baron is in the displaced slot.
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_01_05"); //No i co dalej? Jaki mamy cel?

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_02_10"); //Szukam statku, który siê rozbi³. Wióz³ cenny ³adunek. Muszê go odzyskaæ.
	AI_LogToDiary(TOPIC_GLOBAL, "Dopiero w zatoce Baron powiedzia³, po co p³ynêliœmy tu w sztorm. Chce odzyskaæ cenny ³adunek z rozbitego statku. Chyba rozbi³ siê niedawno, bo Baron obawia siê, ¿e szabrownicy dotr¹ do wraku przed nim.");
	AI_RiggerMoral_AddGreed(self, 35); // Chapter 1 entry (moral tutorial / preview)
	AI_TurnToNpc(Baron, hero);
	AI_Output(other, self, "DIA_BARON_ARRIVAL_GOAL_03_15"); //Statku? A sk¹d wiesz, ¿e rozbi³ siê akurat tutaj?
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_04_10"); //Mam swoje Ÿród³a. Wam te szczegó³y nie s¹ do niczego potrzebne. Macie mi pomóc dotrzeæ do statku, zanim zrobi¹ to szabrownicy.

	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_05_05"); //Dalej nad morzem s¹ urwiska. Jeœli statek rozbi³ siê u ich stóp, trzeba bêdzie zejœæ po linach.

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_06_10"); //St¹d pójdziemy l¹dem. Kiedyœ bieg³ têdy szlak handlowy. Potem trzêsienie ziemi wprowadzi³o... pewne poprawki.
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_07_10"); //Przynajmniej czêœæ starej drogi powinna siê zachowaæ. Musimy na ni¹ wyjœæ i ruszyæ na zachód.

	// The test INI can start directly on the coast, skipping the intro.
	if (!Npc_KnowsInfo(hero, DIA_Baron_Criminal))
	{
		Log_CreateTopic(TOPIC_GLOBAL, LOG_MISSION);
		Log_SetTopicStatus(TOPIC_GLOBAL, LOG_RUNNING);
	};

	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Morzem dalej siê nie da. Trzeba wyjœæ na stary szlak handlowy i ruszyæ nim dalej, zanim szabrownicy dopadn¹ statku.");
	TRIA_Finish();
	AI_StopProcessInfos(self);
	RunWorldTimeUntilFrozen(TIME_PLANKS_H, TIME_PLANKS_M);
};

instance DIA_Baron_ArrivalWreck (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ArrivalWreck_Condition;
	information	= DIA_Baron_ArrivalWreck_Info;
	permanent	= 0;
	important 	= 0;
    description = "Sk¹d wiesz o katastrofie? Ktoœ prze¿y³?";
};

func int DIA_Baron_ArrivalWreck_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	return Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat);
};

func void DIA_Baron_ArrivalWreck_Info()
{
	AI_Output(other, self, "DIA_BARON_ARRIVAL_WRECK_00_15"); //Sk¹d wiesz o katastrofie? Ktoœ prze¿y³?
    AI_Output(self, other, "DIA_BARON_ARRIVAL_WRECK_01_10"); //Mam swoje Ÿród³a. Wam te szczegó³y nie s¹ do niczego potrzebne. Macie mi pomóc dotrzeæ do statku, zanim zrobi¹ to szabrownicy.
};

instance DIA_Baron_ArrivalCargo (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_ArrivalCargo_Condition;
	information	= DIA_Baron_ArrivalCargo_Info;
	permanent	= 0;
	important 	= 0;
    description = "Jakiego ³adunku szukasz?";
};

func int DIA_Baron_ArrivalCargo_Condition()
{
	return (Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat) && (MIS_Detour_status == MIS_INACTIVE));
};

func void DIA_Baron_ArrivalCargo_Info()
{
	AI_Output(other, self, "DIA_BARON_ARRIVAL_CARGO_00_15"); //Jakiego ³adunku szukasz?
    AI_Output(self, other, "DIA_BARON_ARRIVAL_CARGO_01_10"); //Sami zobaczycie, kiedy dotrzemy do statku. Nie chcê wam zawracaæ g³owy szczegó³ami.
    AI_Output(self, other, "DIA_BARON_ARRIVAL_CARGO_02_10"); //Na razie najwa¿niejsze jest odnalezienie statku. Resztê omówimy póŸniej.
};

instance DIA_Rigger_ArrivalRigger (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_ArrivalRigger_Condition;
	information	= DIA_Rigger_ArrivalRigger_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_ArrivalRigger_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat);
};

func void DIA_Rigger_ArrivalRigger_Info()
{
	MIS_Arrival_status = MIS_ACTIVE;
	Npc_ExchangeRoutine(Baron, "to_bridge");
	Npc_ExchangeRoutine(Rigger, "to_bridge");
	Baron.aivar[AIV_PARTYMEMBER] = TRUE;
	Rigger.aivar[AIV_PARTYMEMBER] = TRUE;

	AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_00_05"); //I jak ci siê podoba³a morska przeja¿d¿ka? Rozrusza³eœ siê trochê?
	AI_Output(other, self, "DIA_RIGGER_ARRIVAL_RIGGER_01_15"); //Nawet mi nie mów. Ciesz siê, ¿e jeszcze nie karmimy ryb.
	AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_02_05"); //Ani przez chwilê w ciebie nie w¹tpi³em. Myœlisz, ¿e inaczej poleci³bym Baronowi akurat CIEBIE?
	AI_Output(other, self, "DIA_RIGGER_ARRIVAL_RIGGER_03_15"); //Jak widzisz, na razie ¿yjemy. Ale jeszcze trzeba bêdzie wróciæ.
	AI_RiggerMoral_AddFear(self, 45); // chapter 1 start (moral tutorial / preview)
	AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_04_05"); //Na razie wolê o tym nie myœleæ.

	AI_TurnToNpc(Baron, hero);
	AI_WaitTillEnd(Baron, Rigger);
	AI_Wait(Rigger, 1);
	AI_TurnToNpc(Baron, Rigger);
	AI_Output(Baron, hero, "DIA_RIGGER_ARRIVAL_RIGGER_05_10"); //ChodŸcie! Niedobrze mi ju¿ od tych wodorostów.
	AI_WaitTillEnd(Rigger, Baron);
	AI_StopProcessInfos(self);
	AI_ContinueRoutine(Baron);
	
	B_Kapitelwechsel(1);
};

instance DIA_Rigger_ArrivalStatus (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 998;
	condition	= DIA_Rigger_ArrivalStatus_Condition;
	information	= DIA_Rigger_ArrivalStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "No i co?";
};

func int DIA_Rigger_ArrivalStatus_Condition()
{
	return (MIS_Arrival_status == MIS_ACTIVE);
};

func void DIA_Rigger_ArrivalStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //No i co?
	AI_Output(self, hero, "DIA_RIGGER_ARRIVAL_STATUS_FOLLOW_00_05"); //Idziemy za Baronem!
	AI_StopProcessInfos(self);
};

instance DIA_Baron_ArrivalStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 998;
	condition	= DIA_Baron_ArrivalStatus_Condition;
	information	= DIA_Baron_ArrivalStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Jaki jest plan?";
};

func int DIA_Baron_ArrivalStatus_Condition()
{
	if (MIS_Arrival_status != MIS_ACTIVE) { return FALSE; };
	if (!Npc_KnowsInfo(hero, DIA_Rigger_ArrivalRigger)) { return FALSE; };
	return TRUE;
};

func void DIA_Baron_ArrivalStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Jaki jest plan?
	AI_Output(self, hero, "DIA_RIGGER_ARRIVAL_STATUS_FOLLOW_01_10"); //ChodŸ! Musimy wyjœæ na drogê.
	AI_StopProcessInfos(self);
};

var int Arrival_FirewaransObserved;
var int Arrival_DeadFishObserved;
var int Arrival_DeadSharkObserved;

func void TRIGGER_FIREWARAN_OBSERVE()
{
	if (Arrival_FirewaransObserved)
	{
		return;
	};

	LogOnscreen("TRIGGER_FIREWARAN_OBSERVE");

	if Npc_GetDistToWP(Baron, "ARRIVAL_FIREWARAN_OBSERVE") > 800
	{
		return;
	};

	Arrival_FirewaransObserved = TRUE;

	Npc_ClearAIQueue(Rigger);
	Npc_ClearAIQueue(Baron);
	AI_StandUp(Rigger);
	AI_StandUp(Baron);
	AI_Output(Baron, NULL, "DIA_BARON_ARRIVAL_FIREWARANS_00_10"); //Nie podchodŸcie do jaszczurów!
	AI_TurnToNpc(Rigger, Baron);
	AI_RiggerMoral_AddFear(Rigger, 5); // chapter 1: arrival path, required 
	AI_Wait(Rigger, 2);
	AI_Output(Rigger, NULL, "DIA_BARON_ARRIVAL_FIREWARANS_01_05"); //Cholera! Ja do nich nie podejdê, ale one do mnie tak!
	AI_ContinueRoutine(Baron);
	AI_ContinueRoutine(Rigger);
};

func void TRIGGER_DEAD_FISH()
{
	if (Arrival_DeadFishObserved)
	{
		return;
	};

	Arrival_DeadFishObserved = TRUE;

	Wld_SendTrigger("CAM_DEAD_FISH");
	AI_Wait(hero, 1);
	AI_Output(hero, NULL, "DIA_RIGGER_ARRIVAL_DEAD_FISH_00_15"); //Zdech³e ryby...

	if (Npc_GetDistToNpc(Rigger, hero) < 1500)
	{
		Npc_ClearAIQueue(Rigger);
		AI_GotoWP(Rigger, "ARRIVAL_RIGGER_OBSERVE_DEAD_FISH");
		AI_WaitTillEnd(Rigger, Hero);
		AI_Output(Rigger, NULL, "DIA_RIGGER_ARRIVAL_DEAD_FISH_01_05"); //A¿ trudno uwierzyæ. Ale tu musia³a przejœæ fala!
		AI_ContinueRoutine(Rigger);
	};
};

func void TRIGGER_DEAD_SHARK_OBSERVE()
{
	if (Arrival_DeadSharkObserved)
	{
		return;
	};

	Arrival_DeadSharkObserved = TRUE;

	Wld_SendTrigger("CAM_DEAD_SHARK");
	AI_Output(hero, NULL, "DIA_RIGGER_ARRIVAL_DEAD_SHARK_00_15"); //O rany! Ale morska bestia!

	if (Npc_GetDistToNpc(Rigger, hero) < 1500)
	{
		Npc_ClearAIQueue(Rigger);
		AI_WaitTillEnd(Rigger, Hero);
		AI_Output(Rigger, NULL, "DIA_RIGGER_ARRIVAL_DEAD_SHARK_01_05"); //Rekin?
		AI_ContinueRoutine(Rigger);
	};
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Arrival()
{
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalBoat, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalWreck, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalCargo, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ArrivalRigger, FALSE);
    MIS_Arrival_status = MIS_INACTIVE;

    Arrival_FirewaransObserved = FALSE;
    Arrival_DeadFishObserved = FALSE;
    Arrival_DeadSharkObserved = FALSE;
};

func void MIS_Debug_Finish_Arrival()
{
    Arrival_FirewaransObserved = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalBoat, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalWreck, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalCargo, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ArrivalRigger, TRUE);
    MIS_Arrival_status = MIS_COMPLETED;
};

var int PlanksFoundInGrotto;
var int PlanksFoundInBarn;
var int GrottoPlanksAmbushSpawned;
var int PlanksDelivered;
var int BridgeSeen;
var int BridgeRepaired;
var int RopeBridgeObserved;
var int RopeBridgeEarthquakeTriggered;
var int PlanksDeliveryReminderAt;
var int PlanksIdeasWhereAsked;
var int PlanksSeekTooFarCommentedForest;

const int PLANKS_DELIVERY_REMINDER_DELAY = 180000;

func void TRIGGER_DESTROYED_BRIDGE_APPROACH()
{
	if (BridgeSeen)
	{
		return;
	};

	LogOnscreen("TRIGGER_DESTROYED_BRIDGE_APPROACH");

	if Npc_GetDistToWP(Baron, "DESTROYED_BRIDGE_APPROACH") > 800
	{
		return;
	};

	BridgeSeen = TRUE;

	Npc_ClearAIQueue(Baron);
	AI_StandUp(Baron);
	AI_Output(Baron, NULL, "DIA_BARON_BRIDGE_APPROACH_00_10"); //Widzê przed nami most! Do niego!
	AI_ContinueRoutine(Baron);
};

instance DIA_Baron_ReachDestroyedBridge (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ReachDestroyedBridge_Condition;
	information	= DIA_Baron_ReachDestroyedBridge_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Baron_ReachDestroyedBridge_Condition()
{
	return (Npc_GetDistToWP(Baron, "BRIDGE_OBSERVE_BARON") < Dist_ReactBridgeDestroyed);
};

var int DestroyedBridge_IdeasProposed;

func void DIA_Baron_ReachDestroyedBridge_Info()
{
    MIS_Arrival_status = MIS_COMPLETED;
    MIS_DestroyedBridge_status = MIS_ACTIVE;

    Npc_ExchangeRoutine(Rigger, "observe_bridge");

    Log_CreateTopic(TOPIC_DESTROYED_BRIDGE, LOG_MISSION);
    Log_SetTopicStatus(TOPIC_DESTROYED_BRIDGE, LOG_RUNNING);

    TRIA_Invite(Rigger);
    TRIA_Start();

    Wld_SendTrigger("CAM_DESTROYED_BRIDGE");

	AI_GotoWP(other, "BRIDGE_OBSERVE_HERO");
	AI_GotoWP(self, "BRIDGE_OBSERVE_BARON");
	AI_AlignToWP(self);

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_GotoWP(self, "BRIDGE_OBSERVE_RIGGER");
	AI_AlignToWP(self);

	TRIA_Next(Baron);
	AI_Wait(self, 3);
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_00_10"); //Cholera! T¹ drog¹ dalej nie przejdziemy.

    AI_TurnToNpc(Rigger, Baron);
    TRIA_Next(Rigger);
	AI_Function(self, DiaCAM_Update);
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_01_05"); //A dawno ten most siê zawali³?

    TRIA_Next(Baron);
	AI_TurnToNpc(self, Rigger);
    AI_Output(self, other, "DIA_BARON_BRIDGE_DESTROYED_02_10"); //Co za ró¿nica? Lepiej pomyœlmy, co teraz zrobiæ.
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Droga prowadzi przez zawalony most. Trzeba znaleŸæ sposób, ¿eby dostaæ siê na drug¹ stronê.");

    TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_03_05"); //Mo¿e wrócimy do ³odzi i kawa³ek dalej pop³yniemy morzem?

	AI_TurnToNpc(hero, self);
    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_04_15"); //Widzisz te ska³y? Tam nawet nie ma gdzie przybiæ!

    TRIA_Next(Baron);
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_05_10"); //Czyli morzem nie przejdziemy. Macie jakieœ pomys³y?
	AI_TurnToNpc(hero, self);
	AI_TurnToNpc(self, hero);

    Info_ClearChoices   (DIA_Baron_ReachDestroyedBridge);

    DestroyedBridge_IdeasProposed = 0;
    Info_AddChoice      (DIA_Baron_ReachDestroyedBridge,"WêŸle, mo¿e wymyœlisz coœ z linami?",DIA_Baron_BridgeDestroyedIdea3);
	Info_AddChoice      (DIA_Baron_ReachDestroyedBridge,"Mo¿e da siê obejœæ w¹wóz?",DIA_Baron_BridgeDestroyedIdea1);
    Info_AddChoice      (DIA_Baron_ReachDestroyedBridge,"Mo¿e przerzucimy pieñ na drug¹ stronê?",DIA_Baron_BridgeDestroyedIdea2);
};

func void DIA_Baron_BridgeDestroyed_YetAnotherSillyIdea()
{
    DestroyedBridge_IdeasProposed += 1;

    if (DestroyedBridge_IdeasProposed >= 2)
    {
        Info_ClearChoices (DIA_Baron_ReachDestroyedBridge);

        AI_TurnToNpc(self, Rigger);
        AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA3_01_10"); //Taki z ciebie spec od lin! To zrób z nich u¿ytek!
		AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Stara droga koñczy siê przy zawalonym moœcie. Baron uwa¿a, ¿e Wêze³ powinien u¿yæ swoich lin, ¿eby dostaæ siê na drug¹ stronê. Coœ wymyœlimy.");

        TRIA_Finish();
        AI_StopProcessInfos(self);
    };
};

func void DIA_Baron_BridgeDestroyedIdea1()
{
    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_IDEA1_00_15"); //Mo¿e da siê obejœæ w¹wóz?
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA1_01_10"); //W¹tpiê. Spójrz na mapê.

	AI_ReadFakeMap(hero, 1);

    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_IDEA1_02_15"); //Na mapie jest tylko jedna droga.
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA1_03_10"); //Widzisz? Gdyby tak ³atwo by³o go obejœæ, nikt by tu mostu nie stawia³.

    DIA_Baron_BridgeDestroyed_YetAnotherSillyIdea();
};

func void DIA_Baron_BridgeDestroyedIdea2()
{
    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_IDEA2_00_15"); //Mo¿e przerzucimy pieñ na drug¹ stronê?
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA2_01_10"); //Nie widzê, jak mielibyœmy to zrobiæ.
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA2_02_10"); //Przecie¿ poleci prosto w w¹wóz.

    DIA_Baron_BridgeDestroyed_YetAnotherSillyIdea();
};

func void DIA_Baron_BridgeDestroyedIdea3()
{
    TRIA_Next(Rigger);
    AI_TurnToNpc(hero, self);

    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_IDEA3_00_15"); //WêŸle, mo¿e wymyœlisz coœ z linami?
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Stara droga koñczy siê przy zawalonym moœcie. Dobrze, ¿e Wêze³ ma liny. Coœ wymyœlimy.");

    TRIA_Finish();
    AI_StopProcessInfos(Baron);
};


instance DIA_Rigger_ReachDestroyedBridge(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_ReachDestroyedBridge_Condition;
	information	= DIA_Rigger_ReachDestroyedBridge_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_ReachDestroyedBridge_Condition()
{
	return (Npc_GetDistToWP(hero, "BRIDGE_OBSERVE_BARON") < Dist_ReactBridgeDestroyed && Npc_KnowsInfo(hero, DIA_Baron_ReachDestroyedBridge) && !PlanksDelivered);
};

func void DIA_Rigger_ReachDestroyedBridge_Info()
{
	AI_Output(Rigger, hero, "DIA_RIGGER_BRIDGE_IDEA_00_05"); //Myœlê, ¿e da³bym radê skleciæ tu coœ w rodzaju mostu linowego.
	AI_Output(Rigger, hero, "DIA_RIGGER_BRIDGE_IDEA_01_05"); //Lin mamy doœæ. Tylko desek trzeba bêdzie poszukaæ.

    AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Wêze³ zbuduje most linowy, jeœli znajdziemy mocne, suche deski. Warto siê rozejrzeæ. Baron proponuje wróciæ kawa³ek drog¹. Mo¿e trafimy na jakieœ stare zabudowania.");

    AI_TurnToNpc(Baron, Rigger);
    AI_WaitTillEnd(Baron, Rigger);
	AI_SetWalkmode(Baron, NPC_WALK);
    AI_Output(Baron, hero, "DIA_RIGGER_BRIDGE_IDEA_02_10"); //To ich poszukajcie! Wróæcie kawa³ek drog¹, mo¿e coœ tam znajdziecie. Tylko siê nie guzdrzcie!
	AI_Wait(Baron, 3);
	AI_SetWalkmode(Baron, NPC_RUN);
    AI_StopProcessInfos(self);
    Npc_ExchangeRoutine(Rigger, "follow_seek_planks_BRIDGE_RIGGER");
	Npc_ExchangeRoutine(Baron, "wait_bridge_repair");
	Baron.aivar[AIV_PARTYMEMBER] = FALSE;
	Rigger.aivar[AIV_PARTYMEMBER] = TRUE;
};

instance DIA_Rigger_DestroyedBridgeStatus (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 998;
	condition	= DIA_Rigger_DestroyedBridgeStatus_Condition;
	information	= DIA_Rigger_DestroyedBridgeStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "No i co?";
};

func int DIA_Rigger_DestroyedBridgeStatus_Condition()
{
	if (MIS_DestroyedBridge_status != MIS_ACTIVE) { return FALSE; };
	if (MIS_Hunt_status == MIS_ACTIVE) { return FALSE; };
	return TRUE;
};

func void DIA_Rigger_DestroyedBridgeStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //No i co?
	if ((PlanksFoundInBarn || PlanksFoundInGrotto) && !PlanksDelivered)
	{
		AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVER_REMINDER_00_05"); //No i co? Gotów dŸwigaæ deski?
		Info_ClearChoices(DIA_Rigger_DestroyedBridgeStatus);
		Info_AddChoice(DIA_Rigger_DestroyedBridgeStatus, "(SCENA) Gotów. Bierzmy siê do noszenia.", DIA_Rigger_PlanksDeliveryReady);
		Info_AddChoice(DIA_Rigger_DestroyedBridgeStatus, "Chcê siê tu jeszcze trochê rozejrzeæ.", DIA_Rigger_PlanksDeliveryPause);
	}
	else if (PlanksDelivered)
	{
		AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVERED_01_05"); //Muszê siê przedostaæ po skale na drug¹ stronê i zamocowaæ tam liny. Trochê mi to zajmie.
	}
	else if (Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInCapeGrotto))
	{
		AI_Output(self, hero, "DIA_RIGGER_DESTROYED_BRIDGE_STATUS_GROTTO_00_05"); //Do groty nie wlezê! Jak chcesz, sam j¹ obejrzyj.
	}
	else if (Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInBarn))
	{
		AI_Output(self, hero, "DIA_RIGGER_DESTROYED_BRIDGE_STATUS_BARN_00_05"); //Zajrzyj do szopy, a ja siê w tym czasie umyjê.
	}
	else if (!PlanksIdeasWhereAsked)
	{
		PlanksIdeasWhereAsked = TRUE;
		AI_Output(self, other, "DIA_RIGGER_PLANKS_IDEAS_WHERE_01_05"); //Sam nie wiem.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_IDEAS_WHERE_02_05"); //Sztorm wyrzuci³ na brzeg trochê pni, ale siê nie nadadz¹. Przemok³y na wylot.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_IDEAS_WHERE_03_05"); //Liny nie wytrzymaj¹ takiego ciê¿aru. Potrzebujemy czegoœ suchego.
		AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Wêze³ uwa¿a, ¿e na wybrze¿u niczego nie znajdziemy. Wszystko przemok³o.");
		AI_Output(self, other, "DIA_RIGGER_PLANKS_IDEAS_WHERE_04_05"); //ChodŸ, przejdziemy siê. Po drodze pomyœlimy.
	}
	else
	{
		AI_Output(self, hero, "DIA_RIGGER_DESTROYED_BRIDGE_STATUS_SEARCH_00_05"); //Musimy gdzieœ znaleŸæ deski. ChodŸ.
	};
};

instance DIA_Baron_DestroyedBridgeStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 998;
	condition	= DIA_Baron_DestroyedBridgeStatus_Condition;
	information	= DIA_Baron_DestroyedBridgeStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Jaki jest plan?";
};

func int DIA_Baron_DestroyedBridgeStatus_Condition()
{
	if (MIS_DestroyedBridge_status != MIS_ACTIVE) { return FALSE; };
	if (MIS_Hunt_status == MIS_ACTIVE) { return FALSE; };
	return TRUE;
};

func void DIA_Baron_DestroyedBridgeStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Jaki jest plan?
	AI_Output(self, hero, "DIA_RIGGER_DESTROYED_BRIDGE_STATUS_SEARCH_01_10"); //Musicie znaleŸæ materia³y na most linowy.
};

instance DIA_Rigger_GoSeekPlanksObserveBarn(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksObserveBarn_Condition;
	information	= DIA_Rigger_GoSeekPlanksObserveBarn_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_GoSeekPlanksObserveBarn_Condition()
{
	if PlanksFoundInBarn { return false; };
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_OBSERVE_BARN") < Dist_ReactGoSeekPlanksInBarn) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksObserveBarn_Info()
{
	AI_GotoNpc(self, other);
	AI_Output(self, other, "DIA_RIGGER_PLANKS_OBSERVE_BARN_00_05"); //Tam jest jakaœ chata, po lewej od drogi! Zajrzyjmy do œrodka.
	AI_RiggerMoral_AddGreed(self, 5); // chapter 1: barn branch
	AI_Output(self, other, "DIA_RIGGER_PLANKS_OBSERVE_BARN_01_05"); //Nikt siê ju¿ nie obrazi, jeœli zwêdzimy stamt¹d deskê czy dwie.
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Wêze³ wypatrzy³ szopê po lewej stronie drogi. Trzeba zajrzeæ, mo¿e zosta³o tam coœ, co da siê rozebraæ na deski.");

	Npc_ExchangeRoutine(self, "follow_seek_planks_SEEK_PLANKS_OBSERVE_BARN");
    AI_StopProcessInfos(self);
};

instance DIA_Rigger_GoSeekPlanksOnCape(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksOnCape_Condition;
	information	= DIA_Rigger_GoSeekPlanksOnCape_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_GoSeekPlanksOnCape_Condition()
{
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_CAPE") < Dist_ReactGoSeekPlanksOnCape) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksOnCape_Info()
{
	AI_GotoNpc(self, other);
    AI_Output(self, other, "DIA_RIGGER_PLANKS_CAPE_00_05"); //Idziemy na cypel? Dobry pomys³.
	AI_Output(self, other, "DIA_RIGGER_PLANKS_CAPE_01_05"); //Jest tam grota, któr¹ mo¿na przejœæ na wylot. S³ysza³em bajki, ¿e ukrywa³ siê w niej jakiœ pirat.
	AI_RiggerMoral_AddGreed(self, 5); // chapter 1: cape branch
	AI_Output(self, other, "DIA_RIGGER_PLANKS_CAPE_02_05"); //Mo¿e i nam zostawi³ jakiœ prezent?
	if (!PlanksFoundInGrotto)
	{
		AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Wêze³ mówi, ¿e na cyplu jest grota z dwoma wyjœciami. Podobno ukrywa³ siê tam pirat. Warto zajrzeæ.");
	};

	Npc_ExchangeRoutine(self, "follow_seek_planks_SEEK_PLANKS_CAPE");
    AI_StopProcessInfos(self);
};

instance DIA_Rigger_GoSeekPlanksInCapeGrotto(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksInCapeGrotto_Condition;
	information	= DIA_Rigger_GoSeekPlanksInCapeGrotto_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_GoSeekPlanksInCapeGrotto_Condition()
{
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_CAPE_GROTTO") < Dist_ReactGoSeekPlanksOnCape) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksInCapeGrotto_Info()
{
	AI_GotoNpc(self, other);
	AI_Output(self, hero, "DIA_RIGGER_CAPE_GROTTO_ENTER_00_05"); //Uwa¿aj na g³owê! Jeszcze ciê jakiœ kamieñ z góry zabije.
	AI_Output(self, hero, "DIA_RIGGER_CAPE_GROTTO_ENTER_01_05"); //Nie cierpiê tych jaskiñ. Nie ma w nich czym oddychaæ. Co innego sztorm, kiedy cz³owiek przywi¹¿e siê do masztu!
	AI_RiggerMoral_AddFear(self, 5); // Chapter 1, Planks - cape path, fear of caves
	AI_Output(self, hero, "DIA_RIGGER_CAPE_GROTTO_ENTER_02_05"); //Ja tu chyba poczekam. Zobacz, czy coœ tam jest.
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Wêze³ nie wejdzie do groty. Boi siê, ¿e oberwie kamieniem.");
	AI_Output(hero, self, "DIA_RIGGER_CAPE_GROTTO_ENTER_03_15"); //Dobra, wejdê. A ty uwa¿aj na nietoperze!
    AI_StopProcessInfos(self);
	Npc_ExchangeRoutine(self, "wait_cape_grotto_entrance");
};

func void TRIGGER_GROTTO_PLANKS_FOUND()
{
	if (PlanksFoundInGrotto)
	{
		return;
	};

	PlanksFoundInGrotto = TRUE;

	if Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksOnCape) {
		AI_OutputSVM_Overlay(hero, NULL, "$HeroCapeGrottoPlanksFoundKnown");
	} else {
		AI_OutputSVM_Overlay(hero, NULL, "$HeroCapeGrottoPlanksFoundUnknown");
	};
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Z groty na cyplu mo¿na wzi¹æ deski. Muszê poprosiæ Wêz³a, ¿eby pomóg³ mi je zanieœæ do mostu.");

	if (!GrottoPlanksAmbushSpawned)
	{
		GrottoPlanksAmbushSpawned = TRUE;
		Wld_InsertNpc(GreenGobboSword, "CAPE_GROTTO_04");
		Wld_InsertNpc(GreenGobboClub, "CAPE_GROTTO_04");
		Wld_InsertNpc(GreenGobboSword, "CAPE_GROTTO_04");
		Wld_InsertNpc(GreenGobboClub, "CAPE_GROTTO_04");
		Wld_InsertNpc(GreenGobboSword, "CAPE_GROTTO_04");
	};
};

instance DIA_Rigger_PlanksFoundInGrotto(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_PlanksFoundInGrotto_Condition;
	information	= DIA_Rigger_PlanksFoundInGrotto_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_PlanksFoundInGrotto_Condition()
{
	return PlanksFoundInGrotto && !PlanksDelivered && Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInCapeGrotto);
};

func void DIA_Rigger_PlanksFoundInGrotto_Info()
{
	var C_ITEM armor;
	armor = Npc_GetEquippedArmor(hero);

	if Hlp_IsItem(armor, RF_ARMOR_GROTTO) {
		AI_Output(self, hero, "DIA_RIGGER_GROTTO_ARMOR_FOUND_00_05"); //Ale zbroja! Czyli te bajki o piratach by³y prawdziwe?
	} else {
		AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_GROTTO_00_05"); //No i jak?
	};

	AI_Output(hero, self, "DIA_RIGGER_PLANKS_IN_GROTTO_01_15"); //Naprawdê ukrywa³ siê tam pirat. Zosta³y po nim skrzynie i beczki.
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_GROTTO_02_05"); //Na deski siê nadadz¹. Gotów dŸwigaæ?
	Info_ClearChoices(DIA_Rigger_PlanksFoundInGrotto);
	Info_AddChoice(DIA_Rigger_PlanksFoundInGrotto, "(SCENA) Gotów. Bierzmy siê do noszenia.", DIA_Rigger_PlanksDeliveryReady);
	Info_AddChoice(DIA_Rigger_PlanksFoundInGrotto, "Chcê siê tu jeszcze trochê rozejrzeæ.", DIA_Rigger_PlanksDeliveryPause);
};

instance DIA_Rigger_GoSeekPlanksInBarn(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksInBarn_Condition;
	information	= DIA_Rigger_GoSeekPlanksInBarn_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_GoSeekPlanksInBarn_Condition()
{
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_BARN") < Dist_ReactGoSeekPlanksInBarn) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksInBarn_Info()
{
	Npc_ExchangeRoutine(self, "wait_near_barn");
	AI_GotoNpc(self, other);
    AI_Output(self, other, "DIA_RIGGER_PLANKS_BARN_00_05"); //Tu jest Ÿród³o! S³odkiej wody nam nie zabraknie. I wreszcie zmyjê z twarzy tê cholern¹ sól!
	AI_Output(self, other, "DIA_RIGGER_PLANKS_BARN_01_05"); //Zajrzyj do szopy. Jest tam coœ?
    AI_StopProcessInfos(self);
};

func void TRIGGER_BARN_PLANKS_FOUND()
{
	if (PlanksFoundInBarn)
	{
		return;
	};

	PlanksFoundInBarn = TRUE;
	AI_OutputSVM_Overlay(hero, NULL, "$HeroBarnPlanksFound");

	if (MIS_DestroyedBridge_status == MIS_ACTIVE)
	{
		AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "W szopie s¹ stare beczki i skrzynie. Rozbierzemy je na deski i zaniesiemy do mostu. Trzeba powiedzieæ Wêz³owi.");
	};
};


instance DIA_Rigger_PlanksFoundInBarn(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 2;
	condition	= DIA_Rigger_PlanksFoundInBarn_Condition;
	information	= DIA_Rigger_PlanksFoundInBarn_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_PlanksFoundInBarn_Condition()
{
	return PlanksFoundInBarn && !PlanksDelivered && Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInBarn);
};

func void DIA_Rigger_PlanksFoundInBarn_Info()
{
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_BARN_00_05"); //No i co tam?
	AI_Output(hero, self, "DIA_RIGGER_PLANKS_IN_BARN_01_15"); //To, czego nam trzeba. Stare skrzynie i beczki.
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_BARN_02_05"); //Bêd¹ z tego deski. Gotów dŸwigaæ?
	Info_ClearChoices(DIA_Rigger_PlanksFoundInBarn);
	Info_AddChoice(DIA_Rigger_PlanksFoundInBarn, "(SCENA) Gotów. Bierzmy siê do noszenia.", DIA_Rigger_PlanksDeliveryReady);
	Info_AddChoice(DIA_Rigger_PlanksFoundInBarn, "Chcê siê tu jeszcze trochê rozejrzeæ.", DIA_Rigger_PlanksDeliveryPause);
};

var int Rigger_SearchPlanksTooFarComment;


instance DIA_Rigger_SearchPlanksTooFar(C_INFO)
{
    npc          = NPC_Rigger;
    nr           = 1;
    condition    = DIA_Rigger_SearchPlanksTooFar_Condition;
    information  = DIA_Rigger_SearchPlanksTooFar_Info;
    permanent    = TRUE;
    important    = TRUE;
};

func int DIA_Rigger_SearchPlanksTooFar_Condition()
{
	if !(Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge))
	{
		return FALSE;
	}

	if PlanksDelivered
	{
		return FALSE;
	}

	if (self.aivar[AIV_PARTYMEMBER] == TRUE)
	{
		if (C_Rigger_SearchPlanksTooFar(PLANKS_TOOFAR_COMMENT_TOLERANCE))
		{
			if (Rigger_SearchPlanksTooFarComment == FALSE)
			{
				return TRUE;
			};
		}
		else
		{
			Rigger_SearchPlanksTooFarComment = FALSE;
		};
	};
};

func void DIA_Rigger_SearchPlanksTooFar_Info()
{
	var int toofarLoc;
	toofarLoc = C_Rigger_SearchPlanksTooFar(500);

	if (toofarLoc == PLANKS_TOOFAR_FOREST)
	{
		AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_00_05"); //Do lasu? Na pewno?
		AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_01_05"); //Topór mam porz¹dny, ale tych stuletnich drzew nie zetniemy, jeœli o tym myœlisz.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_02_05"); //A te po³amane ga³êzie... Do niczego siê nie nadaj¹. To samo próchno!
		AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_03_05"); //I diabli wiedz¹, co w tym lesie siedzi. Zostawmy go na koniec. Teraz przejdŸmy siê wzd³u¿ brzegu.
		if !PlanksSeekTooFarCommentedForest
		{
			PlanksSeekTooFarCommentedForest = true;
			AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Wêze³ nie chce iœæ do lasu. Za du¿o zachodu z samodzielnym œcinaniem drzew. Lepiej najpierw poszukaæ gdzie indziej.");
		};
		AI_StopProcessInfos(self);
	}
	else if (toofarLoc == PLANKS_TOOFAR_BAY)
	{
		AI_Output(self, other, "DIA_RIGGER_PLANKS_BOAT_00_05"); //Wracamy? Chyba nie chcesz rozebraæ ³odzi na deski?
		AI_Output(self, other, "DIA_RIGGER_PLANKS_BOAT_01_05"); //Przyjacielu, ja jeszcze zamierzam st¹d wróciæ!
		AI_Output(other, self, "DIA_RIGGER_PLANKS_BOAT_02_15"); //Coœ ty, nawet mi to przez myœl nie przesz³o! Tylko siê rozgl¹dam.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_BOAT_03_05"); //Dobra, jak chcesz. Poczekam tutaj.
		AI_StopProcessInfos(self);
	}
	else
	{
		AI_Output(self, other, "DIA_RIGGER_PLANKS_TOO_FAR_00_05"); //Stój! Chyba zaszliœmy za daleko.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_TOO_FAR_01_05"); //Lepiej poszukaæ bli¿ej.
		AI_StopProcessInfos(self);
	};

	Rigger_SearchPlanksTooFarComment = TRUE;
};

/*

	--------- DELIVER ---------

*/

instance DIA_Rigger_PlanksAlreadyFound(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_PlanksAlreadyFound_Condition;
	information	= DIA_Rigger_PlanksAlreadyFound_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_PlanksAlreadyFound_Condition()
{
	if !Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge)
	{
		return FALSE;
	}

	if (PlanksDelivered)
	{
		return FALSE;
	};

	if !(PlanksFoundInGrotto || PlanksFoundInBarn)
	{
		return FALSE;
	}

	if Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInCapeGrotto) && PlanksFoundInGrotto
	{
		return FALSE;
	};

	if Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInBarn) && PlanksFoundInBarn
	{
		return FALSE;
	};


	return TRUE;
};

func void DIA_Rigger_PlanksAlreadyFound_Info()
{
	AI_Output(other, self, "DIA_RIGGER_PLANKS_ALREADY_FOUND_00_15"); //Wiem, sk¹d wzi¹æ deski.
	AI_Output(self, other, "DIA_RIGGER_PLANKS_ALREADY_FOUND_01_05"); //Tak? Ju¿ myœla³em, ¿e zwia³eœ!
	AI_Output(self, other, "DIA_RIGGER_PLANKS_ALREADY_FOUND_02_05"); //Dobra, poka¿ gdzie. Zaniesiemy je do mostu.
	Info_ClearChoices(DIA_Rigger_PlanksAlreadyFound);
	Info_AddChoice(DIA_Rigger_PlanksAlreadyFound, "(SCENA) Gotów. Bierzmy siê do noszenia.", DIA_Rigger_PlanksDeliveryReady);
	Info_AddChoice(DIA_Rigger_PlanksAlreadyFound, "Chcê siê tu jeszcze trochê rozejrzeæ.", DIA_Rigger_PlanksDeliveryPause);
};

func void DIA_Rigger_PlanksDeliveryReady()
{
	PlanksDeliveryReminderAt = 0;
	AI_Output(hero, self, "DIA_HERO_PLANKS_DELIVER_READY_00_15"); //Gotów. Bierzmy siê do noszenia.
	AI_WaitTillEnd(self, hero);
	AI_Wait(self, 0.3);
	AI_StopProcessInfos(self);
	AI_Function(self, DeliverPlanksPre);
};

func void DIA_Rigger_PlanksDeliveryPause()
{
	AI_Output(hero, self, "DIA_RIGGER_PLANKS_DELIVER_PAUSE_00_15"); //Chcê siê tu jeszcze trochê rozejrzeæ.
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVER_PAUSE_01_05"); //Jak chcesz. Poczekam.
	PlanksDeliveryReminderAt = TimerGT() + PLANKS_DELIVERY_REMINDER_DELAY;
	AI_StopProcessInfos(self);
};

instance DIA_Rigger_PlanksDeliveryReminder(C_INFO)
{
	npc = NPC_Rigger;
	nr = 3;
	condition = DIA_Rigger_PlanksDeliveryReminder_Condition;
	information = DIA_Rigger_PlanksDeliveryReminder_Info;
	permanent = TRUE;
	important = TRUE;
};

func int DIA_Rigger_PlanksDeliveryReminder_Condition()
{
	if (PlanksDeliveryReminderAt == 0) { return FALSE; };
	if (PlanksDelivered) { return FALSE; };
	if !(PlanksFoundInBarn || PlanksFoundInGrotto) { return FALSE; };
	return (TimerGT() >= PlanksDeliveryReminderAt);
};

func void DIA_Rigger_PlanksDeliveryReminder_Info()
{
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVER_REMINDER_00_05"); //No i co? Gotów dŸwigaæ deski?
	Info_ClearChoices(DIA_Rigger_PlanksDeliveryReminder);
	Info_AddChoice(DIA_Rigger_PlanksDeliveryReminder, "(SCENA) Gotów. Bierzmy siê do noszenia.", DIA_Rigger_PlanksDeliveryReady);
	Info_AddChoice(DIA_Rigger_PlanksDeliveryReminder, "Chcê siê tu jeszcze trochê rozejrzeæ.", DIA_Rigger_PlanksDeliveryPause);
};

func void SetPlanksDelivered()
{
	StartWorldTimeTransition(TIME_PLANKS_H, TIME_PLANKS_M, TIME_HUNT_END_H, TIME_HUNT_END_M);

	PlanksDeliveryReminderAt = 0;

	if PlanksFoundInBarn
	{
		Wld_SendTrigger("BARN_PLANKS");
	};

	Wld_SendTrigger("MOVER_BRIDGE_PLANKS_STOCK_SHOW");
	PlanksDelivered = TRUE;
};

func void DeliverPlanksPre()
{
	Npc_ClearAIQueue(Rigger);
	Npc_ClearAIQueue(Baron);
	AI_Teleport(Rigger, "BRIDGE_REPAIR_RIGGER");
	AI_Teleport(Baron, "BRIDGE_BARON_PLANKS_DELIVERED");

	Npc_ExchangeRoutine(Rigger, "repair_bridge");
	Npc_ExchangeRoutine(Baron, "planks_delivered");

	SetPlanksDelivered();

	Rigger.aivar[AIV_INVINCIBLE] = false;
	Baron.aivar[AIV_INVINCIBLE] = false;
	hero.aivar[AIV_INVINCIBLE] = false;
	hero.aivar[AIV_IMPORTANT] = false;

	AI_Function(hero, DeliverPlanksPost);
};

func void DeliverPlanksPost()
{
	PlayVideo("deliver_planks.bik");
	AI_Teleport(hero, "BRIDGE_REPAIR_HERO");
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Razem z Wêz³em przynieœliœmy deski. Mogê odpocz¹æ, póki on mocuje liny.");
};

instance DIA_Baron_PlanksFoundButNotDelivered (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_PlanksFoundButNotDelivered_Condition;
	information	= DIA_Baron_PlanksFoundButNotDelivered_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Baron_PlanksFoundButNotDelivered_Condition()
{
	return (PlanksFoundInGrotto || PlanksFoundInBarn) && !PlanksDelivered && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge);
};

func void DIA_Baron_PlanksFoundButNotDelivered_Info()
{
	AI_Output(self, other, "DIA_BARON_PLANKS_FOUND_BUT_NOT_DELIVERED_00_10"); //Co wy tam tak d³ugo robicie?
	AI_Output(hero, self, "DIA_BARON_PLANKS_FOUND_BUT_NOT_DELIVERED_01_15"); //Znalaz³em deski.
	AI_Output(self, other, "DIA_BARON_PLANKS_FOUND_BUT_NOT_DELIVERED_02_10"); //Tak? To czemu ich tu jeszcze nie ma?
	Info_AddChoice(DIA_Baron_PlanksFoundButNotDelivered,"(SCENA) Spokojnie, wszystko za³atwione. Zaraz je przyniesiemy.", DIA_Baron_PlanksFoundButNotDelivered_GoDeliver);
};

func void DIA_Baron_PlanksFoundButNotDelivered_GoDeliver()
{
	PlanksDeliveryReminderAt = 0;
	Info_ClearChoices	(DIA_Baron_PlanksFoundButNotDelivered);
	AI_Output(hero, self, "DIA_BARON_PLANKS_FOUND_BUT_NOT_DELIVERED_03_15"); //Spokojnie, wszystko za³atwione. Zaraz je przyniesiemy.
	AI_WaitTillEnd(self, hero);
	AI_Wait(self, 0.3);
	AI_StopProcessInfos(self);
	AI_Function(self, DeliverPlanksPre);
};

instance DIA_Rigger_PlanksDelivered(C_INFO)
{
    npc          = NPC_Rigger;
    nr           = 1;
    condition    = DIA_Rigger_PlanksDelivered_Condition;
    information  = DIA_Rigger_PlanksDelivered_Info;
    permanent    = FALSE;
    important    = TRUE;
};

func int DIA_Rigger_PlanksDelivered_Condition()
{
    return PlanksDelivered;
};

func void DIA_Rigger_PlanksDelivered_Info()
{
	AI_Output(other, self, "DIA_RIGGER_PLANKS_DELIVERED_00_15"); //Co dalej? Pomóc ci?
	AI_Output(self, other, "DIA_RIGGER_PLANKS_DELIVERED_01_05"); //Muszê siê przedostaæ po skale na drug¹ stronê i zamocowaæ tam liny. Trochê mi to zajmie.
	AI_Output(self, other, "DIA_RIGGER_PLANKS_DELIVERED_02_05"); //Tu mi raczej nie pomo¿ecie. Odpocznijcie. Popodziwiajcie widoki.
    self.aivar[AIV_PARTYMEMBER] = FALSE;
	AI_StopProcessInfos(self);
	AI_WaitTillEnd(Baron, self);
	AI_StartState(Baron, ZS_Talk, 1, "");
};

func void B_TriggerBridgeRepairedByRigger()
{
	LogWarning("B_TriggerBridgeRepairedByRigger");
    if (BridgeRepaired) 
	{
		LogWarning("BridgeRepaired flag was already set, ignore another trigger call"); 
		return; 
	};
	
    Wld_SendTrigger("BRIDGE_MOVER");
	Wld_SendTrigger("MOVER_BRIDGE_PLANKS_STOCK_HIDE");

    BridgeRepaired = true;
};

func void TRIGGER_OBSERVE_ROPE_BRIDGE_HERO_COMMENT()
{
	AI_OutputSVM_Overlay(hero, NULL, "$HeroObserveRopeBridge");
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Kiedy byliœmy na polowaniu, Wêze³ zd¹¿y³ zbudowaæ most linowy.");
};

func void TRIGGER_OBSERVE_ROPE_BRIDGE()
{
	if (!BridgeRepaired || RopeBridgeObserved) { return; };
	LogOnscreen("TRIGGER_OBSERVE_ROPE_BRIDGE");
	Wld_SendTrigger("CAM_ROPE_BRIDGE");
	RopeBridgeObserved = TRUE;
	FF_ApplyOnceExtGT(TRIGGER_OBSERVE_ROPE_BRIDGE_HERO_COMMENT, 6000, 1);
};

instance DIA_Baron_BridgeOvercome (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_BridgeOvercome_Condition;
	information	= DIA_Baron_BridgeOvercome_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Baron_BridgeOvercome_Condition()
{
	if (!BridgeRepaired)
	{
		return FALSE;
	};

	if (!Hunt_Butcher_Done)
	{
		return FALSE;
	};

	return (Npc_GetDistToWP(Baron, "BRIDGE_REPAIRED_BARON") < Dist_WaypointMid);
};

func void DIA_Baron_BridgeOvercome_Info()
{
    MIS_DestroyedBridge_status = MIS_COMPLETED;
    MIS_Detour_status = MIS_ACTIVE;

    Log_SetTopicStatus(TOPIC_DESTROYED_BRIDGE, LOG_SUCCESS);
    Log_AddEntry(TOPIC_SEARCH_SHIP, "Most za nami. Ruszymy dalej star¹ drog¹.");

    TRIA_Invite(Rigger);
    TRIA_Start();

    AI_TurnToNpc(Rigger, Baron);
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_00_10"); //Nie rozluŸniajcie siê! Jeszcze nie dotarliœmy na miejsce.
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_01_10"); //Wci¹¿ nie wiemy, jak trudno bêdzie zejœæ do statku.

    TRIA_Next(Rigger);
    //AI_TurnToNpc(other, Rigger);
    AI_Output(other, self, "DIA_BARON_BRIDGE_OVERCOME_02_15"); //Mam nadziejê, ¿e zosta³o nam doœæ liny.
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_03_05"); //Trochê liny rzeczywiœcie posz³o na most. Ale mam jeszcze sporo.

    TRIA_Next(Baron);
    AI_TurnToNpc(Rigger, Baron);
    AI_TurnToNpc(other, Baron);
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_04_10"); //Lepiej, ¿ebyœmy nie zu¿ywali jej co sto metrów.

    TRIA_Next(Rigger);
    AI_TurnToNpc(Baron, Rigger); // TRIA swap magic: Rigger turns to Baron 
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_05_05"); //A co ja na to poradzê? Przecie¿ to nie ja zawali³em ten most!

    TRIA_Next(Baron);
	TRIA_Wait();
    AI_TurnToNpc(Baron, Rigger);
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_06_10"); //Dalej! Przed nami podejœcie.
    AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Dziêki Wêz³owi przeprawiliœmy siê przez w¹wóz i mo¿emy ruszyæ dalej drog¹.");

    Npc_ExchangeRoutine(Baron, "road_rockslide");
    Npc_ExchangeRoutine(Rigger, "road_rockslide");

    TRIA_Finish();
    AI_StopProcessInfos(self);
};

func void TRIGGER_STEP_ON_ROPE_BRIDGE()
{
	if RopeBridgeEarthquakeTriggered { return; };
	RopeBridgeEarthquakeTriggered = TRUE;
	AI_OutputSVM_Overlay(hero, NULL, "$Kurwa");
	AI_PlayAni(hero, "T_STUMBLE");
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_DestroyedBridge()
{
    MIS_DestroyedBridge_status = MIS_INACTIVE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_ReachDestroyedBridge, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ReachDestroyedBridge, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksOnCape, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInCapeGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SearchPlanksTooFar, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksAlreadyFound, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksDeliveryReminder, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_PlanksFoundButNotDelivered, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksDelivered, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_BridgeOvercome, FALSE);

    PlanksFoundInGrotto = FALSE;
    PlanksFoundInBarn = FALSE;
    PlanksDelivered = FALSE;
    BridgeSeen = FALSE;
    RopeBridgeObserved = FALSE;
	RopeBridgeEarthquakeTriggered = FALSE;
    DestroyedBridge_IdeasProposed = 0;
    Rigger_SearchPlanksTooFarComment = FALSE;
    PlanksDeliveryReminderAt = 0;
    PlanksIdeasWhereAsked = FALSE;
	PlanksSeekTooFarCommentedForest = false;
};

func void MIS_Debug_Apply_DestroyedBridgeReached()
{
    MIS_DestroyedBridge_status = MIS_ACTIVE;

    BridgeSeen = TRUE;
    DestroyedBridge_IdeasProposed = 3;
    MIS_Debug_SetKnowsInfo(DIA_Baron_ReachDestroyedBridge, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ReachDestroyedBridge, TRUE);
    PlanksIdeasWhereAsked = TRUE;
};

func void MIS_Debug_Apply_DestroyedBridgeCompleted()
{
    PlanksDelivered = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksDelivered, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_BridgeOvercome, TRUE);

    B_TriggerBridgeRepairedByRigger();
    MIS_DestroyedBridge_status = MIS_COMPLETED;
};

func void MIS_Debug_Enter_DestroyedBridge_Barn()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_Clear_DestroyedBridge();
    MIS_Debug_Apply_DestroyedBridgeReached();

    PlanksFoundInBarn = TRUE;
    PlanksFoundInGrotto = FALSE;
    PlanksDelivered = FALSE;

    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_BarnArmorStatus, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, TRUE);

    Baron.aivar[AIV_PARTYMEMBER] = FALSE;
    Rigger.aivar[AIV_PARTYMEMBER] = TRUE;
    Npc_ExchangeRoutine(Baron, "wait_bridge_repair");
    Npc_ExchangeRoutine(Rigger, "wait_near_barn");
    AI_Teleport(Baron, "PATH_FOREST_01");
    AI_Teleport(hero, "SEEK_PLANKS_BARN");
    AI_Teleport(Rigger, "SEEK_PLANKS_BARN");
};

func void MIS_Debug_Apply_DestroyedBridge_BarnPlanks()
{
    MIS_Debug_Apply_DestroyedBridgeReached();

    PlanksFoundInBarn = TRUE;
    PlanksFoundInGrotto = FALSE;

    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksOnCape, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInCapeGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_BarnArmorStatus, TRUE);

	SetPlanksDelivered();
};

func void MIS_Debug_Apply_DestroyedBridge_GrottoPlanks()
{
    MIS_Debug_Apply_DestroyedBridgeReached();

    PlanksFoundInGrotto = TRUE;
    PlanksFoundInBarn = FALSE;

    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksOnCape, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInCapeGrotto, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInGrotto, TRUE);

	SetPlanksDelivered();
};

func void MIS_Debug_Finish_DestroyedBridge()
{
    MIS_Debug_Apply_DestroyedBridge_BarnPlanks();
	MIS_Debug_Apply_DestroyedBridgeCompleted();
	MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_GrottoArmorStatus, true);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_GrottoArmorFoundAlone, true);
};

func void MIS_Debug_Enter_DestroyedBridge_PlaceActors()
{
	AI_Teleport(hero, "ARRIVAL_PATH_024");
	AI_Teleport(Baron, "ARRIVAL_PATH_22");
	AI_Teleport(Rigger, "ARRIVAL_PATH_22");
};

func void MIS_Debug_Enter_DestroyedBridge()
{
    MIS_Debug_PrepareActors();
    Baron.aivar[AIV_PARTYMEMBER] = TRUE;
    Rigger.aivar[AIV_PARTYMEMBER] = TRUE;
    Npc_ExchangeRoutine(Baron, "to_bridge");
    Npc_ExchangeRoutine(Rigger, "to_bridge");
	FF_ApplyOnceExtGT(MIS_Debug_Enter_DestroyedBridge_PlaceActors, 500, 1);
};

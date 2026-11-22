var int Cargo_ShipDoorTried;
var int Cargo_ShipDoorPassedByHeroes;
var int Cargo_ShipDoorUnblocked;
var int Cargo_ChainWinchTried;
var int Cargo_ChainTryIgnored;
var int Cargo_CaveDescentPassed;


func int Cargo_Ship_CountAliveHarpies()
{
	var int counter; counter = 0;
	if !Npc_IsDead(Harpie_Ship_1) { counter += 1; };
	if !Npc_IsDead(Harpie_Ship_2) { counter += 1; };
	if !Npc_IsDead(Harpie_Ship_3) { counter += 1; };
	if !Npc_IsDead(Harpie_Ship_4) { counter += 1; };
	if !Npc_IsDead(Harpie_Ship_5) { counter += 1; };
	if !Npc_IsDead(Harpie_Ship_6) { counter += 1; };
	if !Npc_IsDead(Harpie_Ship_7) { counter += 1; };
	return counter;
};

var int Cargo_ClimbWpY;

func void Cargo_EnableShipClimbPath()
{
	// HACK: move WP higher to block the path
    var int wpPtr; wpPtr = GetWaypointPtrByName("SHIP_BLOCKED_DOOR_CLIMB_003");
	if (wpPtr)
	{
		var zCWaypoint wp; wp = _^(wpPtr);
		if !Cargo_ClimbWpY 
		{
			return; // first call - already enabled
		};
		
		wp.pos[1] = Cargo_ClimbWpY;
	};
};

func void Cargo_DisableShipClimbPath()
{
	// HACK: restore WP coords to unblock the path
    var int wpPtr; wpPtr = GetWaypointPtrByName("SHIP_BLOCKED_DOOR_CLIMB_003");
	if (wpPtr)
	{
		var zCWaypoint wp; wp = _^(wpPtr);
		if !Cargo_ClimbWpY 
		{
			Cargo_ClimbWpY = wp.pos[1]; // first call - initialize with real coord
		};
		
		wp.pos[1] = 10000;
	};
};

// ------------------------- Harpies -----------------------------

func void DIA_AscentLevel2Harpies_StartHeroFirstMovement()
{
	AI_StopProcessInfos(Rigger);
	Npc_ExchangeRoutine(Baron, "cargo_blocked_door_follow_hero");
	Npc_ExchangeRoutine(Rigger, "cargo_blocked_door_follow_hero");
	B_Kapitelwechsel(3);
};

func void DIA_AscentLevel2Harpies_StartBaronFirstMovement()
{
	AI_StopProcessInfos(Rigger);
	Npc_ExchangeRoutine(Baron, "cargo_blocked_door_lead");
	Npc_ExchangeRoutine(Rigger, "cargo_blocked_door_follow_baron");
	B_Kapitelwechsel(3);
};

func void DIA_Baron_AscentLevel2HarpiesCrossbow_Info()
{
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_StopLookAt(self);
	AI_TurnToNpc(self, Baron); // TRIA magic: look at Rigger really
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_CROSSBOW_00_10"); //Harpie nas nie zatrzymaj¹.
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_CROSSBOW_01_10"); //Parê be³tów i bêd¹ siê pluskaæ w morzu.
	AI_StopLookAt(self);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_CROSSBOW_02_10"); //Naprzód! Trzymajcie siê za mn¹!

	TRIA_Finish();
	AI_Function(hero, DIA_AscentLevel2Harpies_StartBaronFirstMovement);
};

func void DIA_Baron_AscentLevel2HarpiesAttackHeroFirst_Info()
{
	Info_ClearChoices(DIA_Rigger_AscentLevel2HarpiesReport);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_HERO_1ST_00_15"); //Pójdê przodem.
	AI_WaitTillEnd(self, hero);
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_HERO_1ST_01_10"); //Widzicie? Nawet nie trzeba by³o ci¹gn¹æ losów.
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_HERO_1ST_02_10"); //Pójdziemy za tob¹.

	TRIA_Finish();
	AI_Function(hero, DIA_AscentLevel2Harpies_StartHeroFirstMovement);
};

func void DIA_Baron_AscentLevel2HarpiesAttackBaronFirst_Info()
{
	Info_ClearChoices(DIA_Rigger_AscentLevel2HarpiesReport);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_BARON_1ST_00_15"); //Ja te¿ nie chcê iœæ pierwszy.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron);

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_BARON_1ST_01_10"); //Chyba nie zamierzacie siê wycofaæ w ostatniej chwili?
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_BARON_1ST_02_10"); //Dobrze, pójdê przodem. Nie zostawajcie w tyle!

	TRIA_Finish();
	AI_Function(hero, DIA_AscentLevel2Harpies_StartBaronFirstMovement);
};

func void DIA_Baron_AscentLevel2HarpiesNoCrossbow_Info()
{
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron); // TRIA swap magic - look at Rigger
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_NO_CROSSBOW_00_10"); //Przebijemy siê. Nie mamy innego wyjœcia.
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_NO_CROSSBOW_01_10"); //Tylko nie dajcie siê otoczyæ.

	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_LETS_ATTACK_00_05"); //Ja tam pierwszy nie w³a¿ê. Sami siê dogadajcie.

	TRIA_Next(Baron);
	TRIA_Wait();	
	AI_StopLookAt(self);
	AI_TurnToNpc(self, Baron); // TRIA swap magic - look at Rigger
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_LETS_ATTACK_01_10"); //Dobrze, zostañ. Nikt ciê tam kijem nie pêdzi.
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_LETS_ATTACK_02_10"); //Ty przede wszystkim pilnuj lin.
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_LETS_ATTACK_03_10"); //No i co?
	
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, hero);

	TRIA_Next(Baron);
	TRIA_Wait();

	Info_AddChoice(DIA_Rigger_AscentLevel2HarpiesReport, "Pójdê przodem.", DIA_Baron_AscentLevel2HarpiesAttackHeroFirst_Info);
	Info_AddChoice(DIA_Rigger_AscentLevel2HarpiesReport, "Ja te¿ nie chcê iœæ pierwszy.", DIA_Baron_AscentLevel2HarpiesAttackBaronFirst_Info);
};

instance DIA_Rigger_AscentLevel2HarpiesReport (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentLevel2HarpiesReport_Condition;
	information	= DIA_Rigger_AscentLevel2HarpiesReport_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_AscentLevel2HarpiesReport_Condition()
{
	return (MIS_Ascent_Level == 2)
		&& (Npc_GetDistToWP(Rigger, "REEF_LEVEL2_RIGGER") <= Dist_WaypointMid)
		&& (Npc_GetDistToWP(Baron, "REEF_LEVEL2_BARON") <= Dist_WaypointMid);
};

func void DIA_Rigger_AscentLevel2HarpiesReport_Info()
{
	MIS_Ascent_status = MIS_COMPLETED;
	MIS_Cargo_status = MIS_ACTIVE;

	Rigger.senses_range = HAI_DIST_ASSESS_MONSTER; // restore Rigger default perc range

	Cargo_DisableShipClimbPath();

	Info_ClearChoices(DIA_Rigger_AscentLevel2HarpiesReport);

	TRIA_Invite(Baron);
	TRIA_Start();

	AI_TurnToNpc(Rigger, Baron);
	
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron); // turn Baron to Rigger: LeGo magic

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_HARPIES_REPORT_00_05"); //Dalej przed wami nie pójdê. Tam s¹ harpie.
	AI_TurnToNpc(self, other);
	AI_RiggerMoral_AddFear(self, 5); // Chapter 3: harpie fear
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_HARPIES_REPORT_01_05"); //Samego rozszarpi¹ mnie na strzêpy.
	Log_CreateTopic(TOPIC_CARGO, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_CARGO, LOG_RUNNING);
	AI_LogToDiary(TOPIC_CARGO, "Dotarliœmy do statku, ale harpie zajê³y go przed nami. Trzeba oczyœciæ drogê, a potem poszukaæ ³adunku.");
	AI_TurnToNpc(self, Baron);

	if (Npc_HasItems(Baron, ItRw_Crossbow_Baron) > 0)
	{
		DIA_Baron_AscentLevel2HarpiesCrossbow_Info();
	}
	else
	{
		DIA_Baron_AscentLevel2HarpiesNoCrossbow_Info();
	};
};

instance DIA_Baron_ShipHarpiesDefeated (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ShipHarpiesDefeated_Condition;
	information	= DIA_Baron_ShipHarpiesDefeated_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_ShipHarpiesDefeated_Condition()
{
	if (MIS_Cargo_status != MIS_ACTIVE) { return false; };
	if Cargo_Ship_CountAliveHarpies() > 2 { return false; };

	return  (Npc_GetDistToWP(Rigger, "SHIP_BLOCKED_DOOR_INSIDE_RIGGER") <= Dist_WaypointMid)
		&& (Npc_GetDistToWP(Baron, "SHIP_BLOCKED_DOOR_INSIDE_BARON") <= Dist_WaypointMid);

};

// ------------------------- Harpies defeated -----------------------------

func void DIA_Baron_ShipHarpiesDefeated_Info()
{
	Npc_ExchangeRoutine(Rigger, "cargo_blocked_door_stay");
	AI_TurnToNpc(Rigger, Baron);
	TRIA_Invite(Rigger);
	TRIA_Start();
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_00_10"); //Reszta paskud postanowi³a siê nie wychylaæ. Tym lepiej dla nich.
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_01_10"); //Idziemy. Musimy dostaæ siê na rufê.
	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_02_05"); //Na rufê? A ³adunek nie jest w ³adowni?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_03_10"); //Zaraz sami zobaczycie.
	Log_AddEntry(TOPIC_GLOBAL, "Baron nawet nie spojrza³ na ³adunek w ³adowni. Prowadzi nas na rufê. Wygl¹da na to, ¿e od pocz¹tku wiedzia³, gdzie szukaæ.");
	AI_LogToDiary(TOPIC_CARGO, "Rozprawiliœmy siê z harpiami. Baron prowadzi nas na rufê. Wygl¹da na to, ¿e od pocz¹tku wiedzia³, gdzie szukaæ.");
	TRIA_Finish();
	AI_StopProcessInfos(self);
};


func int CARGO_SHIP_DOOR_USE_CONDITION()
{
	if !Npc_IsPlayer(self)
    {
        return true;
    };

	if Cargo_ShipDoorUnblocked || Cargo_ShipDoorPassedByHeroes
	{
		return true;
	};

	AI_Output(hero, NULL, "DIA_BARON_SHIP_DOOR_USE_COMMENT_00_15"); //Ani drgnie.

	if !Cargo_ShipDoorTried
	{
		AI_Wait(hero, 0.5);
		AI_Function(hero, MIS_Cargo_ShipDoorTried);
	};

	return false;
};

func int LADDER_SHIP_L0L1_INVISIBLE_CLIMB_CONDITION()
{
	if (Hlp_GetInstanceID(self) == Hlp_GetInstanceID(Baron))
	{
		// @HACK: Baron should not use this climb at all, but if he do - teleport
		AI_Teleport(self, "SHIP_BLOCKED_DOOR_INSIDE_BARON");
		return false;
	};

	return true;
};

func void MIS_Cargo_ShipDoorTried()
{
	Cargo_ShipDoorTried = true;
};	

func void Cargo_RiggerClimbOutDone()
{
	LogOnscreen("Cargo_RiggerClimbOutDone");
	
	Cargo_DisableShipClimbPath();

	Npc_ClearAIQueue(Rigger);
	Npc_ExchangeRoutine(Rigger, "reach_ship_winch");
	AI_ContinueRoutine(Rigger);
	
	Npc_ClearAIQueue(Baron);
	Npc_ExchangeRoutine(Baron, "reach_ship_winch");
	AI_ContinueRoutine(Baron);

	Cargo_ShipDoorPassedByHeroes = true;
};

func void Cargo_ReleaseShipDoor()
{
	Cargo_ShipDoorUnblocked = true;
	Snd_Play3D(Rigger, "PILLAR_CRASH");
};

func void ZS_Cargo_RiggerClimbOutAfterTeleport()
{
	if Cargo_ShipDoorPassedByHeroes { return; };
	AI_Output(Rigger, null, "DIA_RIGGER_SHIP_DOOR_UNBLOCKED_00_05"); //Belka je przygniot³a.
	AI_Function(Rigger, Cargo_ReleaseShipDoor);
	AI_Wait(Rigger, 1);
	AI_AlignToWP(Rigger);
	AI_UseMob(Rigger, "DOOR", 1);
	AI_UseMob(Rigger, "DOOR", -1);
	AI_Wait(Rigger, 1);
	AI_WaitTillEnd(Baron, Rigger);
	AI_TurnToNpc(Baron, Rigger);
	AI_Wait(Baron, 2);
	AI_Output(Baron, null, "DIA_RIGGER_SHIP_DOOR_UNBLOCKED_01_10"); //Naprzód, na rufê!
	AI_Function(Baron, Cargo_RiggerClimbOutDone);
};

func void TRIGGER_SHIP_DOOR_PASSED_BY_PC()
{
	if Cargo_ShipDoorPassedByHeroes { return; };
	LogOnscreen("TRIGGER_SHIP_DOOR_PASSED_BY_PC: Door is unblocked");
	Cargo_RiggerClimbOutDone();
};

func void ZS_Cargo_RiggerClimbOutAfterTeleportDelayed()
{
	FF_ApplyOnceExtGT(ZS_Cargo_RiggerClimbOutAfterTeleport, 3000, 1);
};

func void ZS_Cargo_RiggerClimbOut()
{
	Npc_ExchangeRoutine(self, "cargo_blocked_door_unblock");
	C_ZSInit();
	Npc_PercDisable(self, PERC_ASSESSTALK);
	AI_SetWalkmode(self, NPC_RUN);
	AI_GotoWP(self, "SHIP_BLOCKED_DOOR_CLIMB");
	AI_GotoWP(self, "SHIP_BLOCKED_DOOR_CLIMB_002");

	// next AI_Teleport command will clear AI queue so delayed add pending commands after that
	AI_Function(self, ZS_Cargo_RiggerClimbOutAfterTeleportDelayed);
	AI_Teleport(self, "SHIP_BLOCKED_DOOR_OUTSIDE_RIGGER");
};

func void Cargo_StartRiggerClimbOut()
{
	// commented due to simplier implementation via Rigger teleport
	//Cargo_EnableShipClimbPath(); 
	Npc_ClearAIQueue(Rigger);
	AI_StartState(Rigger, ZS_Cargo_RiggerClimbOut, 1, "");
};

instance DIA_Baron_ShipDoorBlocked (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ShipDoorBlocked_Condition;
	information	= DIA_Baron_ShipDoorBlocked_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_ShipDoorBlocked_Condition()
{
	return (MIS_Cargo_status == MIS_ACTIVE) && Cargo_ShipDoorTried && Npc_KnowsInfo(hero, DIA_Baron_ShipHarpiesDefeated);
};

func void DIA_Baron_ShipDoorBlocked_Info()
{
	Npc_ExchangeRoutine(Rigger, "cargo_blocked_door_stay");
	AI_ContinueRoutine(Rigger);

	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(self, other, "DIA_RIGGER_SHIP_DOOR_BLOCKED_00_10"); //Musimy wydostaæ siê na pok³ad!
	AI_Output(other, self, "DIA_RIGGER_SHIP_DOOR_BLOCKED_01_15"); //Drzwi siê zaciê³y.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger); // TRIA magic swap
	AI_Output(self, other, "DIA_RIGGER_SHIP_DOOR_BLOCKED_02_05"); //Spróbujê siê przecisn¹æ przez wy³om w suficie.
	AI_Output(self, other, "DIA_RIGGER_SHIP_DOOR_BLOCKED_03_05"); //Zaczekajcie tu. Zaraz wracam.
	AI_LogToDiary(TOPIC_CARGO, "Drzwi na pok³ad siê zaciê³y. Wêze³ spróbuje przecisn¹æ siê przez wy³om w suficie i otworzyæ je z drugiej strony.");
	AI_StopLookAt(self);

	TRIA_Finish();
	AI_StopProcessInfos(self);

	AI_Function(hero, Cargo_StartRiggerClimbOut);
};

instance DIA_Baron_ShipDoorWait (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ShipDoorWait_Condition;
	information	= DIA_Baron_ShipDoorWait_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_ShipDoorWait_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Baron_ShipDoorBlocked);
};

func void DIA_Baron_ShipDoorWait_Info()
{
	AI_Output(self, other, "DIA_BARON_SHIP_DOOR_WAIT_00_10"); //Jeœli mu siê nie uda, wywa¿ymy drzwi.
	AI_Output(self, other, "DIA_BARON_SHIP_DOOR_WAIT_01_10"); //Zaszliœmy a¿ tutaj. Zosta³ drobiazg.
	AI_Output(self, other, "DIA_BARON_SHIP_DOOR_WAIT_02_10"); //Tam mog¹ siê przydaæ twoje umiejêtnoœci. Poradzisz sobie z wci¹gark¹?
	AI_Output(hero, self, "DIA_BARON_SHIP_DOOR_WAIT_03_15"); //Poradzê sobie.
	AI_StopProcessInfos(self);
	Npc_ExchangeRoutine(Baron, "cargo_blocked_door_wait");
};

// ------------------ Ship chain -------------------

var int Cargo_WinchFirstlookCameraDone;

func void MIS_Cargo_WinchFirstlookAiStart()
{
	AI_GotoWP(hero, "SHIP_WINCH_HERO_REACH");
	AI_GotoWP(Baron, "SHIP_WINCH_BARON");
	AI_AlignToWP(Baron);
	AI_GotoWP(Rigger, "SHIP_WINCH_RIGGER");
	AI_AlignToWP(Rigger);
};

func void MIS_Cargo_WinchFirstlookCameraDone()
{
	Cargo_WinchFirstlookCameraDone = true;
};

func void TRIGGER_WINCH_DECK()
{
	if Cargo_WinchDeckReached
	{
		return;
	};

	Cargo_WinchDeckReached = true;

	Wld_SendTrigger("CAM_WINCH_FIRSTLOOK");
	FF_ApplyOnceExtGT(MIS_Cargo_WinchFirstlookAiStart, 50, 1);
	// CAM_WINCH_FIRSTLOOK holds its last keyframe for 2 seconds after the 3-second move.
	FF_ApplyOnceExtGT(MIS_Cargo_WinchFirstlookCameraDone, 5000, 1);

	Npc_ClearAIQueue(Baron);
	Npc_ClearAIQueue(Rigger);
	AI_Teleport(Baron, "SHIP_WINCH_BARON_APPROACH");
	AI_Teleport(Rigger, "SHIP_WINCH_RIGGER_APPROACH");
	Npc_ExchangeRoutine(Rigger, "observe_ship_winch");

	// Teleport drops AI queue, continue in MIS_Cargo_WinchFirstlookAiStart
};

instance DIA_Baron_ChainFirstLook (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ChainFirstLook_Condition;
	information	= DIA_Baron_ChainFirstLook_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_ChainFirstLook_Condition()
{
	if (MIS_Cargo_status != MIS_ACTIVE) { return false; };
	if !Cargo_WinchFirstlookCameraDone { return false; };

	return  (Npc_GetDistToWP(hero, "SHIP_WINCH_HERO_REACH") <= Dist_WaypointFar)
		&& (Npc_GetDistToWP(Baron, "SHIP_WINCH_BARON") <= Dist_WaypointFar);
};

func void DIA_Baron_ChainFirstLook_Info()
{
	AI_TurnToNpc(self, hero);
	AI_WaitTillEnd(hero, self);
	AI_TurnToNpc(hero, self);
	AI_Wait(self, 1);
	AI_Output(self, other, "DIA_BARON_CHAIN_FIRST_LOOK_00_10"); //Bosmanie! SprawdŸ wci¹garkê. To twoja dzia³ka.
	AI_Output(self, other, "DIA_BARON_CHAIN_FIRST_LOOK_01_10"); //£añcuch siê przesuwa? £adunek jest do niego przymocowany?
	AI_LogToDiary(TOPIC_CARGO, "Z rufy zwisa ³añcuch. Baron kaza³ mi sprawdziæ wci¹garkê i zobaczyæ, czy ³adunek wci¹¿ trzyma siê ³añcucha.");
	AI_Output(other, self, "DIA_BARON_CHAIN_FIRST_LOOK_02_15"); //Sprawdzê, czy da siê ruszyæ.
	AI_StopProcessInfos(self);
};	

func void MIS_Cargo_SetChainWinchTried()
{
	Cargo_ChainWinchTried = true;
};

func void MIS_Cargo_StartChainDescent()
{
	Npc_ClearAIQueue(Baron);
	Npc_ExchangeRoutine(Baron, "ship_descent_cliff");
	AI_ContinueRoutine(Baron);

	Npc_ClearAIQueue(Rigger);
	Npc_ExchangeRoutine(Rigger, "ship_descent_cliff");
	AI_ContinueRoutine(Rigger);
};

func void MIS_Cargo_PlayChainNeedDescent(var int winchTried)
{
	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_00_10"); //Nie ma co liczyæ na szczêœcie.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_00_05"); //No wiêc co jest na tym ³añcuchu?

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_01_10"); //Tam jest ³adunek, po który tu przyszliœmy.
	AI_LogToDiary(TOPIC_GLOBAL, "Baron przyzna³, ¿e ³adunek, po który tu przyszliœmy, by³ przymocowany do ³añcucha. Teraz wisi pod statkiem, o ile siê nie urwa³. Trzeba zejœæ pod statek i obejrzeæ koniec ³añcucha.");

	if (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_BEAST)
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_FEAR_00_05"); //£adunek na ³añcuchu? Co to za ³adunek? Morska bestia?

		TRIA_Next(Baron);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_FEAR_01_10"); //Nawet nie wiem, sk¹d ci to przysz³o do g³owy.

		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_FEAR_02_05"); //Jak widzisz statek nabity na ska³ê, jeszcze dziwniejsze rzeczy przychodz¹ ci do g³owy.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_GREED_00_05"); //£adunek na ³añcuchu? Co to za ³adunek? Z³ota kotwica?

		TRIA_Next(Baron);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_GREED_01_10"); //Nawet nie wiem, co ci na to odpowiedzieæ.
	};

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_CARGO_NOW_BELOW_00_05"); //Jeœli coœ by³o na ³añcuchu, to teraz dynda pod statkiem.
	AI_Output(self, other, "DIA_RIGGER_CHAIN_CARGO_NOW_BELOW_01_05"); //O ile w ogóle nie wpad³o do morza.

	if winchTried
	{
		AI_Output(other, self, "DIA_BARON_CHAIN_NEED_DESCENT_01_15"); //Jeœli wci¹garka siê zaciê³a, a my u¿yjemy si³y, ³añcuch mo¿e siê zerwaæ.
	}
	else
	{
		AI_Output(other, self, "DIA_BARON_CHAIN_NEED_DESCENT_02_15"); //Nie widzimy, którêdy biegnie ³añcuch. Jeœli zaczniemy ci¹gn¹æ na œlepo, ³adunek mo¿e spaœæ.
	};

	AI_Output(other, self, "DIA_BARON_CHAIN_NEED_DESCENT_03_15"); //Potrzebujê wiêcej czasu, ¿eby siê w tym rozeznaæ.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, other);
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_04_05"); //Ty siê na tym znasz.

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, other);
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_05_10"); //Musimy zejœæ pod statek i sprawdziæ stan ³añcucha.
	AI_LogToDiary(TOPIC_CARGO, "Baron przyzna³, ¿e ³adunek, którego szuka, wisi na ³añcuchu. Z pok³adu go nie widaæ. Trzeba zejœæ pod statek i sprawdziæ, czy ³adunek ocala³.");

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_06_05"); //Chyba tylko tak siê dowiemy, co tam w³aœciwie jest.

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_07_10"); //Doœæ gadania! Czas ucieka. Do roboty.
	AI_StopLookAt(self);
};

instance DIA_Baron_ChainStuckReport (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ChainStuckReport_Condition;
	information	= DIA_Baron_ChainStuckReport_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_ChainStuckReport_Condition()
{
	return (MIS_Cargo_status == MIS_ACTIVE)
		&& Cargo_ChainWinchTried
		&& !Cargo_ChainTryIgnored
		&& Npc_KnowsInfo(hero, DIA_Baron_ChainFirstLook)
		&& !Npc_KnowsInfo(hero, DIA_Baron_ChainOrderIgnored)
		&& (Npc_GetDistToNpc(Rigger, hero) <= 2000);
};

func void DIA_Baron_ChainStuckReport_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();


	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_STUCK_REPORT_01_05"); //Zakrêæmy mocniej! Mo¿e ³añcuch przeskoczy.

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_STUCK_REPORT_02_10"); //Nie! Nie ruszaæ wci¹garki!

	MIS_Cargo_PlayChainNeedDescent(true);

	TRIA_Finish();
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Cargo_StartChainDescent);
};

func void TRIGGER_SHIP_DESCENT()
{
	if (MIS_Cargo_status != MIS_ACTIVE) {
		LogOnscreen("TRIGGER_SHIP_DESCENT: MIS_Cargo not active");
		return;
	};

	if !Npc_KnowsInfo(hero, DIA_Baron_ChainFirstLook) {
		LogOnscreen("TRIGGER_SHIP_DESCENT: No first look dialogue");
		return;
	};

	if Cargo_ChainWinchTried || Cargo_ChainTryIgnored {
		LogOnscreen("TRIGGER_SHIP_DESCENT: not actual anymore");
		return;
	};

	LogOnscreen("TRIGGER_SHIP_DESCENT: set Cargo_ChainTryIgnored");
	Cargo_ChainTryIgnored = true;
	AI_Output(hero, NULL, "DIA_BARON_CHAIN_BETTER_GO_DOWN_00_15"); //Lepiej sprawdzê, co jest na dole!
	MIS_Cargo_StartChainDescent();
};

instance DIA_Baron_ChainOrderIgnored (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ChainOrderIgnored_Condition;
	information	= DIA_Baron_ChainOrderIgnored_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_ChainOrderIgnored_Condition()
{
	if (MIS_Cargo_status != MIS_ACTIVE) { return false; };
	if !Npc_KnowsInfo(hero, DIA_Baron_ChainFirstLook) { return false; };
	if !(Cargo_ChainTryIgnored || Npc_GetDistToWP(hero, "SHIP_WINCH_EXIT") < Dist_WaypointClose) { return false; };
	if (Npc_GetDistToNpc(Rigger, Baron) > Dist_WaypointFar) { return false; };
	return true;
};

func void DIA_Baron_ChainOrderIgnored_Info()
{
	Cargo_ChainTryIgnored = true;

	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(self, other, "DIA_BARON_CHAIN_ORDER_IGNORED_00_10"); //Postanowi³eœ zignorowaæ mój rozkaz?
	AI_Output(other, self, "DIA_BARON_CHAIN_ORDER_IGNORED_01_15"); //Podnoszenie ³adunku na œlepo jest niebezpieczne.
	AI_Output(self, other, "DIA_BARON_CHAIN_ORDER_IGNORED_02_10"); //W sumie rzeczywiœcie siê pospieszy³em.
	AI_Output(self, other, "DIA_BARON_CHAIN_ORDER_IGNORED_03_10"); //Chyba przyznam ci racjê.

	MIS_Cargo_PlayChainNeedDescent(false);

	TRIA_Finish();
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Cargo_StartChainDescent);
};

func void MIS_Cargo_HeroesAdvancedToTheGrotto()
{
	Cargo_CaveDescentPassed = true;
	MIS_Cargo_status = MIS_COMPLETED;
	MIS_Final_status = MIS_ACTIVE;

	Wld_SendTrigger("MOVER_RATLINES");

	Wld_InsertNpc(Harpie_Ship_8, "SHIP_L4_002");
	Wld_InsertNpc(Harpie_Ship_9, "SHIP_WINCH_HERO_CLOSE");
	Wld_InsertNpc(Harpie_Ship_10, "SHIP_L2_005");

	Npc_ExchangeRoutine(Baron, "ship_grotto");
	Npc_ExchangeRoutine(Rigger, "ship_grotto");
	Npc_ClearAIQueue(Baron);
	Npc_ClearAIQueue(Rigger);
	AI_Teleport(Baron, "SHIP_GROTTO_BARON");
	AI_Teleport(Rigger, "SHIP_GROTTO_RIGGER");

	// fix minecrawler reaction
	Baron.senses_range = 700;
	Rigger.senses_range = 700;
};

func void TRIGGER_SHIP_DESCENT_CAVE_CLIFF()
{
	if Cargo_CaveDescentPassed
	{
		LogOnscreen("TRIGGER_SHIP_DESCENT_CAVE_CLIFF: Already passed, ignore");
		return;
	};

	LogOnscreen("TRIGGER_SHIP_DESCENT_CAVE_CLIFF: Passed!");
	MIS_Cargo_HeroesAdvancedToTheGrotto();

	AI_Output(hero, null, "DIA_RIGGER_SHIP_DESCENT_CAVE_SLOPE_00_15"); //Ciê¿ko bêdzie siê têdy wdrapaæ z powrotem.
	AI_LogToDiary(TOPIC_CARGO, "Zsun¹³em siê po mokrych ska³ach w jaskini. Nie³atwo bêdzie siê wdrapaæ z powrotem. Mam nadziejê, ¿e jaskinia rzeczywiœcie ma drugie wyjœcie.");
};


instance DIA_Rigger_ShipDescent (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_ShipDescent_Condition;
	information	= DIA_Rigger_ShipDescent_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_ShipDescent_Condition()
{
	if (MIS_Cargo_status != MIS_ACTIVE) { return false; };
	if Cargo_CaveDescentPassed { return false; };

	return (Npc_GetDistToWP(Rigger, "SHIP_DESCENT_CLIFF_RIGGER") <= Dist_WaypointFar)
		&& (Npc_GetDistToWP(Baron, "SHIP_DESCENT_CLIFF_BARON") <= Dist_WaypointFar);
};

func void DIA_Rigger_ShipDescent_Info()
{
	TRIA_Invite(Baron);
	TRIA_Start();

	Wld_SendTrigger("CAM_SHIP_DESCENT_CLIFF_APPROACH");
	
	AI_GotoWP(hero, "SHIP_DESCENT_CLIFF_HERO");
	AI_GotoWP(self, "SHIP_DESCENT_CLIFF_RIGGER");
	AI_AlignToWP(self);

	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_00_05"); //Wygl¹da na to, ¿e jaskinia prowadzi w dó³...

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_GotoWP(self, "SHIP_DESCENT_CAVE_ENTRANCE");
	TRIA_Wait();
	AI_LookAtNpc(other, self);
	AI_Wait(self, 0.5);
	AI_TurnToNpc(self, Baron); // TRIA swap magic
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_01_10"); //Ci¹gnie stamt¹d ch³odem. Jest przewiew, wiêc gdzieœ musi byæ drugie wyjœcie.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_02_05"); //Za nic nie pójdê pierwszy przez tê jaskiniê!

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron); // TRIA swap magic
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_03_10"); //To szykuj liny. Da siê têdy zejœæ po skale?

	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_04_05"); //Da siê. Ale potrzeba czasu.

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_05_10"); //Czas, czas... Mamy go ma³o. S³oñce zaraz zajdzie.
	AI_TurnToNpc(self, hero);

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, other);
	TRIA_Wait();
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_06_05"); //Co ty na to? Sprawdzisz w tym czasie, czy da siê przejœæ jaskini¹?
	AI_Output(other, self, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_07_15"); //Mnie jaskinie nie przera¿aj¹.

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, other);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_08_10"); //SprawdŸ wiêc, czy da siê tamtêdy zejœæ. Mo¿e tak bêdzie proœciej.
	AI_StopLookAt(self);
	AI_TurnToNpc(self, Baron); // TRIA swap magic

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Baron);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_RIGGER_PLAN_00_05"); //To ja wezmê wanty ze statku. Chyba da siê z nich zrobiæ drabinê.
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_RIGGER_PLAN_01_05"); //Skoczê na statek i zaraz wrócê.
	AI_StopLookAt(self);
	AI_LogToDiary(TOPIC_CARGO, "Wêze³ spróbuje zrobiæ drabinê z want, a ja sprawdzê drogê przez jaskiniê. Ci¹gnie z niej ch³odem, wiêc gdzieœ na dole mo¿e byæ wyjœcie.");

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron); // TRIA swap magic
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_RIGGER_PLAN_02_10"); //Pospiesz siê! Na Innosa, jeœli bêdziesz siê tam szwenda³, ¿eby coœ sobie przyw³aszczyæ...

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_RIGGER_PLAN_03_05"); //Dobra, rozumiem! Nawet mi to przez myœl nie przesz³o.

	AI_StopLookAt(self);
	AI_StopLookAt(other);
	TRIA_Finish();
	AI_StopProcessInfos(self);

	Npc_ExchangeRoutine(self, "ship_fetch_ropes");
	Npc_ExchangeRoutine(Baron, "ship_descent_cliff_wait");
};


// ------------------ Status -------------------


instance DIA_Baron_CargoStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 5;
	condition	= DIA_Baron_CargoStatus_Condition;
	information	= DIA_Baron_CargoStatus_Info;
	permanent	= true;
	important	= false;
	description = "Jaki jest plan?";

};

func int DIA_Baron_CargoStatus_Condition()
{
	return MIS_Cargo_status == MIS_ACTIVE;
};

func void DIA_Baron_CargoStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Jaki jest plan?
	
	if (Cargo_CaveDescentPassed)
	{
		// TODO:
	} else if (Npc_KnowsInfo(hero, DIA_Rigger_ShipDescent))
	{
		AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_STATUS_ROPES_01_10"); //Póki on siê uwija z linami, sprawdŸ tê jaskiniê!
	} else if (Npc_KnowsInfo(hero, DIA_Baron_ChainOrderIgnored) || Npc_KnowsInfo(hero, DIA_Baron_ChainStuckReport)) {
		AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_STATUS_START_01_10"); //Szukamy drogi na dó³, do ³añcucha!
	} else if Npc_KnowsInfo(hero, DIA_Baron_ChainFirstLook) {
		AI_Output(self, other, "DIA_BARON_CHAIN_STATUS_B_00_10"); //SprawdŸ wci¹garkê.
	} else if Cargo_ShipDoorPassedByHeroes {
		AI_Output(self, other, "DIA_BARON_SHIP_STATUS_B_02_10"); //Na rufê!
	} else if Npc_KnowsInfo(hero, DIA_Baron_ShipHarpiesDefeated) {
		AI_Output(self, other, "DIA_BARON_SHIP_STATUS_B_01_10"); //Musimy wydostaæ siê na pok³ad!
	} else {
		AI_Output(self, other, "DIA_BARON_SHIP_STATUS_B_00_10"); //Musimy wybiæ harpie i dostaæ siê na statek.
	};
};


instance DIA_Rigger_CargoStatus (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 5;
	condition	= DIA_Rigger_CargoStatus_Condition;
	information	= DIA_Rigger_CargoStatus_Info;
	permanent	= true;
	important	= false;
	description = "No i co?";
};

func int DIA_Rigger_CargoStatus_Condition()
{
	return MIS_Cargo_status == MIS_ACTIVE;
};

func void DIA_Rigger_CargoStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //No i co?
	
	if (Cargo_CaveDescentPassed)
	{
		// TODO:
	} else if (Npc_KnowsInfo(hero, DIA_Rigger_ShipDescent))
	{
		AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_STATUS_ROPES_00_05"); //Ja zajmê siê linami, a ty spróbuj przejœæ przez jaskiniê.
	} else if (Npc_KnowsInfo(hero, DIA_Baron_ChainOrderIgnored) || Npc_KnowsInfo(hero, DIA_Baron_ChainStuckReport)) {
		AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_STATUS_START_00_05"); //Trzeba wymyœliæ, jak zejœæ pod statek.
	} else if Npc_KnowsInfo(hero, DIA_Baron_ChainFirstLook) {
		AI_Output(self, other, "DIA_RIGGER_CHAIN_STATUS_R_00_05"); //Zakrêæ wci¹gark¹.
	} else if Cargo_ShipDoorPassedByHeroes {
		AI_Output(self, other, "DIA_RIGGER_SHIP_STATUS_R_02_05"); //Wygl¹da na to, ¿e Baron wie dok³adnie, gdzie jest ten ³adunek.
	} else if Npc_KnowsInfo(hero, DIA_Baron_ShipHarpiesDefeated) {
		AI_Output(self, other, "DIA_RIGGER_SHIP_STATUS_R_01_05"); //¯yjê. Ju¿ coœ. W³aŸmy dalej.
	} else {
		AI_Output(self, other, "DIA_RIGGER_SHIP_STATUS_R_00_05"); //Nie uœmiecha mi siê pchaæ do tych harpii. Ale trzeba.
	};

};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Cargo()
{
	MIS_Cargo_status = MIS_INACTIVE;
	Cargo_WinchDeckReached = false;
	Cargo_WinchFirstlookCameraDone = false;
	Cargo_ShipDoorTried = false;
	Cargo_ShipDoorPassedByHeroes = false;
	Cargo_ShipDoorUnblocked = false;
	Cargo_ChainWinchTried = false;
	Cargo_ChainTryIgnored = false;
	Cargo_CaveDescentPassed = false;
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentLevel2HarpiesReport, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorBlocked, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainFirstLook, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainStuckReport, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainOrderIgnored, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_ShipDescent, false);
	Cargo_DisableShipClimbPath();
};

func void MIS_Debug_Cargo_ClearHarpies()
{
	B_KillNpc(Harpie_Ship_1);
	B_KillNpc(Harpie_Ship_2);
	B_KillNpc(Harpie_Ship_3);
	B_KillNpc(Harpie_Ship_4);
	B_KillNpc(Harpie_Ship_5);
	B_KillNpc(Harpie_Ship_6);
	B_KillNpc(Harpie_Ship_7);
};

func void MIS_Debug_Enter_CargoShipDoor()
{
	MIS_Debug_PrepareActors();
	MIS_Debug_Clear_Cargo();
	Kapitel = 3;
	MIS_Cargo_status = MIS_ACTIVE;
	MIS_Debug_Cargo_ClearHarpies();
	Npc_ExchangeRoutine(Baron, "cargo_blocked_door_follow_hero");
	Npc_ExchangeRoutine(Rigger, "cargo_blocked_door_follow_hero");
	SetWorldTimeFrozen(TIME_CH2_END_H, TIME_CH2_END_M);
	AI_Teleport(hero, "SHIP_BLOCKED_DOOR_INSIDE_BARON");
	AI_Teleport(Baron, "SHIP_BLOCKED_DOOR_INSIDE_BARON");
	AI_Teleport(Rigger, "SHIP_BLOCKED_DOOR_INSIDE_RIGGER");
};

func void MIS_Debug_Enter_CargoChain()
{
	MIS_Debug_PrepareActors();
	MIS_Debug_Clear_Cargo();
	Kapitel = 3;
	MIS_Cargo_status = MIS_ACTIVE;
	Cargo_ShipDoorTried = true;
	Cargo_ShipDoorPassedByHeroes = true;
	Cargo_ShipDoorTried = true;
	Cargo_WinchDeckReached = false;
	Cargo_WinchFirstlookCameraDone = false;
	MIS_Debug_Cargo_ClearHarpies();
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipHarpiesDefeated, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorBlocked, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorWait, TRUE);
	Npc_ExchangeRoutine(Baron, "reach_ship_winch");
	Npc_ExchangeRoutine(Rigger, "reach_ship_winch");
	SetWorldTimeFrozen(TIME_CH2_END_H, TIME_CH2_END_M);
	AI_Teleport(hero, "SHIP_WINCH_HERO_REACH");
	AI_Teleport(Baron, "SHIP_WINCH_BARON");
	AI_Teleport(Rigger, "SHIP_WINCH_RIGGER");
};


func void MIS_Debug_Enter_CargoShipDescent()
{
	MIS_Debug_PrepareActors();
	MIS_Debug_Clear_Cargo();
	Kapitel = 3;
	MIS_Cargo_status = MIS_ACTIVE;
	Cargo_ShipDoorTried = true;
	Cargo_ShipDoorPassedByHeroes = true;
	Cargo_WinchDeckReached = true;
	Cargo_WinchFirstlookCameraDone = true;
	Cargo_ChainWinchTried = true;
	Cargo_CaveDescentPassed = false;
	MIS_Debug_Cargo_ClearHarpies();
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentLevel2HarpiesReport, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipHarpiesDefeated, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorBlocked, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainFirstLook, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainStuckReport, true);
	Npc_ExchangeRoutine(Baron, "ship_descent_cliff");
	Npc_ExchangeRoutine(Rigger, "ship_descent_cliff");
	SetWorldTimeFrozen(TIME_CH2_END_H, TIME_CH2_END_M);
	AI_Teleport(hero, "SHIP_DESCENT_CLIFF_HERO");
	AI_Teleport(Baron, "SHIP_DESCENT_CLIFF_BARON");
	AI_Teleport(Rigger, "SHIP_DESCENT_CLIFF_RIGGER");
};

func void MIS_Debug_Finish_Cargo()
{
	MIS_Cargo_status = MIS_COMPLETED;
	Cargo_ShipDoorTried = true;
	Cargo_ShipDoorPassedByHeroes = true;
	Cargo_ChainWinchTried = true;
	Cargo_CaveDescentPassed = true;
	MIS_Debug_Cargo_ClearHarpies();
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentLevel2HarpiesReport, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorBlocked, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorWait, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainFirstLook, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainStuckReport, true);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_ShipDescent, true);
	MIS_Cargo_HeroesAdvancedToTheGrotto();
};

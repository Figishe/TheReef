var int Cargo_ShipDoorTried;
var int Cargo_ShipDoorUnblocked;
var int Cargo_ShipDoorReleased;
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
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_CROSSBOW_00_10"); //Гарпии - не помеха.
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_CROSSBOW_01_10"); //Пара болтов - и они будут бултыхаться в море.
	AI_StopLookAt(self);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_CROSSBOW_02_10"); //Вперед! Держитесь за мной!

	TRIA_Finish();
	AI_Function(hero, DIA_AscentLevel2Harpies_StartBaronFirstMovement);
};

func void DIA_Baron_AscentLevel2HarpiesAttackHeroFirst_Info()
{
	Info_ClearChoices(DIA_Rigger_AscentLevel2HarpiesReport);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_HERO_1ST_00_15"); //Я пойду впереди.
	AI_WaitTillEnd(self, hero);
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_HERO_1ST_01_10"); //Вот видите? Даже не пришлось тянуть жребий.
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_HERO_1ST_02_10"); //Мы пойдем следом.

	TRIA_Finish();
	AI_Function(hero, DIA_AscentLevel2Harpies_StartHeroFirstMovement);
};

func void DIA_Baron_AscentLevel2HarpiesAttackBaronFirst_Info()
{
	Info_ClearChoices(DIA_Rigger_AscentLevel2HarpiesReport);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_BARON_1ST_00_15"); //Я тоже первым не хочу.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron);

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_BARON_1ST_01_10"); //Вы же не решили отказаться от миссии в последний момент?
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_ATTACK_BARON_1ST_02_10"); //Ладно, я пойду впереди. Не отставайте!

	TRIA_Finish();
	AI_Function(hero, DIA_AscentLevel2Harpies_StartBaronFirstMovement);
};

func void DIA_Baron_AscentLevel2HarpiesNoCrossbow_Info()
{
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron); // TRIA swap magic - look at Rigger
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_NO_CROSSBOW_00_10"); //Придется пробиваться. Других вариантов нет.
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_NO_CROSSBOW_01_10"); //Главное - не давайте им себя окружить.

	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_LETS_ATTACK_00_05"); //Я первым не полезу туда. А вы уж между собой решайте.

	TRIA_Next(Baron);
	TRIA_Wait();	
	AI_StopLookAt(self);
	AI_TurnToNpc(self, Baron); // TRIA swap magic - look at Rigger
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_LETS_ATTACK_01_10"); //Ладно, не лезь, никто тебя палками и не гонит.
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_LETS_ATTACK_02_10"); //Ты, главное, веревки береги.
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_HARPIES_LETS_ATTACK_03_10"); //Ну что?
	
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, hero);

	TRIA_Next(Baron);
	TRIA_Wait();

	Info_AddChoice(DIA_Rigger_AscentLevel2HarpiesReport, "Я пойду впереди.", DIA_Baron_AscentLevel2HarpiesAttackHeroFirst_Info);
	Info_AddChoice(DIA_Rigger_AscentLevel2HarpiesReport, "Я тоже первым не хочу.", DIA_Baron_AscentLevel2HarpiesAttackBaronFirst_Info);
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
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_HARPIES_REPORT_00_05"); //Дальше я вперед вас не полезу. Там гарпии.
	AI_TurnToNpc(self, other);
	AI_RiggerMoral_AddFear(self, 5); // Chapter 3: harpie fear
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_HARPIES_REPORT_01_05"); //Они меня одного раздерут.
	Log_CreateTopic(TOPIC_CARGO, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_CARGO, LOG_RUNNING);
	AI_LogToDiary(TOPIC_CARGO, "Мы добрались до корабля, но гарпии захватили его раньше нас. Нужно расчистить путь, а потом искать груз.");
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
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_00_10"); //Остальные твари решили не высовываться. Тем лучше для них.
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_01_10"); //Идем, нам нужно выбраться на корму.
	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_02_05"); //На корму? А груз не в трюме?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_03_10"); //Вы все увидите.
	Log_AddEntry(TOPIC_GLOBAL, "Барон даже не взглянул на груз в трюме. Ведет нас на корму. Похоже, он с самого начала знал, где искать.");
	AI_LogToDiary(TOPIC_CARGO, "С гарпиями разобрались. Барон ведет нас на корму. Похоже, он с самого начала знал, где искать.");
	TRIA_Finish();
	AI_StopProcessInfos(self);
};


func int CARGO_SHIP_DOOR_USE_CONDITION()
{
	if !Npc_IsPlayer(self)
    {
        return true;
    };

	if Cargo_ShipDoorReleased || Cargo_ShipDoorUnblocked
	{
		return true;
	};

	AI_Output(hero, NULL, "DIA_BARON_SHIP_DOOR_USE_COMMENT_00_15"); //Не поддается.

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

	Cargo_ShipDoorUnblocked = true;
};

func void Cargo_ReleaseShipDoor()
{
	Cargo_ShipDoorReleased = true;
	Snd_Play3D(Rigger, "PILLAR_CRASH");
};

func void ZS_Cargo_RiggerClimbOutAfterTeleport()
{
	if Cargo_ShipDoorUnblocked { return; };
	AI_Output(Rigger, null, "DIA_RIGGER_SHIP_DOOR_UNBLOCKED_00_05"); //Балкой привалило.
	AI_Function(Rigger, Cargo_ReleaseShipDoor);
	AI_Wait(Rigger, 1);
	AI_AlignToWP(Rigger);
	AI_UseMob(Rigger, "DOOR", 1);
	AI_UseMob(Rigger, "DOOR", -1);
	AI_Wait(Rigger, 1);
	AI_WaitTillEnd(Baron, Rigger);
	AI_TurnToNpc(Baron, Rigger);
	AI_Wait(Baron, 2);
	AI_Output(Baron, null, "DIA_RIGGER_SHIP_DOOR_UNBLOCKED_01_10"); //Вперед, на корму.
	AI_Function(Baron, Cargo_RiggerClimbOutDone);
};

func void TRIGGER_SHIP_DOOR_PASSED_BY_PC()
{
	if Cargo_ShipDoorUnblocked { return; };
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

	AI_Output(self, other, "DIA_RIGGER_SHIP_DOOR_BLOCKED_00_10"); //Нам нужно выбраться на палубу!
	AI_Output(other, self, "DIA_RIGGER_SHIP_DOOR_BLOCKED_01_15"); //Дверь заклинило.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger); // TRIA magic swap
	AI_Output(self, other, "DIA_RIGGER_SHIP_DOOR_BLOCKED_02_05"); //Я попробую залезть через пролом в потолке.
	AI_Output(self, other, "DIA_RIGGER_SHIP_DOOR_BLOCKED_03_05"); //Подождите пока. Я быстро.
	AI_LogToDiary(TOPIC_CARGO, "Дверь на палубу заклинило. Канат попробует пролезть через пролом в потолке и открыть ее с другой стороны.");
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
	AI_Output(self, other, "DIA_BARON_SHIP_DOOR_WAIT_00_10"); //Если не выйдет у него - будем выбивать дверь.
	AI_Output(self, other, "DIA_BARON_SHIP_DOOR_WAIT_01_10"); //Досюда добрались - дело за малым.
	AI_Output(self, other, "DIA_BARON_SHIP_DOOR_WAIT_02_10"); //А там и твои навыки могут пригодиться. С лебедкой совладаешь?
	AI_Output(hero, self, "DIA_BARON_SHIP_DOOR_WAIT_03_15"); //Совладаю.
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
	AI_Output(self, other, "DIA_BARON_CHAIN_FIRST_LOOK_00_10"); //Боцман! Проверь лебедку. Это по твоей части.
	AI_Output(self, other, "DIA_BARON_CHAIN_FIRST_LOOK_01_10"); //Есть ход цепи? Груз на ней закреплен?
	AI_LogToDiary(TOPIC_CARGO, "С кормы свисает цепь. Барон велел проверить лебедку и посмотреть, держится ли на цепи груз.");
	AI_Output(other, self, "DIA_BARON_CHAIN_FIRST_LOOK_02_15"); //Посмотрю, выйдет ли.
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
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_00_10"); //На удачу тут полагаться не стоит.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_00_05"); //Так а что там на цепи?

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_01_10"); //Там - тот груз, ради которого мы здесь.
	AI_LogToDiary(TOPIC_GLOBAL, "Барон признал, что груз, ради которого мы здесь - закреплен на цепи. И сейчас он висит на этой цепи под кораблем, если вообще не сорвался. Придется спуститься под корабль, чтобы осмотреть конец цепи.");

	if (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_BEAST)
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_FEAR_00_05"); //Груз на цепи? Что это за груз такой? Бестия морская?

		TRIA_Next(Baron);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_FEAR_01_10"); //Даже не знаю, как тебе такое в голову пришло.

		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_FEAR_02_05"); //Когда видишь корабль, нанизанный на скалу - и не такое подумаешь.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_GREED_00_05"); //Груз на цепи? Что это за груз такой? Золотой якорь?

		TRIA_Next(Baron);
		TRIA_Wait();
		AI_LookAtNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_GREED_01_10"); //Даже не знаю, что на это отвечать.
	};

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_CARGO_NOW_BELOW_00_05"); //Если на цепи что-то и было, то это что-то теперь болтается под кораблем.
	AI_Output(self, other, "DIA_RIGGER_CHAIN_CARGO_NOW_BELOW_01_05"); //Если вообще не сорвалось в море.

	if winchTried
	{
		AI_Output(other, self, "DIA_BARON_CHAIN_NEED_DESCENT_01_15"); //Если ее заклинило, а мы надавим - цепь может оборваться.
	}
	else
	{
		AI_Output(other, self, "DIA_BARON_CHAIN_NEED_DESCENT_02_15"); //Нам не видно, как идет цепь. Если будем поднимать вслепую - груз может сорваться.
	};

	AI_Output(other, self, "DIA_BARON_CHAIN_NEED_DESCENT_03_15"); //Тут нужно больше времени, чтобы разобраться.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, other);
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_04_05"); //Тебе виднее, конечно.

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, other);
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_05_10"); //Нужно спускаться под корабль и смотреть на состояние цепи.
	AI_LogToDiary(TOPIC_CARGO, "Барон признал, что нужный ему груз висит на цепи. С палубы его не видно. Надо спуститься под корабль и посмотреть, уцелел ли он.");

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_06_05"); //Похоже, это единственный вариант узнать, что же там такое.

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_07_10"); //Без болтовни! Время идет. За дело.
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
	AI_Output(self, other, "DIA_RIGGER_CHAIN_STUCK_REPORT_01_05"); //Давай крутанем сильнее! Может, цепь проскочит.

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_STUCK_REPORT_02_10"); //Нет! Лебедку не трогать!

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
	AI_Output(hero, NULL, "DIA_BARON_CHAIN_BETTER_GO_DOWN_00_15"); //Лучше посмотрю, что там снизу!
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

	AI_Output(self, other, "DIA_BARON_CHAIN_ORDER_IGNORED_00_10"); //Ты решил меня проигнорировать?
	AI_Output(other, self, "DIA_BARON_CHAIN_ORDER_IGNORED_01_15"); //Поднимать груз вслепую небезопасно.
	AI_Output(self, other, "DIA_BARON_CHAIN_ORDER_IGNORED_02_10"); //Впрочем, решение и правда было поспешным.
	AI_Output(self, other, "DIA_BARON_CHAIN_ORDER_IGNORED_03_10"); //Пожалуй, я соглашусь.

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

	AI_Output(hero, null, "DIA_RIGGER_SHIP_DESCENT_CAVE_SLOPE_00_15"); //Подняться тут назад будет непросто.
	AI_LogToDiary(TOPIC_CARGO, "Я съехал вниз по мокрым пещерным камням. Обратно так просто не взобраться. Надеюсь, пещера и правда выведет меня с другой стороны.");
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
	AI_PointAt(self, "SHIP_DESCENT_CAVE_ENTRANCE");
	AI_Wait(self, 2);

	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_00_05"); //Пещера, кажется, ведет вниз...
	AI_StopPointAt(self);

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_GotoWP(self, "SHIP_DESCENT_CAVE_ENTRANCE");
	TRIA_Wait();
	AI_LookAtNpc(other, self);
	AI_Wait(self, 0.5);
	AI_TurnToNpc(self, Baron); // TRIA swap magic
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_01_10"); //Оттуда веет холодом. Значит, воздух проходит и там где-то есть второй выход.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_02_05"); //Я через пещеру ни за что не полезу первым!

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron); // TRIA swap magic
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_03_10"); //Давай, готовь тогда веревки. Здесь по скале спуститься можно?

	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_04_05"); //Спуститься можно. Но нужно время.

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_05_10"); //Время, время... Времени мало. Скоро и солнце зайдет.
	AI_TurnToNpc(self, hero);

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, other);
	TRIA_Wait();
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_06_05"); //Что скажешь? Проверишь пока, может, есть путь через пещеру?
	AI_Output(other, self, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_07_15"); //Ну, меня пещеры не пугают.

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, other);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_CAVE_PLAN_08_10"); //Тогда проверь, есть ли там спуск. Вдруг это будет проще.
	AI_StopLookAt(self);
	AI_TurnToNpc(self, Baron); // TRIA swap magic

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Baron);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_RIGGER_PLAN_00_05"); //А я тогда корабельные ванты использую для спуска. Думаю, получится сделать из них лестницу.
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_RIGGER_PLAN_01_05"); //В общем, я назад на корабль - и обратно.
	AI_StopLookAt(self);
	AI_LogToDiary(TOPIC_CARGO, "Канат попробует соорудить лестницу из корабельных вант, а я проверю путь через пещеру. Из нее тянет холодом, значит, где-то внизу может быть выход.");

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron); // TRIA swap magic
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_RIGGER_PLAN_02_10"); //Поторопись! Клянусь Инносом, если ты будешь шариться там, чтобы прикарманить что-то...

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Baron);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_RIGGER_PLAN_03_05"); //Да понял я, понял! Я ни о чем таком и не думал.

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
	description = "Каков план?";

};

func int DIA_Baron_CargoStatus_Condition()
{
	return MIS_Cargo_status == MIS_ACTIVE;
};

func void DIA_Baron_CargoStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	
	if (Cargo_CaveDescentPassed)
	{
		// TODO:
	} else if (Npc_KnowsInfo(hero, DIA_Rigger_ShipDescent))
	{
		AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_STATUS_ROPES_01_10"); //Пока он возится с веревками, проверь эту пещеру!
	} else if (Npc_KnowsInfo(hero, DIA_Baron_ChainOrderIgnored) || Npc_KnowsInfo(hero, DIA_Baron_ChainStuckReport)) {
		AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_STATUS_START_01_10"); //Ищем путь вниз, к цепи!
	} else if Npc_KnowsInfo(hero, DIA_Baron_ChainFirstLook) {
		AI_Output(self, other, "DIA_BARON_CHAIN_STATUS_B_00_10"); //Проверь лебедку.
	} else if Cargo_ShipDoorUnblocked {
		AI_Output(self, other, "DIA_BARON_SHIP_STATUS_B_02_10"); //На корму!
	} else if Npc_KnowsInfo(hero, DIA_Baron_ShipHarpiesDefeated) {
		AI_Output(self, other, "DIA_BARON_SHIP_STATUS_B_01_10"); //Нужно выбраться на палубу!
	} else {
		AI_Output(self, other, "DIA_BARON_SHIP_STATUS_B_00_10"); //Нужно перебить гарпий и попасть на корабль.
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
	description = "Ну что?";
};

func int DIA_Rigger_CargoStatus_Condition()
{
	return MIS_Cargo_status == MIS_ACTIVE;
};

func void DIA_Rigger_CargoStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //Ну что?
	
	if (Cargo_CaveDescentPassed)
	{
		// TODO:
	} else if (Npc_KnowsInfo(hero, DIA_Rigger_ShipDescent))
	{
		AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_STATUS_ROPES_00_05"); //Я займусь веревками, а ты попробуй через пещеру.
	} else if (Npc_KnowsInfo(hero, DIA_Baron_ChainOrderIgnored) || Npc_KnowsInfo(hero, DIA_Baron_ChainStuckReport)) {
		AI_Output(self, other, "DIA_RIGGER_SHIP_DESCENT_STATUS_START_00_05"); //Надо понять, как можно спуститься под корабль.
	} else if Npc_KnowsInfo(hero, DIA_Baron_ChainFirstLook) {
		AI_Output(self, other, "DIA_RIGGER_CHAIN_STATUS_R_00_05"); //Крутани лебедку.
	} else if Cargo_ShipDoorUnblocked {
		AI_Output(self, other, "DIA_RIGGER_SHIP_STATUS_R_02_05"); //Похоже, Барон знает, где именно тот груз.
	} else if Npc_KnowsInfo(hero, DIA_Baron_ShipHarpiesDefeated) {
		AI_Output(self, other, "DIA_RIGGER_SHIP_STATUS_R_01_05"); //Жив остался. Уже неплохо. Лезем дальше.
	} else {
		AI_Output(self, other, "DIA_RIGGER_SHIP_STATUS_R_00_05"); //Не хочется мне лезть к гарпиям. Но придется.
	};

};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Cargo()
{
	MIS_Cargo_status = MIS_INACTIVE;
	Cargo_WinchDeckReached = false;
	Cargo_WinchFirstlookCameraDone = false;
	Cargo_ShipDoorTried = false;
	Cargo_ShipDoorUnblocked = false;
	Cargo_ShipDoorReleased = false;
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
	Cargo_ShipDoorUnblocked = true;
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
	Cargo_ShipDoorUnblocked = true;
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
	Cargo_ShipDoorUnblocked = true;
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

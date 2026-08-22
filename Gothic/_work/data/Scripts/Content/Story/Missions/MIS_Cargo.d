var int Cargo_ShipDoorTried;
var int Cargo_ChainWinchTried;
var int Cargo_ChainTryIgnored;
var int Cargo_CaveDescentPassed;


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
	return  (Npc_GetDistToWP(Rigger, "SHIP_BLOCKED_DOOR_INSIDE_RIGGER") <= Dist_WaypointFar)
		&& (Npc_GetDistToWP(Baron, "SHIP_BLOCKED_DOOR_INSIDE_BARON") <= Dist_WaypointFar);

};

func void DIA_Baron_ShipHarpiesDefeated_Info()
{
	AI_TurnToNpc(Rigger, Baron);
	TRIA_Invite(Rigger);
	TRIA_Start();
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_00_10"); //Остальные твари решили не высовываться. Тем лучше для них.
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_01_10"); //Идем, нам нужно выбраться на корму.
	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_02_05"); //На корму? А груз не в трюме?
	TRIA_Next(Baron);
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_SHIP_HARPIES_DEFEATED_03_10"); //Вы все увидите.
	TRIA_Finish();
	AI_StopProcessInfos(self);
};


func int CARGO_SHIP_DOOR_USE_CONDITION()
{
	if !Npc_IsPlayer(self)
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

func void MIS_Cargo_ShipDoorTried()
{
	Cargo_ShipDoorTried = true;
};	

func void Cargo_RiggerClimbOutDone()
{
	LogOnscreen("Cargo_RiggerClimbOutDone");
	
	Npc_ClearAIQueue(Rigger);
	Npc_ExchangeRoutine(Rigger, "reach_ship_winch");
	AI_ContinueRoutine(Rigger);
	
	Npc_ClearAIQueue(Baron);
	Npc_ExchangeRoutine(Baron, "reach_ship_winch");
	AI_ContinueRoutine(Baron);
};

func void ZS_Cargo_RiggerClimbOut()
{
	C_ZSInit();
	Npc_PercDisable(self, PERC_ASSESSTALK);
	AI_SetWalkmode(self, NPC_RUN);
	AI_GotoWP(self, "SHIP_BLOCKED_DOOR_CLIMB");
	AI_GotoWP(self, "SHIP_BLOCKED_DOOR_CLIMB_001");
	AI_GotoWP(self, "SHIP_BLOCKED_DOOR_CLIMB_002");
	AI_GotoWP(self, "SHIP_BLOCKED_DOOR_CLIMB_003");
	AI_GotoWP(self, "SHIP_BLOCKED_DOOR_CLIMB_004");
	AI_GotoWP(self, "SHIP_BLOCKED_DOOR_OUTSIDE_RIGGER");
	AI_Output(self, null, "DIA_RIGGER_SHIP_DOOR_UNBLOCKED_00_05"); //Балкой привалило.
	AI_Function_NS(self, Snd_Play3D, self, "PILLAR_CRASH");
	AI_Wait(self, 1);
	AI_AlignToWP(self);
	AI_UseMob(self, "DOOR", 1);
	AI_UseMob(self, "DOOR", -1);
	AI_WaitTillEnd(Baron, self);
	AI_Output(Baron, null, "DIA_RIGGER_SHIP_DOOR_UNBLOCKED_01_10"); //Вперёд, на корму.
	AI_WaitTillEnd(self, Baron);
	AI_Function(self, Cargo_RiggerClimbOutDone);
};

func void Cargo_StartRiggerClimbOut()
{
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

	AI_LookAtNpc(self, other);
	AI_Output(self, other, "DIA_RIGGER_SHIP_DOOR_BLOCKED_00_10"); //Нам нужно выбраться на палубу!
	AI_Output(other, self, "DIA_RIGGER_SHIP_DOOR_BLOCKED_01_15"); //Дверь заклинило.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger); // TRIA magic swap
	AI_Output(self, other, "DIA_RIGGER_SHIP_DOOR_BLOCKED_02_05"); //Я попробую залезть через пролом в потолке.
	AI_Output(self, other, "DIA_RIGGER_SHIP_DOOR_BLOCKED_03_05"); //Подождите пока. Я быстро.
	AI_StopLookAt(self);

	TRIA_Finish();
	AI_StopProcessInfos(self);

	AI_Function(hero, Cargo_StartRiggerClimbOut);
};

// ------------------ Ship chain -------------------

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
	if !Npc_KnowsInfo(hero, DIA_Baron_ShipDoorBlocked) { return false; };

	return  (Npc_GetDistToWP(hero, "SHIP_WINCH_HERO") <= Dist_WaypointFar)
		&& (Npc_GetDistToWP(Baron, "SHIP_WINCH_BARON") <= Dist_WaypointMid)
		&& (Npc_GetDistToWP(Rigger, "SHIP_WINCH_RIGGER") <= Dist_WaypointFar);
};

func void DIA_Baron_ChainFirstLook_Info()
{
	Wld_SendTrigger("CAM_SHIP_WINCH_FIRSTLOOK");
	AI_GotoWP(self, "SHIP_WINCH_BARON");
	AI_AlignToWP(self);
	AI_GotoWP(Rigger, "SHIP_WINCH_RIGGER");
	AI_AlignToWP(Rigger);
	AI_Wait(self, 1);
	AI_Output(self, other, "DIA_BARON_CHAIN_FIRST_LOOK_00_10"); //Боцман! Проверь лебедку. Это по твоей части.
	AI_Output(self, other, "DIA_BARON_CHAIN_FIRST_LOOK_01_10"); //Сможешь поднять груз?
	AI_Output(other, self, "DIA_BARON_CHAIN_FIRST_LOOK_02_15"); //Посмотрю, выйдет ли.
	AI_StopProcessInfos(self);
};	

func void MIS_Cargo_SetChainWinchTried()
{
	Cargo_ChainWinchTried = true;
};

func int CARGO_SHIP_WINCH_USE_CONDITION()
{
	if !Npc_IsPlayer(self)
	{
		return true;
	};

	if (MIS_Cargo_status != MIS_ACTIVE)
	{
		return false;
	};

	if !Cargo_ChainWinchTried
	{
		AI_Output(hero, NULL, "DIA_RIGGER_CHAIN_STUCK_REPORT_00_15"); //Заклинило.
		AI_Wait(hero, 0.5);
		AI_Function(hero, MIS_Cargo_SetChainWinchTried);
	};

	return false;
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
	AI_Output(self, other, "DIA_BARON_CHAIN_NEED_DESCENT_00_10"); //На удачу тут полагаться не стоит.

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

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_00_05"); //Так а что там на цепи?

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_01_10"); //Там - тот груз, ради которого мы здесь.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_02_05"); //Груз на цепи? Что это за груз такой? Золотой якорь?

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_03_10"); //Даже не знаю, что на это отвечать.

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_04_05"); //Если на цепи что-то и было, то это что-то теперь болтается под кораблем.
	AI_Output(self, other, "DIA_RIGGER_CHAIN_WHAT_IS_CARGO_05_05"); //Если вообще не сорвалось в море.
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
		&& (Npc_GetDistToNpc(Rigger, Baron) <= Dist_WaypointFar);
};

func void DIA_Baron_ChainStuckReport_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();


	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_CHAIN_STUCK_REPORT_01_05"); //Давай крутанем сильнее! Может, цепь проскочит.

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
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
	return (MIS_Cargo_status == MIS_ACTIVE)
		&& Cargo_ChainTryIgnored
		&& (Npc_GetDistToNpc(Rigger, Baron) <= Dist_WaypointFar);
};

func void DIA_Baron_ChainOrderIgnored_Info()
{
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


func void TRIGGER_SHIP_DESCENT_CAVE_CLIFF()
{
	if Cargo_CaveDescentPassed
	{
		LogOnscreen("TRIGGER_SHIP_DESCENT_CAVE_CLIFF: Already passed, ignore");
		return;
	};

	LogOnscreen("TRIGGER_SHIP_DESCENT_CAVE_CLIFF: Passed!");
	Cargo_CaveDescentPassed = true;

	Npc_ExchangeRoutine(Baron, "ship_grotto");
	Npc_ExchangeRoutine(Rigger, "ship_grotto");
	Npc_ClearAIQueue(Baron);
	Npc_ClearAIQueue(Rigger);
	AI_Teleport(Baron, "SHIP_GROTTO_BARON");
	AI_Teleport(Rigger, "SHIP_GROTTO_RIGGER");
};



// ------------------ Debug -------------------

func void MIS_Debug_Clear_Cargo()
{
	MIS_Cargo_status = MIS_INACTIVE;
	Cargo_ShipDoorTried = false;
	Cargo_ChainWinchTried = false;
	Cargo_ChainTryIgnored = false;
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorBlocked, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainFirstLook, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainStuckReport, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainOrderIgnored, false);
};

func void MIS_Debug_Enter_CargoShipDoor()
{
	MIS_Debug_PrepareActors();
	MIS_Debug_Clear_Cargo();
	Kapitel = 3;
	MIS_Cargo_status = MIS_ACTIVE;
	B_KillNpc(Harpie_Ship_1);
	B_KillNpc(Harpie_Ship_2);
	B_KillNpc(Harpie_Ship_3);
	B_KillNpc(Harpie_Ship_4);
	B_KillNpc(Harpie_Ship_5);
	B_KillNpc(Harpie_Ship_6);
	B_KillNpc(Harpie_Ship_7);
	Npc_ExchangeRoutine(Baron, "cargo_blocked_door_follow_hero");
	Npc_ExchangeRoutine(Rigger, "cargo_blocked_door_follow_hero");
	SetWorldTimeFrozen(19, 00);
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
	Cargo_ShipDoorTried = TRUE;
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipHarpiesDefeated, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorBlocked, TRUE);
	Npc_ExchangeRoutine(Baron, "reach_ship_winch");
	Npc_ExchangeRoutine(Rigger, "reach_ship_winch");
	SetWorldTimeFrozen(19, 00);
	AI_Teleport(hero, "SHIP_WINCH_HERO");
	AI_Teleport(Baron, "SHIP_WINCH_BARON");
	AI_Teleport(Rigger, "SHIP_WINCH_RIGGER");
};

func void MIS_Debug_Finish_Cargo()
{
	MIS_Cargo_status = MIS_COMPLETED;
	Cargo_ShipDoorTried = true;
	Cargo_ChainWinchTried = true;
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorBlocked, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainFirstLook, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_ChainStuckReport, true);
	Npc_ExchangeRoutine(Rigger, "reach_ship_winch");
};

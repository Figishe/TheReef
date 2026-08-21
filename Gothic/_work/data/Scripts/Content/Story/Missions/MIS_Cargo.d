var int Cargo_ShipDoorTried;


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

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Cargo()
{
	MIS_Cargo_status = MIS_INACTIVE;
	Cargo_ShipDoorTried = FALSE;
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorBlocked, FALSE);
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

func void MIS_Debug_Finish_Cargo()
{
	MIS_Cargo_status = MIS_COMPLETED;
	Cargo_ShipDoorTried = TRUE;
	MIS_Debug_SetKnowsInfo(DIA_Baron_ShipDoorBlocked, TRUE);
	Npc_ExchangeRoutine(Rigger, "reach_ship_winch");
};

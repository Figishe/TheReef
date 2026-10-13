//////////////////////////////////////////////////////////////////////////
//  ZS_RiggerInspectRock
//  ====================
//
//  Rigger walks between nearby INSPECT_ROCK freepoints, inspects the
//  ascent route, and occasionally comments aloud.
//////////////////////////////////////////////////////////////////////////

const int RIGGER_INSPECT_ROCK_RADIUS = 3000;
const int RIGGER_INSPECT_ROCK_WP_REACHED_DISTANCE = 150;

var int RiggerInspectRockNextFP;
var int RiggerInspectRockReachedWP;

func string ZS_RiggerInspectRock_SelectFP()
{
	if      (RiggerInspectRockNextFP == 1) { return "FP_INSPECT_ROCK_01"; }
	else if (RiggerInspectRockNextFP == 2) { return "FP_INSPECT_ROCK_02"; }
	else if (RiggerInspectRockNextFP == 3) { return "FP_INSPECT_ROCK_03"; }
	else if (RiggerInspectRockNextFP == 4) { return "FP_INSPECT_ROCK_04"; }
	else if (RiggerInspectRockNextFP == 5) { return "FP_INSPECT_ROCK_05"; }
	else if (RiggerInspectRockNextFP == 6) { return "FP_INSPECT_ROCK_06"; }
	else if (RiggerInspectRockNextFP == 7) { return "FP_INSPECT_ROCK_07"; }
	else                                  { return "FP_INSPECT_ROCK_08"; };
};

func void ZS_RiggerInspectRock_AdvanceFP()
{
	RiggerInspectRockNextFP = RiggerInspectRockNextFP + 1;

	if (RiggerInspectRockNextFP > 8)
	{
		RiggerInspectRockNextFP = 1;
	};
};

func string ZS_RiggerInspectRock_SelectPhrase()
{
	var int choice;
	choice = Hlp_Random(9);

	if      (choice == 0) { return "$RiggerInspectRock01"; }
	else if (choice == 1) { return "$RiggerInspectRock02"; }
	else if (choice == 2) { return "$RiggerInspectRock03"; }
	else if (choice == 3) { return "$RiggerInspectRock04"; }
	else if (choice == 4) { return "$RiggerInspectRock05"; }
	else if (choice == 5) { return "$RiggerInspectRock06"; }
	else if (choice == 6) { return "$RiggerInspectRock07"; }
	else if (choice == 7) { return "$RiggerInspectRock08"; }
	else                   { return "$RiggerInspectRock09"; };
};

func void ZS_RiggerInspectRock()
{
	PrintDebugNpc(PD_TA_FRAME, "ZS_RiggerInspectRock");

	B_SetPerception(self);
	AI_SetWalkmode(self, NPC_WALK);
	RiggerInspectRockNextFP = Hlp_Random(8) + 1;

	if (!RiggerInspectRockReachedWP)
	{
		AI_GotoWP(self, self.wp);
	};

	Npc_SetStateTime(self, 0);
};

func int ZS_RiggerInspectRock_Loop()
{
	PrintDebugNpc(PD_TA_LOOP, "ZS_RiggerInspectRock_Loop");

	var string nextFP;

	if B_CheckForImportantInfoNear(self, hero)
	{
		return LOOP_CONTINUE;
	};

	if (!RiggerInspectRockReachedWP)
	{
		if (Npc_GetDistToWP(self, self.wp) > RIGGER_INSPECT_ROCK_WP_REACHED_DISTANCE)
		{
			AI_SetWalkmode(self, NPC_WALK);
			AI_GotoWP(self, self.wp);
			AI_Wait(self, 1);
			return LOOP_CONTINUE;
		};

		RiggerInspectRockReachedWP = TRUE;
		Npc_SetStateTime(self, 0);
		AI_Wait(self, 1);
		return LOOP_CONTINUE;
	};

	if (Npc_GetDistToWP(self, self.wp) > RIGGER_INSPECT_ROCK_RADIUS)
	{
		RiggerInspectRockReachedWP = FALSE;
		AI_StopLookAt(self);
		AI_SetWalkmode(self, NPC_WALK);
		AI_GotoWP(self, self.wp);
		Npc_SetStateTime(self, 0);
		AI_Wait(self, 1);
		return LOOP_CONTINUE;
	};

	if (Npc_GetStateTime(self) < 6)
	{
		AI_Wait(self, 1);
		return LOOP_CONTINUE;
	};

	nextFP = ZS_RiggerInspectRock_SelectFP();
	ZS_RiggerInspectRock_AdvanceFP();

	if (Wld_IsNextFPAvailable(self, nextFP))
	{
		AI_SetWalkmode(self, NPC_WALK);
		AI_GotoNextFP(self, nextFP);
	};

	if (Hlp_Random(2) == 0)
	{
		AI_QueuedLookAt(self, "REEF_LEVEL1_RIGGER");
		B_Say(self, NULL, ZS_RiggerInspectRock_SelectPhrase());
		AI_Wait(self, 3);
		AI_StopLookAt(self);
	}
	else
	{
		AI_PlayAni(self, "R_SCRATCHHEAD");
		B_Say(self, NULL, ZS_RiggerInspectRock_SelectPhrase());
	};

	Npc_SetStateTime(self, 0);
	AI_Wait(self, 2);
	return LOOP_CONTINUE;
};

func void ZS_RiggerInspectRock_End()
{
	PrintDebugNpc(PD_TA_FRAME, "ZS_RiggerInspectRock_End");
	AI_StopLookAt(self);
};

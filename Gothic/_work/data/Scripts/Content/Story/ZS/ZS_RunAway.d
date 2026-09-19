
func void ZS_RunAway ()
{	
	PrintDebugNpc		(PD_ZS_FRAME, "ZS_RunAway" );			
	PrintGlobals		(PD_ZS_CHECK);

	Npc_PercEnable  	(self, 	PERC_ASSESSMAGIC		,	B_AssessMagic			);			
	C_ZSInit			();

	Mdl_ApplyOverlayMds	(self,	"HUMANS_FLEE.MDS");

    AI_StandUp		(self);				
    AI_SetWalkmode 	(self,	NPC_RUN);
	AI_GotoWP		(self, self.wp);
};

func int ZS_RunAway_Loop ()
{
    if (Npc_IsPlayer(other))
	{
		Npc_SetTempAttitude (self,	ATT_HOSTILE);
	};

	return LOOP_CONTINUE;
};

func void ZS_RunAway_End ()
{
};


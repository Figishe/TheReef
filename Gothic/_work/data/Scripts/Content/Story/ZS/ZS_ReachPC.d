//////////////////////////////////////////////////////////////////////////
//  ZS_ReachPC
//  ==========
//  The NPC stays at the assigned waypoint unless an important info is
//  available. In that case the NPC runs to the player and starts it.
//////////////////////////////////////////////////////////////////////////
func void ZS_ReachPC()
{
    PrintDebugNpc(PD_TA_FRAME, "ZS_ReachPC");

    C_ZSInit();
    ObservingPerception();

    self.senses = SENSE_SEE | SENSE_HEAR | SENSE_SMELL;
};

func int ZS_ReachPC_Loop()
{
    PrintDebugNpc(PD_TA_LOOP, "ZS_ReachPC_Loop");

    if Npc_CheckInfo(self, 1)
    {
        if (Npc_GetDistToNpc(self, hero) > PERC_DIST_DIALOG)
        || !Npc_CanSeeNpc(self, hero)
        {
            AI_SetWalkmode(self, NPC_RUN);
            AI_GotoNpc(self, hero);
        }
        else
        {
            B_CheckForImportantInfo(self, hero);
        };
    }
    else if Npc_GetDistToWP(self, self.wp) > PERC_DIST_DIALOG
    {
        AI_SetWalkmode(self, NPC_WALK);
        AI_GotoWP(self, self.wp);
    }
    else
    {
        AI_AlignToWP(self);
    };

    AI_Wait(self, 1);
    return LOOP_CONTINUE;
};

func void ZS_ReachPC_End()
{
    PrintDebugNpc(PD_TA_FRAME, "ZS_ReachPC_End");

    self.senses = hero.senses;
};

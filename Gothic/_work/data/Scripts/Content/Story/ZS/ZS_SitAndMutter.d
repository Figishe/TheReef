//////////////////////////////////////////////////////////////////////////
//  ZS_SitAndMutter
//  =================
//
//  The NPC sits on a nearby bench and occasionally mutters SVM lines.
//////////////////////////////////////////////////////////////////////////

var int WindCatcherHeardMutter;

func void WindCatcher_OnMutterHeard(var C_NPC speaker)
{
	if (WindCatcherHeardMutter)
	{
		return;
	};

	if (Npc_GetDistToNpc(speaker, hero) > Dist_WaypointMid)
	{
		return;
	};

	WindCatcherHeardMutter = TRUE;
};

func void ZS_SitAndMutter()
{
    PrintDebugNpc(PD_TA_FRAME, "ZS_SitAndMutter");

    B_SetPerception(self);

    if (Npc_GetDistToWP(self, self.wp) > PERC_DIST_FLEE)
    {
        PrintDebugNpc(PD_TA_CHECK, "...zu weit weg vom TA-Startpunkt!");
        AI_StandUp(self);
        AI_SetWalkmode(self, NPC_WALK);
        AI_GotoWP(self, self.wp);
    };
};

func int ZS_SitAndMutter_Loop()
{
    PrintDebugNpc(PD_TA_LOOP, "ZS_SitAndMutter_Loop");

    if (!C_BodyStateContains(self, BS_SIT))
    {
        if (Wld_IsMobAvailable(self, "BENCH"))
        {
            PrintDebugNpc(PD_TA_CHECK, "...Bank gefunden!");
            AI_UseMob(self, "BENCH", 1);
            self.aivar[AIV_HangAroundStatus] = 2;
        }
        else
        {
            PrintDebugNpc(PD_TA_CHECK, "...keine Bank gefunden!");
            AI_StartState(self, ZS_StandAround, 1, "");
            return LOOP_CONTINUE;
        };
    }
    else if (Npc_GetStateTime(self) >= 8)
    {
        var int mutter;
        mutter = Hlp_Random(100);

        if (mutter < 10)
        {
            B_Say(self, NULL, "$HermitMutterWings01");
            WindCatcher_OnMutterHeard(self);
            Npc_SetStateTime(self, 0);
        }
        else if (mutter < 20)
        {
            B_Say(self, NULL, "$HermitMutterWings02");
            WindCatcher_OnMutterHeard(self);
            Npc_SetStateTime(self, 0);
        }
        else if (mutter < 30)
        {
            B_Say(self, NULL, "$HermitMutterWings03");
            WindCatcher_OnMutterHeard(self);
            Npc_SetStateTime(self, 0);
        };
    };

    AI_Wait(self, 1);
    return LOOP_CONTINUE;
};

func void ZS_SitAndMutter_End()
{
    PrintDebugNpc(PD_TA_FRAME, "ZS_SitAndMutter_End");

    if (self.aivar[AIV_HangAroundStatus] == 2)
    {
        AI_UseMob(self, "BENCH", -1);
        self.aivar[AIV_HangAroundStatus] = 0;
    };
};

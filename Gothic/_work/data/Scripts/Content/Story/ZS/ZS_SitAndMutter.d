//////////////////////////////////////////////////////////////////////////
//  ZS_SitAndMutter
//  =================
//
//  The NPC sits on a nearby bench and occasionally mutters SVM lines.
//////////////////////////////////////////////////////////////////////////

func string ZS_Mutter_SelectPhrase(var int theme, var int rnd100)
{
    if (theme == MUTTER_WINGS)
    {
        if      (rnd100 < 33)   { return "$HermitMutterWings01"; }
        else if (rnd100 < 66)   { return "$HermitMutterWings02"; }
        else                    { return "$HermitMutterWings03"; };
    }
    else if (theme == MUTTER_SHIPWRECK)
    {
        if      (rnd100 < 20)   { return "$HermitMutterShipwreck01"; }
        else if (rnd100 < 40)   { return "$HermitMutterShipwreck02"; }
        else if (rnd100 < 60)   { return "$HermitMutterShipwreck03"; }
        else if (rnd100 < 80)   { return "$HermitMutterShipwreck04"; }
        else                    { return "$HermitMutterShipwreck05"; };
    }
    else if (theme == MUTTER_FOLIANT)
    {
        if      (rnd100 < 12)   { return "$HermitMutterFoliant01"; }
        else if (rnd100 < 24)   { return "$HermitMutterFoliant02"; }
        else if (rnd100 < 36)   { return "$HermitMutterFoliant03"; }
        else if (rnd100 < 48)   { return "$HermitMutterFoliant04"; }
        else if (rnd100 < 60)   { return "$HermitMutterFoliant05"; }
        else if (rnd100 < 72)   { return "$HermitMutterFoliant06"; }
        else if (rnd100 < 84)   { return "$HermitMutterFoliant07"; }
        else                    { return "$HermitMutterFoliant08"; };
    }
    else if (theme == MUTTER_HERBS_STOLEN)
    {
        if      (rnd100 < 12)   { return "$HermitMutterWings01"; }
        else if (rnd100 < 24)   { return "$HermitMutterWings02"; }
        else if (rnd100 < 36)   { return "$HermitMutterWings03"; }
        else if (rnd100 < 48)   { return "$HermitMutterHerbs01"; }
        else if (rnd100 < 60)   { return "$HermitMutterHerbs02"; }
        else if (rnd100 < 72)   { return "$HermitMutterHerbs03"; }
        else if (rnd100 < 84)   { return "$HermitMutterHerbs04"; }
        else                    { return "$HermitMutterHerbs05"; };
    };

    return "$HermitMutterShipwreck05"; // failsafe
};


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
            AI_UseMob(self, "BENCH", 1);
            self.aivar[AIV_HangAroundStatus] = 2;
        }
        else
        {
            AI_StartState(self, ZS_StandAround, 1, "");
            return LOOP_CONTINUE;
        };
    }
    else if (Npc_GetStateTime(self) >= 4 + Hlp_Random(5))
    {
        var int rnd;
        rnd = Hlp_Random(100);

        var string phrase;
        phrase = ZS_Mutter_SelectPhrase(HermitMutterTheme, rnd);

        B_Say(self, NULL, phrase);
        if STR_IndexOf(phrase, "Wings") > 0
        {
            WindCatcher_OnMutterHeard(self);
        };
        
        Npc_SetStateTime(self, 0);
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

//////////////////////////////////////////////////////////////////////////
//  ZS_SitAndMutter
//  =================
//
//  The NPC sits on a nearby bench and occasionally mutters SVM lines.
//////////////////////////////////////////////////////////////////////////

func string ZS_Mutter_SelectPhrase(var int theme)
{
    var int rnd10;
    rnd10 = Hlp_Random(10);

    var int needsWings;
    needsWings = (MIS_WindCatcher_status != MIS_COMPLETED)
        && !Npc_KnowsInfo(hero, DIA_Hermit_WindcatcherDeliverWings);

    if (needsWings && (theme == MUTTER_WINGS))
    {
        if      (rnd10 == 0) { return "$HermitMutterWings01"; }
        else if (rnd10 == 1) { return "$HermitMutterWings02"; }
        else if (rnd10 == 2) { return "$HermitMutterWings03"; }
        else if (rnd10 == 3) { return "$HermitMutterWings01"; }
        else if (rnd10 == 4) { return "$HermitMutterWings02"; }
        else if (rnd10 == 5) { return "$HermitMutterWings03"; }
        else if (rnd10 == 6) { return "$HermitMutterWings01"; }
        else if (rnd10 == 7) { return "$HermitMutterWings02"; }
        else if (rnd10 == 8) { return "$HermitMutterWings03"; }
        else                 { return "$HermitMutterWings01"; };
    };

    if (needsWings)
    {
        if      (rnd10 == 5) { return "$HermitMutterWings01"; }
        else if (rnd10 == 6) { return "$HermitMutterWings02"; }
        else if (rnd10 == 7) { return "$HermitMutterWings03"; }
        else if (rnd10 == 8) { return "$HermitMutterWings01"; }
        else if (rnd10 == 9) { return "$HermitMutterWings02"; };
    };

    if (theme == MUTTER_FOLIANT)
    {
        if      (rnd10 == 0) { return "$HermitMutterFoliant01"; }
        else if (rnd10 == 1) { return "$HermitMutterFoliant02"; }
        else if (rnd10 == 2) { return "$HermitMutterFoliant03"; }
        else if (rnd10 == 3) { return "$HermitMutterFoliant04"; }
        else if (rnd10 == 4) { return "$HermitMutterFoliant05"; }
        else if (rnd10 == 5) { return "$HermitMutterFoliant06"; }
        else if (rnd10 == 6) { return "$HermitMutterFoliant07"; }
        else if (rnd10 == 7) { return "$HermitMutterFoliant08"; }
        else if (rnd10 == 8) { return "$HermitMutterFoliant07"; }
        else                 { return "$HermitMutterFoliant08"; };
    }
    else if (theme == MUTTER_HERBS_STOLEN)
    {
        if      (rnd10 == 0) { return "$HermitMutterHerbs01"; }
        else if (rnd10 == 1) { return "$HermitMutterHerbs02"; }
        else if (rnd10 == 2) { return "$HermitMutterHerbs03"; }
        else if (rnd10 == 3) { return "$HermitMutterHerbs04"; }
        else if (rnd10 == 4) { return "$HermitMutterHerbs05"; }
        else if (rnd10 == 5) { return "$HermitMutterHerbs01"; }
        else if (rnd10 == 6) { return "$HermitMutterHerbs02"; }
        else if (rnd10 == 7) { return "$HermitMutterHerbs03"; }
        else if (rnd10 == 8) { return "$HermitMutterHerbs04"; }
        else                 { return "$HermitMutterHerbs05"; };
    }
    else
    {
        if      (rnd10 == 0) { return "$HermitMutterShipwreck01"; }
        else if (rnd10 == 1) { return "$HermitMutterShipwreck02"; }
        else if (rnd10 == 2) { return "$HermitMutterShipwreck03"; }
        else if (rnd10 == 3) { return "$HermitMutterShipwreck04"; }
        else if (rnd10 == 4) { return "$HermitMutterShipwreck05"; }
        else if (rnd10 == 5) { return "$HermitMutterShipwreck01"; }
        else if (rnd10 == 6) { return "$HermitMutterShipwreck02"; }
        else if (rnd10 == 7) { return "$HermitMutterShipwreck03"; }
        else if (rnd10 == 8) { return "$HermitMutterShipwreck04"; }
        else                 { return "$HermitMutterShipwreck05"; };
    };
};


func void WindCatcher_OnMutterHeard(var C_NPC speaker)
{
	if (WindCatcherHeardMutter)
	{
		return;
	};

	if (Npc_GetDistToNpc(speaker, hero) > Dist_WaypointFar)
	{
		return;
	};

	WindCatcherHeardMutter = TRUE;
    MIS_WindCatcher_status = MIS_ACTIVE;
    Log_CreateTopic(TOPIC_WINGS, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_WINGS, LOG_RUNNING);
    Log_AddEntry(TOPIC_WINGS, "Pustelnik mamrocze coœ o jakichœ skrzyd³ach. Zupe³nie postrada³ rozum. Co on chce powiedzieæ?");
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
        var string phrase;
        phrase = ZS_Mutter_SelectPhrase(HermitMutterTheme);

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

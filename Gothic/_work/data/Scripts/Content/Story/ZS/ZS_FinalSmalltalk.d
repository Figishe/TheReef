// Final grotto variant of ZS_Smalltalk; moral state selects the line pool.
func void ZS_FinalSmalltalk()
{
    B_SetPerception(self);
    AI_SetWalkmode(self, NPC_WALK);
    if (!Npc_IsOnFP(self, "SMALLTALK"))
    {
        AI_GotoWP(self, self.wp);
    };
    AI_GotoFP(self, "SMALLTALK");
    AI_AlignToFP(self);
};

func void ZS_FinalSmalltalk_Loop()
{
    if B_CheckForImportantInfoNear(self, hero)
    {
        return;
    };

    Npc_PerceiveAll(self);
    var int partner;
    if (Hlp_GetInstanceID(self) == Hlp_GetInstanceID(Rigger))
    {
        partner = Hlp_GetInstanceID(Baron);
    }
    else
    {
        partner = Hlp_GetInstanceID(Rigger);
    };

    // Resolve other before evaluating the distance expression.
    var int partnerFound;
    partnerFound = Wld_DetectNpc(self, partner, ZS_FinalSmalltalk, -1);
    if (partnerFound
        && (Npc_GetDistToNpc(self, other) < HAI_DIST_SMALLTALK))
    {
        AI_TurnToNpc(self, other);
        var int talktime;
        talktime = Hlp_Random(200);
        if RiggerMoral_IsScared()
        {
            if (talktime < 20)
            {
                B_Say(self, NULL, "$FinalSmalltalkFear01");
            }
            else if (talktime < 40)
            {
                B_Say(self, NULL, "$FinalSmalltalkFear02");
            }
            else if (talktime < 60)
            {
                B_Say(self, NULL, "$FinalSmalltalkFear03");
            }
            else if (talktime < 80)
            {
                B_Say(self, NULL, "$FinalSmalltalkFear04");
            }
            else if (talktime < 100)
            {
                B_Say(self, NULL, "$FinalSmalltalkFear05");
            }
            else if (talktime < 120)
            {
                B_Say(self, NULL, "$FinalSmalltalkFear06");
            };
        }
        else if RiggerMoral_IsGreedy()
        {
            if (talktime < 20)
            {
                B_Say(self, NULL, "$FinalSmalltalkGreed01");
            }
            else if (talktime < 40)
            {
                B_Say(self, NULL, "$FinalSmalltalkGreed02");
            }
            else if (talktime < 60)
            {
                B_Say(self, NULL, "$FinalSmalltalkGreed03");
            }
            else if (talktime < 80)
            {
                B_Say(self, NULL, "$FinalSmalltalkGreed04");
            }
            else if (talktime < 100)
            {
                B_Say(self, NULL, "$FinalSmalltalkGreed05");
            }
            else if (talktime < 120)
            {
                B_Say(self, NULL, "$FinalSmalltalkGreed06");
            };
        }
        else
        {
            if (talktime < 20)
            {
                B_Say(self, NULL, "$SMALLTALK01");
            }
            else if (talktime < 40)
            {
                B_Say(self, NULL, "$SMALLTALK02");
            }
            else if (talktime < 60)
            {
                B_Say(self, NULL, "$SMALLTALK03");
            }
            else if (talktime < 80)
            {
                B_Say(self, NULL, "$SMALLTALK04");
            }
            else if (talktime < 100)
            {
                B_Say(self, NULL, "$SMALLTALK05");
            }
            else if (talktime < 120)
            {
                B_Say(self, NULL, "$SMALLTALK06");
            };
        };

        AI_Wait(self, 3);
        Npc_SetStateTime(self, 0);
    }
    else if (Npc_GetStateTime(self) >= 5)
    {
        AI_StartState(self, ZS_Stand, 1, "");
    };
    AI_Wait(self, 1);
};

func void ZS_FinalSmalltalk_End()
{
};

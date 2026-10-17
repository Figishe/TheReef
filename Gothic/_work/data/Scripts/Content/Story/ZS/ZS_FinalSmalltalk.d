// Shared line pair and speaker; advance only after speech and its pause finish.
var int ZS_FinalSmalltalk_Line;
var int ZS_FinalSmalltalk_BaronTurn;

func void ZS_FinalSmalltalk_Advance()
{
    if ZS_FinalSmalltalk_BaronTurn
    {
        ZS_FinalSmalltalk_BaronTurn = false;
        ZS_FinalSmalltalk_Line += 1;
        if (ZS_FinalSmalltalk_Line >= 6)
        {
            ZS_FinalSmalltalk_Line = 0;
        };
    }
    else
    {
        ZS_FinalSmalltalk_BaronTurn = true;
    };
};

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
    var int isRigger;
    isRigger = (Hlp_GetInstanceID(self) == Hlp_GetInstanceID(Rigger));
    if isRigger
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
        Npc_SetStateTime(self, 0);
        AI_TurnToNpc(self, other);
        if ((ZS_FinalSmalltalk_BaronTurn && isRigger)
            || (!ZS_FinalSmalltalk_BaronTurn && !isRigger))
        {
            AI_Wait(self, 1);
            return;
        };

        var int lineIndex;
        lineIndex = ZS_FinalSmalltalk_Line;
        if RiggerMoral_IsScared()
        {
            if (lineIndex == 0)
            {
                B_Say(self, other, "$FinalSmalltalkFear01");
            }
            else if (lineIndex == 1)
            {
                B_Say(self, other, "$FinalSmalltalkFear02");
            }
            else if (lineIndex == 2)
            {
                B_Say(self, other, "$FinalSmalltalkFear03");
            }
            else if (lineIndex == 3)
            {
                B_Say(self, other, "$FinalSmalltalkFear04");
            }
            else if (lineIndex == 4)
            {
                B_Say(self, other, "$FinalSmalltalkFear05");
            }
            else if (lineIndex == 5)
            {
                B_Say(self, other, "$FinalSmalltalkFear06");
            };
        }
        else if RiggerMoral_IsGreedy()
        {
            if (lineIndex == 0)
            {
                B_Say(self, other, "$FinalSmalltalkGreed01");
            }
            else if (lineIndex == 1)
            {
                B_Say(self, other, "$FinalSmalltalkGreed02");
            }
            else if (lineIndex == 2)
            {
                B_Say(self, other, "$FinalSmalltalkGreed03");
            }
            else if (lineIndex == 3)
            {
                B_Say(self, other, "$FinalSmalltalkGreed04");
            }
            else if (lineIndex == 4)
            {
                B_Say(self, other, "$FinalSmalltalkGreed05");
            }
            else if (lineIndex == 5)
            {
                B_Say(self, other, "$FinalSmalltalkGreed06");
            };
        }
        else
        {
            if (lineIndex == 0)
            {
                B_Say(self, other, "$SMALLTALK01");
            }
            else if (lineIndex == 1)
            {
                B_Say(self, other, "$SMALLTALK02");
            }
            else if (lineIndex == 2)
            {
                B_Say(self, other, "$SMALLTALK03");
            }
            else if (lineIndex == 3)
            {
                B_Say(self, other, "$SMALLTALK04");
            }
            else if (lineIndex == 4)
            {
                B_Say(self, other, "$SMALLTALK05");
            }
            else if (lineIndex == 5)
            {
                B_Say(self, other, "$SMALLTALK06");
            };
        };

        AI_Wait(self, 1);
        AI_Function(self, ZS_FinalSmalltalk_Advance);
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

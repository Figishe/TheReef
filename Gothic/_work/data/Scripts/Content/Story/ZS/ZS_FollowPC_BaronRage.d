const int BARON_RAGE_DIALOG_DIST = 1000;

func int B_FollowPC_BaronRage_CheckInfo()
{
    if (Npc_GetDistToNpc(self, hero) >= BARON_RAGE_DIALOG_DIST)
    || !Npc_CanSeeNpcFreeLOS(self, hero)
    || (!Npc_HasReadiedMeleeWeapon(self) && !Npc_HasReadiedRangedWeapon(self))
    {
        return false;
    };

    return B_CheckForImportantInfo(self, hero);
};

func void B_FollowPC_BaronRage_AssessSC()
{
    B_FollowPC_BaronRage_CheckInfo();
};

func void ZS_FollowPC_BaronRage()
{
    ZS_FollowPC();
    Npc_PercEnable(self, PERC_ASSESSPLAYER, B_FollowPC_BaronRage_AssessSC);
    if Npc_HasItems(self, ItRw_Crossbow_Baron) > 0
    {
        AI_ReadyRangedWeapon(self);
    }
    else
    {
        AI_ReadyMeleeWeapon(self);
    };
};

func int ZS_FollowPC_BaronRage_Loop()
{
    if B_FollowPC_BaronRage_CheckInfo()
    {
        return LOOP_CONTINUE;
    };

    return ZS_FollowPC_Loop();
};

func void ZS_FollowPC_BaronRage_End()
{
    ZS_FollowPC_End();
};

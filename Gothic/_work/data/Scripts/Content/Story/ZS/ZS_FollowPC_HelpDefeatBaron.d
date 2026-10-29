func void ZS_FollowPC_HelpDefeatBaron()
{
    ZS_FollowPC();
    Npc_PercDisable(self, PERC_ASSESSTALK);
    AI_Wait(self, 7);
};

func int ZS_FollowPC_HelpDefeatBaron_Loop()
{
    return ZS_FollowPC_Loop();
};

func void ZS_FollowPC_HelpDefeatBaron_End()
{
    ZS_FollowPC_End();
};

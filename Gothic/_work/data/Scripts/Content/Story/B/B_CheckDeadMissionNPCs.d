var int shadowbeastKilledNearBaron;

func void B_CheckDeadMissionNPCs (var C_NPC victim, var C_NPC killer)
{
    if Hlp_GetInstanceID(victim) == Hlp_GetInstanceID(Shadowbeast_Hunt)
    {
        if Npc_GetDistToNpc(victim, Baron) < 2500 || killer == Baron
        {
            shadowbeastKilledNearBaron = TRUE;
        };
    };
};


			
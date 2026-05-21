var int shadowbeastKilledNearBaron;

func void B_CheckDeadMissionNPCs (var C_NPC deadNpc)
{
    if Hlp_GetInstanceID(deadNpc) == Hlp_GetInstanceID(Shadowbeast_Hunt)
    {
        if Npc_GetDistToNpc(deadNpc, Baron) < 1500
        {
            shadowbeastKilledNearBaron = TRUE;
        };
    };
};


			
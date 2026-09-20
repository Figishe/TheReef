var int shadowbeastKilledNearBaron;
var int RivalsBaronKilledVagrant;

func void B_CheckDeadMissionNPCs (var C_NPC victim, var C_NPC killer)
{
	if ((Hlp_GetInstanceID(victim) == Hlp_GetInstanceID(VagrantLeader)
	 || Hlp_GetInstanceID(victim) == Hlp_GetInstanceID(VagrantArcher))
	&& (Hlp_GetInstanceID(killer) == Hlp_GetInstanceID(Baron)))
	{
		RivalsBaronKilledVagrant = true;
	};

    if Hlp_GetInstanceID(victim) == Hlp_GetInstanceID(Shadowbeast_Hunt)
    {
        if Npc_GetDistToNpc(victim, Baron) < 2500 || killer == Baron
        {
            shadowbeastKilledNearBaron = TRUE;
        };
    };
};


			
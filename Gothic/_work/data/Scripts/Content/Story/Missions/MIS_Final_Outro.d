func void MIS_Final_TransitionToOutro()
{
    Final_BaronKilledBeforeOutro = Npc_IsDead(Baron);
    AI_Teleport(hero, "REEFOUTRO");
};

func void MIS_Final_InitOutro()
{
	// every game load
	

	
};

func void MIS_Final_StartupOutro()
{
	// one time per story
	if Final_EggDecision == EGG_LOWERED
	{
		Wld_SendTrigger ("CHAIN_LOWER");
	} else if Final_EggDecision == EGG_DROPPED {
    	Wld_SendTrigger ("CHAIN_DROP");
	};

    if Final_BaronKilledBeforeOutro
    {
        Wld_InsertNpc(NPC_Rigger, "SHIP_GROTTO_RIGGER");
        Rigger = Hlp_GetNpc(NPC_Rigger);
        // Baron is feeding fish now
    } else {
        Wld_InsertNpc(NPC_Baron, "SHIP_GROTTO_BARON");
        Baron = Hlp_GetNpc(NPC_Baron);

        if RiggerMoral_IsGreedy() || RiggerMoral_IsScared() {
            Wld_InsertNpc(NPC_Rigger, "SHIP_GROTTO_RIGGER_DEAD");
            Rigger = Hlp_GetNpc(NPC_Rigger);
            Npc_ExchangeRoutine(Rigger, "ship_grotto_dead");
            AI_Teleport(Rigger, "SHIP_GROTTO_RIGGER_DEAD");
            B_KillNpc(Rigger);
        } else {
            Wld_InsertNpc(NPC_Rigger, "SHIP_GROTTO_RIGGER");
            Rigger = Hlp_GetNpc(NPC_Rigger);
        };
    };

};
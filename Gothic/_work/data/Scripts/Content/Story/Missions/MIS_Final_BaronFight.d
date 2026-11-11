func void MIS_Final_OutroBaronAttacksHero()
{
    LogMessage("MIS_Final_OutroBaronAttacksHero()");
    hero.guild = GIL_ORG;
    Npc_SetPermAttitude(Baron, ATT_HOSTILE);
    Npc_ClearAIQueue(Baron);
    Npc_SetTarget(Baron, hero);
    AI_StartState(Baron, ZS_Attack, 0, "");
};

func void MIS_Final_RiggerAttacksBaron()
{
    if !Hlp_IsValidNpc(Rigger) || !Hlp_IsValidNpc(Baron) { return; };
    if Npc_IsDead(Rigger) || Npc_IsDead(Baron) { return; };

    LogMessage("MIS_Final_RiggerAttacksBaron()");
    RiggerSelectiveDamage_Activate();
    Rigger.guild = GIL_ORG;
    Npc_PercDisable(Rigger, PERC_ASSESSPLAYER);
    Npc_ClearAIQueue(Rigger);
    Npc_SetTarget(Rigger, Baron);
    AI_StartState(Rigger, ZS_Attack, 0, "");

    // hero is guilty too, but no target should be forced
    hero.guild = GIL_ORG;
    Npc_SetPermAttitude(Baron, ATT_HOSTILE);
};

func void MIS_Final_MonitorBaronFight()
{
    if Final_LastCutsceneStarted || Final_BaronFightResolved { return; };
    if !Hlp_IsValidNpc(Baron) || Npc_IsDead(hero) { return; };

    // Check death before attitude: even a lethal first hit must finish the branch.
    if Npc_IsDead(Baron)
    {
        if Npc_IsDead(Rigger) && Final_RiggerDestiny == RIGGER_DESTINY_SURVIVED // survived till now
        {
            Final_RiggerDestiny = RIGGER_DESTINY_KILLED_IN_FIGHT;
        };
        
        Final_BaronFightResolved = true;
        FF_Remove(MIS_Final_MonitorBaronFight);
        if !Final_GrottoTrialogueFinished
        {
            Final_GrottoTrialogueFinished = true;
            RiggerMoral_FinalizeConfrontation();
        };
        if Hlp_IsValidNpc(Rigger) && !Npc_IsDead(Rigger)
        {
            RiggerSelectiveDamage_Deactivate();
            // Resume normal perceptions so Rigger can start the victory dialogue.
            Npc_ClearAIQueue(Rigger);
            Npc_SetPermAttitude(Rigger, ATT_FRIENDLY);
            AI_RemoveWeapon(Rigger);
            AI_StartState(Rigger, ZS_ReachPC, 1, "");
        }
        else if LoadedToReefOutro
        {
            AI_Wait(hero, 1);
            AI_Output(hero, null, "DIA_HERO_OUTRO_BARON_DEFEATED_00_15"); //Вот и все.
            AI_Wait(hero, 1);
            AI_Function(hero, MIS_Final_StartCutscene);
        };
        return;
    };

    if Npc_GetAttitude(Baron, hero) != ATT_HOSTILE { return; };
    if Hlp_IsValidNpc(Rigger) && !Npc_IsDead(Rigger)
        && !Npc_IsInState(Rigger, ZS_Attack)
    {
        MIS_Final_RiggerAttacksBaron();
    };
};

func int MIS_Final_IsBaronFightAllowed()
{
    LogMessage("MIS_Final_IsBaronFightAllowed ...");

    if !Hlp_IsValidNpc(Baron) { 
        LogMessage("FALSE, invalid NPC Baron");
        return false; 
    };

    if !Final_GrottoTrialogueStarted 
    { 
        LogMessage("FALSE, grotto tria was not yet started");
        return false; 
    };

    if Final_LastCutsceneStarted 
    { 
        LogMessage("FALSE, last cutscene is already started");
        return false; 
    };

    if Final_BaronFightResolved 
    { 
        LogMessage("FALSE, fight is already resolved");
        return false; 
    };

    LogMessage("TRUE, Baron fight allowed");
    return true;
};

func void MIS_Final_InitBaronFight()
{
    LogMessage("MIS_Final_InitBaronFight");
    Baron.flags = Baron.flags - (Baron.flags & NPC_FLAG_IMMORTAL);
    
    if Baron.npctype == NPCTYPE_FRIEND
    {
        LogMessage("Change Baron's npctype from NPCTYPE_FRIEND to NPCTYPE_MAIN (stop ignoring player damage)");
        Baron.npctype = NPCTYPE_MAIN;
    };
    
    if Npc_GetPermAttitude(Baron, hero) == ATT_FRIENDLY {
        LogMessage("Change Baron's ATT_FRIENDLY to ATT_NEUTRAL (stop ignoring player damage)");
        Npc_SetPermAttitude(Baron, ATT_NEUTRAL);
    };
    
    if !FF_Active(MIS_Final_MonitorBaronFight)
    {
        LogOnscreen("Monitor Baron fight...");
        FF_ApplyExt(MIS_Final_MonitorBaronFight, 500, -1);
    };
    
};

func void MIS_Final_OutroStartBaronFightWithRigger()
{
    MIS_Final_RiggerAttacksBaron();
};

func void MIS_Final_OutroStartBaronFightAlone()
{
    MIS_Final_OutroBaronAttacksHero();
};


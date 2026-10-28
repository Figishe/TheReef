func void MIS_Final_OutroBaronAttacksHero()
{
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

    RiggerSelectiveDamage_Activate();
    Rigger.guild = GIL_ORG;
    Npc_PercDisable(Rigger, PERC_ASSESSPLAYER);
    Npc_ClearAIQueue(Rigger);
    Npc_SetTarget(Rigger, Baron);
    AI_StartState(Rigger, ZS_Attack, 0, "");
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
        if Hlp_IsValidNpc(Rigger) && !Npc_IsDead(Rigger)
        {
            RiggerSelectiveDamage_Deactivate();
            // Resume normal perceptions; the important victory info owns the ending.
            Npc_ClearAIQueue(Rigger);
            Npc_SetPermAttitude(Rigger, ATT_FRIENDLY);
            AI_RemoveWeapon(Rigger);
            AI_StartState(Rigger, ZS_ReachPC, 1, "");
        }
        else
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

func void MIS_Final_InitBaronFight()
{
    if !Hlp_IsValidNpc(Baron) { return; };
    if !Npc_KnowsInfo(hero, DIA_Rigger_Egg) && !Final_GrottoTrialogueStarted { return; };
    Baron.flags = Baron.flags - (Baron.flags & NPC_FLAG_IMMORTAL);
    Baron.npctype = NPCTYPE_ROGUE;
    if Final_LastCutsceneStarted || Final_BaronFightResolved { return; };
    FF_ApplyOnceExt(MIS_Final_MonitorBaronFight, 250, -1);
};

func void MIS_Final_OutroStartBaronFightWithRigger()
{
    MIS_Final_RiggerAttacksBaron();
    MIS_Final_OutroBaronAttacksHero();
};

func void MIS_Final_OutroStartBaronFightAlone()
{
    MIS_Final_OutroBaronAttacksHero();
};


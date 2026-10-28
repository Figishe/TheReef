const int RIGGER_UNDYING_FATIGUE_HP_PERCENT = 50;
const int RIGGER_UNDYING_RECOVER_HP_PERCENT = 50;
const int RIGGER_UNDYING_UPDATE_DELAY_MS = 250;
const int RIGGER_UNDYING_SHOUT_COOLDOWN_TICKS = 60;
const int RIGGER_UNDYING_SHOUT_CHANCE_PERCENT = 10;

var int RiggerUndying_IsFatigued;
var int RiggerUndying_SavedStrength;
var int RiggerUndying_SavedOneHanded;
var int RiggerUndying_ShoutCooldownTicks;

func void RiggerUndying_ApplyFatigue()
{
    RiggerUndying_SavedStrength =
        Rigger.attribute[ATR_STRENGTH];
    RiggerUndying_SavedOneHanded =
        Npc_GetTalentSkill(Rigger, NPC_TALENT_1H);

    Rigger.attribute[ATR_STRENGTH] =
        RiggerUndying_SavedStrength / 2;

    if (Rigger.attribute[ATR_STRENGTH] < 1)
    {
        Rigger.attribute[ATR_STRENGTH] = 1;
    };

    Npc_SetTalentSkill(Rigger, NPC_TALENT_1H, 0);
    Mdl_RemoveOverlayMDS(Rigger, "HUMANS_1HST1.MDS");
    Mdl_RemoveOverlayMDS(Rigger, "HUMANS_1HST2.MDS");
    RiggerUndying_IsFatigued = TRUE;
};

func void RiggerUndying_RemoveFatigue()
{
    Rigger.attribute[ATR_STRENGTH] =
        RiggerUndying_SavedStrength;
    Npc_SetTalentSkill(
        Rigger,
        NPC_TALENT_1H,
        RiggerUndying_SavedOneHanded
    );

    Mdl_RemoveOverlayMDS(Rigger, "HUMANS_1HST1.MDS");
    Mdl_RemoveOverlayMDS(Rigger, "HUMANS_1HST2.MDS");

    if (RiggerUndying_SavedOneHanded == 1)
    {
        Mdl_ApplyOverlayMds(Rigger, "HUMANS_1HST1.MDS");
    }
    else if (RiggerUndying_SavedOneHanded >= 2)
    {
        Mdl_ApplyOverlayMds(Rigger, "HUMANS_1HST2.MDS");
    };

    RiggerUndying_IsFatigued = FALSE;
};

func void RiggerUndying_PlayLowHpShout()
{
    var int shout;
    shout = Hlp_Random(5);

    if (shout == 0)
    {
        AI_OutputSVM_Overlay(
            Rigger,
            NULL,
            "$RiggerCombatLowHp01"
        );
    }
    else if (shout == 1)
    {
        AI_OutputSVM_Overlay(
            Rigger,
            NULL,
            "$RiggerCombatLowHp02"
        );
    }
    else if (shout == 2)
    {
        AI_OutputSVM_Overlay(
            Rigger,
            NULL,
            "$RiggerCombatLowHp03"
        );
    }
    else if (shout == 3)
    {
        AI_OutputSVM_Overlay(
            Rigger,
            NULL,
            "$RiggerCombatLowHp04"
        );
    }
    else
    {
        AI_OutputSVM_Overlay(
            Rigger,
            NULL,
            "$RiggerCombatLowHp05"
        );
    };

    RiggerUndying_ShoutCooldownTicks =
        RIGGER_UNDYING_SHOUT_COOLDOWN_TICKS;
};

func void RiggerUndying_UpdateLowHpShout()
{
    if (!Npc_IsInState(Rigger, ZS_Attack))
    {
        RiggerUndying_ShoutCooldownTicks = 0;
        return;
    };

    if ((Rigger.attribute[ATR_HITPOINTS] * 100)
        > (Rigger.attribute[ATR_HITPOINTS_MAX]
            * RIGGER_UNDYING_FATIGUE_HP_PERCENT))
    {
        RiggerUndying_ShoutCooldownTicks = 0;
        return;
    };

    if (RiggerUndying_ShoutCooldownTicks > 0)
    {
        RiggerUndying_ShoutCooldownTicks -= 1;
        return;
    };

    if (Hlp_Random(100)
        < RIGGER_UNDYING_SHOUT_CHANCE_PERCENT)
    {
        RiggerUndying_PlayLowHpShout();
    };
};

func void RiggerUndying_Update()
{
    if (!MEM_InstToPtr(Rigger))
    {
        return;
    };

    // ZenGin evaluates every operand of ||, in reverse source order here.
    // Keep validity, flags and attribute access in separate statements.
    if (!Hlp_IsValidNpc(Rigger))
    {
        return;
    };

    if (!C_NpcIsUndying(Rigger))
    {
        return;
    };

    if (Rigger.attribute[ATR_HITPOINTS_MAX] < 1)
    {
        return;
    };

    if (!RiggerUndying_IsFatigued)
    && ((Rigger.attribute[ATR_HITPOINTS] * 100)
        <= (Rigger.attribute[ATR_HITPOINTS_MAX]
            * RIGGER_UNDYING_FATIGUE_HP_PERCENT))
    {
        RiggerUndying_ApplyFatigue();
    }
    else if (RiggerUndying_IsFatigued)
    && ((Rigger.attribute[ATR_HITPOINTS] * 100)
        > (Rigger.attribute[ATR_HITPOINTS_MAX]
            * RIGGER_UNDYING_RECOVER_HP_PERCENT))
    {
        RiggerUndying_RemoveFatigue();
    };

    RiggerUndying_UpdateLowHpShout();
};

func void InitRiggerUndying()
{
    FF_ApplyOnceExt(
        RiggerUndying_Update,
        RIGGER_UNDYING_UPDATE_DELAY_MS,
        -1
    );
};

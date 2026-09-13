const int NPC_FLAG_UNDYING = 1 << 2;
const int UNDYING_MIN_HP_PERCENT = 30;
const int UNDYING_POST_COMBAT_HP_PERCENT = 80;

const int DAMAGE_RESULT_IS_DEAD = 1 << 2;
const int DAMAGE_RESULT_IS_UNCONSCIOUS = 1 << 3;

func int C_NpcIsUndying(var C_NPC npc)
{
    return npc.flags & NPC_FLAG_UNDYING;
};

func int B_Undying_GetHitpointsForPercent(
    var C_NPC victim,
    var int percent
)
{
    var int hitpoints;
    hitpoints =
        ((victim.attribute[ATR_HITPOINTS_MAX] * percent) + 99)
        / 100;

    if (hitpoints < 1)
    {
        hitpoints = 1;
    };

    return hitpoints;
};

func int B_Undying_GetMinHitpoints(var C_NPC victim)
{
    return B_Undying_GetHitpointsForPercent(
        victim,
        UNDYING_MIN_HP_PERCENT
    );
};

func void B_Undying_HealAfterCombat(var C_NPC victim)
{
    var int targetHitpoints;

    if (!C_NpcIsUndying(victim))
    {
        return;
    };

    targetHitpoints = B_Undying_GetHitpointsForPercent(
        victim,
        UNDYING_POST_COMBAT_HP_PERCENT
    );

    if (victim.attribute[ATR_HITPOINTS] < targetHitpoints)
    {
        victim.attribute[ATR_HITPOINTS] = targetHitpoints;
    };
};

func void B_Undying_KeepAlive(var C_NPC victim)
{
    var int minHitpoints;

    if (!C_NpcIsUndying(victim))
    {
        return;
    };

    minHitpoints = B_Undying_GetMinHitpoints(victim);
    if (victim.attribute[ATR_HITPOINTS] < minHitpoints)
    {
        victim.attribute[ATR_HITPOINTS] = minHitpoints;
    };
};

// Called immediately before the engine applies a change to an NPC attribute.
// HookEngineF restores registers, so prepare the stored HP value instead of EDX:
// the displaced engine ADD will leave an UNDYING NPC at its configured HP floor.
func void B_Undying_PrepareHitpointChange(
    var C_NPC victim,
    var int delta
)
{
    var int minHitpoints;

    if (delta >= 0)
    || (!C_NpcIsUndying(victim))
    {
        return;
    };

    minHitpoints = B_Undying_GetMinHitpoints(victim);
    if ((victim.attribute[ATR_HITPOINTS] + delta) < minHitpoints)
    {
        victim.attribute[ATR_HITPOINTS] = minHitpoints - delta;
    };
};

func void _Undying_BeforeAttributeChange()
{
    var C_NPC victim;

    if (EAX != ATR_HITPOINTS)
    {
        return;
    };

    victim = _^(ECX);
    B_Undying_PrepareHitpointChange(victim, EDX);
};

// OnDamage_Condition has decided between unconsciousness and death here,
// but OnDamage_Anim and the other consumers have not processed that result yet.
func void _InstantDeath_AfterDamageCondition()
{
    var int resultFlagsAddress;
    var int resultFlags;
    var C_NPC victim;

    resultFlagsAddress =
        ESI + oSDamageDescriptor_resultFlags_offset;
    resultFlags = MEM_ReadByte(resultFlagsAddress);

    if (!(resultFlags & DAMAGE_RESULT_IS_UNCONSCIOUS))
    {
        return;
    };

    if (!EDI)
    {
        return;
    };

    victim = _^(EDI);
    if (!victim.aivar[AIV_INSTANT_DEATH])
    {
        return;
    };

    resultFlags =
        (resultFlags - DAMAGE_RESULT_IS_UNCONSCIOUS)
        | DAMAGE_RESULT_IS_DEAD;
    MEM_WriteByte(resultFlagsAddress, resultFlags);
};

func int C_InstantDeathHookAddressIsCompatible()
{
    return
        (MEM_ReadByte(oCNpc__OnDamage_afterCondition + 0) == 246)
        && (MEM_ReadByte(oCNpc__OnDamage_afterCondition + 1) == 134)
        && (MEM_ReadByte(oCNpc__OnDamage_afterCondition + 2) == 136)
        && (MEM_ReadByte(oCNpc__OnDamage_afterCondition + 3) == 0)
        && (MEM_ReadByte(oCNpc__OnDamage_afterCondition + 4) == 0)
        && (MEM_ReadByte(oCNpc__OnDamage_afterCondition + 5) == 0)
        && (MEM_ReadByte(oCNpc__OnDamage_afterCondition + 6) == 1);
};

func void InitInstantDeath()
{
    if (!C_InstantDeathHookAddressIsCompatible())
    {
        LogError(
            "INSTANT_DEATH: incompatible GothicMod.exe; hook disabled"
        );
        return;
    };

    HookEngineF(
        oCNpc__OnDamage_afterCondition,
        7,
        _InstantDeath_AfterDamageCondition
    );
};

func void InitUndying()
{
    HookEngineF(
        oCNpc__ChangeAttribute_apply,
        7,
        _Undying_BeforeAttributeChange
    );
};

const int NPC_FLAG_UNDYING = 1 << 2;

func int C_NpcIsUndying(var C_NPC npc)
{
    return npc.flags & NPC_FLAG_UNDYING;
};

func int B_Undying_GetMinHitpoints(var C_NPC victim)
{
    var int minHitpoints;
    minHitpoints =
        (victim.attribute[ATR_HITPOINTS_MAX] + 9) / 10;

    if (minHitpoints < 1)
    {
        minHitpoints = 1;
    };

    return minHitpoints;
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
// the displaced engine ADD will leave an UNDYING NPC at its 10% HP floor.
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

func void InitUndying()
{
    HookEngineF(
        oCNpc__ChangeAttribute_apply,
        7,
        _Undying_BeforeAttributeChange
    );
};

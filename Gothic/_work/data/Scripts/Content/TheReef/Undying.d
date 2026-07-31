const int NPC_FLAG_UNDYING = 1 << 2;

func int C_NpcIsUndying(var C_NPC npc)
{
    return npc.flags & NPC_FLAG_UNDYING;
};

func void B_Undying_KeepAlive(var C_NPC victim)
{
    if (C_NpcIsUndying(victim))
    && (victim.attribute[ATR_HITPOINTS] < 1)
    {
        victim.attribute[ATR_HITPOINTS] = 1;
    };
};

// Called immediately before the engine applies a change to an NPC attribute.
// HookEngineF restores registers, so prepare the stored HP value instead of EDX:
// the displaced engine ADD will turn (1 - delta) + delta into exactly 1 HP.
func void B_Undying_PrepareHitpointChange(
    var C_NPC victim,
    var int delta
)
{
    if (delta < 0)
    && (C_NpcIsUndying(victim))
    && ((victim.attribute[ATR_HITPOINTS] + delta) < 1)
    {
        victim.attribute[ATR_HITPOINTS] = 1 - delta;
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

func void B_Undying_ProtectUnconscious(var C_NPC victim)
{
    if (!C_NpcIsUndying(victim))
    {
        return;
    };

    B_Undying_KeepAlive(victim);
    victim.flags = victim.flags | NPC_FLAG_IMMORTAL;
};

func void B_Undying_UnprotectUnconscious(var C_NPC victim)
{
    if (C_NpcIsUndying(victim))
    && (victim.flags & NPC_FLAG_IMMORTAL)
    {
        victim.flags -= NPC_FLAG_IMMORTAL;
    };
};

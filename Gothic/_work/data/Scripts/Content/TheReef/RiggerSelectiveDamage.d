const int RIGGER_SELECTIVE_DAMAGE_HIT_RETURN = 7567340; // 0x7377EC
const int RIGGER_SELECTIVE_DAMAGE_CHANGE_ATTRIBUTE_ENTRY = 6870976; // 0x68D7C0
const int RIGGER_SELECTIVE_DAMAGE_DESCRIPTOR_STACK_OFFSET = 560; // 0x230

var int RiggerSelectiveDamage_Active;

func void RiggerSelectiveDamage_Activate()
{
    if (!Hlp_IsValidNpc(Rigger))
    {
        return;
    };

    RiggerSelectiveDamage_Active = true;
    Rigger.aivar[AIV_INSTANT_DEATH] = true;
    Rigger.flags =
        Rigger.flags - (Rigger.flags & NPC_FLAG_UNDYING);
};

func void RiggerSelectiveDamage_Deactivate()
{
    RiggerSelectiveDamage_Active = false;

    if (Hlp_IsValidNpc(Rigger)) && (!Npc_IsDead(Rigger))
    {
        Rigger.aivar[AIV_INSTANT_DEATH] = false;
        Rigger.flags = Rigger.flags | NPC_FLAG_UNDYING;
    };
};

// ChangeAttribute has not moved ESP at the ADD. The OnDamage_Hit caller
// keeps its descriptor at ESP+0x224 before pushing two arguments and calling.
func void _RiggerSelectiveDamage_BeforeAttributeChange()
{
    var int descriptorPtr;

    if (!RiggerSelectiveDamage_Active)
    || (EAX != ATR_HITPOINTS)
    || (EDX >= 0)
    || (ECX != MEM_InstToPtr(Rigger))
    {
        return;
    };

    if (MEM_ReadInt(ESP) == RIGGER_SELECTIVE_DAMAGE_HIT_RETURN)
    {
        descriptorPtr = MEM_ReadInt(
            ESP + RIGGER_SELECTIVE_DAMAGE_DESCRIPTOR_STACK_OFFSET
        );
        if (descriptorPtr)
        && (MEM_ReadInt(descriptorPtr + oSDamageDescriptor_npcAttacker_offset)
            == MEM_InstToPtr(Baron))
        {
            return;
        };
    };

    EDX = 0;
};

func void InitRiggerSelectiveDamage()
{
    // InitUndying owns the shared attribute hook and runs before this init.
    // Verify the CALL that supplies the damage frame used by this listener.
    if (!IsHooked(oCNpc__ChangeAttribute_apply))
    || (MEM_ReadByte(RIGGER_SELECTIVE_DAMAGE_HIT_RETURN - 5) != 232)
    || (RIGGER_SELECTIVE_DAMAGE_HIT_RETURN
        + MEM_ReadInt(RIGGER_SELECTIVE_DAMAGE_HIT_RETURN - 4)
        != RIGGER_SELECTIVE_DAMAGE_CHANGE_ATTRIBUTE_ENTRY)
    {
        LogError(
            "RIGGER_SELECTIVE_DAMAGE: incompatible damage call site; hook disabled"
        );
        return;
    };

    HookEngineF(
        oCNpc__ChangeAttribute_apply,
        7,
        _RiggerSelectiveDamage_BeforeAttributeChange
    );
};

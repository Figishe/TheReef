const int RIGGER_SELECTIVE_DAMAGE_NPC_BITFIELD_OFFSET = 1948; //0x079C

var int RiggerSelectiveDamage_Active;
var int RiggerSelectiveDamage_VictimPtr;
var int RiggerSelectiveDamage_AttackerPtr;

func void RiggerSelectiveDamage_Activate()
{
    if (!Hlp_IsValidNpc(Rigger))
    {
        return;
    };

    RiggerSelectiveDamage_Active = true;
    Rigger.flags =
        Rigger.flags - (Rigger.flags & NPC_FLAG_UNDYING);
};

func void RiggerSelectiveDamage_Deactivate()
{
    RiggerSelectiveDamage_Active = false;
    RiggerSelectiveDamage_VictimPtr = 0;
    RiggerSelectiveDamage_AttackerPtr = 0;

    if (Hlp_IsValidNpc(Rigger)) && (!Npc_IsDead(Rigger))
    {
        Rigger.flags = Rigger.flags | NPC_FLAG_UNDYING;
    };
};

// oCNpc::OnDamage_Hit(oSDamageDescriptor&): ECX is the victim and the
// descriptor pointer is the first stack argument. In Gothic 1, +8 is
// oSDamageDescriptor::pNpcAttacker.
func void _RiggerSelectiveDamage_OnDamageHit()
{
    var int descriptorPtr;

    RiggerSelectiveDamage_VictimPtr = ECX;
    RiggerSelectiveDamage_AttackerPtr = 0;

    descriptorPtr = MEM_ReadInt(ESP + 4);
    if (descriptorPtr)
    {
        RiggerSelectiveDamage_AttackerPtr = MEM_ReadInt(
            descriptorPtr + oSDamageDescriptor_npcAttacker_offset
        );
    };
};

func int RiggerSelectiveDamage_IsInsideOnDamage(var int victimPtr)
{
    return MEM_ReadInt(
        victimPtr + RIGGER_SELECTIVE_DAMAGE_NPC_BITFIELD_OFFSET
    ) & oCNpc_bitfield0_inOnDamage;
};

// This runs before the engine applies EDX to the attribute. Compensating the
// stored HP by -EDX makes the displaced ADD leave HP unchanged.
func void _RiggerSelectiveDamage_BeforeAttributeChange()
{
    var C_NPC victim;
    var int allowDamage;

    if (!RiggerSelectiveDamage_Active)
    || (EAX != ATR_HITPOINTS)
    || (EDX >= 0)
    || (ECX != MEM_InstToPtr(Rigger))
    {
        return;
    };

    allowDamage =
        (RiggerSelectiveDamage_VictimPtr == ECX)
        && (RiggerSelectiveDamage_AttackerPtr == MEM_InstToPtr(Baron))
        && RiggerSelectiveDamage_IsInsideOnDamage(ECX);

    RiggerSelectiveDamage_VictimPtr = 0;
    RiggerSelectiveDamage_AttackerPtr = 0;

    if (allowDamage)
    {
        return;
    };

    victim = _^(ECX);
    victim.attribute[ATR_HITPOINTS] =
        victim.attribute[ATR_HITPOINTS] - EDX;
};

func int C_RiggerSelectiveDamageHookAddressIsCompatible()
{
    // GothicMod.exe 1.08k_mod function prologue:
    // push -1; push <exception handler>
    return
        (MEM_ReadByte(oCNpc__OnDamage_Hit + 0) == 106)
        && (MEM_ReadByte(oCNpc__OnDamage_Hit + 1) == 255)
        && (MEM_ReadByte(oCNpc__OnDamage_Hit + 2) == 104);
};

func void InitRiggerSelectiveDamage()
{
    RiggerSelectiveDamage_VictimPtr = 0;
    RiggerSelectiveDamage_AttackerPtr = 0;

    if (!C_RiggerSelectiveDamageHookAddressIsCompatible())
    {
        LogError(
            "RIGGER_SELECTIVE_DAMAGE: incompatible GothicMod.exe; hook disabled"
        );
        return;
    };

    HookEngineF(
        oCNpc__OnDamage_Hit,
        7,
        _RiggerSelectiveDamage_OnDamageHit
    );
    HookEngineF(
        oCNpc__ChangeAttribute_apply,
        7,
        _RiggerSelectiveDamage_BeforeAttributeChange
    );
};

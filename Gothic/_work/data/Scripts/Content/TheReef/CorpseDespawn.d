// Gothic I Classic 1.08k_mod. Only the spawn-manager cleanup caller is affected.
const int CORPSE_DESPAWN_HAS_MISSION_ITEM = 6966672; // 0x006A4D90
const int CORPSE_DESPAWN_MISSION_CALL = 7142971; // 0x006CFE3B
const int CORPSE_DESPAWN_MISSION_RETURN = 7142976; // 0x006CFE40
const int CORPSE_DESPAWN_KEEP_CORPSE = 7142984; // 0x006CFE48
const int CORPSE_DESPAWN_DELETE_CORPSE = 7143162; // 0x006CFEFA
const int CORPSE_DESPAWN_HOOK_LENGTH = 6;

func int C_CorpseDespawnHookIsCompatible()
{
    // call HasMissionItem; test eax,eax; jz delete-corpse; keep-corpse:
    if (MEM_ReadByte(CORPSE_DESPAWN_MISSION_CALL) != 232)
    || (MEM_ReadInt(CORPSE_DESPAWN_MISSION_CALL + 1)
        != CORPSE_DESPAWN_HAS_MISSION_ITEM - CORPSE_DESPAWN_MISSION_RETURN)
    || (MEM_ReadByte(CORPSE_DESPAWN_MISSION_RETURN) != 133)
    || (MEM_ReadByte(CORPSE_DESPAWN_MISSION_RETURN + 1) != 192)
    || (MEM_ReadByte(CORPSE_DESPAWN_MISSION_RETURN + 2) != 15)
    || (MEM_ReadByte(CORPSE_DESPAWN_MISSION_RETURN + 3) != 132)
    || (MEM_ReadInt(CORPSE_DESPAWN_MISSION_RETURN + 4)
        != CORPSE_DESPAWN_DELETE_CORPSE - CORPSE_DESPAWN_KEEP_CORPSE)
    {
        return false;
    };

    if (IsHooked(CORPSE_DESPAWN_HAS_MISSION_ITEM)) { return true; };

    // Complete prologue instructions: push ebx/ebp/esi/edi; xor esi,esi.
    // No relative branches need relocating in LeGo's displaced code.
    return
        (MEM_ReadByte(CORPSE_DESPAWN_HAS_MISSION_ITEM) == 83)
        && (MEM_ReadByte(CORPSE_DESPAWN_HAS_MISSION_ITEM + 1) == 85)
        && (MEM_ReadByte(CORPSE_DESPAWN_HAS_MISSION_ITEM + 2) == 86)
        && (MEM_ReadByte(CORPSE_DESPAWN_HAS_MISSION_ITEM + 3) == 87)
        && (MEM_ReadByte(CORPSE_DESPAWN_HAS_MISSION_ITEM + 4) == 51)
        && (MEM_ReadByte(CORPSE_DESPAWN_HAS_MISSION_ITEM + 5) == 246);
};

func void _CorpseDespawn_KeepProtectedNpc()
{
    // Entry to HasMissionItem: ECX is oCNpc*, ESP points to the caller's return.
    // Other callers keep the real inventory-based result without modification.
    if (MEM_ReadInt(ESP) != CORPSE_DESPAWN_MISSION_RETURN) { return; };
    if (!ECX) { return; };

    var C_NPC npc; npc = _^(ECX);
    if (!npc.aivar[AIV_NO_CORPSE_DESPAWN]) { return; };

    // Run HasMissionItem and its normal epilogue, then resume at the keep branch
    // regardless of its result. Avoid relocating the caller's conditional jump
    // or changing the meaning of HasMissionItem for inventory/dialogue code.
    MEM_WriteInt(ESP, CORPSE_DESPAWN_KEEP_CORPSE);
};

func void InitCorpseDespawnProtection()
{
    if (!C_CorpseDespawnHookIsCompatible())
    {
        LogError("NO_CORPSE_DESPAWN: incompatible GothicMod.exe; hook disabled");
        return;
    };

    // LeGo registers this listener once even when INIT_GLOBAL repeats on load.
    HookEngineF(
        CORPSE_DESPAWN_HAS_MISSION_ITEM,
        CORPSE_DESPAWN_HOOK_LENGTH,
        _CorpseDespawn_KeepProtectedNpc
    );
};

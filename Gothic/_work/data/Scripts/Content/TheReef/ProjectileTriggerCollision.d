const int PROJECTILE_TRIGGER_COLLISION_HOOK_LENGTH = 6;
const int PROJECTILE_TRIGGER_NPC_RETURN = 6395295; // 0x61959F
const int PROJECTILE_TRIGGER_NPC_HOOK_LENGTH = 9;
const int PROJECTILE_TRIGGER_PLAYER_TOUCH_FLAGS =
    zCTrigger_bitfield_reactToOnTouch
    | zCTrigger_bitfield_respondToPC;

func int C_ProjectileTriggerCollisionHookIsCompatible()
{
    return
        (MEM_ReadByte(oCAIArrow__CanThisCollideWith_positive + 0) == 94)
        && (MEM_ReadByte(oCAIArrow__CanThisCollideWith_positive + 1) == 139)
        && (MEM_ReadByte(oCAIArrow__CanThisCollideWith_positive + 2) == 193)
        && (MEM_ReadByte(oCAIArrow__CanThisCollideWith_positive + 3) == 194)
        && (MEM_ReadByte(oCAIArrow__CanThisCollideWith_positive + 4) == 4)
        && (MEM_ReadByte(oCAIArrow__CanThisCollideWith_positive + 5) == 0);
};

func int C_ProjectileTriggerIsPlayerTouchZone(var int vobPtr)
{
    if (!vobPtr) { return false; };

    var zCVob vob;
    vob = _^(vobPtr);

    if (vob._vtbl != oCTriggerScript__vtbl)
    {
        return false;
    };

    var zCTrigger trigger;
    trigger = _^(vobPtr);

    return (trigger.bitfield & PROJECTILE_TRIGGER_PLAYER_TOUCH_FLAGS)
        == PROJECTILE_TRIGGER_PLAYER_TOUCH_FLAGS;
};

func void _ProjectileTriggerCollisionFix()
{
    // At the positive return of oCAIArrow::CanThisCollideWith in Gothic 1:
    // ESI is oCAIArrow*, the tested zCVob* is at ESP+8, and ECX is the result.
    var int vobPtr;
    vobPtr = MEM_ReadInt(ESP + 8);

    if (!C_ProjectileTriggerIsPlayerTouchZone(vobPtr))
    {
        return;
    };

    // Cache the decision per projectile-vob pair. The original function has
    // already checked the list, so the trigger is not present yet.
    var int ignoreVobList;
    ignoreVobList = MEM_ReadInt(ESI + oCAIArrowBase_ignoreVobList_offset);

    if (ignoreVobList)
    {
        List_AddFront(ignoreVobList, vobPtr);

        // oCAIArrowBase::ClearIgnoreCDVob decrements this reference later.
        var zCVob vob;
        vob = _^(vobPtr);
        vob._zCObject_refCtr += 1;
    };

    // The displaced epilogue copies ECX to EAX and returns it.
    ECX = false;
};

func void _ProjectileTriggerNpcCollisionFix()
{
    // A targeted NPC shot returns here without consulting the ignore list.
    // The tested zCVob* is still at ESP+8. The epilogue returns EAX.
    EAX = !C_ProjectileTriggerIsPlayerTouchZone(MEM_ReadInt(ESP + 8));
};

func void InitProjectileTriggerNpcCollisionFix()
{
    if (IsHooked(PROJECTILE_TRIGGER_NPC_RETURN)) { return; };

    // mov eax,1; pop esi; ret 4
    if (MEM_ReadByte(PROJECTILE_TRIGGER_NPC_RETURN) != 184)
    || (MEM_ReadInt(PROJECTILE_TRIGGER_NPC_RETURN + 1) != 1)
    || (MEM_ReadInt(PROJECTILE_TRIGGER_NPC_RETURN + 5) != 311902) // 5E C2 04 00
    {
        LogError("PROJECTILE_TRIGGER_COLLISION_FIX: incompatible NPC shot return; hook disabled");
        return;
    };

    // LeGo replays the displaced instructions. Replace mov eax,1 with NOPs
    // first so it can replay the original epilogue with the filtered result.
    MemoryProtectionOverride(PROJECTILE_TRIGGER_NPC_RETURN, 5);
    MEM_WriteByte(PROJECTILE_TRIGGER_NPC_RETURN, ASMINT_OP_nop);
    MEM_WriteInt(PROJECTILE_TRIGGER_NPC_RETURN + 1, -1869574000); // 0x90909090
    HookEngineF(
        PROJECTILE_TRIGGER_NPC_RETURN,
        PROJECTILE_TRIGGER_NPC_HOOK_LENGTH,
        _ProjectileTriggerNpcCollisionFix
    );
};

func void InitProjectileTriggerCollisionFix()
{
    InitProjectileTriggerNpcCollisionFix();

    if (!IsHooked(oCAIArrow__CanThisCollideWith_positive))
    && (!C_ProjectileTriggerCollisionHookIsCompatible())
    {
        LogError(
            "PROJECTILE_TRIGGER_COLLISION_FIX: incompatible GothicMod.exe; hook disabled"
        );
        return;
    };

    HookEngineF(
        oCAIArrow__CanThisCollideWith_positive,
        PROJECTILE_TRIGGER_COLLISION_HOOK_LENGTH,
        _ProjectileTriggerCollisionFix
    );
};

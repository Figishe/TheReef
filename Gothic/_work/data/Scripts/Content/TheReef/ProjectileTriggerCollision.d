const int PROJECTILE_TRIGGER_COLLISION_HOOK_LENGTH = 6;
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

func void _ProjectileTriggerCollisionFix()
{
    // At the positive return of oCAIArrow::CanThisCollideWith in Gothic 1:
    // ESI is oCAIArrow*, the tested zCVob* is at ESP+8, and ECX is the result.
    var int vobPtr;
    vobPtr = MEM_ReadInt(ESP + 8);

    var zCVob vob;
    vob = _^(vobPtr);

    if (vob._vtbl != oCTriggerScript__vtbl)
    {
        return;
    };

    var zCTrigger trigger;
    trigger = _^(vobPtr);

    if ((trigger.bitfield & PROJECTILE_TRIGGER_PLAYER_TOUCH_FLAGS)
        != PROJECTILE_TRIGGER_PLAYER_TOUCH_FLAGS)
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
        vob._zCObject_refCtr += 1;
    };

    // The displaced epilogue copies ECX to EAX and returns it.
    ECX = false;
};

func void InitProjectileTriggerCollisionFix()
{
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

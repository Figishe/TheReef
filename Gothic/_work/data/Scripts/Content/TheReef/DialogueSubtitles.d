// Gothic 1 1.08k_mod: oCNpc::EV_PlaySound (0x006B2800).
// At 0x006B2A07 the speaker/player squared distance is compared with 500^2.
// The far branch can skip subtitle creation while sound/timing still run.
// Keep the normal limit and talk box for ambient speech; exempt participants of
// the active C_INFO. The second hook runs after the engine's screen-space test:
// forcing EAX to true keeps off-screen dialogue in the regular Hero/NPC box.
const int DIALOG_SUBTITLE_HOOK = 7023094; // 0x006B29F6: mov eax, [oCNpc::player]
const int DIALOG_SUBTITLE_OPERAND = 7023113; // 0x006B2A09: fcomp operand
const int DIALOG_SUBTITLE_DEFAULT = 8205216; // 0x007D33A0: 250000.0f
const int DIALOG_SUBTITLE_BOX_HOOK = 7023824; // 0x006B2CD0: mov ecx, [esp+0x10]
var int DialogueSubtitleDistanceSquared;

func int _DialogueSubtitles_IsActiveParticipant()
{
    if (InfoManager_HasFinished())
    {
        return false;
    };

    return (EDI == MEM_InformationMan.Npc)
        || (EDI == MEM_InformationMan.Player);
};

func void _DialogueSubtitles_SelectDistance()
{
    DialogueSubtitleDistanceSquared = MEM_ReadInt(DIALOG_SUBTITLE_DEFAULT);
    // EDI is the physical speaker. TRIA_Next swaps character data into this proxy.
    if (_DialogueSubtitles_IsActiveParticipant())
    {
        DialogueSubtitleDistanceSquared = 2139095039; // FLT_MAX
    };
};

func void _DialogueSubtitles_SelectBox()
{
    if (_DialogueSubtitles_IsActiveParticipant())
    {
        // The original instructions do not overwrite EAX. A true result skips
        // the Color_Noise branch and selects the regular dialogue talk box.
        EAX = true;
    };
};

func int _DialogueSubtitles_BoxHookAddressIsCompatible()
{
    return
        (MEM_ReadByte(DIALOG_SUBTITLE_BOX_HOOK + 0) == 139)
        && (MEM_ReadByte(DIALOG_SUBTITLE_BOX_HOOK + 1) == 76)
        && (MEM_ReadByte(DIALOG_SUBTITLE_BOX_HOOK + 2) == 36)
        && (MEM_ReadByte(DIALOG_SUBTITLE_BOX_HOOK + 3) == 16)
        && (MEM_ReadByte(DIALOG_SUBTITLE_BOX_HOOK + 4) == 133)
        && (MEM_ReadByte(DIALOG_SUBTITLE_BOX_HOOK + 5) == 201);
};

func void _DialogueSubtitles_InitBoxHook()
{
    if (IsHooked(DIALOG_SUBTITLE_BOX_HOOK))
    {
        HookEngineF(DIALOG_SUBTITLE_BOX_HOOK, 6, _DialogueSubtitles_SelectBox);
        return;
    };

    if (!_DialogueSubtitles_BoxHookAddressIsCompatible())
    {
        LogError("DIALOG_SUBTITLES: incompatible talk box code; box hook disabled");
        return;
    };

    HookEngineF(DIALOG_SUBTITLE_BOX_HOOK, 6, _DialogueSubtitles_SelectBox);
};

func void InitDialogueSubtitles()
{
    var int operand;
    operand = MEM_ReadInt(DIALOG_SUBTITLE_OPERAND);
    if (operand == MEM_GetIntAddress(DialogueSubtitleDistanceSquared))
    {
        // INIT_GLOBAL also runs on loading a save/world.
        HookEngineF(DIALOG_SUBTITLE_HOOK, 5, _DialogueSubtitles_SelectDistance);
        _DialogueSubtitles_InitBoxHook();
        return;
    };

    if (MEM_ReadByte(DIALOG_SUBTITLE_HOOK) != 161)
        || (MEM_ReadInt(DIALOG_SUBTITLE_HOOK + 1) != 9288624)
        || (MEM_ReadByte(DIALOG_SUBTITLE_OPERAND - 2) != 216)
        || (MEM_ReadByte(DIALOG_SUBTITLE_OPERAND - 1) != 29)
        || (operand != DIALOG_SUBTITLE_DEFAULT)
        || (MEM_ReadByte(DIALOG_SUBTITLE_OPERAND + 9) != 123)
        || (MEM_ReadByte(DIALOG_SUBTITLE_OPERAND + 10) != 62)
    {
        LogError("DIALOG_SUBTITLES: incompatible engine code; patch disabled");
        return;
    };

    DialogueSubtitleDistanceSquared = MEM_ReadInt(DIALOG_SUBTITLE_DEFAULT);
    MemoryProtectionOverride(DIALOG_SUBTITLE_OPERAND, 4);
    MEM_WriteInt(DIALOG_SUBTITLE_OPERAND, MEM_GetIntAddress(DialogueSubtitleDistanceSquared));
    HookEngineF(DIALOG_SUBTITLE_HOOK, 5, _DialogueSubtitles_SelectDistance);
    _DialogueSubtitles_InitBoxHook();
};

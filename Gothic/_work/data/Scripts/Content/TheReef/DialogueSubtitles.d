// Gothic 1 1.08k_mod: oCNpc::EV_PlaySound (0x006B2800).
// At 0x006B2A07 the speaker/player squared distance is compared with 500^2.
// The far branch can skip subtitle creation while sound/timing still run.
// Keep the normal limit for ambient speech; exempt the active dialogue proxy.
const int DIALOG_SUBTITLE_HOOK = 7023094; // 0x006B29F6: mov eax, [oCNpc::player]
const int DIALOG_SUBTITLE_OPERAND = 7023113; // 0x006B2A09: fcomp operand
const int DIALOG_SUBTITLE_DEFAULT = 8205216; // 0x007D33A0: 250000.0f
var int DialogueSubtitleDistanceSquared;

func void _DialogueSubtitles_SelectDistance()
{
    DialogueSubtitleDistanceSquared = MEM_ReadInt(DIALOG_SUBTITLE_DEFAULT);
    // EDI is the physical speaker. TRIA_Next swaps character data into this proxy.
    if (!InfoManager_HasFinished())
        && (EDI == MEM_InformationMan.Npc)
    {
        DialogueSubtitleDistanceSquared = 2139095039; // FLT_MAX
    };
};

func void InitDialogueSubtitles()
{
    var int operand;
    operand = MEM_ReadInt(DIALOG_SUBTITLE_OPERAND);
    if (operand == MEM_GetIntAddress(DialogueSubtitleDistanceSquared))
    {
        // INIT_GLOBAL also runs on loading a save/world.
        HookEngineF(DIALOG_SUBTITLE_HOOK, 5, _DialogueSubtitles_SelectDistance);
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
};

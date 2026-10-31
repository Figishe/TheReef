// Gothic I can retain missing ranged aim IDs after loading a save.
// Rebuild them only after the NPC's model and overlays are available.
func void RefreshRangedFightAnimations(var C_NPC npc)
{
    if (!Npc_IsInFightMode(npc, FMODE_FAR)) { return; };
    var oCNpc engineNpc; engineNpc = MEM_PtrToInst(MEM_InstToPtr(npc));
    if (engineNpc._zCVob_homeWorld != MEM_InstToPtr(MEM_World)) { return; };
    if (!engineNpc._zCVob_visual) { return; };
    var int controller; controller = engineNpc.human_ai;
    if (!controller) { return; };
    if (!MEM_ReadInt(controller + 104)) { return; }; // controller model at +0x68
    // oCAniCtrl_Human: _t_walk_2_aim, _s_aim, _t_aim_2_walk.
    if (MEM_ReadInt(controller + 4328) >= 0)
    && (MEM_ReadInt(controller + 4332) >= 0)
    && (MEM_ReadInt(controller + 4336) >= 0) { return; };
    var int mode; mode = engineNpc.fmode;
    if (mode != 5) && (mode != 6) { return; };

    // Rebuild per-weapon arrays, then select the active weapon's cached IDs.
    // Gothic I Classic; verified against the installed GothicMod.exe.
    const int initCall = 0;
    if (CALL_Begin(initCall))
    {
        CALL_IntParam(_@(mode));
        CALL_PutRetValTo(0);
        CALL__thiscall(_@(controller), 6429296); // 0x00621A70 InitFightAnis
        initCall = CALL_End();
    };
    const int selectCall = 0;
    if (CALL_Begin(selectCall))
    {
        CALL_IntParam(_@(mode));
        CALL_PutRetValTo(0);
        CALL__thiscall(_@(controller), 6431744); // 0x00622400 SetFightAnis
        selectCall = CALL_End();
    };
    if (MEM_ReadInt(controller + 4328) >= 0)
    && (MEM_ReadInt(controller + 4332) >= 0)
    && (MEM_ReadInt(controller + 4336) >= 0)
    {
        PrintDebugCh(PD_ZS_CHECK, ConcatStrings("...restored ranged aim animations: ", npc.name));
    };
};

func void RefreshLoadedRangedFightAnimations()
{
    // Resolve the current world's live list; retain no NPC pointers across loads.
    var int node; node = MEM_World.voblist_npcs;
    while (node);
        var int ptr; ptr = MEM_ReadInt(node + 4);
        node = MEM_ReadInt(node + 8);
        if (ptr)
        {
            var C_NPC npc; npc = MEM_PtrToInst(ptr);
            RefreshRangedFightAnimations(npc);
        };
    end;
};

func void InitRangedFightAnimations()
{
    // INIT_GLOBAL runs after world/NPC unarchiving and before AI resumes.
    // Run directly: allocating a one-shot FF here can collide with PermMem
    // handles when loading another save in the same process.
    RefreshLoadedRangedFightAnimations();
};

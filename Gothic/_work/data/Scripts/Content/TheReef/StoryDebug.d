CLASS MIS_StoryDebugStage
{
    VAR STRING id;
    VAR FUNC clear;          // remove facts for canonical reset
    VAR FUNC finish;         // set only story completion facts
    VAR FUNC enter;          // set scene/routines to continue from here
};


func void MIS_Debug_NoOp()
{
};

func void MIS_Debug_ResetStory()
{
    MIS_DebugOutcome_DestroyedBridge = MIS_DBG_OUTCOME_DEFAULT;
    MIS_DebugOutcome_Hunt = MIS_DBG_OUTCOME_DEFAULT;

    MIS_Debug_Clear_Intro();
    MIS_Debug_Clear_Arrival();
    MIS_Debug_Clear_RiggersGreed();
    MIS_Debug_Clear_DestroyedBridge();
    MIS_Debug_Clear_Hunt();
    MIS_Debug_Clear_PathAboveAbyss();
    MIS_Debug_Clear_FoundArmor();
};

func int MIS_Debug_FinishBeforeStage(var string stage)
{
    if ((Hlp_StrCmp(stage, "START")) || (Hlp_StrCmp(stage, "INTRO")))
    {
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "ARRIVAL"))
    {
        MIS_Debug_Finish_Intro();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "BRIDGE")) || (Hlp_StrCmp(stage, "DESTROYED_BRIDGE")))
    {
        MIS_Debug_Finish_Arrival();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "PLANKS"))
    {
        MIS_Debug_Finish_BridgeReached();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "BRIDGE_DONE")) || (Hlp_StrCmp(stage, "PLANKS_DELIVERED")))
    {
        MIS_Debug_Finish_DestroyedBridge();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "HUNT"))
    {
        MIS_Debug_Finish_DestroyedBridge();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "HUNT_DONE"))
    {
        MIS_Debug_Finish_Hunt();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "ROAD")) || (Hlp_StrCmp(stage, "ROAD_ROCKSLIDE")))
    {
        MIS_Debug_Finish_BridgeOvercome();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "SLOPE"))
    {
        MIS_Debug_Finish_RoadRockslide();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "SLOPE_DONE"))
    {
        MIS_Debug_Finish_Slope();
        return TRUE;
    };

    return FALSE;
};

func int MIS_Debug_FinishUpTo(var string stage)
{
    if (Hlp_StrCmp(stage, "START"))
    {
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "INTRO"))
    {
        MIS_Debug_Finish_Intro();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "ARRIVAL"))
    {
        MIS_Debug_Finish_Arrival();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "BRIDGE")) || (Hlp_StrCmp(stage, "DESTROYED_BRIDGE")))
    {
        MIS_Debug_Finish_BridgeReached();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "PLANKS")) || (Hlp_StrCmp(stage, "BRIDGE_DONE")) || (Hlp_StrCmp(stage, "PLANKS_DELIVERED")))
    {
        MIS_Debug_Finish_DestroyedBridge();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "HUNT")) || (Hlp_StrCmp(stage, "HUNT_DONE")))
    {
        MIS_Debug_Finish_Hunt();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "ROAD")) || (Hlp_StrCmp(stage, "ROAD_ROCKSLIDE")))
    {
        MIS_Debug_Finish_RoadRockslide();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "SLOPE")) || (Hlp_StrCmp(stage, "SLOPE_DONE")))
    {
        MIS_Debug_Finish_Slope();
        return TRUE;
    };

    return FALSE;
};

func int MIS_Debug_EnterStage(var string stage)
{
    if (Hlp_StrCmp(stage, "START"))
    {
        MIS_Debug_Enter_Start();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "INTRO"))
    {
        MIS_Debug_Enter_Intro();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "ARRIVAL"))
    {
        MIS_Debug_Enter_Arrival();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "BRIDGE")) || (Hlp_StrCmp(stage, "DESTROYED_BRIDGE")))
    {
        MIS_Debug_Enter_DestroyedBridge();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "PLANKS"))
    {
        MIS_Debug_Enter_Planks();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "BRIDGE_DONE")) || (Hlp_StrCmp(stage, "PLANKS_DELIVERED")))
    {
        MIS_Debug_Enter_BridgeDone();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "HUNT"))
    {
        MIS_Debug_Enter_Hunt();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "HUNT_DONE"))
    {
        MIS_Debug_Enter_HuntDone();
        return TRUE;
    };

    if ((Hlp_StrCmp(stage, "ROAD")) || (Hlp_StrCmp(stage, "ROAD_ROCKSLIDE")))
    {
        MIS_Debug_Enter_RoadRockslide();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "SLOPE"))
    {
        MIS_Debug_Enter_Slope();
        return TRUE;
    };

    if (Hlp_StrCmp(stage, "SLOPE_DONE"))
    {
        MIS_Debug_Enter_SlopeDone();
        return TRUE;
    };

    return FALSE;
};

func void MIS_Debug_ApplyOutcome(var string outcome)
{
    if ((Hlp_StrCmp(outcome, "BARN")) || (Hlp_StrCmp(outcome, "BRIDGE_BARN")))
    {
        MIS_DebugOutcome_DestroyedBridge = MIS_DBG_OUTCOME_BARN;
    };

    if ((Hlp_StrCmp(outcome, "GROTTO")) || (Hlp_StrCmp(outcome, "BRIDGE_GROTTO")))
    {
        MIS_DebugOutcome_DestroyedBridge = MIS_DBG_OUTCOME_GROTTO;
    };

    if ((Hlp_StrCmp(outcome, "MOLERAT")) || (Hlp_StrCmp(outcome, "HUNT_MOLERAT")))
    {
        MIS_DebugOutcome_Hunt = MIS_DBG_OUTCOME_MOLERAT;
    };

    if ((Hlp_StrCmp(outcome, "SHADOWBEAST")) || (Hlp_StrCmp(outcome, "HUNT_SHADOWBEAST")))
    {
        MIS_DebugOutcome_Hunt = MIS_DBG_OUTCOME_SHADOWBEAST;
    };
};

func int MIS_Debug_ApplyStageWithOutcome(var string stage, var string outcome)
{
    MIS_Debug_ResetStory();
    MIS_Debug_ApplyOutcome(outcome);

    if (!MIS_Debug_FinishBeforeStage(stage))
    {
        return FALSE;
    };

    if (!MIS_Debug_EnterStage(stage))
    {
        return FALSE;
    };

    return TRUE;
};

func int MIS_Debug_ApplyStage(var string stage)
{
    return MIS_Debug_ApplyStageWithOutcome(stage, "");
};

func int MIS_Debug_ApplyOptional(var string name)
{
    if ((Hlp_StrCmp(name, "RIGGER_GREED")) || (Hlp_StrCmp(name, "GREED")))
    {
        MIS_Debug_Finish_RiggersGreed();
        return TRUE;
    };

    if ((Hlp_StrCmp(name, "BRIDGE_GROTTO")) || (Hlp_StrCmp(name, "GROTTO")))
    {
        MIS_DebugOutcome_DestroyedBridge = MIS_DBG_OUTCOME_GROTTO;
        MIS_Debug_Finish_DestroyedBridge();
        return TRUE;
    };

    if ((Hlp_StrCmp(name, "HUNT_SHADOWBEAST")) || (Hlp_StrCmp(name, "SHADOWBEAST")))
    {
        MIS_DebugOutcome_Hunt = MIS_DBG_OUTCOME_SHADOWBEAST;
        MIS_Debug_Finish_Hunt();
        return TRUE;
    };

    if (Hlp_StrCmp(name, "ARMOR_GROTTO"))
    {
        MIS_Debug_Finish_FoundArmorGrotto();
        return TRUE;
    };

    if (Hlp_StrCmp(name, "ARMOR_BARN"))
    {
        MIS_Debug_Finish_FoundArmorBarn();
        return TRUE;
    };

    return FALSE;
};

func string CC_Story(var string param)
{
    var string command;
    var string arg;

    command = STR_Upper(STR_Split(param, " ", 1));
    arg = STR_Upper(STR_Split(param, " ", 2));

    if ((Hlp_StrCmp(command, "")) || (Hlp_StrCmp(command, "HELP")))
    {
        return "story <stage>|finish <stage>|opt <name>";
    };

    if (Hlp_StrCmp(command, "RESET"))
    {
        MIS_Debug_ResetStory();
        return "Story debug state reset";
    };

    if (Hlp_StrCmp(command, "FINISH"))
    {
        MIS_Debug_ResetStory();

        if (MIS_Debug_FinishUpTo(arg))
        {
            return ConcatStrings("Story facts finished up to: ", arg);
        };

        return ConcatStrings("Unknown story stage: ", arg);
    };

    if ((Hlp_StrCmp(command, "OPT")) || (Hlp_StrCmp(command, "OPTION")))
    {
        if (MIS_Debug_ApplyOptional(arg))
        {
            return ConcatStrings("Story optional applied: ", arg);
        };

        return ConcatStrings("Unknown story optional: ", arg);
    };

    if (MIS_Debug_ApplyStageWithOutcome(command, arg))
    {
        return ConcatStrings("Story stage applied: ", command);
    };

    return ConcatStrings("Unknown story stage: ", command);
};

instance MIS_STAGE_START(MIS_StoryDebugStage)
{
    id = "START";
    clear = MIS_Debug_ResetStory;
    finish = MIS_Debug_NoOp;
    enter = MIS_Debug_Enter_Start;
};

instance MIS_STAGE_INTRO(MIS_StoryDebugStage)
{
    id = "INTRO";
    clear = MIS_Debug_Clear_Intro;
    finish = MIS_Debug_Finish_Intro;
    enter = MIS_Debug_Enter_Intro;
};

instance MIS_STAGE_ARRIVAL(MIS_StoryDebugStage)
{
    id = "ARRIVAL";
    clear = MIS_Debug_Clear_Arrival;
    finish = MIS_Debug_Finish_Arrival;
    enter = MIS_Debug_Enter_Arrival;
};

instance MIS_STAGE_BRIDGE(MIS_StoryDebugStage)
{
    id = "BRIDGE";
    clear = MIS_Debug_Clear_DestroyedBridge;
    finish = MIS_Debug_Finish_BridgeReached;
    enter = MIS_Debug_Enter_DestroyedBridge;
};

instance MIS_STAGE_PLANKS(MIS_StoryDebugStage)
{
    id = "PLANKS";
    clear = MIS_Debug_Clear_DestroyedBridge;
    finish = MIS_Debug_Finish_DestroyedBridge;
    enter = MIS_Debug_Enter_Planks;
};

instance MIS_STAGE_HUNT(MIS_StoryDebugStage)
{
    id = "HUNT";
    clear = MIS_Debug_Clear_Hunt;
    finish = MIS_Debug_Finish_Hunt;
    enter = MIS_Debug_Enter_Hunt;
};

instance MIS_STAGE_ROAD(MIS_StoryDebugStage)
{
    id = "ROAD";
    clear = MIS_Debug_Clear_PathAboveAbyss;
    finish = MIS_Debug_Finish_RoadRockslide;
    enter = MIS_Debug_Enter_RoadRockslide;
};

instance MIS_STAGE_SLOPE(MIS_StoryDebugStage)
{
    id = "SLOPE";
    clear = MIS_Debug_Clear_PathAboveAbyss;
    finish = MIS_Debug_Finish_Slope;
    enter = MIS_Debug_Enter_Slope;
};

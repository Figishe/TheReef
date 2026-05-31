CLASS MIS_StoryDebugStage
{
    VAR STRING id;
    VAR FUNC clear;          // remove facts for canonical reset
    VAR FUNC finish;         // set only story completion facts
    VAR FUNC enter;          // set scene/routines to continue from here
};

const int MIS_DBG_OUTCOME_DEFAULT = 0;
const int MIS_DBG_OUTCOME_BARN = 1;
const int MIS_DBG_OUTCOME_GROTTO = 2;
const int MIS_DBG_OUTCOME_MOLERAT = 1;
const int MIS_DBG_OUTCOME_SHADOWBEAST = 2;

var int MIS_DebugOutcome_DestroyedBridge;
var int MIS_DebugOutcome_Hunt;

func void MIS_Debug_NoOp()
{
};

func void MIS_Debug_SetKnowsInfo(var int infoInstance, var int told)
{
    var oCInfo info;
    info = _^(MEM_InstGetOffset(infoInstance) - oCInfo_C_INFO_Offset);
    info.told = told;
};

func void Debug_SetKnowsInfo(var int infoInstance)
{
    MIS_Debug_SetKnowsInfo(infoInstance, TRUE);
};

func void MIS_Debug_ClearInfo_All()
{
    MIS_Debug_SetKnowsInfo(DIA_Baron_Criminal, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_Hello, FALSE);

    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalBoat, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalWreck, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalCargo, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ArrivalRigger, FALSE);

    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_HiringConcerns, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_RiggerPayment, FALSE);

    MIS_Debug_SetKnowsInfo(DIA_Baron_ReachDestroyedBridge, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ReachDestroyedBridge, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksIdeasWhere, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksOnCape, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInCapeGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SearchPlanksTooFar, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksAlreadyFound, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_PlanksFoundButNotDelivered, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksDelivered, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_BridgeOvercome, FALSE);

    MIS_Debug_SetKnowsInfo(DIA_Baron_GoHunt, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntShadowbeastDead, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratHoleOutside, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratsDead, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Hunt_Butcher_Molerat, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Shadowbeast_HuntButcherShadowbeast, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_Jerky, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntFinallyMeat, FALSE);

    MIS_Debug_SetKnowsInfo(DIA_Baron_RoadRockslideObserve, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_FoolBaron, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, FALSE);

    MIS_Debug_SetKnowsInfo(DIA_Rigger_GrottoArmorFoundAlone, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_GrottoArmorStatus, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_BarnArmorStatus, FALSE);
};

func void MIS_Debug_Clear_Intro()
{
    ArrivedToReefCoast = FALSE;
};

func void MIS_Debug_Clear_Arrival()
{
    Arrival_FirewaransObserved = FALSE;
    Arrival_DeadFishObserved = FALSE;
    Arrival_DeadSharkObserved = FALSE;
};

func void MIS_Debug_Clear_RiggersGreed()
{
};

func void MIS_Debug_Clear_DestroyedBridge()
{
    PlanksFoundInGrotto = FALSE;
    PlanksFoundInBarn = FALSE;
    PlanksDelivered = FALSE;
    BridgeSeen = FALSE;
    BridgeRepaired = FALSE;
    RopeBridgeObserved = FALSE;
    DestroyedBridge_IdeasProposed = 0;
    Rigger_SearchPlanksTooFarComment = FALSE;
};

func void MIS_Debug_Clear_Hunt()
{
    Hunt_Butcher_Active = FALSE;
    Hunt_Butcher_Done = FALSE;
    shadowbeastKilledNearBaron = FALSE;
};

func void MIS_Debug_Clear_PathAboveAbyss()
{
    RiggerFoolBaronAnswered = FALSE;
    PathAboveAbyssRiggerDown = FALSE;
    PathAboveAbyssHeroDown = FALSE;
};

func void MIS_Debug_ResetStory()
{
    MIS_DebugOutcome_DestroyedBridge = MIS_DBG_OUTCOME_DEFAULT;
    MIS_DebugOutcome_Hunt = MIS_DBG_OUTCOME_DEFAULT;

    MIS_Debug_ClearInfo_All();
    MIS_Debug_Clear_Intro();
    MIS_Debug_Clear_Arrival();
    MIS_Debug_Clear_RiggersGreed();
    MIS_Debug_Clear_DestroyedBridge();
    MIS_Debug_Clear_Hunt();
    MIS_Debug_Clear_PathAboveAbyss();
};

func void MIS_Debug_PrepareActors()
{
    Npc_ClearAIQueue(hero);
    Npc_ClearAIQueue(Baron);
    Npc_ClearAIQueue(Rigger);

    AI_StandUpQuick(hero);
    AI_StandUpQuick(Baron);
    AI_StandUpQuick(Rigger);

    Baron.aivar[AIV_PARTYMEMBER] = FALSE;
    Rigger.aivar[AIV_PARTYMEMBER] = FALSE;
};

func void MIS_Debug_Finish_Intro()
{
    ArrivedToReefCoast = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_Criminal, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_Hello, TRUE);
};

func void MIS_Debug_Finish_Arrival()
{
    MIS_Debug_Finish_Intro();

    Arrival_FirewaransObserved = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalBoat, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalWreck, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalCargo, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ArrivalRigger, TRUE);
};

func void MIS_Debug_Finish_RiggersGreed()
{
    MIS_Debug_Finish_Arrival();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, TRUE);
};

func void MIS_Debug_Finish_BridgeReached()
{
    MIS_Debug_Finish_Arrival();

    BridgeSeen = TRUE;
    DestroyedBridge_IdeasProposed = 3;
    MIS_Debug_SetKnowsInfo(DIA_Baron_ReachDestroyedBridge, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ReachDestroyedBridge, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksIdeasWhere, TRUE);
};

func void MIS_Debug_Finish_DestroyedBridge_Barn()
{
    MIS_Debug_Finish_BridgeReached();

    PlanksFoundInBarn = TRUE;
    PlanksFoundInGrotto = FALSE;
    PlanksDelivered = TRUE;

    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksOnCape, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInCapeGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksDelivered, TRUE);
};

func void MIS_Debug_Finish_DestroyedBridge_Grotto()
{
    MIS_Debug_Finish_BridgeReached();

    PlanksFoundInGrotto = TRUE;
    PlanksFoundInBarn = FALSE;
    PlanksDelivered = TRUE;

    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksOnCape, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInCapeGrotto, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInGrotto, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksDelivered, TRUE);
};

func void MIS_Debug_Finish_DestroyedBridge()
{
    if (MIS_DebugOutcome_DestroyedBridge == MIS_DBG_OUTCOME_GROTTO)
    {
        MIS_Debug_Finish_DestroyedBridge_Grotto();
    }
    else
    {
        MIS_Debug_Finish_DestroyedBridge_Barn();
    };
};

func void MIS_Debug_Finish_Hunt_Molerat()
{
    MIS_Debug_Finish_DestroyedBridge();

    BridgeRepaired = TRUE;
    RopeBridgeObserved = TRUE;
    Hunt_Butcher_Active = FALSE;
    Hunt_Butcher_Done = TRUE;

    shadowbeastKilledNearBaron = FALSE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntShadowbeastDead, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Shadowbeast_HuntButcherShadowbeast, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_GoHunt, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratHoleOutside, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratsDead, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Hunt_Butcher_Molerat, TRUE);
};

func void MIS_Debug_Finish_Hunt_Shadowbeast()
{
    MIS_Debug_Finish_DestroyedBridge();

    BridgeRepaired = TRUE;
    RopeBridgeObserved = TRUE;
    Hunt_Butcher_Active = FALSE;
    Hunt_Butcher_Done = TRUE;
    shadowbeastKilledNearBaron = TRUE;

    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratHoleOutside, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratsDead, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Hunt_Butcher_Molerat, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_GoHunt, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntShadowbeastDead, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Shadowbeast_HuntButcherShadowbeast, TRUE);
};

func void MIS_Debug_Finish_Hunt()
{
    if (MIS_DebugOutcome_Hunt == MIS_DBG_OUTCOME_SHADOWBEAST)
    {
        MIS_Debug_Finish_Hunt_Shadowbeast();
    }
    else
    {
        MIS_Debug_Finish_Hunt_Molerat();
    };
};

func void MIS_Debug_Finish_BridgeOvercome()
{
    MIS_Debug_Finish_Hunt();

    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntFinallyMeat, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_BridgeOvercome, TRUE);
};

func void MIS_Debug_Finish_RoadRockslide()
{
    MIS_Debug_Finish_BridgeOvercome();

    RiggerFoolBaronAnswered = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_RoadRockslideObserve, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_FoolBaron, TRUE);
};

func void MIS_Debug_Finish_Slope()
{
    MIS_Debug_Finish_RoadRockslide();

    PathAboveAbyssRiggerDown = TRUE;
    PathAboveAbyssHeroDown = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, TRUE);
};

func void MIS_Debug_Enter_Start()
{
    MIS_Debug_PrepareActors();
    AI_Teleport(hero, "BALCONY_HERO");
    AI_Teleport(Baron, "WP_BALCONY_04");
    AI_Teleport(Rigger, "BAY_RIGGER");
};

func void MIS_Debug_Enter_Intro()
{
    MIS_Debug_PrepareActors();
    AI_Teleport(hero, "BALCONY_HERO");
    AI_Teleport(Baron, "WP_BALCONY_04");
    AI_Teleport(Rigger, "BAY_RIGGER");
};

func void MIS_Debug_Enter_Arrival()
{
    MIS_Debug_PrepareActors();
    Npc_ExchangeRoutine(Baron, "arrival");
    Npc_ExchangeRoutine(Rigger, "arrival");
    AI_Teleport(hero, "TO_REEFCOAST");
    AI_Teleport(Baron, "ARRIVAL_BARON");
    AI_Teleport(Rigger, "ARRIVAL_RIGGER");
};

func void MIS_Debug_Enter_DestroyedBridge()
{
    MIS_Debug_PrepareActors();
    Baron.aivar[AIV_PARTYMEMBER] = TRUE;
    Rigger.aivar[AIV_PARTYMEMBER] = TRUE;
    Npc_ExchangeRoutine(Baron, "to_bridge");
    Npc_ExchangeRoutine(Rigger, "to_bridge");
    AI_Teleport(hero, "BRIDGE_OBSERVE_BARON");
    AI_Teleport(Baron, "BRIDGE_OBSERVE_BARON");
    AI_Teleport(Rigger, "BRIDGE_OBSERVE_RIGGER");
};

func void MIS_Debug_Enter_Planks()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_Finish_BridgeReached();
    Npc_ExchangeRoutine(Baron, "wait_bridge_repair");
    Npc_ExchangeRoutine(Rigger, "follow_seek_planks_SEEK_PLANKS_OBSERVE_BARN");
    AI_Teleport(hero, "SEEK_PLANKS_OBSERVE_BARN");
    AI_Teleport(Baron, "BRIDGE_WAIT_BARON");
    AI_Teleport(Rigger, "SEEK_PLANKS_OBSERVE_BARN");
};

func void MIS_Debug_Enter_BridgeDone()
{
    MIS_Debug_PrepareActors();
    Npc_ExchangeRoutine(Baron, "planks_delivered");
    Npc_ExchangeRoutine(Rigger, "repair_bridge");
    AI_Teleport(hero, "BRIDGE_REPAIR_HERO");
    AI_Teleport(Baron, "BRIDGE_BARON_PLANKS_DELIVERED");
    AI_Teleport(Rigger, "BRIDGE_REPAIR_RIGGER");
};

func void MIS_Debug_Enter_Hunt()
{
    MIS_Debug_PrepareActors();
    Baron.aivar[AIV_PARTYMEMBER] = TRUE;
    Npc_ExchangeRoutine(Baron, "hunt");
    Npc_ExchangeRoutine(Rigger, "repair_bridge");
    AI_Teleport(hero, "HUNT_MOLERAT_HOLE");
    AI_Teleport(Baron, "HUNT_MOLERAT_HOLE");
    AI_Teleport(Rigger, "BRIDGE_REPAIR_RIGGER");
};

func void MIS_Debug_Enter_HuntDone()
{
    MIS_Debug_PrepareActors();
    Npc_ExchangeRoutine(Baron, "bridge_repaired");
    Npc_ExchangeRoutine(Rigger, "bridge_repaired");
    AI_Teleport(hero, "BRIDGE_REPAIRED_BARON");
    AI_Teleport(Baron, "BRIDGE_REPAIRED_BARON");
    AI_Teleport(Rigger, "BRIDGE_REPAIRED_RIGGER");
};

func void MIS_Debug_Enter_RoadRockslide()
{
    MIS_Debug_PrepareActors();
    Npc_ExchangeRoutine(Baron, "road_rockslide");
    Npc_ExchangeRoutine(Rigger, "road_rockslide");
    AI_Teleport(hero, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "ROAD_ROCKSLIDE_RIGGER");
};

func void MIS_Debug_Enter_Slope()
{
    MIS_Debug_PrepareActors();
    Npc_ExchangeRoutine(Baron, "road_rockslide_headache");
    Npc_ExchangeRoutine(Rigger, "slope_approach");
    AI_Teleport(hero, "SLOPE_APPROACH_RIGGER");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "SLOPE_APPROACH_RIGGER");
};

func void MIS_Debug_Enter_SlopeDone()
{
    MIS_Debug_PrepareActors();
    Npc_ExchangeRoutine(Baron, "road_rockslide_headache");
    Npc_ExchangeRoutine(Rigger, "slope_below");
    AI_Teleport(hero, "SLOPE_RIGGER_BELOW");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "SLOPE_RIGGER_BELOW");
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
        MIS_Debug_SetKnowsInfo(DIA_Rigger_GrottoArmorFoundAlone, TRUE);
        MIS_Debug_SetKnowsInfo(DIA_Baron_GrottoArmorStatus, TRUE);
        return TRUE;
    };

    if (Hlp_StrCmp(name, "ARMOR_BARN"))
    {
        MIS_Debug_SetKnowsInfo(DIA_Rigger_BarnArmorStatus, TRUE);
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

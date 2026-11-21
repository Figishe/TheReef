// Apply this outcome only where the checkpoint has already resolved the quest.
func void StoryDebug_FinishCrossbow()
{
    if (DbgCrossbowReturned)
    {
        MIS_Debug_Finish_Crossbow();
    }
    else
    {
        MIS_Debug_Fail_Crossbow();
    };
};

func void StoryDebug_FinishChapter(var int chapter)
{
    if chapter >= 1
    {
        MIS_Debug_Finish_Intro();
        MIS_Debug_Finish_Arrival();
        MIS_Debug_Finish_DestroyedBridge();
        MIS_Debug_Finish_Hunt();
    };

    if chapter >= 2
    {
        MIS_Debug_Finish_Detour();
        MIS_Debug_Finish_Headache();
        MIS_Debug_Finish_WindCatcher();
        MIS_Debug_Finish_Rivals();
        StoryDebug_FinishCrossbow();
        MIS_Debug_Finish_Ascent();
    };
};

func void StoryDebug_Goto_IntroDeparture()
{
    MIS_Debug_Clear_Intro();
    MIS_Debug_SetKnowsInfo(DIA_Baron_Criminal, true);
    MIS_Debug_PrepareActors();

    Npc_ExchangeRoutine(Baron, "departure_stay");
    Npc_ExchangeRoutine(Rigger, "start");
    AI_Teleport(Baron, "BAY_03");
    AI_Teleport(Rigger, "BAY_RIGGER");
    AI_Teleport(hero, "BAY_02");
    AI_TurnToNpc(hero, Rigger);
};

func void StoryDebug_Goto_Bridge()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Enter_DestroyedBridge();
};

func void StoryDebug_Goto_Barn()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Enter_DestroyedBridge_Barn();
};

func void StoryDebug_Goto_Hunt()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Apply_DestroyedBridge_BarnPlanks();
    MIS_Debug_Enter_Hunt();
};

func void StoryDebug_Goto_Detour()
{
    StoryDebug_FinishChapter(1);
    MIS_Debug_Enter_Detour();
};

func void StoryDebug_Goto_Slope()
{
    StoryDebug_FinishChapter(1);
    MIS_Debug_Enter_Slope();
};

func void StoryDebug_Goto_Wreck()
{
    StoryDebug_FinishChapter(1);
    MIS_Debug_Enter_Wreck();
};

func void StoryDebug_Goto_Camp()
{
    StoryDebug_FinishChapter(1);
    MIS_Debug_Enter_CampReached();
};

func void StoryDebug_Goto_Crossbow()
{
    StoryDebug_FinishChapter(1);
    MIS_Debug_Finish_Detour();

    MIS_Headache_status = MIS_ACTIVE;
    MIS_WindCatcher_status = MIS_ACTIVE;
    MIS_Ascent_status = MIS_ACTIVE;
    MIS_Ascent_Level = 1;
    MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsStolen, FALSE);
    if (Npc_HasItems(hero, ItPl_HeadacheHerb) > 0)
    {
        Npc_RemoveInvItems(
            hero,
            ItPl_HeadacheHerb,
            Npc_HasItems(hero, ItPl_HeadacheHerb)
        );
    };
    CreateInvItems(hero, ItPl_HeadacheHerb, 1);
    MIS_Debug_Enter_Crossbow();
};

func void StoryDebug_Goto_Foliant()
{
    StoryDebug_FinishChapter(1);
    MIS_Debug_Finish_Detour();
    MIS_Debug_Finish_Headache();

    MIS_WindCatcher_status = MIS_ACTIVE;
    MIS_Debug_Apply_CrossbowStolen();
    MIS_Debug_Enter_Foliant();
};

func void StoryDebug_PrepareAscent2()
{
    StoryDebug_FinishChapter(1);
    MIS_Debug_Finish_Detour();
    MIS_Debug_Finish_Headache();
    MIS_Debug_Finish_WindCatcher();
    StoryDebug_FinishCrossbow();
    MIS_Debug_Enter_Ascent2();
};

func void StoryDebug_Goto_RivalsNegotiate()
{
    StoryDebug_PrepareAscent2();
    MIS_Debug_Enter_RivalsNegotiation_Conflict();
};

func void StoryDebug_Goto_ShipDoor()
{
    StoryDebug_FinishChapter(2);
    MIS_Debug_Enter_CargoShipDoor();
};

func void StoryDebug_Goto_Chain()
{
    StoryDebug_FinishChapter(2);
    MIS_Debug_Enter_CargoChain();
};


func void StoryDebug_Goto_ShipDescent()
{
    StoryDebug_FinishChapter(2);
    MIS_Debug_Enter_CargoShipDescent();
};

func void StoryDebug_Goto_Final_Grotto()
{
    StoryDebug_Goto_ShipDescent();
    MIS_Debug_Finish_Cargo();
    MIS_Debug_RiggersGreed_HeroWillHelp();
    MIS_Debug_Enter_Final_Grotto();
};

func void StoryDebug_Goto_Final_Winch()
{
    StoryDebug_Goto_ShipDescent();
    MIS_Debug_Finish_Cargo();
    MIS_Debug_RiggersGreed_HeroWillHelp();
    MIS_Debug_Enter_Final_Winch();
};

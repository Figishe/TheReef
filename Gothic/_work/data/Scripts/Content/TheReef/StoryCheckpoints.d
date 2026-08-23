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
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
    MIS_Debug_Enter_Detour();
};

func void StoryDebug_Goto_Slope()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
    MIS_Debug_Enter_Slope();
};

func void StoryDebug_Goto_Wreck()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
    MIS_Debug_Enter_Wreck();
};

func void StoryDebug_Goto_Camp()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
    MIS_Debug_Enter_CampReached();
};

func void StoryDebug_Goto_Crossbow()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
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
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
    MIS_Debug_Finish_Detour();
    MIS_Debug_Finish_Headache();

    MIS_WindCatcher_status = MIS_ACTIVE;
    MIS_Debug_Apply_CrossbowStolen();
    MIS_Debug_Enter_Foliant();
};

func void StoryDebug_Goto_Ascent2()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
    MIS_Debug_Finish_Detour();
    MIS_Debug_Finish_Headache();
    MIS_Debug_Finish_WindCatcher();
    MIS_Debug_Apply_CrossbowStolen();
    MIS_Crossbow_status = MIS_FAILED;
    MIS_Debug_Enter_Ascent2();
};

func void StoryDebug_Goto_ShipDoor()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
    MIS_Debug_Finish_Detour();
    MIS_Debug_Finish_Headache();
    MIS_Debug_Finish_WindCatcher();
    MIS_Debug_Apply_CrossbowStolen();
    MIS_Crossbow_status = MIS_FAILED;
    MIS_Debug_Finish_Ascent();
    MIS_Debug_Enter_CargoShipDoor();
};

func void StoryDebug_Goto_Chain()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
    MIS_Debug_Finish_Detour();
    MIS_Debug_Finish_Headache();
    MIS_Debug_Finish_WindCatcher();
    MIS_Debug_Apply_CrossbowStolen();
    MIS_Crossbow_status = MIS_FAILED;
    MIS_Debug_Finish_Ascent();
    MIS_Debug_Enter_CargoChain();
};


func void StoryDebug_Goto_ShipDescent()
{
    MIS_Debug_Finish_Intro();
    MIS_Debug_Finish_Arrival();
    MIS_Debug_Finish_DestroyedBridge();
    MIS_Debug_Finish_Hunt();
    MIS_Debug_Finish_Detour();
    MIS_Debug_Finish_Headache();
    MIS_Debug_Finish_WindCatcher();
    MIS_Debug_Apply_CrossbowStolen();
    MIS_Crossbow_status = MIS_FAILED;
    MIS_Debug_Finish_Ascent();
    MIS_Debug_Enter_CargoShipDescent();
};

func void StoryDebug_Goto_Final_Grotto(var int greedScore, var int fearScore)
{
    StoryDebug_Goto_ShipDescent();
    MIS_Debug_Finish_Cargo();
    MIS_Debug_Enter_Final_Grotto(greedScore, fearScore);
};

func void StoryDebug_Goto_Final_GrottoGreed()
{
    StoryDebug_Goto_Final_Grotto(100, 0);
};

func void StoryDebug_Goto_Final_GrottoNeutral()
{
    StoryDebug_Goto_Final_Grotto(0, 0);
};

func void StoryDebug_Goto_Final_GrottoFear()
{
    StoryDebug_Goto_Final_Grotto(0, 100);
};

func void StoryDebug_Goto_Final_Winch()
{
    StoryDebug_Goto_ShipDescent();
    MIS_Debug_Finish_Cargo();
    MIS_Debug_Enter_Final_Winch();
};

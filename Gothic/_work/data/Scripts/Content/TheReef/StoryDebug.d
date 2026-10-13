const string STORY_DEBUG_HELP = "goto story bridge|barn|hunt|detour|slope|wreck|camp|crossbow|foliant|rivals_negotiate_crossbow|rivals_negotiate_melee|ascent2|ship_door|chain|ship_descent|final_greed|final_neutral|final_fear|final_winch";

func void StoryDebug_EnsureHasItem(var C_NPC npc, var int itemInstance)
{
    if (Npc_HasItems(npc, itemInstance) == 0)
    {
        CreateInvItems(npc, itemInstance, 1);
    };
};

func void StoryDebug_EnsureHasItems(var C_NPC npc, var int itemInstance, var int amountNeeded)
{
    var int amountHas; amountHas = Npc_HasItems(npc, itemInstance);
    if (amountHas < amountNeeded)
    {
        CreateInvItems(npc, itemInstance, amountNeeded - amountHas);
    };
};

func void StoryDebug_PrepareHeroForChapter(var int chapter)
{
    if (chapter == 1)
    {
        hero.attribute[ATR_STRENGTH] = 13;
        hero.attribute[ATR_DEXTERITY] = 13;

        StoryDebug_EnsureHasItem(hero, RF_ARMOR_BARN);
        StoryDebug_EnsureHasItem(hero, RF_ARMOR_GROTTO);
        StoryDebug_EnsureHasItem(hero, ItMwRf_1H_Sword_Short_04);
        StoryDebug_EnsureHasItem(hero, ITMWRF_2H_STAFF_03);
        StoryDebug_EnsureHasItem(hero, ItRwRf_Bow_Small_02);
        StoryDebug_EnsureHasItems(hero, ItAmArrow, 20);
        StoryDebug_EnsureHasItems(hero, ItFo_Plants_mushroom_02, 5);
    }
    else if (chapter == 2)
    {
        // Neutral profile at the chapter 2 entry after the wreck reveal.
        RiggerMoral_GreedScore = 70;
        RiggerMoral_FearScore = 75;
        RiggerMoral_FinalConfrontation = false;

        // Median at the chapter 2 detour entry in the Balancer progression report.
        hero.attribute[ATR_STRENGTH] = 23;
        hero.attribute[ATR_DEXTERITY] = 20;
        hero.attribute[ATR_MANA_MAX] = 20;
        hero.attribute[ATR_MANA] = 20;
        hero.attribute[ATR_HITPOINTS_MAX] = 60;
        hero.attribute[ATR_HITPOINTS] = 60;
        hero.protection[PROT_EDGE] = 10;
        hero.protection[PROT_BLUNT] = 10;

        StoryDebug_EnsureHasItem(hero, RF_ARMOR_BARN);
        StoryDebug_EnsureHasItem(hero, RF_ARMOR_GROTTO);
        StoryDebug_EnsureHasItem(hero, ITMWRF_1H_MACE_01);
        StoryDebug_EnsureHasItem(hero, ITMWRF_1H_MACE_02);
        StoryDebug_EnsureHasItem(hero, ITMWRF_1H_SWORD_LONG_01);
        StoryDebug_EnsureHasItem(hero, ITMWRF_2H_STAFF_03);
        StoryDebug_EnsureHasItem(hero, ItMwRf_2H_Sword_Old_01);
        StoryDebug_EnsureHasItem(hero, ITRWRF_BOW_SMALL_05);
        StoryDebug_EnsureHasItems(hero, ItAmArrow, 20);
        StoryDebug_EnsureHasItems(hero, ItFo_Plants_mushroom_02, 5);
    }
    else if (chapter == 3)
    {
        // Force debug invulnerability without toggling an already active god mode.
        hero.flags = hero.flags | NPC_FLAG_IMMORTAL;

        // Median at the chapter 3 entry (foliant stage exit) in the Balancer progression report.
        hero.attribute[ATR_STRENGTH] = 33;
        hero.attribute[ATR_DEXTERITY] = 28;
        hero.attribute[ATR_MANA_MAX] = 20;
        hero.attribute[ATR_MANA] = 20;
        hero.attribute[ATR_HITPOINTS_MAX] = 65;
        hero.attribute[ATR_HITPOINTS] = 65;
        hero.protection[PROT_EDGE] = 31;
        hero.protection[PROT_BLUNT] = 31;

        StoryDebug_EnsureHasItem(hero, RF_ARMOR_BARN);
        StoryDebug_EnsureHasItem(hero, RF_ARMOR_GROTTO);
        StoryDebug_EnsureHasItem(hero, ITMWRF_1H_SWORD_LONG_01);
        StoryDebug_EnsureHasItem(hero, ITMWRF_2H_SWORD_LIGHT_02);
        StoryDebug_EnsureHasItem(hero, ITRWRF_BOW_SMALL_05);
        StoryDebug_EnsureHasItem(hero, ITRWRF_BOW_LONG_03);
        StoryDebug_EnsureHasItems(hero, ItAmArrow, 20);
        StoryDebug_EnsureHasItems(hero, ItFo_Plants_mushroom_02, 5);
    };
};

func int StoryDebug_ApplyCheckpoint(var string checkpoint)
{
    checkpoint = STR_Upper(checkpoint);

    if (Hlp_StrCmp(checkpoint, "BRIDGE"))
    {
        StoryDebug_Goto_Bridge();
    }
    else if (Hlp_StrCmp(checkpoint, "BARN"))
    {
        StoryDebug_PrepareHeroForChapter(1);
        StoryDebug_Goto_Barn();
    }
    else if (Hlp_StrCmp(checkpoint, "HUNT"))
    {
        StoryDebug_PrepareHeroForChapter(1);
        StoryDebug_Goto_Hunt();
    }
    else if (Hlp_StrCmp(checkpoint, "DETOUR"))
    {
        StoryDebug_PrepareHeroForChapter(1);
        StoryDebug_Goto_Detour();
    }
    else if (Hlp_StrCmp(checkpoint, "SLOPE"))
    {
        StoryDebug_PrepareHeroForChapter(1);
        StoryDebug_Goto_Slope();
    }
    else if (Hlp_StrCmp(checkpoint, "WRECK"))
    {
        StoryDebug_PrepareHeroForChapter(1);
        StoryDebug_Goto_Wreck();
    }
    else if (Hlp_StrCmp(checkpoint, "CAMP"))
    {
        StoryDebug_PrepareHeroForChapter(2);
        StoryDebug_Goto_Camp();
    }
    else if (Hlp_StrCmp(checkpoint, "CROSSBOW"))
    {
        StoryDebug_PrepareHeroForChapter(2);
        StoryDebug_Goto_Crossbow();
    }
    else if (Hlp_StrCmp(checkpoint, "FOLIANT"))
    {
        StoryDebug_PrepareHeroForChapter(2);
        StoryDebug_Goto_Foliant();
    }
    else if (Hlp_StrCmp(checkpoint, "RIVALS_NEGOTIATE_CROSSBOW"))
    {
        StoryDebug_PrepareHeroForChapter(2);
        StoryDebug_Goto_RivalsNegotiateCrossbow();
    }
    else if (Hlp_StrCmp(checkpoint, "RIVALS_NEGOTIATE_MELEE"))
    {
        StoryDebug_PrepareHeroForChapter(2);
        StoryDebug_Goto_RivalsNegotiateMelee();
    }
    else if (Hlp_StrCmp(checkpoint, "ASCENT2"))
    {
        MIS_Debug_Fail_Crossbow();
        StoryDebug_PrepareHeroForChapter(3);
        StoryDebug_Goto_Ascent2();
    }
    else if (Hlp_StrCmp(checkpoint, "SHIP_DOOR"))
    {
        StoryDebug_PrepareHeroForChapter(3);
        StoryDebug_Goto_ShipDoor();
    }
    else if (Hlp_StrCmp(checkpoint, "CHAIN"))
    {
        StoryDebug_PrepareHeroForChapter(3);
        StoryDebug_Goto_Chain();
    }
    else if (Hlp_StrCmp(checkpoint, "SHIP_DESCENT"))
    {
        StoryDebug_PrepareHeroForChapter(3);
        StoryDebug_Goto_ShipDescent();
    }
    else if (Hlp_StrCmp(checkpoint, "FINAL_GREED"))
    {
        StoryDebug_PrepareHeroForChapter(3);
        StoryDebug_Goto_Final_GrottoGreed();
    }
    else if (Hlp_StrCmp(checkpoint, "FINAL_NEUTRAL"))
    {
        StoryDebug_PrepareHeroForChapter(3);
        StoryDebug_Goto_Final_GrottoNeutral();
    }
    else if (Hlp_StrCmp(checkpoint, "FINAL_FEAR"))
    {
        StoryDebug_PrepareHeroForChapter(3);
        StoryDebug_Goto_Final_GrottoFear();
    }
    else if (Hlp_StrCmp(checkpoint, "FINAL_WINCH"))
    {
        StoryDebug_PrepareHeroForChapter(3);
        StoryDebug_Goto_Final_Winch();
    }
    else
    {
        return FALSE;
    };

    return TRUE;
};

func void StoryDebug_ApplyConfiguredCheckpoint()
{
    if (DbgStoryCheckpointApplied)
    {
        return;
    };

    if (Hlp_StrCmp(DbgStorySkipStage, ""))
    {
        return;
    };

    DbgStoryCheckpointApplied = StoryDebug_ApplyCheckpoint(DbgStorySkipStage);
};

func string CC_GotoStory(var string param)
{
    var int splitCount; splitCount = STR_SplitCount(param, " ");

    if (splitCount != 2)
    {
        return STORY_DEBUG_HELP;
    };

    var string checkpoint;
    checkpoint = STR_Upper(STR_Split(param, " ", 1));

    if (Hlp_StrCmp(checkpoint, "HELP"))
    {
        return STORY_DEBUG_HELP;
    };

    if (!StoryDebug_ApplyCheckpoint(checkpoint))
    {
        return STORY_DEBUG_HELP;
    };

    RememberTheReefDebugStage(checkpoint);

    return ConcatStrings("Story checkpoint applied: ", checkpoint);
};

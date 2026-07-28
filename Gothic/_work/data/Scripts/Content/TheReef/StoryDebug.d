const string STORY_DEBUG_HELP = "goto story bridge|barn|hunt|slope|wreck|camp|crossbow|foliant";

func void StoryDebug_PrepareChapterTwoHero()
{
    hero.attribute[ATR_STRENGTH] = 20;
    hero.attribute[ATR_DEXTERITY] = 20;

    if (Npc_HasItems(hero, RF_ARMOR_BARN) == 0)
    {
        CreateInvItems(hero, RF_ARMOR_BARN, 1);
    };

    if (Npc_HasItems(hero, ItMwRf_1H_Sword_01) == 0)
    {
        CreateInvItems(hero, ItMwRf_1H_Sword_01, 1);
    };

    AI_EquipBestMeleeWeapon(hero);
    AI_EquipBestRangedWeapon(hero);
    AI_EquipBestArmor(hero);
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
        StoryDebug_Goto_Barn();
    }
    else if (Hlp_StrCmp(checkpoint, "HUNT"))
    {
        StoryDebug_Goto_Hunt();
    }
    else if (Hlp_StrCmp(checkpoint, "SLOPE"))
    {
        StoryDebug_PrepareChapterTwoHero();
        StoryDebug_Goto_Slope();
    }
    else if (Hlp_StrCmp(checkpoint, "WRECK"))
    {
        StoryDebug_PrepareChapterTwoHero();
        StoryDebug_Goto_Wreck();
    }
    else if (Hlp_StrCmp(checkpoint, "CAMP"))
    {
        StoryDebug_PrepareChapterTwoHero();
        StoryDebug_Goto_Camp();
    }
    else if (Hlp_StrCmp(checkpoint, "CROSSBOW"))
    {
        StoryDebug_PrepareChapterTwoHero();
        StoryDebug_Goto_Crossbow();
    }
    else if (Hlp_StrCmp(checkpoint, "FOLIANT"))
    {
        StoryDebug_PrepareChapterTwoHero();
        StoryDebug_Goto_Foliant();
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

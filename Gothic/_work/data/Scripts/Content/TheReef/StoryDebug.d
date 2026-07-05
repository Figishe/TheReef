const string STORY_DEBUG_HELP = "goto story bridge|hunt|slope|wreck|camp|crossbow|foliant";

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

    if (Hlp_StrCmp(checkpoint, "BRIDGE"))
    {
        StoryDebug_Goto_Bridge();
    }
    else if (Hlp_StrCmp(checkpoint, "HUNT"))
    {
        StoryDebug_Goto_Hunt();
    }
    else if (Hlp_StrCmp(checkpoint, "SLOPE"))
    {
        StoryDebug_Goto_Slope();
    }
    else if (Hlp_StrCmp(checkpoint, "WRECK"))
    {
        StoryDebug_Goto_Wreck();
    }
    else if (Hlp_StrCmp(checkpoint, "CAMP"))
    {
        StoryDebug_Goto_Camp();
    }
    else if (Hlp_StrCmp(checkpoint, "CROSSBOW"))
    {
        StoryDebug_Goto_Crossbow();
    }
    else if (Hlp_StrCmp(checkpoint, "FOLIANT"))
    {
        StoryDebug_Goto_Foliant();
    }
    else
    {
        return STORY_DEBUG_HELP;
    };

    return ConcatStrings("Story checkpoint applied: ", checkpoint);
};

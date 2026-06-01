var int frozenTime;
var int WorldTime_CommandHour;
var int WorldTime_CommandMinute;

func int WorldTime_IsDigits(var string value) {
    var int len; len = STR_Len(value);

    if (len <= 0)
    {
        return FALSE;
    };

    var int i; i = 0;
    var int loopStart; loopStart = MEM_StackPos.position;

    if (i < len)
    {
        var int chr; chr = STR_GetCharAt(value, i);

        if ((chr < 48) || (chr > 57))
        {
            return FALSE;
        };

        i += 1;
        MEM_StackPos.position = loopStart;
    };

    return TRUE;
};

func string WorldTime_FormatClock(var int hour, var int minute) {
    var string hourText; hourText = IntToString(hour);
    var string minuteText; minuteText = IntToString(minute);

    if (hour < 10)
    {
        hourText = ConcatStrings("0", hourText);
    };

    if (minute < 10)
    {
        minuteText = ConcatStrings("0", minuteText);
    };

    return ConcatStrings(ConcatStrings(hourText, ":"), minuteText);
};

func int WorldTime_ParseConsoleArgs(var string param) {
    var int splitCount; splitCount = STR_SplitCount(param, " ");

    if (splitCount != 3)
    {
        return FALSE;
    };

    var string hourArg; hourArg = STR_Split(param, " ", 1);
    var string minuteArg; minuteArg = STR_Split(param, " ", 2);

    if ((!WorldTime_IsDigits(hourArg)) || (!WorldTime_IsDigits(minuteArg)))
    {
        return FALSE;
    };

    WorldTime_CommandHour = STR_ToInt(hourArg);
    WorldTime_CommandMinute = STR_ToInt(minuteArg);

    if ((WorldTime_CommandHour < 0) || (WorldTime_CommandHour > 23))
    {
        return FALSE;
    };

    if ((WorldTime_CommandMinute < 0) || (WorldTime_CommandMinute > 59))
    {
        return FALSE;
    };

    return TRUE;
};

func void FreezeWorldTime() {
    frozenTime = MEM_WorldTimer.worldTime;
    if (!FF_Active(KeepWorldTimeFrozen)) 
    {
        FF_Apply(KeepWorldTimeFrozen);
    };
};

func void UnfreezeWorldTime() {
    if (FF_Active(KeepWorldTimeFrozen)) 
    {
        FF_Remove(KeepWorldTimeFrozen);
    };
};

func void KeepWorldTimeFrozen() {
    MEM_WorldTimer.worldTime = frozenTime;
};

func void SetWorldTimeFrozen(var int hour, var int minute) {
    UnfreezeWorldTime();
    Wld_SetTime(hour, minute);
    FreezeWorldTime();
};

func string CC_GotoTime(var string param) {
    var string firstArg; firstArg = "";

    if (STR_SplitCount(param, " ") > 1)
    {
        firstArg = STR_Upper(STR_Split(param, " ", 1));
    };

    if ((Hlp_StrCmp(firstArg, "")) || (Hlp_StrCmp(firstArg, "HELP")))
    {
        return "goto time <hour> <minute>";
    };

    if (!WorldTime_ParseConsoleArgs(param))
    {
        return "Usage: goto time <hour> <minute> (0-23, 0-59)";
    };

    SetWorldTimeFrozen(WorldTime_CommandHour, WorldTime_CommandMinute);

    return ConcatStrings("World time frozen at ", WorldTime_FormatClock(WorldTime_CommandHour, WorldTime_CommandMinute));
};

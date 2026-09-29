var int frozenTime;
var int WorldTime_CommandHour;
var int WorldTime_CommandMinute;
var int WorldTime_AutoFreezeHour;
var int WorldTime_AutoFreezeMinute;
var int WorldTime_AutoFreezeActive;
var int WorldTime_LogFreezeFramePending;
var int WorldTime_HasFrozenTime;

func int WorldTime_IsValidClock(var int hour, var int minute) {
    if ((hour < 0) || (hour > 23))
    {
        return FALSE;
    };

    if ((minute < 0) || (minute > 59))
    {
        return FALSE;
    };

    return TRUE;
};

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

func void WorldTime_LogState(var string action) {
    var string message; message = ConcatStrings("WorldTime ", action);
    message = ConcatStrings(message, " day=");
    message = ConcatStrings(message, IntToString(MEM_WorldTimer.day));
    message = ConcatStrings(message, " worldTimeBits=");
    message = ConcatStrings(message, IntToString(MEM_WorldTimer.worldTime));
    message = ConcatStrings(message, " frozenTimeBits=");
    message = ConcatStrings(message, IntToString(frozenTime));
    message = ConcatStrings(message, " hasFrozenTime=");
    message = ConcatStrings(message, IntToString(WorldTime_HasFrozenTime));
    message = ConcatStrings(message, " autoFreezeActive=");
    message = ConcatStrings(message, IntToString(WorldTime_AutoFreezeActive));
    message = ConcatStrings(message, " target=");
    message = ConcatStrings(message, WorldTime_FormatClock(WorldTime_AutoFreezeHour, WorldTime_AutoFreezeMinute));
    LogMessage(message);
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
    WorldTime_LogState("FreezeWorldTime enter");
    frozenTime = MEM_WorldTimer.worldTime;
    WorldTime_HasFrozenTime = TRUE;
    WorldTime_LogFreezeFramePending = TRUE;
    if (!FF_Active(KeepWorldTimeFrozen)) 
    {
        FF_Apply(KeepWorldTimeFrozen);
    };
    WorldTime_LogState("FreezeWorldTime exit");
};

func void UnfreezeWorldTime() {
    WorldTime_LogState("UnfreezeWorldTime enter");
    if (FF_Active(KeepWorldTimeFrozen)) 
    {
        FF_Remove(KeepWorldTimeFrozen);
    };
    WorldTime_HasFrozenTime = FALSE;
    WorldTime_LogFreezeFramePending = FALSE;
    WorldTime_LogState("UnfreezeWorldTime exit");
};

func void KeepWorldTimeFrozen() {
    if (WorldTime_LogFreezeFramePending)
    {
        WorldTime_LogState("KeepWorldTimeFrozen first frame before write");
        WorldTime_LogFreezeFramePending = FALSE;
    };
    MEM_WorldTimer.worldTime = frozenTime;
};

func void CancelWorldTimeAutoFreeze() {
    WorldTime_LogState("CancelWorldTimeAutoFreeze enter");
    WorldTime_AutoFreezeActive = FALSE;

    if (FF_Active(WorldTime_UpdateAutoFreeze))
    {
        FF_Remove(WorldTime_UpdateAutoFreeze);
    };
    WorldTime_LogState("CancelWorldTimeAutoFreeze exit");
};

func void SetWorldTimeFrozen(var int hour, var int minute) {
    WorldTime_LogState(ConcatStrings("SetWorldTimeFrozen enter requested=", WorldTime_FormatClock(hour, minute)));
    CancelWorldTimeAutoFreeze();
    UnfreezeWorldTime();
    Wld_SetTime(hour, minute);
    WorldTime_LogState("SetWorldTimeFrozen after Wld_SetTime");
    FreezeWorldTime();
    WorldTime_LogState("SetWorldTimeFrozen exit");
};

func void RunWorldTime() {
    WorldTime_LogState("RunWorldTime enter");
    CancelWorldTimeAutoFreeze();
    UnfreezeWorldTime();
    WorldTime_LogState("RunWorldTime exit");
};

func int WorldTime_IsAutoFreezePending() {
    return WorldTime_AutoFreezeActive;
};

func int WorldTime_IsAtAutoFreezeTarget() {
    return Wld_IsTime(
        WorldTime_AutoFreezeHour,
        WorldTime_AutoFreezeMinute,
        23,
        59
    );
};

func void WorldTime_UpdateAutoFreeze() {
    if (!WorldTime_AutoFreezeActive)
    {
        WorldTime_LogState("WorldTime_UpdateAutoFreeze inactive; removing callback");
        FF_Remove(WorldTime_UpdateAutoFreeze);
        return;
    };

    if (WorldTime_IsAtAutoFreezeTarget())
    {
        WorldTime_LogState("WorldTime_UpdateAutoFreeze target reached");
        WorldTime_AutoFreezeActive = FALSE;

        // Savegame time loses the boundary minute. Freeze one minute past the target.
        var int frozenHour; frozenHour = WorldTime_AutoFreezeHour;
        var int frozenMinute; frozenMinute = WorldTime_AutoFreezeMinute + 1;
        if (frozenMinute >= 60)
        {
            if (frozenHour < 23)
            {
                frozenMinute = 0;
                frozenHour += 1;
            }
            else
            {
                frozenMinute = 59;
            };
        };
        SetWorldTimeFrozen(frozenHour, frozenMinute);
    };
};

func void RunWorldTimeUntilFrozen(var int hour, var int minute) {
    WorldTime_LogState(ConcatStrings("RunWorldTimeUntilFrozen enter requested=", WorldTime_FormatClock(hour, minute)));
    if (!WorldTime_IsValidClock(hour, minute))
    {
        WorldTime_LogState("RunWorldTimeUntilFrozen invalid clock");
        return;
    };

    CancelWorldTimeAutoFreeze();

    WorldTime_AutoFreezeHour = hour;
    WorldTime_AutoFreezeMinute = minute;
    WorldTime_AutoFreezeActive = TRUE;

    UnfreezeWorldTime();
    FF_ApplyOnce(WorldTime_UpdateAutoFreeze);
    WorldTime_LogState("RunWorldTimeUntilFrozen exit");
};

func void RestoreWorldTimeControl() {
    WorldTime_LogState("RestoreWorldTimeControl enter");
    if (WorldTime_IsAutoFreezePending())
    {
        UnfreezeWorldTime();
        FF_ApplyOnce(WorldTime_UpdateAutoFreeze);
        WorldTime_LogState("RestoreWorldTimeControl resumed auto-freeze");
        return;
    };

    if (WorldTime_HasFrozenTime)
    {
        // The saved engine clock is one minute behind; keep the script's exact frozen time.
        MEM_WorldTimer.worldTime = frozenTime;
        WorldTime_LogState("RestoreWorldTimeControl reapplied saved frozenTime");
    };
    FreezeWorldTime();
    WorldTime_LogState("RestoreWorldTimeControl restored freeze");
};

func void StartWorldTimeTransition(var int startHour, var int startMinute, var int stopHour, var int stopMinute) {
    WorldTime_LogState(ConcatStrings(ConcatStrings("StartWorldTimeTransition enter ", WorldTime_FormatClock(startHour, startMinute)), ConcatStrings(" -> ", WorldTime_FormatClock(stopHour, stopMinute))));
    if (!WorldTime_IsValidClock(startHour, startMinute))
    {
        WorldTime_LogState("StartWorldTimeTransition invalid start");
        return;
    };

    if (!WorldTime_IsValidClock(stopHour, stopMinute))
    {
        WorldTime_LogState("StartWorldTimeTransition invalid stop");
        return;
    };

    SetWorldTimeFrozen(startHour, startMinute);
    RunWorldTimeUntilFrozen(stopHour, stopMinute);
    WorldTime_LogState("StartWorldTimeTransition exit");
};

func string CC_GotoTime(var string param) {
    LogMessage(ConcatStrings("WorldTime CC_GotoTime param=", param));
    var string firstArg; firstArg = "";

    if (STR_SplitCount(param, " ") > 1)
    {
        firstArg = STR_Upper(STR_Split(param, " ", 1));
    };

    if ((Hlp_StrCmp(firstArg, "")) || (Hlp_StrCmp(firstArg, "HELP")))
    {
        return "goto time <hour> <minute>|run|until <hour> <minute>|transition <startHour> <startMinute> <stopHour> <stopMinute>";
    };

    if (Hlp_StrCmp(firstArg, "RUN"))
    {
        RunWorldTime();
        return "World time running";
    };

    if (Hlp_StrCmp(firstArg, "UNTIL"))
    {
        if (STR_SplitCount(param, " ") != 4)
        {
            return "Usage: goto time until <hour> <minute>";
        };

        var string untilHourArg; untilHourArg = STR_Split(param, " ", 2);
        var string untilMinuteArg; untilMinuteArg = STR_Split(param, " ", 3);

        if ((!WorldTime_IsDigits(untilHourArg)) || (!WorldTime_IsDigits(untilMinuteArg)))
        {
            return "Usage: goto time until <hour> <minute>";
        };

        var int untilHour; untilHour = STR_ToInt(untilHourArg);
        var int untilMinute; untilMinute = STR_ToInt(untilMinuteArg);

        if (!WorldTime_IsValidClock(untilHour, untilMinute))
        {
            return "Usage: goto time until <hour> <minute> (0-23, 0-59)";
        };

        RunWorldTimeUntilFrozen(untilHour, untilMinute);
        return ConcatStrings("World time running until ", WorldTime_FormatClock(untilHour, untilMinute));
    };

    if (Hlp_StrCmp(firstArg, "TRANSITION"))
    {
        if (STR_SplitCount(param, " ") != 6)
        {
            return "Usage: goto time transition <startHour> <startMinute> <stopHour> <stopMinute>";
        };

        var string startHourArg; startHourArg = STR_Split(param, " ", 2);
        var string startMinuteArg; startMinuteArg = STR_Split(param, " ", 3);
        var string stopHourArg; stopHourArg = STR_Split(param, " ", 4);
        var string stopMinuteArg; stopMinuteArg = STR_Split(param, " ", 5);

        if ((!WorldTime_IsDigits(startHourArg))
        || (!WorldTime_IsDigits(startMinuteArg))
        || (!WorldTime_IsDigits(stopHourArg))
        || (!WorldTime_IsDigits(stopMinuteArg)))
        {
            return "Usage: goto time transition <startHour> <startMinute> <stopHour> <stopMinute>";
        };

        var int startHour; startHour = STR_ToInt(startHourArg);
        var int startMinute; startMinute = STR_ToInt(startMinuteArg);
        var int stopHour; stopHour = STR_ToInt(stopHourArg);
        var int stopMinute; stopMinute = STR_ToInt(stopMinuteArg);

        if ((!WorldTime_IsValidClock(startHour, startMinute))
        || (!WorldTime_IsValidClock(stopHour, stopMinute)))
        {
            return "Usage: goto time transition <startHour> <startMinute> <stopHour> <stopMinute> (hours 0-23, minutes 0-59)";
        };

        StartWorldTimeTransition(startHour, startMinute, stopHour, stopMinute);
        return ConcatStrings(
            ConcatStrings("World time transition ", WorldTime_FormatClock(startHour, startMinute)),
            ConcatStrings(" -> ", WorldTime_FormatClock(stopHour, stopMinute))
        );
    };

    if (!WorldTime_ParseConsoleArgs(param))
    {
        return "Usage: goto time <hour> <minute> (0-23, 0-59)";
    };

    SetWorldTimeFrozen(WorldTime_CommandHour, WorldTime_CommandMinute);

    return ConcatStrings("World time frozen at ", WorldTime_FormatClock(WorldTime_CommandHour, WorldTime_CommandMinute));
};

// Story callbacks apply a moral change, then refresh the player feedback.
const string RIGGER_MORAL_COMMAND_USAGE = "rigger moral <neg/pos value>";

func void RiggerMoral_ShowCurrent()
{
    DisplayRiggerMoral(RiggerMoral_GetBalance(), RiggerMoral_FinalConfrontation);
};

func void _RiggerMoral_LogAndShow()
{
    var string message;
    message = ConcatStrings("Rigger moral: greed ", IntToString(RiggerMoral_GreedScore));
    message = ConcatStrings(message, ", fear ");
    message = ConcatStrings(message, IntToString(RiggerMoral_FearScore));
    message = ConcatStrings(message, ", balance ");
    message = ConcatStrings(message, IntToString(RiggerMoral_GetBalance()));
    LogOnscreen(message);
    RiggerMoral_ShowCurrent();
};

func void RiggerMoral_AddGreed(var int greed)
{
    if RiggerMoral_TryAddGreed(greed)
    {
        _RiggerMoral_LogAndShow();
    };
};

func void RiggerMoral_AddFear(var int fear)
{
    if RiggerMoral_TryAddFear(fear)
    {
        _RiggerMoral_LogAndShow();
    };
};

func void AI_RiggerMoral_AddGreed(var C_NPC npc, var int greed)
{
    AI_Function_I(npc, RiggerMoral_AddGreed, greed);
};

func void AI_RiggerMoral_AddFear(var C_NPC npc, var int fear)
{
    AI_Function_I(npc, RiggerMoral_AddFear, fear);
};

func void RiggerMoral_FinalizeConfrontation()
{
    if RiggerMoral_TryFinalizeConfrontation()
    {
        _RiggerMoral_LogAndShow();
    };
};

func int _RiggerMoralCommand_IsSignedInteger(var string value)
{
    var int len; len = STR_Len(value);

    if (len <= 0)
    {
        return FALSE;
    };

    var int i; i = 0;

    if (STR_GetCharAt(value, 0) == 45)
    {
        if (len == 1)
        {
            return FALSE;
        };

        i = 1;
    };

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

func string CC_RiggerMoral(var string param)
{
    if (STR_SplitCount(param, " ") != 2)
    {
        return RIGGER_MORAL_COMMAND_USAGE;
    };

    var string valueArg; valueArg = STR_Split(param, " ", 1);
    if (!_RiggerMoralCommand_IsSignedInteger(valueArg))
    {
        return RIGGER_MORAL_COMMAND_USAGE;
    };

    RiggerMoral_SetBalance(STR_ToInt(valueArg));
    RiggerMoral_ShowCurrent();
    return ConcatStrings("Rigger moral balance: ", IntToString(RiggerMoral_GetBalance()));
};

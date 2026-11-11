var int RiggerMoral_GreedScore;
var int RiggerMoral_FearScore;

var int RiggerMoral_FinalConfrontation;

const string RIGGER_MORAL_COMMAND_USAGE =
    "rigger moral <neg/pos value>";

func int RiggerMoral_GetBalance()
{
    return (RiggerMoral_GreedScore - RiggerMoral_FearScore);
};

func int RiggerMoral_GetPercent()
{
    var int diff;
    var int percent;

    diff = RiggerMoral_GetBalance();
    percent = (diff * 100) / RIGGER_MORAL_MAX_SCORE;

    // Reserve the endpoints for the final confrontation.
    var int limit; limit = 90;
    if RiggerMoral_FinalConfrontation { limit = 100; };

    if (percent < -limit)
    {
        return -limit;
    };

    if (percent > limit)
    {
        return limit;
    };

    return percent;
};

func int RiggerMoral_IsNeutral()
{
    var int balance; balance = RiggerMoral_GetBalance();
    return (balance > -RIGGER_MORAL_THRESHOLD && balance < RIGGER_MORAL_THRESHOLD);
};

func int RiggerMoral_IsScared()
{
    return (RiggerMoral_GetBalance() <= -RIGGER_MORAL_THRESHOLD);
};

func int RiggerMoral_IsGreedy()
{
    return (RiggerMoral_GetBalance() >= RIGGER_MORAL_THRESHOLD);
};

func int RiggerMoral_IsExtremelyScared()
{
    return (RiggerMoral_GetBalance() <= -RIGGER_MORAL_EXTREME_THRESHOLD);
};

func int RiggerMoral_IsExtremelyGreedy()
{
    return (RiggerMoral_GetBalance() >= RIGGER_MORAL_EXTREME_THRESHOLD);
};

func void RiggerMoral_LogValues(var int percent)
{
    var string message;

    message = ConcatStrings("Rigger moral: greed ", IntToString(RiggerMoral_GreedScore));
    message = ConcatStrings(message, ", fear ");
    message = ConcatStrings(message, IntToString(RiggerMoral_FearScore));
    message = ConcatStrings(message, ", balance ");
    message = ConcatStrings(message, IntToString(percent));
    message = ConcatStrings(message, "%");

    LogOnscreen(message);
};

func void RiggerMoral_AddGreed(var int greed)
{  
    var int percent;

    if RiggerMoral_FinalConfrontation { return; };
    RiggerMoral_GreedScore += greed;
    percent = RiggerMoral_GetPercent();
    RiggerMoral_LogValues(percent);
    DisplayRiggerMoral(percent);
};

func void RiggerMoral_AddFear(var int fear)
{
    var int percent;

    if RiggerMoral_FinalConfrontation { return; };
    RiggerMoral_FearScore += fear;
    percent = RiggerMoral_GetPercent();
    RiggerMoral_LogValues(percent);
    DisplayRiggerMoral(percent);
};

func void AI_RiggerMoral_AddGreed(var C_NPC npc, var int greed)
{
    AI_Function_I(npc, RiggerMoral_AddGreed, greed);
};

func void AI_RiggerMoral_AddFear(var C_NPC npc, var int fear)
{
    AI_Function_I(npc, RiggerMoral_AddFear, fear);
};

func string CC_RiggerMoral(var string param)
{
    if (STR_SplitCount(param, " ") != 2)
    {
        return RIGGER_MORAL_COMMAND_USAGE;
    };

    var string valueArg; valueArg = STR_Split(param, " ", 1);

    if (Hlp_StrCmp(STR_Upper(valueArg), "HELP"))
    {
        return RIGGER_MORAL_COMMAND_USAGE;
    };

    if (!_RiggerMoralHUD_IsSignedInteger(valueArg))
    {
        return RIGGER_MORAL_COMMAND_USAGE;
    };

    var int score; score = STR_ToInt(valueArg);

    RiggerMoral_FinalConfrontation = false;
    RiggerMoral_FearScore = 0;
    RiggerMoral_GreedScore = 0;

    if score > 0 { 
        RiggerMoral_GreedScore = score; 
    }
    else {
        RiggerMoral_FearScore = -score;
    };

    DisplayRiggerMoral(RiggerMoral_GetPercent());

    return ConcatStrings(
        "Rigger moral %: ",
        IntToString(RiggerMoral_GetPercent())
    );
};

func void RiggerMoral_FinalizeConfrontation()
{
    if RiggerMoral_FinalConfrontation { return; };
    RiggerMoral_FinalConfrontation = true;
    RiggerMoral_LogValues(RiggerMoral_GetPercent());
    DisplayRiggerMoral(RiggerMoral_GetPercent());
};

var int RiggerMoral_GreedScore;
var int RiggerMoral_FearScore;

const int RIGGER_MORAL_MAX_SCORE = 100;

func int RiggerMoral_GetPercent()
{
    var int diff;
    var int percent;

    diff = RiggerMoral_GreedScore - RiggerMoral_FearScore;
    percent = (diff * 100) / RIGGER_MORAL_MAX_SCORE;

    if (percent < -100)
    {
        return -100;
    };

    if (percent > 100)
    {
        return 100;
    };

    return percent;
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

    RiggerMoral_GreedScore += greed;
    percent = RiggerMoral_GetPercent();
    RiggerMoral_LogValues(percent);
    DisplayRiggerMoral(percent);
};

func void RiggerMoral_AddFear(var int fear)
{
    var int percent;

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


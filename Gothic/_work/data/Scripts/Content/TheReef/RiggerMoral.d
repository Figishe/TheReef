var int RiggerMoral_GreedScore;
var int RiggerMoral_FearScore;

var int RiggerMoral_FinalConfrontation;

func int RiggerMoral_GetBalance()
{
    return (RiggerMoral_GreedScore - RiggerMoral_FearScore);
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

func void RiggerMoral_SetBalance(var int score)
{
    RiggerMoral_FinalConfrontation = false;
    RiggerMoral_FearScore = 0;
    RiggerMoral_GreedScore = 0;

    if score > 0
    {
        RiggerMoral_GreedScore = score;
    }
    else
    {
        RiggerMoral_FearScore = -score;
    };
};

func int RiggerMoral_TryAddGreed(var int greed)
{
    if RiggerMoral_FinalConfrontation { return false; };
    RiggerMoral_GreedScore += greed;
    return true;
};

func int RiggerMoral_TryAddFear(var int fear)
{
    if RiggerMoral_FinalConfrontation { return false; };
    RiggerMoral_FearScore += fear;
    return true;
};

func int RiggerMoral_TryFinalizeConfrontation()
{
    if RiggerMoral_FinalConfrontation { return false; };
    RiggerMoral_FinalConfrontation = true;
    return true;
};

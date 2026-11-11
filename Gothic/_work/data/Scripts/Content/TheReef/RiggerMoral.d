var int RiggerMoral_GreedScore;
var int RiggerMoral_FearScore;

const int RIGGER_MORAL_FINAL_EXTREME_SCORE = 150;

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

func void RiggerMoral_AddGreed(var int delta)
{
    RiggerMoral_GreedScore += delta;
};

func void RiggerMoral_AddFear(var int delta)
{
    RiggerMoral_FearScore += delta;
};

func void RiggerMoral_ResolveConfrontation()
{
    var int target; target = 0;
    if RiggerMoral_IsScared()
    {
        target = -RIGGER_MORAL_FINAL_EXTREME_SCORE;
    }
    else if RiggerMoral_IsGreedy()
    {
        target = RIGGER_MORAL_FINAL_EXTREME_SCORE;
    };

    // Reach the target by adding to one score and keeping the other intact.
    var int adjustment; adjustment = target - RiggerMoral_GetBalance();
    if adjustment > 0
    {
        RiggerMoral_AddGreed(adjustment);
    }
    else if adjustment < 0
    {
        RiggerMoral_AddFear(-adjustment);
    };
};

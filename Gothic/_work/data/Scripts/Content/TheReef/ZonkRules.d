// Zonk rules. Pure integer state; rendering and dialogue live separately.
// Six faces packed into 3-bit slots, masks select slots (bit 0..5).
// This avoids dynamic Daedalus array indexing and recursive parser locals.
const int ZONK_ALL = 63;
const int ZONK_MIN_BANK = 350;
const int ZONK_MAX_REMAINING = 3;
const int ZONK_LIMIT_SHORT = 2000;
const int ZONK_LIMIT_MEDIUM = 4000;
const int ZONK_LIMIT_LONG = 6000;
const int ZONK_RESULT_NONE = 0;
const int ZONK_RESULT_WIN = 1;
const int ZONK_RESULT_LOSS = 2;
const int ZONK_RESULT_ABORT = 3;

var int Zonk_Active;
var int Zonk_Limit;
var int Zonk_Turn;
var int Zonk_HeroScore;
var int Zonk_RiggerScore;
var int Zonk_Bank;
var int Zonk_Faces;
var int Zonk_Available;
var int Zonk_Selected;

// Persistent public result API. Finish is idempotent; consumers can compare
// Zonk_GamesFinished with their last processed serial before granting rewards.
var int Zonk_LastResult;
var int Zonk_LastLimit;
var int Zonk_LastHeroScore;
var int Zonk_LastRiggerScore;
var int Zonk_GamesFinished;
var int Zonk_GamesWon;
var int Zonk_GamesLost;
var int Zonk_GamesAborted;

func int Zonk_Count(var int mask)
{
    return (mask & 1) + ((mask >> 1) & 1) + ((mask >> 2) & 1)
        + ((mask >> 3) & 1) + ((mask >> 4) & 1) + ((mask >> 5) & 1);
};

func int Zonk_Face(var int faces, var int slot)
{
    return (faces >> (slot * 3)) & 7;
};

func int _Zonk_Match(var int faces, var int mask, var int slot, var int face)
{
    return ((mask & (1 << slot)) != 0) && (Zonk_Face(faces, slot) == face);
};

func int Zonk_CountFace(var int faces, var int mask, var int face)
{
    return _Zonk_Match(faces, mask, 0, face) + _Zonk_Match(faces, mask, 1, face)
        + _Zonk_Match(faces, mask, 2, face) + _Zonk_Match(faces, mask, 3, face)
        + _Zonk_Match(faces, mask, 4, face) + _Zonk_Match(faces, mask, 5, face);
};

func int _Zonk_Group(var int face, var int count)
{
    if (count == 0) { return 0; };
    if (count < 3)
    {
        if (face == 1) { return count * 100; };
        if (face == 5) { return count * 50; };
        return -1;
    };
    var int base; base = face * 100;
    if (face == 1) { base = 1000; };
    return base << (count - 3);
};

func int _Zonk_Groups(var int a, var int b, var int c, var int d, var int e, var int f)
{
    a = _Zonk_Group(1, a);
    b = _Zonk_Group(2, b);
    c = _Zonk_Group(3, c);
    d = _Zonk_Group(4, d);
    e = _Zonk_Group(5, e);
    f = _Zonk_Group(6, f);
    if (a < 0) || (b < 0) || (c < 0) || (d < 0) || (e < 0) || (f < 0)
    { return -1; };
    return a + b + c + d + e + f;
};

// -1 means at least one chosen die does not belong to a scoring combination.
// All competing decompositions are evaluated; dice are never counted twice.
func int Zonk_Score(var int faces, var int mask)
{
    if (mask <= 0) || (mask > ZONK_ALL) { return -1; };
    var int a; a = Zonk_CountFace(faces, mask, 1);
    var int b; b = Zonk_CountFace(faces, mask, 2);
    var int c; c = Zonk_CountFace(faces, mask, 3);
    var int d; d = Zonk_CountFace(faces, mask, 4);
    var int e; e = Zonk_CountFace(faces, mask, 5);
    var int f; f = Zonk_CountFace(faces, mask, 6);
    if (a + b + c + d + e + f != Zonk_Count(mask)) { return -1; };
    var int best; best = _Zonk_Groups(a, b, c, d, e, f);
    var int rest;
    if (a > 0) && (b > 0) && (c > 0) && (d > 0) && (e > 0) && (f > 0)
    { return 1500; };
    if (a > 0) && (b > 0) && (c > 0) && (d > 0) && (e > 0)
    {
        rest = _Zonk_Groups(a - 1, b - 1, c - 1, d - 1, e - 1, f);
        if (rest >= 0) && (rest + 500 > best) { best = rest + 500; };
    };
    if (b > 0) && (c > 0) && (d > 0) && (e > 0) && (f > 0)
    {
        rest = _Zonk_Groups(a, b - 1, c - 1, d - 1, e - 1, f - 1);
        if (rest >= 0) && (rest + 750 > best) { best = rest + 750; };
    };
    return best;
};

func int Zonk_HasScore()
{
    if (Zonk_CountFace(Zonk_Faces, Zonk_Available, 1) > 0)
    || (Zonk_CountFace(Zonk_Faces, Zonk_Available, 5) > 0)
    { return true; };
    return (Zonk_CountFace(Zonk_Faces, Zonk_Available, 2) >= 3)
        || (Zonk_CountFace(Zonk_Faces, Zonk_Available, 3) >= 3)
        || (Zonk_CountFace(Zonk_Faces, Zonk_Available, 4) >= 3)
        || (Zonk_CountFace(Zonk_Faces, Zonk_Available, 6) >= 3);
};

func int Zonk_SelectedScore()
{
    if ((Zonk_Selected & Zonk_Available) != Zonk_Selected) { return -1; };
    return Zonk_Score(Zonk_Faces, Zonk_Selected);
};

func int Zonk_CanBank()
{
    if (!Zonk_Active) { return false; };
    var int score; score = Zonk_SelectedScore();
    return (score > 0) && (Zonk_Bank + score >= ZONK_MIN_BANK)
        && (Zonk_Count(Zonk_Available & ~Zonk_Selected) <= ZONK_MAX_REMAINING);
};

func void Zonk_Finish(var int result)
{
    if (!Zonk_Active) { return; };
    if (result < ZONK_RESULT_WIN) || (result > ZONK_RESULT_ABORT) { return; };
    Zonk_LastResult = result;
    Zonk_LastLimit = Zonk_Limit;
    Zonk_LastHeroScore = Zonk_HeroScore;
    Zonk_LastRiggerScore = Zonk_RiggerScore;
    Zonk_GamesFinished += 1;
    if (result == ZONK_RESULT_WIN) { Zonk_GamesWon += 1; };
    if (result == ZONK_RESULT_LOSS) { Zonk_GamesLost += 1; };
    if (result == ZONK_RESULT_ABORT) { Zonk_GamesAborted += 1; };
    Zonk_Active = false;
    Zonk_Bank = 0;
    Zonk_Selected = 0;
};

func void Zonk_NewTurn()
{
    Zonk_Turn = 1 - Zonk_Turn;
    Zonk_Bank = 0;
    Zonk_Selected = 0;
    Zonk_Available = ZONK_ALL;
};

func int Zonk_Start(var int limit)
{
    if (Zonk_Active) { return false; };
    if (limit != ZONK_LIMIT_SHORT) && (limit != ZONK_LIMIT_MEDIUM)
    && (limit != ZONK_LIMIT_LONG) { return false; };
    Zonk_Active = true;
    Zonk_Limit = limit;
    Zonk_HeroScore = 0;
    Zonk_RiggerScore = 0;
    Zonk_Bank = 0;
    Zonk_Selected = 0;
    Zonk_Faces = 0;
    Zonk_Available = ZONK_ALL;
    Zonk_Turn = Hlp_Random(2);
    return true;
};

func int Zonk_Accept()
{
    if (!Zonk_Active) { return false; };
    var int score; score = Zonk_SelectedScore();
    if (score <= 0) { return false; };
    Zonk_Bank += score;
    Zonk_Available = Zonk_Available & ~Zonk_Selected;
    Zonk_Selected = 0;
    return true;
};

func int Zonk_Reroll()
{
    if (!Zonk_Accept()) { return false; };
    // Hot dice are optional: this path is entered only after choosing a reroll.
    if (Zonk_Available == 0) { Zonk_Available = ZONK_ALL; };
    return true;
};

func int Zonk_BankTurn()
{
    if (!Zonk_CanBank()) { return false; };
    if (!Zonk_Accept()) { return false; };
    if (Zonk_Turn == 0)
    {
        Zonk_HeroScore += Zonk_Bank;
        if (Zonk_HeroScore >= Zonk_Limit) { Zonk_Finish(ZONK_RESULT_WIN); };
    }
    else
    {
        Zonk_RiggerScore += Zonk_Bank;
        if (Zonk_RiggerScore >= Zonk_Limit) { Zonk_Finish(ZONK_RESULT_LOSS); };
    };
    if (Zonk_Active) { Zonk_NewTurn(); };
    return true;
};

func void Zonk_Bust()
{
    if (Zonk_Active) && (!Zonk_HasScore()) { Zonk_NewTurn(); };
};

func void _Zonk_RollDie(var int slot)
{
    if ((Zonk_Available & (1 << slot)) == 0) { return; };
    var int shift; shift = slot * 3;
    Zonk_Faces = (Zonk_Faces & ~(7 << shift)) | ((1 + Hlp_Random(6)) << shift);
};

func void Zonk_Roll()
{
    if (!Zonk_Active) || (Zonk_Available == 0) { return; };
    Zonk_Selected = 0;
    _Zonk_RollDie(0);
    _Zonk_RollDie(1);
    _Zonk_RollDie(2);
    _Zonk_RollDie(3);
    _Zonk_RollDie(4);
    _Zonk_RollDie(5);
};

// Presentation/queue handoff state (also visible to the story harness).
const int ZONK_UI_MENU = 0;
const int ZONK_UI_ROLL = 1;
const int ZONK_UI_SELECT = 2;
const int ZONK_UI_RELEASE = 3;
const int ZONK_UI_DECIDE = 4;
const int ZONK_EVENT_ROLLED = 1;
const int ZONK_EVENT_SELECTED = 2;
const int ZONK_EVENT_CANCEL = 3;
const int ZONK_EVENT_REROLL = 4;
const int ZONK_EVENT_BANK = 5;
const int ZONK_EVENT_EDIT = 6;
const int ZONK_EVENT_ABORT = 7;

var int Zonk_UIState;
var int Zonk_UIEvent;

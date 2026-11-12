// LeGo presentation. UI events are consumed by the dialogue AI queue.
var int _Zonk_Back;
var int _Zonk_Text;
var int _Zonk_Cup;
var int _Zonk_CursorView;
var int _Zonk_Dice[6];
var int _Zonk_Cursor;
var int _Zonk_StartMs;
var int _Zonk_DidRoll;
var int _Zonk_Revealed;
var int _Zonk_ActionKey;
var int _Zonk_ActionKey2;
var int _Zonk_KeysArmed;
var int _Zonk_ExitRequested;
var int _Zonk_Width;
var int _Zonk_Height;
var string _Zonk_Status;
var int _Zonk_Decision;
var int _Zonk_ShowReroll;
var int _Zonk_ShowBank;
const string ZONK_FONT_MAIN = "FONT_OLD_20_WHITE.TGA";
const string ZONK_FONT_SMALL = "FONT_OLD_10_WHITE.TGA";

func int _Zonk_Px(var int value)
{
    var int scale; scale = Print_Screen[PS_Y];
    if (Print_Screen[PS_X] * 900 / 1200 < scale)
    { scale = Print_Screen[PS_X] * 900 / 1200; };
    return value * scale / 900;
};

func void _Zonk_Place(var int view, var int x, var int y, var int w, var int h)
{
    View_ResizePxl(view, _Zonk_Px(w), _Zonk_Px(h));
    View_MoveToPxl(view, x - _Zonk_Px(w) / 2, y - _Zonk_Px(h) / 2);
};

func void _Zonk_CenteredText(var string text, var int x, var int y, var string font)
{
    x -= Print_GetStringWidth(text, font) / 2;
    View_AddTextColored(_Zonk_Text, Print_ToVirtual(x, PS_X),
        Print_ToVirtual(y, PS_Y), text, font, -1);
};

func int _Zonk_DecisionVisible(var int action)
{
    if (action == ZONK_EVENT_REROLL) { return _Zonk_ShowReroll; };
    if (action == ZONK_EVENT_BANK) { return _Zonk_ShowBank; };
    return true;
};

func string _Zonk_DecisionText(var int action)
{
    if (action == ZONK_EVENT_REROLL) { return "Перебросить"; };
    if (action == ZONK_EVENT_BANK) { return "Остановиться"; };
    if (action == ZONK_EVENT_EDIT) { return "Выбрать другие кости"; };
    return "Закончить партию";
};

func void Zonk_UIRefreshText()
{
    if (!Hlp_IsValidHandle(_Zonk_Text)) { return; };
    View_DeleteText(_Zonk_Text);
    var int cx; cx = Print_Screen[PS_X] / 2;
    var int boardX; boardX = Print_Screen[PS_X] * 18 / 100;
    var int boardY; boardY = Print_Screen[PS_Y] * 34 / 100;
    var int lineHeight; lineHeight = Print_GetFontHeight(ZONK_FONT_SMALL);
    var string text;
    text = ConcatStrings("До ", IntToString(Zonk_Limit));
    _Zonk_CenteredText(text, boardX, boardY, ZONK_FONT_SMALL);
    text = ConcatStrings("Ты: ", IntToString(Zonk_HeroScore));
    _Zonk_CenteredText(text, boardX, boardY + lineHeight, ZONK_FONT_SMALL);
    text = ConcatStrings("Канат: ", IntToString(Zonk_RiggerScore));
    _Zonk_CenteredText(text, boardX, boardY + 2 * lineHeight, ZONK_FONT_SMALL);
    text = "Твой ход";
    if (Zonk_Turn == 1) { text = "Ход Каната"; };
    _Zonk_CenteredText(text, cx, Print_Screen[PS_Y] * 20 / 100, ZONK_FONT_MAIN);
    var int score; score = Zonk_SelectedScore();
    if (score < 0) { score = 0; };
    text = ConcatStrings("Выбрано: ", IntToString(score));
    text = ConcatStrings(text, ConcatStrings("   За ход: ", IntToString(Zonk_Bank + score)));
    _Zonk_CenteredText(text, cx, Print_Screen[PS_Y] * 58 / 100, ZONK_FONT_MAIN);
    _Zonk_CenteredText(_Zonk_Status, cx, Print_Screen[PS_Y] * 72 / 100, ZONK_FONT_SMALL);
    if (Zonk_UIState == ZONK_UI_SELECT) && (Zonk_Turn == 0)
    {
        _Zonk_CenteredText("Стрелки: выбор   Действие: отметить   Enter: решения",
            cx, Print_Screen[PS_Y] * 77 / 100, ZONK_FONT_SMALL);
    }
    else if (Zonk_UIState == ZONK_UI_DECIDE)
    {
        var int y; y = Print_Screen[PS_Y] * 77 / 100;
        var int action; action = ZONK_EVENT_REROLL;
        while (action <= ZONK_EVENT_ABORT);
            if (_Zonk_DecisionVisible(action))
            {
                text = _Zonk_DecisionText(action);
                if (action == _Zonk_Decision) { text = ConcatStrings("> ", text); };
                _Zonk_CenteredText(text, cx, y, ZONK_FONT_SMALL);
                y += lineHeight;
            };
            action += 1;
        end;
        _Zonk_CenteredText("Вверх/вниз: выбор   Enter: подтвердить   Esc: назад",
            cx, y + lineHeight / 2, ZONK_FONT_SMALL);
    };
};

func int _Zonk_DieY(var int slot)
{
    var int y; y = Print_Screen[PS_Y] * 40 / 100 + _Zonk_Px((slot / 3) * 106 - 38);
    if ((Zonk_Selected & (1 << slot)) != 0) { y -= _Zonk_Px(16); };
    return y;
};

func void _Zonk_DrawDice()
{
    var int i; i = 0;
    var int view;
    var int x;
    var int y;
    var int size;
    var int face;
    var string tex;
    while (i < 6);
        view = MEM_ReadStatArr(_Zonk_Dice, i);
        face = Zonk_Face(Zonk_Faces, i);
        View_Close(view);
        if (face > 0) && (face <= 6)
        {
            if (_Zonk_Revealed) || ((Zonk_Available & (1 << i)) == 0)
            {
                tex = ConcatStrings("RF_UI_ZONK_DIE_", IntToString(face));
                View_SetTexture(view, ConcatStrings(tex, ".TGA"));
                size = 100;
                x = Print_Screen[PS_X] / 2 + _Zonk_Px((i % 3 - 1) * 100);
                y = _Zonk_DieY(i);
                View_SetColor(view, -1);
                if ((Zonk_Available & (1 << i)) == 0)
                {
                    size = 70;
                    x = Print_Screen[PS_X] / 2 + _Zonk_Px(i * 80 - 200);
                    y = Print_Screen[PS_Y] * 66 / 100;
                    View_SetAlpha(view, 130);
                }
                else if ((Zonk_Selected & (1 << i)) != 0)
                {
                    View_SetColor(view, -13057); // warm selection tint, opaque ARGB
                };
                _Zonk_Place(view, x, y, size, size);
                View_Open(view);
            };
        };
        i += 1;
    end;
    View_Close(_Zonk_CursorView);
    if (Zonk_UIState == ZONK_UI_SELECT) && (Zonk_Turn == 0)
    {
        x = Print_Screen[PS_X] / 2 + _Zonk_Px((_Zonk_Cursor % 3 - 1) * 100);
        y = _Zonk_DieY(_Zonk_Cursor);
        _Zonk_Place(_Zonk_CursorView, x, y + _Zonk_Px(2), 92, 92);
        View_Open(_Zonk_CursorView);
        View_Top(_Zonk_CursorView);
    };
};

func void Zonk_UIStatus(var string text)
{
    _Zonk_Status = text;
    Zonk_UIRefreshText();
    _Zonk_DrawDice();
};

func void Zonk_UIClose()
{
    // Frame callback removes itself on its next tick after the handles vanish.
    if (Hlp_IsValidHandle(_Zonk_Back)) { View_Delete(_Zonk_Back); };
    if (Hlp_IsValidHandle(_Zonk_Text))
    {
        View_DeleteText(_Zonk_Text);
        View_Delete(_Zonk_Text);
    };
    if (Hlp_IsValidHandle(_Zonk_Cup)) { View_Delete(_Zonk_Cup); };
    if (Hlp_IsValidHandle(_Zonk_CursorView)) { View_Delete(_Zonk_CursorView); };
    var int i; i = 0;
    var int view;
    while (i < 6);
        view = MEM_ReadStatArr(_Zonk_Dice, i);
        if (Hlp_IsValidHandle(view)) { View_Delete(view); };
        MEM_WriteStatArr(_Zonk_Dice, i, 0);
        i += 1;
    end;
    _Zonk_Back = 0;
    _Zonk_Text = 0;
    _Zonk_Cup = 0;
    _Zonk_CursorView = 0;
    Zonk_UIState = ZONK_UI_MENU;
    Zonk_UIEvent = 0;
};

func void _Zonk_MoveCursor(var int direction)
{
    var int n; n = 0;
    while (n < 6);
        _Zonk_Cursor = (_Zonk_Cursor + direction + 6) % 6;
        if ((Zonk_Available & (1 << _Zonk_Cursor)) != 0) { return; };
        n += 1;
    end;
};

func int _Zonk_KeyDown(var int key)
{
    if (key <= 0) { return false; };
    return MEM_KeyPressed(key);
};

func int _Zonk_AnyKey()
{
    return MEM_KeyPressed(KEY_RETURN) || MEM_KeyPressed(KEY_ESCAPE)
        || MEM_KeyPressed(KEY_UPARROW) || MEM_KeyPressed(KEY_DOWNARROW)
        || MEM_KeyPressed(KEY_LEFTARROW) || MEM_KeyPressed(KEY_RIGHTARROW)
        || _Zonk_KeyDown(_Zonk_ActionKey) || _Zonk_KeyDown(_Zonk_ActionKey2);
};

func void _Zonk_SelectionFrame()
{
    // Arm after ALL keys are released. This also prevents a key used in the
    // dialogue menu from selecting a die, and prevents hold-to-repeat toggles.
    if (!_Zonk_AnyKey()) { _Zonk_KeysArmed = true; return; };
    if (!_Zonk_KeysArmed) { return; };
    _Zonk_KeysArmed = false;
    if (MEM_KeyPressed(KEY_ESCAPE))
    {
        Zonk_UIState = ZONK_UI_RELEASE;
        _Zonk_ExitRequested = true;
    }
    else if (MEM_KeyPressed(KEY_RETURN))
    {
        if (Zonk_SelectedScore() > 0)
        {
            Zonk_UIState = ZONK_UI_RELEASE;
            _Zonk_ExitRequested = false;
        }
        else { Zonk_UIStatus("Выбери только кости, приносящие очки."); };
    }
    else if (MEM_KeyPressed(KEY_LEFTARROW)) { _Zonk_MoveCursor(-1); }
    else if (MEM_KeyPressed(KEY_RIGHTARROW)) { _Zonk_MoveCursor(1); }
    else if (_Zonk_KeyDown(_Zonk_ActionKey)) || (_Zonk_KeyDown(_Zonk_ActionKey2))
    {
        var int bit; bit = 1 << _Zonk_Cursor;
        if ((Zonk_Selected & bit) != 0) { Zonk_Selected -= bit; }
        else { Zonk_Selected = Zonk_Selected | bit; };
        _Zonk_Status = "";
        if (Zonk_Selected != 0) && (Zonk_SelectedScore() < 0)
        { _Zonk_Status = "В выборе есть кости без очков."; };
    };
    _Zonk_DrawDice();
    Zonk_UIRefreshText();
};

// Gothic 1 1.08k_mod, oCInformationManager::CollectChoices(oCInfo*).
// The engine normally calls it immediately after OnChoice. A queued callback
// can change the C_INFO list later, before the engine opens the native view.
const int ZONK_COLLECT_CHOICES = 7524288; // 0x0072CFC0
const int ZONK_INFO_MODE_CHOICE = 2;

func int Zonk_UICanRefreshChoices()
{
    if (MEM_InformationMan.IsDone) || (!MEM_InformationMan.IsWaitingForScript)
    || (MEM_InformationMan.Mode != ZONK_INFO_MODE_CHOICE)
    || (!MEM_InformationMan.MustOpen)
    || (!MEM_InformationMan.DlgChoice) || (!MEM_InformationMan.Info)
    { return false; };
    var oCInfo info; info = MEM_PtrToInst(MEM_InformationMan.Info);
    if (info._instance != MEM_GetSymbolIndex("DIA_Rigger_Zonk")) { return false; };

    // Verify the function entry and its argument setup before using the address.
    return (MEM_ReadInt(ZONK_COLLECT_CHOICES) == 1393093763)
        && (MEM_ReadInt(ZONK_COLLECT_CHOICES + 32) == 1418316683);
};

func void Zonk_UIRefreshChoices()
{
    CALL__fastcall(MEMINT_oCInformationManager_Address,
        MEM_InformationMan.Info, ZONK_COLLECT_CHOICES);
    var int result; result = CALL_RetValAsInt();
    LogMessage(ConcatStrings("ZONK native.collect result=", IntToString(result)));
};

func void Zonk_UIDecide(var int canReroll, var int canBank)
{
    Zonk_UIState = ZONK_UI_DECIDE;
    _Zonk_ShowReroll = canReroll;
    _Zonk_ShowBank = canBank;
    _Zonk_Decision = ZONK_EVENT_EDIT;
    _Zonk_KeysArmed = false;
};

func void _Zonk_DecisionFrame()
{
    if (!_Zonk_AnyKey()) { _Zonk_KeysArmed = true; return; };
    if (!_Zonk_KeysArmed) { return; };
    _Zonk_KeysArmed = false;
    if (MEM_KeyPressed(KEY_ESCAPE) || MEM_KeyPressed(KEY_RETURN))
    {
        Zonk_UIEvent = _Zonk_Decision;
        if (MEM_KeyPressed(KEY_ESCAPE)) { Zonk_UIEvent = ZONK_EVENT_EDIT; };
        Zonk_UIState = ZONK_UI_MENU;
        Zonk_UIRefreshText();
        return;
    };
    var int direction; direction = 0;
    if (MEM_KeyPressed(KEY_UPARROW)) { direction = -1; };
    if (MEM_KeyPressed(KEY_DOWNARROW)) { direction = 1; };
    if (direction == 0) { return; };
    var int visible; visible = false;
    while (!visible);
        _Zonk_Decision += direction;
        if (_Zonk_Decision < ZONK_EVENT_REROLL) { _Zonk_Decision = ZONK_EVENT_ABORT; };
        if (_Zonk_Decision > ZONK_EVENT_ABORT) { _Zonk_Decision = ZONK_EVENT_REROLL; };
        visible = _Zonk_DecisionVisible(_Zonk_Decision);
    end;
    Zonk_UIRefreshText();
};

func void Zonk_UISelect()
{
    Zonk_UIEvent = 0;
    Zonk_UIState = ZONK_UI_SELECT;
    _Zonk_KeysArmed = false;
    _Zonk_Cursor = 5;
    _Zonk_MoveCursor(1);
    _Zonk_Revealed = true;
    Zonk_UIStatus("");
};

func void Zonk_UIRoll()
{
    Zonk_UIState = ZONK_UI_ROLL;
    Zonk_UIEvent = 0;
    _Zonk_StartMs = Timer();
    _Zonk_DidRoll = false;
    _Zonk_Revealed = false;
    View_Open(_Zonk_Cup);
    View_Top(_Zonk_Cup);
    Zonk_UIStatus("Бросок...");
};

func void _Zonk_AnimateCup()
{
    var int t; t = Timer() - _Zonk_StartMs;
    var int cx; cx = Print_Screen[PS_X] / 2;
    var int cy; cy = Print_Screen[PS_Y] * 40 / 100;
    var int size; size = 400;
    if (t < 550)
    {
        cx += _Zonk_Px(((t / 55) % 3 - 1) * 14);
        cy -= _Zonk_Px(30 + ((t / 70) % 2) * 10);
    }
    else if (t < 750)
    {
        if (!_Zonk_DidRoll)
        {
            Zonk_Roll();
            _Zonk_DidRoll = true;
        };
    }
    else if (t < 1050)
    {
        size += (t - 750) * 100 / 300;
        cy -= _Zonk_Px((t - 750) * 65 / 300);
    }
    else
    {
        // Handle low FPS crossing several phases without ever skipping RNG.
        if (!_Zonk_DidRoll) { Zonk_Roll(); _Zonk_DidRoll = true; };
        if (!_Zonk_Revealed) { _Zonk_Revealed = true; _Zonk_DrawDice(); };
        var int travel; travel = t - 1050;
        if (travel > 550) { travel = 550; };
        size = 500 - travel * 330 / 550;
        cx += _Zonk_Px(travel * 350 / 550);
        cy += _Zonk_Px(-65 + travel * 95 / 550);
    };
    _Zonk_Place(_Zonk_Cup, cx, cy, size, size);
    View_Top(_Zonk_Cup);
    if (t >= 1600)
    {
        Zonk_UIState = ZONK_UI_MENU;
        Zonk_UIEvent = ZONK_EVENT_ROLLED;
        Zonk_UIStatus("");
    };
};

func void _Zonk_Layout()
{
    View_Resize(_Zonk_Back, 8192, 8192);
    View_Resize(_Zonk_Text, 8192, 8192);
    _Zonk_DrawDice();
    Zonk_UIRefreshText();
};

func void _Zonk_Frame()
{
    if (!Hlp_IsValidHandle(_Zonk_Back))
    { FF_RemoveAll(_Zonk_Frame); return; };
    if (InfoManager_HasFinished())
    {
        Zonk_Finish(ZONK_RESULT_ABORT);
        Zonk_UIClose();
        FF_RemoveAll(_Zonk_Frame);
        return;
    };
    // A stale player input phase must not survive a turn transition.
    if (Zonk_Turn != 0) && ((Zonk_UIState == ZONK_UI_SELECT)
        || (Zonk_UIState == ZONK_UI_RELEASE) || (Zonk_UIState == ZONK_UI_DECIDE))
    {
        LogWarning("ZONK ui.clear stale hero input during Rigger turn");
        Zonk_UIState = ZONK_UI_MENU;
        Zonk_UIEvent = 0;
        Zonk_UIStatus("");
    };
    Print_GetScreenSize();
    if (_Zonk_Width != Print_Screen[PS_X]) || (_Zonk_Height != Print_Screen[PS_Y])
    {
        _Zonk_Width = Print_Screen[PS_X];
        _Zonk_Height = Print_Screen[PS_Y];
        _Zonk_Layout();
    };
    if (Zonk_UIState == ZONK_UI_ROLL) { _Zonk_AnimateCup(); }
    else if (Zonk_UIState == ZONK_UI_SELECT) && (Zonk_Turn == 0) { _Zonk_SelectionFrame(); }
    else if (Zonk_UIState == ZONK_UI_DECIDE) { _Zonk_DecisionFrame(); }
    else if (Zonk_UIState == ZONK_UI_RELEASE)
    {
        if (!_Zonk_AnyKey())
        {
            Zonk_UIState = ZONK_UI_MENU;
            Zonk_UIEvent = ZONK_EVENT_SELECTED;
            if (_Zonk_ExitRequested) { Zonk_UIEvent = ZONK_EVENT_CANCEL; };
            _Zonk_DrawDice();
            Zonk_UIRefreshText();
        };
    };
};

func void Zonk_UIOpen()
{
    FF_RemoveAll(_Zonk_Frame);
    Zonk_UIClose();
    Print_GetScreenSize();
    HideRiggerMoral();
    _Zonk_Back = View_Create(0, 0, 8192, 8192);
    View_SetTexture(_Zonk_Back, "BLACK.TGA");
    View_SetAlpha(_Zonk_Back, 180);
    View_Open(_Zonk_Back);
    _Zonk_Text = View_Create(0, 0, 8192, 8192);
    View_Open(_Zonk_Text);
    var int i; i = 0;
    while (i < 6);
        MEM_WriteStatArr(_Zonk_Dice, i, View_Create(0, 0, 1, 1));
        i += 1;
    end;
    _Zonk_CursorView = View_Create(0, 0, 1, 1);
    View_SetTexture(_Zonk_CursorView, "RF_UI_ZONK_CURSOR.TGA");
    _Zonk_Cup = View_Create(0, 0, 1, 1);
    View_SetTexture(_Zonk_Cup, "RF_UI_ZONK_CUP.TGA");
    _Zonk_ActionKey = MEM_GetKey("keyAction");
    _Zonk_ActionKey2 = MEM_GetSecondaryKey("keyAction");
    if (_Zonk_ActionKey <= 0) { _Zonk_ActionKey = KEY_LCONTROL; };
    _Zonk_Status = "";
    _Zonk_Revealed = false;
    _Zonk_Width = Print_Screen[PS_X];
    _Zonk_Height = Print_Screen[PS_Y];
    _Zonk_Layout();
    FF_ApplyExt(_Zonk_Frame, 0, -1);
};

func void InitZonk()
{
    // A saved/loaded or interrupted UI is not a resumable match in this prototype.
    // Only the result ledger is persistent. Never record an unfinished match twice.
    FF_RemoveAll(_Zonk_Frame);
    Zonk_Finish(ZONK_RESULT_ABORT);
    Zonk_UIClose();
};

func void Zonk_AISelect()
{
    var int mask; mask = 1;
    var int score;
    var int best; best = -1;
    Zonk_Selected = 0;
    while (mask <= ZONK_ALL);
        if ((mask & Zonk_Available) == mask)
        {
            score = Zonk_Score(Zonk_Faces, mask);
            if (score > best)
            || ((score == best) && (Zonk_Count(mask) > Zonk_Count(Zonk_Selected)))
            {
                best = score;
                Zonk_Selected = mask;
            };
        };
        mask += 1;
    end;
    Zonk_UIStatus("");
};

func int Zonk_AIShouldBank()
{
    if (!Zonk_CanBank()) { return false; };
    var int bank; bank = Zonk_Bank + Zonk_SelectedScore();
    if (Zonk_RiggerScore + bank >= Zonk_Limit) { return true; };
    var int remaining; remaining = Zonk_Count(Zonk_Available & ~Zonk_Selected);
    var int threshold; threshold = 450 + remaining * 100;
    if (remaining == 0) { threshold = 1200; };
    if (Zonk_HeroScore > Zonk_RiggerScore)
    { threshold += (Zonk_HeroScore - Zonk_RiggerScore) / 4; };
    if (threshold > 1800) { threshold = 1800; };
    return bank >= threshold;
};

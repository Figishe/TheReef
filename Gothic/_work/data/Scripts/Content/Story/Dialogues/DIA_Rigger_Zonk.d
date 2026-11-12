// Hybrid C_INFO / LeGo game. Queue every continuation on the hero, explicitly
// synchronizing with the opponent's previous speech before starting a UI phase.
// AI_Function resets 'other' and binds 'self' to its owner, so queued functions
// deliberately use Hlp_GetNpc(NPC_Rigger), never dialogue-context aliases.
var int _Zonk_HotCommented;

func void _Zonk_Queue(var string functionName)
{
    var C_NPC opponent; opponent = Hlp_GetNpc(NPC_Rigger);
    AI_WaitTillEnd(hero, opponent);
    _AI_Function(hero, IntToString(MEM_GetSymbolIndex(functionName)));
};

instance DIA_Rigger_Zonk (C_INFO)
{
    npc = NPC_Rigger;
    nr = 90;
    condition = DIA_Rigger_Zonk_Condition;
    information = DIA_Rigger_Zonk_Info;
    permanent = true;
    important = false;
    description = "Сыграем в кости?";
};

func int DIA_Rigger_Zonk_Condition()
{
    return !Zonk_Active;
};

func void _Zonk_Close()
{
    Info_ClearChoices(DIA_Rigger_Zonk);
    Zonk_UIClose();
};

func void _Zonk_EndConversation()
{
    _Zonk_Close();
    var C_NPC opponent; opponent = Hlp_GetNpc(NPC_Rigger);
    AI_StopProcessInfos(opponent);
};

func void _Zonk_Result()
{
    var C_NPC opponent; opponent = Hlp_GetNpc(NPC_Rigger);
    Info_ClearChoices(DIA_Rigger_Zonk);
    if (Zonk_LastResult == ZONK_RESULT_WIN)
    {
        Zonk_UIStatus("Победа!");
        AI_Output(opponent, hero, "DIA_RIGGER_ZONK_HERO_WIN_00_05"); //Твоя взяла. Хорошо, что без денег играли.
        AI_Output(hero, opponent, "DIA_RIGGER_ZONK_HERO_WIN_01_15"); //А то бы ты сейчас совсем иначе заговорил.
    }
    else if (Zonk_LastResult == ZONK_RESULT_LOSS)
    {
        Zonk_UIStatus("Канат победил.");
        AI_Output(opponent, hero, "DIA_RIGGER_ZONK_RIGGER_WIN_00_05"); //Ну вот. Учись, пока бесплатно!
        AI_Output(hero, opponent, "DIA_RIGGER_ZONK_RIGGER_WIN_01_15"); //Посмотрим, как в следующий раз повезет.
    };
    _Zonk_Queue("_Zonk_Close");
};

func void _Zonk_Abort()
{
    if (!Zonk_Active) { _Zonk_Close(); return; };
    Info_ClearChoices(DIA_Rigger_Zonk);
    Zonk_Finish(ZONK_RESULT_ABORT);
    Zonk_UIStatus("Партия прервана.");
    var C_NPC opponent; opponent = Hlp_GetNpc(NPC_Rigger);
    AI_Output(hero, opponent, "DIA_RIGGER_ZONK_ABORT_00_15"); //На этом закончим.
    AI_Output(opponent, hero, "DIA_RIGGER_ZONK_ABORT_01_05"); //Ладно. Кости никуда не денутся.
    _Zonk_Queue("_Zonk_EndConversation");
};

// Keep a real exit choice while AI work is pending, so the information
// manager retains this submenu when its synchronous choice callback returns.
func void _Zonk_KeepGameMenu()
{
    Info_ClearChoices(DIA_Rigger_Zonk);
    Info_AddChoice(DIA_Rigger_Zonk, DIALOG_ENDE, _Zonk_Abort);
};

func void _Zonk_ChooseAgain()
{
    if (!Zonk_Active) { return; };
    _Zonk_Queue("_Zonk_BeginSelection");
};

func void _Zonk_HeroReroll()
{
    if (Zonk_Turn != 0) || (!Zonk_Reroll()) { return; };
    var C_NPC opponent; opponent = Hlp_GetNpc(NPC_Rigger);
    AI_Output(hero, opponent, "DIA_RIGGER_ZONK_HERO_REROLL_00_15"); //Еще раз.
    _Zonk_Queue("_Zonk_BeginRoll");
};

func void _Zonk_HeroBank()
{
    if (Zonk_Turn != 0) || (!Zonk_BankTurn()) { return; };
    var C_NPC opponent; opponent = Hlp_GetNpc(NPC_Rigger);
    AI_Output(hero, opponent, "DIA_RIGGER_ZONK_HERO_BANK_00_15"); //Хватит. Записывай.
    if (Zonk_Active) { _Zonk_Queue("_Zonk_BeginRoll"); }
    else { _Zonk_Queue("_Zonk_Result"); };
};

func void _Zonk_Menu()
{
    if (!Zonk_Active) { return; };
    var string status; status = "";
    if (Zonk_SelectedScore() > 0) && (!Zonk_CanBank())
    {
        status = ConcatStrings("Нужно от ", IntToString(ZONK_MIN_BANK));
        status = ConcatStrings(status, " очков, остаток — до 3 костей.");
    };
    Zonk_UIDecide(Zonk_SelectedScore() > 0, Zonk_CanBank());
    Zonk_UIStatus(status);
    if (Zonk_Selected == Zonk_Available) && (!_Zonk_HotCommented)
    {
        _Zonk_HotCommented = true;
        var C_NPC opponent; opponent = Hlp_GetNpc(NPC_Rigger);
        AI_Output(opponent, hero, "DIA_RIGGER_ZONK_HERO_HOT_00_05"); //Все забрал! Ну что, еще по кругу?
    };
};

func void _Zonk_AIDecide()
{
    if (!Zonk_Active) || (Zonk_Turn != 1) { return; };
    var C_NPC opponent; opponent = Hlp_GetNpc(NPC_Rigger);
    if (Zonk_AIShouldBank())
    {
        if (!Zonk_BankTurn()) { return; };
        if (Zonk_Active)
        {
            AI_Output(opponent, hero, "DIA_RIGGER_ZONK_RIGGER_BANK_00_05"); //Пожалуй, хватит. Твой ход.
            _Zonk_Queue("_Zonk_BeginRoll");
        }
        else { _Zonk_Queue("_Zonk_Result"); };
    }
    else
    {
        if (!Zonk_Reroll()) { return; };
        AI_Output(opponent, hero, "DIA_RIGGER_ZONK_RIGGER_REROLL_00_05"); //Маловато. Брошу еще.
        _Zonk_Queue("_Zonk_BeginRoll");
    };
};

func void _Zonk_RollDone()
{
    if (!Zonk_Active) { return; };
    var C_NPC opponent; opponent = Hlp_GetNpc(NPC_Rigger);
    if (!Zonk_HasScore())
    {
        Zonk_UIStatus("Пустой бросок. Очки хода потеряны.");
        if (Zonk_Turn == 0)
        {
            AI_Output(opponent, hero, "DIA_RIGGER_ZONK_HERO_BUST_00_05"); //Вот и все. А мог бы вовремя остановиться.
        }
        else
        {
            AI_Output(opponent, hero, "DIA_RIGGER_ZONK_RIGGER_BUST_00_05"); //Вот говно! Все насмарку.
        };
        Zonk_Bust();
        AI_Wait(hero, 0.8);
        _Zonk_Queue("_Zonk_BeginRoll");
        return;
    };
    if (Zonk_Turn == 0)
    {
        if (Zonk_Score(Zonk_Faces, Zonk_Available) >= 750)
        {
            AI_Output(opponent, hero, "DIA_RIGGER_ZONK_HERO_GOOD_00_05"); //Неплохо! Только не зазнавайся.
        };
        _Zonk_Queue("_Zonk_BeginSelection");
    }
    else
    {
        Zonk_AISelect();
        if (Zonk_Selected == Zonk_Available)
        {
            AI_Output(opponent, hero, "DIA_RIGGER_ZONK_RIGGER_HOT_00_05"); //Все шесть! Можно и еще разок.
        }
        else if (Zonk_SelectedScore() >= 750)
        {
            AI_Output(opponent, hero, "DIA_RIGGER_ZONK_RIGGER_GOOD_00_05"); //Вот это уже другое дело!
        };
        AI_Wait(hero, 0.8);
        _Zonk_Queue("_Zonk_AIDecide");
    };
};

func void _Zonk_AwaitUI()
{
    if (!Zonk_Active) { return; };
    if (InfoManager_HasFinished())
    {
        Zonk_Finish(ZONK_RESULT_ABORT);
        Zonk_UIClose();
        return;
    };
    var int event; event = Zonk_UIEvent;
    Zonk_UIEvent = 0;
    if (event == ZONK_EVENT_ROLLED) { _Zonk_RollDone(); }
    else if (event == ZONK_EVENT_SELECTED) || (event == ZONK_EVENT_CANCEL)
    {
        _Zonk_Menu();
        AI_Wait(hero, 0.1);
        AI_Function(hero, _Zonk_AwaitUI);
    }
    else if (event == ZONK_EVENT_REROLL) { _Zonk_HeroReroll(); }
    else if (event == ZONK_EVENT_BANK) { _Zonk_HeroBank(); }
    else if (event == ZONK_EVENT_EDIT) { _Zonk_ChooseAgain(); }
    else if (event == ZONK_EVENT_ABORT) { _Zonk_Abort(); }
    else
    {
        // AI_Function itself does not wait. Retain a short queued wait until
        // the frame callback reports completion; no parser busy loop.
        AI_Wait(hero, 0.1);
        AI_Function(hero, _Zonk_AwaitUI);
    };
};

func void _Zonk_BeginRoll()
{
    if (!Zonk_Active) { return; };
    _Zonk_HotCommented = false;
    Zonk_UIRoll();
    AI_Wait(hero, 0.1);
    AI_Function(hero, _Zonk_AwaitUI);
};

func void _Zonk_BeginSelection()
{
    if (!Zonk_Active) { return; };
    Zonk_UISelect();
    AI_Wait(hero, 0.1);
    AI_Function(hero, _Zonk_AwaitUI);
};

func void _Zonk_BeginMatch()
{
    if (!Zonk_Active) { return; };
    Zonk_UIOpen();
    _Zonk_BeginRoll();
};

func void _Zonk_StartMatch(var int limit)
{
    if (!Zonk_Start(limit)) { return; };
    _Zonk_KeepGameMenu();
    _Zonk_Queue("_Zonk_BeginMatch");
};

func void _Zonk_Start2000() { _Zonk_StartMatch(ZONK_LIMIT_SHORT); };
func void _Zonk_Start4000() { _Zonk_StartMatch(ZONK_LIMIT_MEDIUM); };
func void _Zonk_Start6000() { _Zonk_StartMatch(ZONK_LIMIT_LONG); };

func void _Zonk_MenuBack()
{
    Info_ClearChoices(DIA_Rigger_Zonk);
};

func void DIA_Rigger_Zonk_Info()
{
    AI_Output(hero, self, "DIA_RIGGER_ZONK_00_15"); //Сыграем в кости?
    AI_Output(self, hero, "DIA_RIGGER_ZONK_01_05"); //Давай. До скольких играем?
    Info_ClearChoices(DIA_Rigger_Zonk);
    Info_AddChoice(DIA_Rigger_Zonk, "Назад", _Zonk_MenuBack);
    Info_AddChoice(DIA_Rigger_Zonk, "6000", _Zonk_Start6000);
    Info_AddChoice(DIA_Rigger_Zonk, "4000", _Zonk_Start4000);
    Info_AddChoice(DIA_Rigger_Zonk, "2000", _Zonk_Start2000);
};

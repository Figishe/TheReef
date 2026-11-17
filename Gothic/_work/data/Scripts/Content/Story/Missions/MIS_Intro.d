

instance DIA_Baron_Criminal (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_Criminal_Condition;
	information	= DIA_Baron_Criminal_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Baron_Criminal_Condition()
{
	return !ArrivedToReefCoast;
};

func void DIA_Baron_Criminal_Info()
{

    VAR C_NPC Guard;
    VAR C_NPC SayToGuard;
    VAR C_NPC SayToBaron;
    VAR C_NPC Criminal;

    Guard = Hlp_GetNpc(NPC_Guard);
    SayToGuard = Hlp_GetNpc(PC_Hero);
    SayToBaron = Hlp_GetNpc(PC_Hero);
    Baron = Hlp_GetNpc(NPC_Baron);
    Criminal = Hlp_GetNpc(PC_Hero);

    Wld_SendTrigger ("DOOR_GUARD");

    AI_TurnToNpc(Baron, Guard);
    AI_TurnToNpc(Guard, Baron);

    AI_GotoWP(Criminal, "BALCONY_HERO");
    AI_TurnToNpc(Criminal, Baron);
    AI_WaitTillEnd(Guard, Criminal);
    AI_WaitTillEnd(Baron, Criminal);

    AI_Output(Guard, SayToBaron, "DIA_BARON_CRIMINAL_00_06"); //Господин, я привел преступника по вашему приказу!
    AI_WaitTillEnd(Baron, Guard);
    AI_WaitTillEnd(Criminal, Guard);

    AI_Output(hero, Baron, "DIA_BARON_CRIMINAL_01_15"); //Я не преступник!
    AI_TurnToNpc(Baron, Criminal);
    AI_Output(Baron, Criminal, "DIA_BARON_CRIMINAL_02_10"); //Тишина! С тобой мы еще поговорим.

    AI_TurnToNpc(Baron, Guard);
    AI_Output(Baron, SayToGuard, "DIA_BARON_CRIMINAL_03_10"); //Капитану передай: штраф этого оборванца уплачен. Он искупит свою вину трудом.
    AI_TurnToNpc(Baron, Criminal);
    AI_Output(Baron, Criminal, "DIA_BARON_CRIMINAL_04_10"); //Я как раз собираюсь на охоту. Кто-то же должен носить все тяжести.
    AI_WaitTillEnd(Guard, Baron);
    AI_Output(Guard, SayToBaron, "DIA_BARON_CRIMINAL_05_06"); //Но господин, капитан собирался отправить его с утренним конвоем на рудники!
    AI_WaitTillEnd(Baron, Guard);
    AI_TurnToNpc(Baron, Guard);
    AI_Output(Baron, SayToGuard, "DIA_BARON_CRIMINAL_06_10"); //Я сказал - он идет со мной! Или капитан хочет оспорить мое слово? Свободен!
    AI_WaitTillEnd(Guard, Baron);
    AI_Output(Guard, SayToBaron, "DIA_BARON_CRIMINAL_07_06"); //Слушаюсь!

    // guard leaves
    AI_SetWalkmode(Guard,	NPC_RUN);
    AI_GotoWP(Guard, "WP_GUARD_ROOM_01");
    Npc_ExchangeRoutine		(Guard, "leave");
    AI_ContinueRoutine  (Guard);

    AI_TurnToNpc(Baron, Criminal);

    Info_ClearChoices	(DIA_Baron_Criminal);
    Info_AddChoice		(DIA_Baron_Criminal,"Дайте мне все объяснить! Я не преступник!",DIA_Baron_Intro);
};


func void DIA_Baron_Intro()
{
    Log_CreateTopic(TOPIC_GLOBAL, LOG_MISSION);
    Log_SetTopicStatus(TOPIC_GLOBAL, LOG_RUNNING);

    AI_Output(other, self, "DIA_BARON_CRIMINAL_08_15"); //Дайте мне все объяснить! Я не преступник!
    AI_Output(self, other, "DIA_BARON_CRIMINAL_09_10"); //Мне плевать, что ты там натворил. Это не имеет значения.

    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_00_10"); //Как мне сообщил твой "приятель", ты - опытный боцман. И можешь провести лодку даже в шторм.
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_01_15"); //Пожалуй, так и есть. Правда, в кандалах тяжеловато управлять судном.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_02_10"); //В твоем положении я бы не разбрасывался шутками. Впрочем, я могу облегчить твою участь.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_03_10"); //Так уж вышло, что мне нужна помощь опытных моряков. А кандидатов тут не так много.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_04_10"); //У меня к тебе предложение. Ты помогаешь мне провести лодку через рифы, а я - освобождаю тебя от обвинений.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_05_10"); //Надеюсь, тебя устраивают такие условия?
    AI_LogToDiary(TOPIC_GLOBAL, "Мне выдался шанс выбраться из-под стражи! Барон обещает снять с меня обвинения, если я проведу лодку через рифы. Говорит, нужна помощь опытных моряков. Интересно, а где же все остальные 'опытные моряки', почему я?");

	Info_ClearChoices	(DIA_Baron_Criminal);

	Info_AddChoice		(DIA_Baron_Criminal,"(СОГЛАСИЕ) Не спешу оказаться на рудниках.",DIA_Baron_Intro_Accepted);
    Info_AddChoice		(DIA_Baron_Criminal,"(ОТКАЗ) Я предпочту отправиться на рудники.",DIA_Baron_Intro_Declined);
    Info_AddChoice		(DIA_Baron_Criminal,"Но зачем идти на лодке в шторм?",DIA_Baron_Intro_Storm);
    Info_AddChoice		(DIA_Baron_Criminal,"Лодку? Рифы? Мы охотимся на акул?",DIA_Baron_Intro_Hunt);
    Info_AddChoice		(DIA_Baron_Criminal,"Мой приятель? О ком ты?",DIA_Baron_Intro_Rigger);
};

func void DIA_Baron_Intro_Rigger()
{
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_RIGGER_00_15"); //Мой приятель? О ком ты?
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_RIGGER_01_10"); //Марсовой по прозвищу Канат. Он уже ждет у лодки. Именно он рекомендовал твою кандидатуру.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_RIGGER_02_10"); //Скажи ему спасибо. Если бы он не намекнул перехватить тебя у стражи - отправили бы на рудники. Времена сейчас такие, всем нелегко.
};

func void DIA_Baron_Intro_Hunt()
{
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_HUNT_00_15"); //Лодку? Рифы? Мы охотимся на акул?
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_HUNT_01_10"); //Охота - это легенда для остальных. Моя истинная цель отличается. Мне нужно пройти через рифы. Как я понял, ты способен провести лодку даже в шторм.
};

func void DIA_Baron_Intro_Storm()
{
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_STORM_00_15"); //Но зачем идти на лодке в шторм? Я всякое видал, но если есть возможность обождать на суше...
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_STORM_01_10"); //Возможности нет. Мы отправляемся прямо сейчас. Я объясню все детали на месте.
};

func void DIA_Baron_Intro_Declined()
{
    AI_Output(other, self, "DIA_BARON_MISSION_DECLINED_00_15"); //Не то чтобы у меня было много вариантов... Но я предпочту отправиться на рудники.
    AI_Output(self, other, "DIA_BARON_MISSION_DECLINED_01_10"); //Как жаль, что наше знакомство было таким коротким.
    AI_Output(self, other, "DIA_BARON_MISSION_DECLINED_02_10"); //Я найду, кем тебя заменить. Но это уже совсем другая история.
    AI_StopProcessInfos(self);
    AI_StartState(self, ZS_PlayCreditsAndExit, 1, "");
};

func void ZS_PlayCreditsAndExit()
{
    PlayVideo("Credits.bik");
    ExitGame();
};

func void DIA_Baron_Intro_Accepted()
{
    VAR C_NPC Guard;	Guard = Hlp_GetNpc(NPC_Guard);

    Info_ClearChoices	(DIA_Baron_Criminal);

    AI_Output(other, self, "DIA_BARON_MISSION_ACCEPTED_00_15"); //Не то чтобы у меня было много вариантов... Не спешу оказаться на рудниках.
    AI_Output(self, other, "DIA_BARON_MISSION_ACCEPTED_01_10"); //Я могу считать это согласием?
    AI_Output(other, self, "DIA_BARON_MISSION_ACCEPTED_02_15"); //Да, я согласен.
    AI_Output(self, other, "DIA_BARON_MISSION_ACCEPTED_03_10"); //Вот, я отметил на карте нашу цель. Продумай маршрут.
    AI_LogToDiary(TOPIC_GLOBAL, "Было бы глупо не согласиться. Барон дал мне карту, на ней отмечена цель. Это час-два отсюда по морю. Требует отчаливать прямо сейчас. Да уж, надеюсь, не потонем. Куда он спешит в такой шторм?");

    AI_ReadFakeMap(hero, 1);

    AI_Output(other, self, "DIA_BARON_MISSION_ACCEPTED_04_15"); //Это будет непросто. Но я в жизни рисковал и сильнее.
    AI_Output(self, other, "DIA_BARON_MISSION_ACCEPTED_05_10"); //Тогда готовься, отчаливаем сейчас. Следуй за мной!

    AI_StopProcessInfos(self);

    Npc_ExchangeRoutine(self, "departure");
    Wld_SendTrigger("DOOR_GUARD_MOVER"); // force lock the door behind
    AI_Teleport(Guard, "WP_GUARD_ROOM_02");

};

// Finish the dialogue and its ZS_Talk cleanup before unloading its NPCs.
func void MIS_Intro_TransitionToCoast()
{
    if (!InfoManager_HasFinished()) { return; };
    if (Npc_IsInState(Rigger, ZS_Talk)) { return; };
    if (hero.aivar[AIV_INVINCIBLE]) { return; };
    if (hero.aivar[AIV_IMPORTANT]) { return; };

    FF_Remove(MIS_Intro_TransitionToCoast);
    DepartedForReef = true;
    AI_Teleport(hero, "TO_REEFCOAST");
};

instance DIA_Rigger_Hello (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_Hello_Condition;
	information	= DIA_Rigger_Hello_Info;
	permanent	= 0;
	important 	= 1;
    description = "Канат! Так и знал, что это был ты.";
};

func int DIA_Rigger_Hello_Condition()
{
	return !ArrivedToReefCoast;
};

func void DIA_Rigger_Hello_Info()
{
    var int distToBaron;
    var string debugMsg;
    distToBaron = Npc_GetDistToNpc(self, Baron);

    debugMsg = ConcatStrings("Distance to Baron: ", IntToString(distToBaron));
    PrintDebug(debugMsg);
    // PrintScreen (debugMsg, -1, -1, "font_old_10_white.tga", 10);

    if (Npc_IsDead(Baron) || distToBaron > 3000)
    {
        AI_Output(other, self, "DIA_RIGGER_RIGGER_HELLO_NO_BARON_00_15"); //Канат! Так и знал, что это был ты.
        AI_Output(self, other, "DIA_RIGGER_RIGGER_HELLO_NO_BARON_01_05"); //Конечно. А где барон?
        AI_Output(other, self, "DIA_RIGGER_RIGGER_HELLO_NO_BARON_02_15"); //Барон? А зачем нам барон? Погнали на лодке кататься!
        AI_Output(self, other, "DIA_RIGGER_RIGGER_HELLO_NO_BARON_03_05"); //Погнали!
        AI_StopProcessInfos(self);
        AI_StartState(self, ZS_PlayCreditsAndExit, 1, "");
    }
    else
    {
        if (distToBaron > 1000)
        {
            Npc_ExchangeRoutine(Baron, "departure_stay");
            AI_WaitTillEnd(hero, Baron);
            PrintDebug("Baron is too far away, force teleport!");
            // PrintScreen ("Baron is too far away, force teleport!", -1, -1, "font_old_10_white.tga", 10);
            Npc_ClearAIQueue(Baron);
            AI_ContinueRoutine  (Baron);
            AI_StandUpQuick(Baron);
            AI_Teleport(Baron, "BAY_03");
            //AI_GotoWP(Baron, "BAY_03");
        };

        AI_Output(hero, self, "DIA_RIGGER_RIGGER_HELLO_00_15"); //Канат! Так и знал, что это был ты.
        AI_Output(self, hero, "DIA_RIGGER_RIGGER_HELLO_01_05"); //Конечно. Ты ведь мне должен за выпивку. Как ты отдашь долг, если будешь сидеть в темнице? Или того хуже - уплывешь на Хоринис.
        AI_Output(self, hero, "DIA_RIGGER_RIGGER_HELLO_02_05"); //Лодка выдержит, я проверил. Ты сам-то готов?
        AI_Output(hero, self, "DIA_RIGGER_RIGGER_HELLO_03_15"); //Все весьма сумбурно. Но не похоже, чтобы у меня был выбор.
        AI_LogToDiary(TOPIC_GLOBAL, "Мой знакомый, Канат, тоже в деле. Он взял веревки - значит, куда-то придется лезть. Впрочем, как и всегда - он в этом специалист.");
        AI_WaitTillEnd(Baron, hero);
        AI_TurnToNpc(Baron, hero);
        AI_Output(Baron, hero, "DIA_RIGGER_RIGGER_HELLO_04_10"); //Хватит болтать! Спускайте лодку! За дело!
        AI_Wait(hero, 5);

        AI_StopProcessInfos(self);
        FF_ApplyOnceExt(MIS_Intro_TransitionToCoast, 100, -1);
    };
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Intro()
{
    MIS_Debug_SetKnowsInfo(DIA_Baron_Criminal, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_Hello, FALSE);

    DepartedForReef = false;
    ArrivedToReefCoast = FALSE;
};

func void MIS_Debug_Finish_Intro()
{
    DepartedForReef = true;
    ArrivedToReefCoast = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_Criminal, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_Hello, TRUE);
};

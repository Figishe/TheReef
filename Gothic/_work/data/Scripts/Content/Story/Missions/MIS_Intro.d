

INSTANCE DIA_Baron_Criminal (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_Criminal_Condition;
	information	= DIA_Baron_Criminal_Info;
	permanent	= 0;
	important 	= 1;
};                       

FUNC INT DIA_Baron_Criminal_Condition()
{
	return 1;
};

FUNC VOID DIA_Baron_Criminal_Info()
{	

    VAR C_NPC Guard;		Guard = Hlp_GetNpc(NPC_Guard);
    VAR C_NPC SayToGuard;	SayToGuard = Hlp_GetNpc(PC_Hero);
    VAR C_NPC SayToBaron;	SayToBaron = Hlp_GetNpc(PC_Hero);
    VAR C_NPC Baron;		Baron = Hlp_GetNpc(NPC_Baron);
    VAR C_NPC Criminal;		Criminal = Hlp_GetNpc(PC_Hero);

    Wld_SendTrigger ("DOOR_GUARD");

    AI_TurnToNpc(Baron, Guard);
    AI_TurnToNpc(Guard, Baron);

    AI_GotoWP(Criminal, "BALCONY_HERO");
    AI_WaitTillEnd(Guard, Criminal);
    AI_WaitTillEnd(Baron, Criminal);

    AI_Output(Guard, SayToBaron, "DIA_BARON_CRIMINAL_00_06"); //Господин, я привел преступника по вашему приказу!
    AI_WaitTillEnd(Baron, Guard);
    AI_WaitTillEnd(Criminal, Guard);

    AI_Output(Criminal, Baron, "DIA_BARON_CRIMINAL_01_15"); //Дайте мне все объяснить! Я не преступник!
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
    Npc_ExchangeRoutine		(Guard, "leave"); 
    AI_ContinueRoutine  (Guard);
    AI_Wait(Baron, 3);

    AI_TurnToNpc(Baron, Criminal);
    AI_StopProcessInfos(self);
};

INSTANCE DIA_Baron_Intro (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_Intro_Condition;
	information	= DIA_Baron_Intro_Info;
	permanent	= 0;
	important 	= 1;
};                       

FUNC INT DIA_Baron_Intro_Condition()
{
	if ( Npc_KnowsInfo(hero, DIA_Baron_Criminal))
	{
		return 1;
	};
};

FUNC VOID DIA_Baron_Intro_Info()
{	
    Wld_SendTrigger ("DOOR_GUARD");
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_00_10"); //Как мне сообщил твой "приятель", ты - опытный боцман. И можешь провести лодку даже в шторм.
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_01_15"); //Пожалуй, так и есть. Правда, в кандалах тяжеловато управлять судном.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_02_10"); //В твоем положении я бы не разбрасывался шутками. Впрочем, я могу облегчить твою участь.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_03_10"); //Так уж вышло, что мне нужна помощь опытных моряков. А кандидатов тут не так много. 
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_04_10"); //У меня к тебе предложение. Ты помогаешь мне провести лодку через рифы, а я - освобождаю тебя от обвинений.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_05_10"); //Надеюсь, тебя устраивают такие условия?
    
	Info_ClearChoices	(DIA_Baron_Intro);
	
	Info_AddChoice		(DIA_Baron_Intro,"(СОГЛАСИЕ) Не спешу оказаться на рудниках.",DIA_Baron_Intro_Accepted);
    Info_AddChoice		(DIA_Baron_Intro,"(ОТКАЗ) Я предпочту отправиться на рудники.",DIA_Baron_Intro_Declined);
    Info_AddChoice		(DIA_Baron_Intro,"Но зачем идти на лодке в шторм?",DIA_Baron_Intro_Storm);
    Info_AddChoice		(DIA_Baron_Intro,"Лодку? Рифы? Мы охотимся на акул?",DIA_Baron_Intro_Hunt);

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
    PlayVideo ( "Credits.bik");
	ExitGame();
};

func void DIA_Baron_Intro_Accepted()
{
    AI_Output(other, self, "DIA_BARON_MISSION_ACCEPTED_00_15"); //Не то чтобы у меня было много вариантов... Не спешу оказаться на рудниках.
    AI_Output(self, other, "DIA_BARON_MISSION_ACCEPTED_01_10"); //Я могу считать это согласием?
    AI_Output(other, self, "DIA_BARON_MISSION_ACCEPTED_02_15"); //Да, я согласен.
    AI_Output(self, other, "DIA_BARON_MISSION_ACCEPTED_03_10"); //Вот, я отметил на карте нашу цель. Продумай маршрут.
    
    CreateInvItem (other, Fakescroll);
    AI_UseItemToState (other, Fakescroll, 1);
    AI_Wait (other, 3);
    AI_UseItemToState (other, Fakescroll, -1);
    Npc_RemoveInvItems(other,	Fakescroll,	1);

    AI_Output(other, self, "DIA_BARON_MISSION_ACCEPTED_04_15"); //Это будет непросто. Но я в жизни рисковал и сильнее.
    AI_Output(self, other, "DIA_BARON_MISSION_ACCEPTED_05_10"); //Тогда готовься, отчаливаем через десять минут.
    AI_StopProcessInfos(self);
};
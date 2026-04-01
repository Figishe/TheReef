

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

    AI_TurnToNpc(Baron, Guard);
    AI_TurnToNpc(Guard, Baron);
    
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
    AI_Wait(Baron, 3);

    AI_TurnToNpc(Baron, Criminal);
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
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_00_10"); //Как мне сообщил твой "приятель", ты - опытный боцман. И можешь провести лодку даже в шторм.
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_01_15"); //Пожалуй, так и есть. Правда, в кандалах тяжеловато управлять судном.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_02_10"); //В твоем положении я бы не разбрасывался шутками. Впрочем, я могу облегчить твою участь.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_03_10"); //Так уж вышло, что мне нужна помощь опытных моряков. А кандидатов тут не так много. 
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_04_10"); //У меня к тебе предложение. Ты помогаешь мне провести лодку через рифы, а я - освобождаю тебя от обвинений.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_05_10"); //Надеюсь, тебя устраивают такие условия?
    // AI_Output(self, other, "DIA_BARON_MISSION_INTRO_06_10"); //Я могу считать это согласием?
    // AI_Output(other, self, "DIA_BARON_MISSION_INTRO_07_15"); //Но зачем идти на лодке в шторм? Я всякое видал, но если есть возможность обождать на суше…
    // AI_Output(self, other, "DIA_BARON_MISSION_INTRO_08_10"); //Возможности нет. Мы отправляемся прямо сейчас. Я объясню все детали на месте.
};
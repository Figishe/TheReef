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
	return 1;
};

FUNC VOID DIA_Baron_Intro_Info()
{	
	AI_Output(self, other, "DIA_BARON_MISSION_INTRO_00_10"); //Как мне сообщил, хм.. твой приятель — ты — лучший боцман в округе.
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_01_15"); //Пожалуй, так и есть. Правда, в кандалах тяжеловато управлять судном.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_02_10"); //В твоем положении я бы не разбрасывался шутками. Впрочем, я могу облегчить твою участь.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_03_10"); //Так уж вышло, что мне нужна команда опытных моряков. А кандидатов тут не так много. 
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_04_10"); //У меня к тебе предложение. Ты помогаешь мне провести лодку через рифы, а я — освобождаю тебя от обвинений.
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_05_15"); //Не то чтобы у меня было много вариантов… Не спешу оказаться на рудниках.
    // AI_Output(self, other, "DIA_BARON_MISSION_INTRO_06_10"); //Я могу считать это согласием?
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_07_15"); //Но зачем идти на лодке в шторм? Я всякое видал, но если есть возможность обождать на суше…
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_08_10"); //Возможности нет. Мы отправляемся прямо сейчас. Я объясню все детали на месте.
};
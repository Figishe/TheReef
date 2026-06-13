// ************************************************************
// 			  				   EXIT 
// ************************************************************

INSTANCE DIA_Hermit_EXIT (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 999;
	condition	= DIA_Hermit_EXIT_Condition;
	information	= DIA_Hermit_EXIT_Info;
	permanent	= 1;
	description = DIALOG_ENDE;
};                       

FUNC INT DIA_Hermit_EXIT_Condition()
{
	return 1;
};

FUNC VOID DIA_Hermit_EXIT_Info()
{	
	AI_StopProcessInfos	(self);
};


// ************************************************************
// 						Intro
// ************************************************************

INSTANCE DIA_Hermit_Hello (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_Hello_Condition;
	information	= DIA_Hermit_Hello_Info;
	permanent	= 0;
	important 	= 1;
};                       

FUNC INT DIA_Hermit_Hello_Condition()
{
	return 1;
};

FUNC VOID DIA_Hermit_Hello_Info()
{	
	AI_Output(other, self, "DIA_HERMIT_INTRO_00_15"); //Здравствуй, старик
	AI_Output(self, other, "DIA_HERMIT_INTRO_01_03"); //Море-то знает... скалы не прощают, не, не прощают...
	AI_Output(self, other, "DIA_HERMIT_INTRO_02_03"); //Ветер принес соль, а теперь принес и шаги... чужие шаги.
	AI_Output(other, self, "DIA_HERMIT_INTRO_03_15"); //Эй, старик! Ты в порядке?
	AI_Output(self, other, "DIA_HERMIT_INTRO_04_03"); //Слышу? Я слышу, как камни хрустят.
	AI_Output(self, other, "DIA_HERMIT_INTRO_05_03"); //А ты... а что тебе надо?
	AI_Output(self, other, "DIA_HERMIT_INTRO_06_03"); //Всегда ведь что-то надо, да?
};

// ************************************************************
// 						Herbs: ask
// ************************************************************

INSTANCE DIA_Hermit_HerbsAsk (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_HerbsAsk_Condition;
	information	= DIA_Hermit_HerbsAsk_Info;
	permanent	= 0;
	description	= "Есть у тебя трава, чтобы успокоить головную боль?";
};                       

FUNC INT DIA_Hermit_HerbsAsk_Condition()
{
	if ((MIS_Headache_status == MIS_ACTIVE) && (Npc_KnowsInfo(hero, DIA_Hermit_Hello)))
	{
		return TRUE;
	};

	return FALSE;
};

FUNC VOID DIA_Hermit_HerbsAsk_Info()
{	
	AI_Output(other, self, "DIA_HERMIT_HERBS_ASK_00_15"); //Есть у тебя трава, чтобы успокоить головную боль?
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_01_03"); //Есть, есть такие. На грядке-то погляди!
	AI_Output(self, other, "DIA_HERMIT_HERBS_ASK_02_03"); //Бери, бери, чего ждешь?
};


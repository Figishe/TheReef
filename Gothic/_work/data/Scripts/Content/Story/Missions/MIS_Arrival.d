instance DIA_Baron_ArrivalBoat (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ArrivalBoat_Condition;
	information	= DIA_Baron_ArrivalBoat_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Baron_ArrivalBoat_Condition()
{
	return ArrivedToReefCoast;
};

func void DIA_Baron_ArrivalBoat_Info()
{
	Log_CreateTopic(TOPIC_SEARCH_SHIP, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_SEARCH_SHIP, LOG_RUNNING);

	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_ARRIVAL_GOAL_00_15"); //Дальше морем не пройти - самоубийство.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger); // Baron is in the displaced slot.
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_01_05"); //Так и что дальше? В чем наша цель?

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_02_10"); //Я ищу корабль, который потерпел крушение. На нем перевозили ценный груз. Мне нужно вернуть его.
	AI_LogToDiary(TOPIC_GLOBAL, "Только в бухте Барон сказал, зачем мы сюда поплыли в шторм. Ему нужен ценный груз с разбившегося корабля. Судя по всему, крушение случилось недавно - Барон обеспокоен тем, что мародеры доберутся до корабля раньше него.");
	AI_RiggerMoral_AddGreed(self, 35); // Chapter 1 entry (moral tutorial / preview)
	AI_TurnToNpc(Baron, hero);
	AI_Output(other, self, "DIA_BARON_ARRIVAL_GOAL_03_15"); //Корабль? А откуда ты знаешь, что он разбился здесь?
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_04_10"); //У меня есть свои источники. А вам эти детали ни к чему. Ваша задача - помочь мне добраться до корабля раньше, чем до него доберутся мародеры.

	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_05_05"); //Дальше у моря отвесные скалы. Если корабль разбился под ними - придется спускаться по веревкам.

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_06_10"); //Отсюда пойдем по суше. Здесь когда-то проходил торговый путь. Потом землетрясение внесло... коррективы.
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_07_10"); //По крайней мере частично старая дорога должна была сохраниться. Нам надо выйти на нее - и двигаться на запад.

	// The test INI can start directly on the coast, skipping the intro.
	if (!Npc_KnowsInfo(hero, DIA_Baron_Criminal))
	{
		Log_CreateTopic(TOPIC_GLOBAL, LOG_MISSION);
		Log_SetTopicStatus(TOPIC_GLOBAL, LOG_RUNNING);
	};

	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Дальше морем хода нет. Надо выйти на старую торговую дорогу и двигаться по ней. пока мародеры не добрались до корабля первыми.");
	TRIA_Finish();
	AI_StopProcessInfos(self);
	RunWorldTimeUntilFrozen(TIME_PLANKS_H, TIME_PLANKS_M);
};

instance DIA_Baron_ArrivalWreck (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ArrivalWreck_Condition;
	information	= DIA_Baron_ArrivalWreck_Info;
	permanent	= 0;
	important 	= 0;
    description = "Откуда ты знаешь о крушении? Кто-то выжил?";
};

func int DIA_Baron_ArrivalWreck_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	return Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat);
};

func void DIA_Baron_ArrivalWreck_Info()
{
	AI_Output(other, self, "DIA_BARON_ARRIVAL_WRECK_00_15"); //Откуда ты знаешь о крушении? Кто-то выжил?
    AI_Output(self, other, "DIA_BARON_ARRIVAL_WRECK_01_10"); //У меня есть свои источники. А вам эти детали ни к чему. Ваша задача - помочь мне добраться до корабля раньше, чем до него доберутся мародеры.
};

instance DIA_Baron_ArrivalCargo (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_ArrivalCargo_Condition;
	information	= DIA_Baron_ArrivalCargo_Info;
	permanent	= 0;
	important 	= 0;
    description = "Что за груз ты ищешь?";
};

func int DIA_Baron_ArrivalCargo_Condition()
{
	return (Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat) && (MIS_Detour_status == MIS_INACTIVE));
};

func void DIA_Baron_ArrivalCargo_Info()
{
	AI_Output(other, self, "DIA_BARON_ARRIVAL_CARGO_00_15"); //Что за груз ты ищешь?
    AI_Output(self, other, "DIA_BARON_ARRIVAL_CARGO_01_10"); //Вы сами увидите, когда мы доберемся до корабля. Не хочу забивать вам голову такими нюансами.
    AI_Output(self, other, "DIA_BARON_ARRIVAL_CARGO_02_10"); //Сейчас главная задача - найти сам корабль. Остальное обсудим позже.
};

instance DIA_Rigger_ArrivalRigger (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_ArrivalRigger_Condition;
	information	= DIA_Rigger_ArrivalRigger_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_ArrivalRigger_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat);
};

func void DIA_Rigger_ArrivalRigger_Info()
{
	MIS_Arrival_status = MIS_ACTIVE;
	Npc_ExchangeRoutine(Baron, "to_bridge");
	Npc_ExchangeRoutine(Rigger, "to_bridge");
	Baron.aivar[AIV_PARTYMEMBER] = TRUE;
	Rigger.aivar[AIV_PARTYMEMBER] = TRUE;

	AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_00_05"); //Как тебе морская прогулка, а? Размялся?
	AI_Output(other, self, "DIA_RIGGER_ARRIVAL_RIGGER_01_15"); //И не говори. Скажи спасибо, что мы еще не кормим рыб.
	AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_02_05"); //Я в тебе и не сомневался. Стал бы я иначе рекомендовать именно ТЕБЯ Барону!
	AI_Output(other, self, "DIA_RIGGER_ARRIVAL_RIGGER_03_15"); //Как видишь, мы пока живы. Но нам еще предстоит обратный путь.
	AI_RiggerMoral_AddFear(self, 45); // chapter 1 start (moral tutorial / preview)
	AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_04_05"); //Об этом я пока предпочитаю не задумываться.

	AI_TurnToNpc(Baron, hero);
	AI_WaitTillEnd(Baron, Rigger);
	AI_Wait(Rigger, 1);
	AI_TurnToNpc(Baron, Rigger);
	AI_Output(Baron, hero, "DIA_RIGGER_ARRIVAL_RIGGER_05_10"); //Идемте! От этих водорослей уже тошнит.
	AI_WaitTillEnd(Rigger, Baron);
	AI_StopProcessInfos(self);
	AI_ContinueRoutine(Baron);
	
	B_Kapitelwechsel(1);
};

instance DIA_Rigger_ArrivalStatus (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 998;
	condition	= DIA_Rigger_ArrivalStatus_Condition;
	information	= DIA_Rigger_ArrivalStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Ну что?";
};

func int DIA_Rigger_ArrivalStatus_Condition()
{
	return (MIS_Arrival_status == MIS_ACTIVE);
};

func void DIA_Rigger_ArrivalStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //Ну что?
	AI_Output(self, hero, "DIA_RIGGER_ARRIVAL_STATUS_FOLLOW_00_05"); //Идем за Бароном!
	AI_StopProcessInfos(self);
};

instance DIA_Baron_ArrivalStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 998;
	condition	= DIA_Baron_ArrivalStatus_Condition;
	information	= DIA_Baron_ArrivalStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Каков план?";
};

func int DIA_Baron_ArrivalStatus_Condition()
{
	if (MIS_Arrival_status != MIS_ACTIVE) { return FALSE; };
	if (!Npc_KnowsInfo(hero, DIA_Rigger_ArrivalRigger)) { return FALSE; };
	return TRUE;
};

func void DIA_Baron_ArrivalStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	AI_Output(self, hero, "DIA_RIGGER_ARRIVAL_STATUS_FOLLOW_01_10"); //Идем! Нам нужно выйти на дорогу.
	AI_StopProcessInfos(self);
};

var int Arrival_FirewaransObserved;
var int Arrival_DeadFishObserved;
var int Arrival_DeadSharkObserved;

func void TRIGGER_FIREWARAN_OBSERVE()
{
	if (Arrival_FirewaransObserved)
	{
		return;
	};

	LogOnscreen("TRIGGER_FIREWARAN_OBSERVE");

	if Npc_GetDistToWP(Baron, "ARRIVAL_FIREWARAN_OBSERVE") > 800
	{
		return;
	};

	Arrival_FirewaransObserved = TRUE;

	Npc_ClearAIQueue(Rigger);
	Npc_ClearAIQueue(Baron);
	AI_StandUp(Rigger);
	AI_StandUp(Baron);
	AI_Output(Baron, NULL, "DIA_BARON_ARRIVAL_FIREWARANS_00_10"); //Не подходите к ящерицам!
	AI_TurnToNpc(Rigger, Baron);
	AI_RiggerMoral_AddFear(Rigger, 5); // chapter 1: arrival path, required 
	AI_Wait(Rigger, 2);
	AI_Output(Rigger, NULL, "DIA_BARON_ARRIVAL_FIREWARANS_01_05"); //Черт! Я-то не буду, но они сами подойдут!
	AI_ContinueRoutine(Baron);
	AI_ContinueRoutine(Rigger);
};

func void TRIGGER_DEAD_FISH()
{
	if (Arrival_DeadFishObserved)
	{
		return;
	};

	Arrival_DeadFishObserved = TRUE;

	Wld_SendTrigger("CAM_DEAD_FISH");
	AI_Wait(hero, 1);
	AI_Output(hero, NULL, "DIA_RIGGER_ARRIVAL_DEAD_FISH_00_15"); //Дохлые рыбы...

	if (Npc_GetDistToNpc(Rigger, hero) < 1500)
	{
		Npc_ClearAIQueue(Rigger);
		AI_GotoWP(Rigger, "ARRIVAL_RIGGER_OBSERVE_DEAD_FISH");
		AI_WaitTillEnd(Rigger, Hero);
		AI_Output(Rigger, NULL, "DIA_RIGGER_ARRIVAL_DEAD_FISH_01_05"); //Даже не верится. Вот это волна тут была!
		AI_ContinueRoutine(Rigger);
	};
};

func void TRIGGER_DEAD_SHARK_OBSERVE()
{
	if (Arrival_DeadSharkObserved)
	{
		return;
	};

	Arrival_DeadSharkObserved = TRUE;

	Wld_SendTrigger("CAM_DEAD_SHARK");
	AI_Output(hero, NULL, "DIA_RIGGER_ARRIVAL_DEAD_SHARK_00_15"); //Ого! Вот это гадина морская!

	if (Npc_GetDistToNpc(Rigger, hero) < 1500)
	{
		Npc_ClearAIQueue(Rigger);
		AI_WaitTillEnd(Rigger, Hero);
		AI_Output(Rigger, NULL, "DIA_RIGGER_ARRIVAL_DEAD_SHARK_01_05"); //Акула?
		AI_ContinueRoutine(Rigger);
	};
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Arrival()
{
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalBoat, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalWreck, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalCargo, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ArrivalRigger, FALSE);
    MIS_Arrival_status = MIS_INACTIVE;

    Arrival_FirewaransObserved = FALSE;
    Arrival_DeadFishObserved = FALSE;
    Arrival_DeadSharkObserved = FALSE;
};

func void MIS_Debug_Finish_Arrival()
{
    Arrival_FirewaransObserved = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalBoat, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalWreck, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_ArrivalCargo, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ArrivalRigger, TRUE);
    MIS_Arrival_status = MIS_COMPLETED;
};

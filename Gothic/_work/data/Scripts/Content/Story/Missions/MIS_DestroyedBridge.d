var int PlanksFoundInGrotto;
var int PlanksFoundInBarn;
var int GrottoPlanksAmbushSpawned;
var int PlanksDelivered;
var int BridgeSeen;
var int BridgeRepaired;
var int RopeBridgeObserved;
var int RopeBridgeEarthquakeTriggered;
var int PlanksDeliveryReminderAt;
var int PlanksIdeasWhereAsked;
var int PlanksSeekTooFarCommentedForest;

const int PLANKS_DELIVERY_REMINDER_DELAY = 180000;

func void TRIGGER_DESTROYED_BRIDGE_APPROACH()
{
	if (BridgeSeen)
	{
		return;
	};

	LogOnscreen("TRIGGER_DESTROYED_BRIDGE_APPROACH");

	if Npc_GetDistToWP(Baron, "DESTROYED_BRIDGE_APPROACH") > 800
	{
		return;
	};

	BridgeSeen = TRUE;

	Npc_ClearAIQueue(Baron);
	AI_StandUp(Baron);
	AI_Output(Baron, NULL, "DIA_BARON_BRIDGE_APPROACH_00_10"); //Вижу впереди мост! К нему!
	AI_ContinueRoutine(Baron);
};

instance DIA_Baron_ReachDestroyedBridge (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ReachDestroyedBridge_Condition;
	information	= DIA_Baron_ReachDestroyedBridge_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Baron_ReachDestroyedBridge_Condition()
{
	return (Npc_GetDistToWP(Baron, "BRIDGE_OBSERVE_BARON") < Dist_ReactBridgeDestroyed);
};

var int DestroyedBridge_IdeasProposed;

func void DIA_Baron_ReachDestroyedBridge_Info()
{
    MIS_Arrival_status = MIS_COMPLETED;
    MIS_DestroyedBridge_status = MIS_ACTIVE;

    Npc_ExchangeRoutine(Rigger, "observe_bridge");

    Log_CreateTopic(TOPIC_DESTROYED_BRIDGE, LOG_MISSION);
    Log_SetTopicStatus(TOPIC_DESTROYED_BRIDGE, LOG_RUNNING);

    TRIA_Invite(Rigger);
    TRIA_Start();

    Wld_SendTrigger("CAM_DESTROYED_BRIDGE");

	AI_GotoWP(other, "BRIDGE_OBSERVE_HERO");
	AI_GotoWP(self, "BRIDGE_OBSERVE_BARON");
	AI_AlignToWP(self);

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_GotoWP(self, "BRIDGE_OBSERVE_RIGGER");
	AI_AlignToWP(self);

	TRIA_Next(Baron);
	AI_Wait(self, 3);
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_00_10"); //Черт! Ни метра не пройти по этой дороге.

    AI_TurnToNpc(Rigger, Baron);
    TRIA_Next(Rigger);
	AI_Function(self, DiaCAM_Update);
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_01_05"); //И давно этот мост обвалился?

    TRIA_Next(Baron);
	AI_TurnToNpc(self, Rigger);
    AI_Output(self, other, "DIA_BARON_BRIDGE_DESTROYED_02_10"); //А какая разница? Давайте думать, как быть дальше.
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Дорога ведет через обрушенный мост. Придется искать варианты перебраться на ту сторону.");

    TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_03_05"); //Может, вернемся к лодке да пройдем еще немного морем?

	AI_TurnToNpc(hero, self);
    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_04_15"); //Ты видишь эти скалы? Там даже негде причалить!

    TRIA_Next(Baron);
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_05_10"); //Значит, морем не пройти. Ваши идеи?
	AI_TurnToNpc(hero, self);
	AI_TurnToNpc(self, hero);

    Info_ClearChoices   (DIA_Baron_ReachDestroyedBridge);

    DestroyedBridge_IdeasProposed = 0;
    Info_AddChoice      (DIA_Baron_ReachDestroyedBridge,"Канат, может, придумаешь что-то с веревками?",DIA_Baron_BridgeDestroyedIdea3);
	Info_AddChoice      (DIA_Baron_ReachDestroyedBridge,"Может, ущелье получится обойти?",DIA_Baron_BridgeDestroyedIdea1);
    Info_AddChoice      (DIA_Baron_ReachDestroyedBridge,"Может, перекинем бревно на ту сторону?",DIA_Baron_BridgeDestroyedIdea2);
};

func void DIA_Baron_BridgeDestroyed_YetAnotherSillyIdea()
{
    DestroyedBridge_IdeasProposed += 1;

    if (DestroyedBridge_IdeasProposed >= 2)
    {
        Info_ClearChoices (DIA_Baron_ReachDestroyedBridge);

        AI_TurnToNpc(self, Rigger);
        AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA3_01_10"); //Вот ты же хваленый канатчик! Так используй свои веревки!
		AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Старая дорога упирается в обвалившийся мост. Барон считает, что Канат должен использовать свои веревки, чтобы перебраться на ту сторону. Что-нибудь придумаем.");

        TRIA_Finish();
        AI_StopProcessInfos(self);
    };
};

func void DIA_Baron_BridgeDestroyedIdea1()
{
    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_IDEA1_00_15"); //Может, ущелье получится обойти?
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA1_01_10"); //Сильно сомневаюсь. Посмотри на карту.

	AI_ReadFakeMap(hero, 1);

    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_IDEA1_02_15"); //На карте здесь единственный путь.
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA1_03_10"); //Видишь? Если бы его так просто было обойти - тут бы вообще не строили мост.

    DIA_Baron_BridgeDestroyed_YetAnotherSillyIdea();
};

func void DIA_Baron_BridgeDestroyedIdea2()
{
    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_IDEA2_00_15"); //Может, перекинем бревно на ту сторону?
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA2_01_10"); //Не представляю, как это возможно.
    AI_Output(self, hero, "DIA_BARON_BRIDGE_DESTROYED_IDEA2_02_10"); //Оно же просто сорвется в ущелье.

    DIA_Baron_BridgeDestroyed_YetAnotherSillyIdea();
};

func void DIA_Baron_BridgeDestroyedIdea3()
{
    TRIA_Next(Rigger);
    AI_TurnToNpc(hero, self);

    AI_Output(hero, self, "DIA_BARON_BRIDGE_DESTROYED_IDEA3_00_15"); //Канат, может, придумаешь что-то с веревками?
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Старая дорога упирается в обвалившийся мост. Хорошо, что у Каната есть веревки. Что-нибудь придумаем.");

    TRIA_Finish();
    AI_StopProcessInfos(Baron);
};


instance DIA_Rigger_ReachDestroyedBridge(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_ReachDestroyedBridge_Condition;
	information	= DIA_Rigger_ReachDestroyedBridge_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_ReachDestroyedBridge_Condition()
{
	return (Npc_GetDistToWP(hero, "BRIDGE_OBSERVE_BARON") < Dist_ReactBridgeDestroyed && Npc_KnowsInfo(hero, DIA_Baron_ReachDestroyedBridge) && !PlanksDelivered);
};

func void DIA_Rigger_ReachDestroyedBridge_Info()
{
	AI_Output(Rigger, hero, "DIA_RIGGER_BRIDGE_IDEA_00_05"); //Думаю, я могу соорудить тут что-то вроде веревочного моста.
	AI_Output(Rigger, hero, "DIA_RIGGER_BRIDGE_IDEA_01_05"); //Веревки у нас достаточно. Правда вот доски придется поискать.

    AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Канат готов соорудить веревочный мост, если найдем крепкие сухие доски. Стоит поискать в округе - Барон предлагает сходить назад по дороге. Может, наткнемся на старые постройки.");

    AI_TurnToNpc(Baron, Rigger);
    AI_WaitTillEnd(Baron, Rigger);
	AI_SetWalkmode(Baron, NPC_WALK);
    AI_Output(Baron, hero, "DIA_RIGGER_BRIDGE_IDEA_02_10"); //Так найдите их! Сходите назад по дороге, может там что есть. Но не задерживайтесь!
	AI_Wait(Baron, 3);
	AI_SetWalkmode(Baron, NPC_RUN);
    AI_StopProcessInfos(self);
    Npc_ExchangeRoutine(Rigger, "follow_seek_planks_BRIDGE_RIGGER");
	Npc_ExchangeRoutine(Baron, "wait_bridge_repair");
	Baron.aivar[AIV_PARTYMEMBER] = FALSE;
	Rigger.aivar[AIV_PARTYMEMBER] = TRUE;
};

instance DIA_Rigger_DestroyedBridgeStatus (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 998;
	condition	= DIA_Rigger_DestroyedBridgeStatus_Condition;
	information	= DIA_Rigger_DestroyedBridgeStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Ну что?";
};

func int DIA_Rigger_DestroyedBridgeStatus_Condition()
{
	if (MIS_DestroyedBridge_status != MIS_ACTIVE) { return FALSE; };
	if (MIS_Hunt_status == MIS_ACTIVE) { return FALSE; };
	return TRUE;
};

func void DIA_Rigger_DestroyedBridgeStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //Ну что?
	if ((PlanksFoundInBarn || PlanksFoundInGrotto) && !PlanksDelivered)
	{
		AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVER_REMINDER_00_05"); //Ну что? Готов тащить доски?
		Info_ClearChoices(DIA_Rigger_DestroyedBridgeStatus);
		Info_AddChoice(DIA_Rigger_DestroyedBridgeStatus, "(СЦЕНА) Готов, потащили.", DIA_Rigger_PlanksDeliveryReady);
		Info_AddChoice(DIA_Rigger_DestroyedBridgeStatus, "Хочу еще немного осмотреться тут.", DIA_Rigger_PlanksDeliveryPause);
	}
	else if (PlanksDelivered)
	{
		AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVERED_01_05"); //Мне надо перелезть на другую сторону по скале и закрепить там веревки. Это займет время.
	}
	else if (Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInCapeGrotto))
	{
		AI_Output(self, hero, "DIA_RIGGER_DESTROYED_BRIDGE_STATUS_GROTTO_00_05"); //Я в грот не полезу! Если хочешь, можешь осмотреть его сам.
	}
	else if (Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInBarn))
	{
		AI_Output(self, hero, "DIA_RIGGER_DESTROYED_BRIDGE_STATUS_BARN_00_05"); //Осмотри сарай, я пока умоюсь.
	}
	else if (!PlanksIdeasWhereAsked)
	{
		PlanksIdeasWhereAsked = TRUE;
		AI_Output(self, other, "DIA_RIGGER_PLANKS_IDEAS_WHERE_01_05"); //Даже не знаю.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_IDEAS_WHERE_02_05"); //На побережье шторм вынес бревна - но это не годится. Они вымокшие насквозь.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_IDEAS_WHERE_03_05"); //Веревки такой вес не выдержат. Нам бы что-то сухое.
		AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Канат считает, что на побережье мы ничего не найдем - все вымокло.");
		AI_Output(self, other, "DIA_RIGGER_PLANKS_IDEAS_WHERE_04_05"); //Пойдем, пройдемся. По пути подумаем.
	}
	else
	{
		AI_Output(self, hero, "DIA_RIGGER_DESTROYED_BRIDGE_STATUS_SEARCH_00_05"); //Надо где-то найти доски. Идем.
	};
};

instance DIA_Baron_DestroyedBridgeStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 998;
	condition	= DIA_Baron_DestroyedBridgeStatus_Condition;
	information	= DIA_Baron_DestroyedBridgeStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Каков план?";
};

func int DIA_Baron_DestroyedBridgeStatus_Condition()
{
	if (MIS_DestroyedBridge_status != MIS_ACTIVE) { return FALSE; };
	if (MIS_Hunt_status == MIS_ACTIVE) { return FALSE; };
	return TRUE;
};

func void DIA_Baron_DestroyedBridgeStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	AI_Output(self, hero, "DIA_RIGGER_DESTROYED_BRIDGE_STATUS_SEARCH_01_10"); //Вам нужно найти материалы на веревочный мост.
};

instance DIA_Rigger_GoSeekPlanksObserveBarn(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksObserveBarn_Condition;
	information	= DIA_Rigger_GoSeekPlanksObserveBarn_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_GoSeekPlanksObserveBarn_Condition()
{
	if PlanksFoundInBarn { return false; };
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_OBSERVE_BARN") < Dist_ReactGoSeekPlanksInBarn) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksObserveBarn_Info()
{
	AI_GotoNpc(self, other);
	AI_Output(self, other, "DIA_RIGGER_PLANKS_OBSERVE_BARN_00_05"); //Там какая-то хижина, левее от дороги! Давай осмотрим ее.
	AI_RiggerMoral_AddGreed(self, 5); // chapter 1: barn branch
	AI_Output(self, other, "DIA_RIGGER_PLANKS_OBSERVE_BARN_01_05"); //Никто уже не обидится, если мы украдем там доску-другую.
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Слева от дороги Канат заметил сарай. Надо заглянуть, вдруг там осталось что-нибудь на доски.");

	Npc_ExchangeRoutine(self, "follow_seek_planks_SEEK_PLANKS_OBSERVE_BARN");
    AI_StopProcessInfos(self);
};

instance DIA_Rigger_GoSeekPlanksOnCape(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksOnCape_Condition;
	information	= DIA_Rigger_GoSeekPlanksOnCape_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_GoSeekPlanksOnCape_Condition()
{
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_CAPE") < Dist_ReactGoSeekPlanksOnCape) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksOnCape_Info()
{
	AI_GotoNpc(self, other);
    AI_Output(self, other, "DIA_RIGGER_PLANKS_CAPE_00_05"); //Идем на мыс? Хорошая идея.
	AI_Output(self, other, "DIA_RIGGER_PLANKS_CAPE_01_05"); //Там есть сквозной грот. Я слышал байки о том, как там укрывался один пират.
	AI_RiggerMoral_AddGreed(self, 5); // chapter 1: cape branch
	AI_Output(self, other, "DIA_RIGGER_PLANKS_CAPE_02_05"); //Может, он оставил и нам подарок?
	if (!PlanksFoundInGrotto)
	{
		AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Канат говорит, что на мысу есть сквозной грот, где прятался пират. Стоит заглянуть туда.");
	};

	Npc_ExchangeRoutine(self, "follow_seek_planks_SEEK_PLANKS_CAPE");
    AI_StopProcessInfos(self);
};

instance DIA_Rigger_GoSeekPlanksInCapeGrotto(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksInCapeGrotto_Condition;
	information	= DIA_Rigger_GoSeekPlanksInCapeGrotto_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_GoSeekPlanksInCapeGrotto_Condition()
{
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_CAPE_GROTTO") < Dist_ReactGoSeekPlanksOnCape) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksInCapeGrotto_Info()
{
	AI_GotoNpc(self, other);
	AI_Output(self, hero, "DIA_RIGGER_CAPE_GROTTO_ENTER_00_05"); //Береги голову! А то, знаешь, камень сверху отвалится и убьет.
	AI_Output(self, hero, "DIA_RIGGER_CAPE_GROTTO_ENTER_01_05"); //Не люблю я эти пещеры. Не дышится мне в них. То ли дело в шторм, да на мачте привязанным!
	AI_RiggerMoral_AddFear(self, 5); // Chapter 1, Planks - cape path, fear of caves
	AI_Output(self, hero, "DIA_RIGGER_CAPE_GROTTO_ENTER_02_05"); //Я тут, пожалуй, подожду. Ты глянь, есть там чего или нет.
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Канат в грот не полезет - боится, что камнем пришибет.");
	AI_Output(hero, self, "DIA_RIGGER_CAPE_GROTTO_ENTER_03_15"); //Ладно, я зайду. А ты - берегись летучих мышей!
    AI_StopProcessInfos(self);
	Npc_ExchangeRoutine(self, "wait_cape_grotto_entrance");
};

func void TRIGGER_GROTTO_PLANKS_FOUND()
{
	if (PlanksFoundInGrotto)
	{
		return;
	};

	PlanksFoundInGrotto = TRUE;

	if Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksOnCape) {
		AI_OutputSVM_Overlay(hero, NULL, "$HeroCapeGrottoPlanksFoundKnown");
	} else {
		AI_OutputSVM_Overlay(hero, NULL, "$HeroCapeGrottoPlanksFoundUnknown");
	};
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "В гроте на мысу можно взять доски. Надо сказать Канату, чтобы помог отнести их к мосту.");

	if (!GrottoPlanksAmbushSpawned)
	{
		GrottoPlanksAmbushSpawned = TRUE;
		Wld_InsertNpc(GreenGobboSword, "CAPE_GROTTO_04");
		Wld_InsertNpc(GreenGobboClub, "CAPE_GROTTO_04");
		Wld_InsertNpc(GreenGobboSword, "CAPE_GROTTO_04");
		Wld_InsertNpc(GreenGobboClub, "CAPE_GROTTO_04");
		Wld_InsertNpc(GreenGobboSword, "CAPE_GROTTO_04");
	};
};

instance DIA_Rigger_PlanksFoundInGrotto(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_PlanksFoundInGrotto_Condition;
	information	= DIA_Rigger_PlanksFoundInGrotto_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_PlanksFoundInGrotto_Condition()
{
	return PlanksFoundInGrotto && !PlanksDelivered && Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInCapeGrotto);
};

func void DIA_Rigger_PlanksFoundInGrotto_Info()
{
	var C_ITEM armor;
	armor = Npc_GetEquippedArmor(hero);

	if Hlp_IsItem(armor, RF_ARMOR_GROTTO) {
		AI_Output(self, hero, "DIA_RIGGER_GROTTO_ARMOR_FOUND_00_05"); //Вот это доспех! Байки про пиратов оказались правдой?
	} else {
		AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_GROTTO_00_05"); //Ну как?
	};

	AI_Output(hero, self, "DIA_RIGGER_PLANKS_IN_GROTTO_01_15"); //Там и правда скрывался пират. Остались ящики, бочки.
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_GROTTO_02_05"); //На доски пойдет. Готов тащить?
	Info_ClearChoices(DIA_Rigger_PlanksFoundInGrotto);
	Info_AddChoice(DIA_Rigger_PlanksFoundInGrotto, "(СЦЕНА) Готов, потащили.", DIA_Rigger_PlanksDeliveryReady);
	Info_AddChoice(DIA_Rigger_PlanksFoundInGrotto, "Хочу еще немного осмотреться тут.", DIA_Rigger_PlanksDeliveryPause);
};

instance DIA_Rigger_GoSeekPlanksInBarn(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksInBarn_Condition;
	information	= DIA_Rigger_GoSeekPlanksInBarn_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_GoSeekPlanksInBarn_Condition()
{
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_BARN") < Dist_ReactGoSeekPlanksInBarn) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksInBarn_Info()
{
	Npc_ExchangeRoutine(self, "wait_near_barn");
	AI_GotoNpc(self, other);
    AI_Output(self, other, "DIA_RIGGER_PLANKS_BARN_00_05"); //Тут источник! Без пресной воды не останемся. И наконец-то я смою эту чертову соль с лица!
	AI_Output(self, other, "DIA_RIGGER_PLANKS_BARN_01_05"); //Загляни в сарай, есть там что?
    AI_StopProcessInfos(self);
};

func void TRIGGER_BARN_PLANKS_FOUND()
{
	if (PlanksFoundInBarn)
	{
		return;
	};

	PlanksFoundInBarn = TRUE;
	AI_OutputSVM_Overlay(hero, NULL, "$HeroBarnPlanksFound");

	if (MIS_DestroyedBridge_status == MIS_ACTIVE)
	{
		AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "В сарае есть старые бочки и ящики. Разберем их на доски и отнесем к мосту. Нужно сказать Канату.");
	};
};


instance DIA_Rigger_PlanksFoundInBarn(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 2;
	condition	= DIA_Rigger_PlanksFoundInBarn_Condition;
	information	= DIA_Rigger_PlanksFoundInBarn_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_PlanksFoundInBarn_Condition()
{
	return PlanksFoundInBarn && !PlanksDelivered && Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInBarn);
};

func void DIA_Rigger_PlanksFoundInBarn_Info()
{
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_BARN_00_05"); //Ну что там?
	AI_Output(hero, self, "DIA_RIGGER_PLANKS_IN_BARN_01_15"); //То что нужно. Старые ящики, бочки.
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_BARN_02_05"); //Пойдет на доски. Готов тащить?
	Info_ClearChoices(DIA_Rigger_PlanksFoundInBarn);
	Info_AddChoice(DIA_Rigger_PlanksFoundInBarn, "(СЦЕНА) Готов, потащили.", DIA_Rigger_PlanksDeliveryReady);
	Info_AddChoice(DIA_Rigger_PlanksFoundInBarn, "Хочу еще немного осмотреться тут.", DIA_Rigger_PlanksDeliveryPause);
};

var int Rigger_SearchPlanksTooFarComment;


instance DIA_Rigger_SearchPlanksTooFar(C_INFO)
{
    npc          = NPC_Rigger;
    nr           = 1;
    condition    = DIA_Rigger_SearchPlanksTooFar_Condition;
    information  = DIA_Rigger_SearchPlanksTooFar_Info;
    permanent    = TRUE;
    important    = TRUE;
};

func int DIA_Rigger_SearchPlanksTooFar_Condition()
{
	if !(Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge))
	{
		return FALSE;
	}

	if PlanksDelivered
	{
		return FALSE;
	}

	if (self.aivar[AIV_PARTYMEMBER] == TRUE)
	{
		if (C_Rigger_SearchPlanksTooFar(PLANKS_TOOFAR_COMMENT_TOLERANCE))
		{
			if (Rigger_SearchPlanksTooFarComment == FALSE)
			{
				return TRUE;
			};
		}
		else
		{
			Rigger_SearchPlanksTooFarComment = FALSE;
		};
	};
};

func void DIA_Rigger_SearchPlanksTooFar_Info()
{
	var int toofarLoc;
	toofarLoc = C_Rigger_SearchPlanksTooFar(500);

	if (toofarLoc == PLANKS_TOOFAR_FOREST)
	{
		AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_00_05"); //Идем в лес? Ты уверен?
		AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_01_05"); //Мой топор, конечно, хорош, но эти столетние деревья мы не повалим, если ты об этом подумал.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_02_05"); //А эти опавшие ветки... Они никуда не годятся. Это же труха!
		AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_03_05"); //И черт его знает, кто водится в этом лесу. Давай оставим этот вариант напоследок. А сейчас пройдемся по побережью.
		if !PlanksSeekTooFarCommentedForest
		{
			PlanksSeekTooFarCommentedForest = true;
			AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "В лес Канат идти не хочет. Рубить дерево самим - слишком много хлопот. Лучше сначала поискать еще где-то.");
		};
		AI_StopProcessInfos(self);
	}
	else if (toofarLoc == PLANKS_TOOFAR_BAY)
	{
		AI_Output(self, other, "DIA_RIGGER_PLANKS_BOAT_00_05"); //Назад? Ты же не думаешь пустить лодку на доски?
		AI_Output(self, other, "DIA_RIGGER_PLANKS_BOAT_01_05"); //Дружище, я еще планирую вернуться отсюда!
		AI_Output(other, self, "DIA_RIGGER_PLANKS_BOAT_02_15"); //Ты что, я и подумать не мог! Просто осматриваюсь.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_BOAT_03_05"); //Ладно, как знаешь. Я тут подожду.
		AI_StopProcessInfos(self);
	}
	else
	{
		AI_Output(self, other, "DIA_RIGGER_PLANKS_TOO_FAR_00_05"); //Постой! Кажется, мы зашли слишком далеко.
		AI_Output(self, other, "DIA_RIGGER_PLANKS_TOO_FAR_01_05"); //Думаю, нужно искать ближе.
		AI_StopProcessInfos(self);
	};

	Rigger_SearchPlanksTooFarComment = TRUE;
};

/*

	--------- DELIVER ---------

*/

instance DIA_Rigger_PlanksAlreadyFound(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_PlanksAlreadyFound_Condition;
	information	= DIA_Rigger_PlanksAlreadyFound_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_PlanksAlreadyFound_Condition()
{
	if !Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge)
	{
		return FALSE;
	}

	if (PlanksDelivered)
	{
		return FALSE;
	};

	if !(PlanksFoundInGrotto || PlanksFoundInBarn)
	{
		return FALSE;
	}

	if Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInCapeGrotto) && PlanksFoundInGrotto
	{
		return FALSE;
	};

	if Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInBarn) && PlanksFoundInBarn
	{
		return FALSE;
	};


	return TRUE;
};

func void DIA_Rigger_PlanksAlreadyFound_Info()
{
	AI_Output(other, self, "DIA_RIGGER_PLANKS_ALREADY_FOUND_00_15"); //Я нашел, где взять доски.
	AI_Output(self, other, "DIA_RIGGER_PLANKS_ALREADY_FOUND_01_05"); //Да? Я уж подумал, что ты сбежал!
	AI_Output(self, other, "DIA_RIGGER_PLANKS_ALREADY_FOUND_02_05"); //Ладно, покажи, где они. И потащим к мосту.
	Info_ClearChoices(DIA_Rigger_PlanksAlreadyFound);
	Info_AddChoice(DIA_Rigger_PlanksAlreadyFound, "(СЦЕНА) Готов, потащили.", DIA_Rigger_PlanksDeliveryReady);
	Info_AddChoice(DIA_Rigger_PlanksAlreadyFound, "Хочу еще немного осмотреться тут.", DIA_Rigger_PlanksDeliveryPause);
};

func void DIA_Rigger_PlanksDeliveryReady()
{
	PlanksDeliveryReminderAt = 0;
	AI_Output(hero, self, "DIA_HERO_PLANKS_DELIVER_READY_00_15"); //Готов, потащили.
	AI_WaitTillEnd(self, hero);
	AI_Wait(self, 0.3);
	AI_StopProcessInfos(self);
	AI_Function(self, DeliverPlanksPre);
};

func void DIA_Rigger_PlanksDeliveryPause()
{
	AI_Output(hero, self, "DIA_RIGGER_PLANKS_DELIVER_PAUSE_00_15"); //Хочу еще немного осмотреться тут.
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVER_PAUSE_01_05"); //Как знаешь. Я подожду.
	PlanksDeliveryReminderAt = TimerGT() + PLANKS_DELIVERY_REMINDER_DELAY;
	AI_StopProcessInfos(self);
};

instance DIA_Rigger_PlanksDeliveryReminder(C_INFO)
{
	npc = NPC_Rigger;
	nr = 3;
	condition = DIA_Rigger_PlanksDeliveryReminder_Condition;
	information = DIA_Rigger_PlanksDeliveryReminder_Info;
	permanent = TRUE;
	important = TRUE;
};

func int DIA_Rigger_PlanksDeliveryReminder_Condition()
{
	if (PlanksDeliveryReminderAt == 0) { return FALSE; };
	if (PlanksDelivered) { return FALSE; };
	if !(PlanksFoundInBarn || PlanksFoundInGrotto) { return FALSE; };
	return (TimerGT() >= PlanksDeliveryReminderAt);
};

func void DIA_Rigger_PlanksDeliveryReminder_Info()
{
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVER_REMINDER_00_05"); //Ну что? Готов тащить доски?
	Info_ClearChoices(DIA_Rigger_PlanksDeliveryReminder);
	Info_AddChoice(DIA_Rigger_PlanksDeliveryReminder, "(СЦЕНА) Готов, потащили.", DIA_Rigger_PlanksDeliveryReady);
	Info_AddChoice(DIA_Rigger_PlanksDeliveryReminder, "Хочу еще немного осмотреться тут.", DIA_Rigger_PlanksDeliveryPause);
};

func void SetPlanksDelivered()
{
	StartWorldTimeTransition(TIME_PLANKS_H, TIME_PLANKS_M, TIME_HUNT_END_H, TIME_HUNT_END_M);

	PlanksDeliveryReminderAt = 0;

	if PlanksFoundInBarn
	{
		Wld_SendTrigger("BARN_PLANKS");
	};

	Wld_SendTrigger("MOVER_BRIDGE_PLANKS_STOCK_SHOW");
	PlanksDelivered = TRUE;
};

func void DeliverPlanksPre()
{
	Npc_ClearAIQueue(Rigger);
	Npc_ClearAIQueue(Baron);
	AI_Teleport(Rigger, "BRIDGE_REPAIR_RIGGER");
	AI_Teleport(Baron, "BRIDGE_BARON_PLANKS_DELIVERED");

	Npc_ExchangeRoutine(Rigger, "repair_bridge");
	Npc_ExchangeRoutine(Baron, "planks_delivered");

	SetPlanksDelivered();

	Rigger.aivar[AIV_INVINCIBLE] = false;
	Baron.aivar[AIV_INVINCIBLE] = false;
	hero.aivar[AIV_INVINCIBLE] = false;
	hero.aivar[AIV_IMPORTANT] = false;

	AI_Function(hero, DeliverPlanksPost);
};

func void DeliverPlanksPost()
{
	PlayVideo("deliver_planks.bik");
	AI_Teleport(hero, "BRIDGE_REPAIR_HERO");
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Мы с Канатом принесли доски. Пока он крепит веревки, можно передохнуть.");
};

instance DIA_Baron_PlanksFoundButNotDelivered (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_PlanksFoundButNotDelivered_Condition;
	information	= DIA_Baron_PlanksFoundButNotDelivered_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Baron_PlanksFoundButNotDelivered_Condition()
{
	return (PlanksFoundInGrotto || PlanksFoundInBarn) && !PlanksDelivered && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge);
};

func void DIA_Baron_PlanksFoundButNotDelivered_Info()
{
	AI_Output(self, other, "DIA_BARON_PLANKS_FOUND_BUT_NOT_DELIVERED_00_10"); //Чего вы там так долго?
	AI_Output(hero, self, "DIA_BARON_PLANKS_FOUND_BUT_NOT_DELIVERED_01_15"); //Я нашел доски.
	AI_Output(self, other, "DIA_BARON_PLANKS_FOUND_BUT_NOT_DELIVERED_02_10"); //Да? Тогда почему они еще не здесь?
	Info_AddChoice(DIA_Baron_PlanksFoundButNotDelivered,"(СЦЕНА) Спокойно, все схвачено. Сейчас принесем.", DIA_Baron_PlanksFoundButNotDelivered_GoDeliver);
};

func void DIA_Baron_PlanksFoundButNotDelivered_GoDeliver()
{
	PlanksDeliveryReminderAt = 0;
	Info_ClearChoices	(DIA_Baron_PlanksFoundButNotDelivered);
	AI_Output(hero, self, "DIA_BARON_PLANKS_FOUND_BUT_NOT_DELIVERED_03_15"); //Спокойно, все схвачено. Сейчас принесем.
	AI_WaitTillEnd(self, hero);
	AI_Wait(self, 0.3);
	AI_StopProcessInfos(self);
	AI_Function(self, DeliverPlanksPre);
};

instance DIA_Rigger_PlanksDelivered(C_INFO)
{
    npc          = NPC_Rigger;
    nr           = 1;
    condition    = DIA_Rigger_PlanksDelivered_Condition;
    information  = DIA_Rigger_PlanksDelivered_Info;
    permanent    = FALSE;
    important    = TRUE;
};

func int DIA_Rigger_PlanksDelivered_Condition()
{
    return PlanksDelivered;
};

func void DIA_Rigger_PlanksDelivered_Info()
{
	AI_Output(other, self, "DIA_RIGGER_PLANKS_DELIVERED_00_15"); //Что дальше? Помощь нужна?
	AI_Output(self, other, "DIA_RIGGER_PLANKS_DELIVERED_01_05"); //Мне надо перелезть на другую сторону по скале и закрепить там веревки. Это займет время.
	AI_Output(self, other, "DIA_RIGGER_PLANKS_DELIVERED_02_05"); //Тут вы наврятли чем-то поможете. Расслабьтесь. Полюбуйтесь пейзажем.
    self.aivar[AIV_PARTYMEMBER] = FALSE;
	AI_StopProcessInfos(self);
	AI_WaitTillEnd(Baron, self);
	AI_StartState(Baron, ZS_Talk, 1, "");
};

func void B_TriggerBridgeRepairedByRigger()
{
	LogWarning("B_TriggerBridgeRepairedByRigger");
    if (BridgeRepaired) 
	{
		LogWarning("BridgeRepaired flag was already set, ignore another trigger call"); 
		return; 
	};
	
    Wld_SendTrigger("BRIDGE_MOVER");
	Wld_SendTrigger("MOVER_BRIDGE_PLANKS_STOCK_HIDE");

    BridgeRepaired = true;
};

func void TRIGGER_OBSERVE_ROPE_BRIDGE_HERO_COMMENT()
{
	AI_OutputSVM_Overlay(hero, NULL, "$HeroObserveRopeBridge");
	AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Пока мы охотились, Канат успел возвести веревочный мост.");
};

func void TRIGGER_OBSERVE_ROPE_BRIDGE()
{
	if (!BridgeRepaired || RopeBridgeObserved) { return; };
	LogOnscreen("TRIGGER_OBSERVE_ROPE_BRIDGE");
	Wld_SendTrigger("CAM_ROPE_BRIDGE");
	RopeBridgeObserved = TRUE;
	FF_ApplyOnceExtGT(TRIGGER_OBSERVE_ROPE_BRIDGE_HERO_COMMENT, 6000, 1);
};

instance DIA_Baron_BridgeOvercome (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_BridgeOvercome_Condition;
	information	= DIA_Baron_BridgeOvercome_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Baron_BridgeOvercome_Condition()
{
	if (!BridgeRepaired)
	{
		return FALSE;
	};

	if (!Hunt_Butcher_Done)
	{
		return FALSE;
	};

	return (Npc_GetDistToWP(Baron, "BRIDGE_REPAIRED_BARON") < Dist_WaypointMid);
};

func void DIA_Baron_BridgeOvercome_Info()
{
    MIS_DestroyedBridge_status = MIS_COMPLETED;
    MIS_Detour_status = MIS_ACTIVE;

    Log_SetTopicStatus(TOPIC_DESTROYED_BRIDGE, LOG_SUCCESS);
    Log_AddEntry(TOPIC_SEARCH_SHIP, "Мост позади. Пойдем дальше по старой дороге.");

    TRIA_Invite(Rigger);
    TRIA_Start();

    AI_TurnToNpc(Rigger, Baron);
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_00_10"); //Не расслабляйтесь! Мы еще не на месте.
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_01_10"); //Еще непонятно, насколько сложным будет спуск к кораблю.

    TRIA_Next(Rigger);
    //AI_TurnToNpc(other, Rigger);
    AI_Output(other, self, "DIA_BARON_BRIDGE_OVERCOME_02_15"); //Надеюсь, у нас еще достаточно веревки.
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_03_05"); //Часть веревки и правда ушла на мост. Но у меня еще достаточно.

    TRIA_Next(Baron);
    AI_TurnToNpc(Rigger, Baron);
    AI_TurnToNpc(other, Baron);
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_04_10"); //Лучше бы ее не расходовать каждые сто метров.

    TRIA_Next(Rigger);
    AI_TurnToNpc(Baron, Rigger); // TRIA swap magic: Rigger turns to Baron 
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_05_05"); //А что я тут сделаю? Не я же этот мост обвалил!

    TRIA_Next(Baron);
	TRIA_Wait();
    AI_TurnToNpc(Baron, Rigger);
    AI_Output(self, other, "DIA_BARON_BRIDGE_OVERCOME_06_10"); //Идем дальше! Впереди подъем.
    AI_LogToDiary(TOPIC_DESTROYED_BRIDGE, "Благодаря Канату мы перебрались через ущелье и можем продвигаться дальше по дороге.");

    Npc_ExchangeRoutine(Baron, "road_rockslide");
    Npc_ExchangeRoutine(Rigger, "road_rockslide");

    TRIA_Finish();
    AI_StopProcessInfos(self);
};

func void TRIGGER_STEP_ON_ROPE_BRIDGE()
{
	if RopeBridgeEarthquakeTriggered { return; };
	RopeBridgeEarthquakeTriggered = TRUE;
	AI_OutputSVM_Overlay(hero, NULL, "$Kurwa");
	AI_PlayAni(hero, "T_STUMBLE");
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_DestroyedBridge()
{
    MIS_DestroyedBridge_status = MIS_INACTIVE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_ReachDestroyedBridge, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ReachDestroyedBridge, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksOnCape, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInCapeGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SearchPlanksTooFar, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksAlreadyFound, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksDeliveryReminder, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_PlanksFoundButNotDelivered, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksDelivered, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_BridgeOvercome, FALSE);

    PlanksFoundInGrotto = FALSE;
    PlanksFoundInBarn = FALSE;
    PlanksDelivered = FALSE;
    BridgeSeen = FALSE;
    RopeBridgeObserved = FALSE;
	RopeBridgeEarthquakeTriggered = FALSE;
    DestroyedBridge_IdeasProposed = 0;
    Rigger_SearchPlanksTooFarComment = FALSE;
    PlanksDeliveryReminderAt = 0;
    PlanksIdeasWhereAsked = FALSE;
	PlanksSeekTooFarCommentedForest = false;
};

func void MIS_Debug_Apply_DestroyedBridgeReached()
{
    MIS_DestroyedBridge_status = MIS_ACTIVE;

    BridgeSeen = TRUE;
    DestroyedBridge_IdeasProposed = 3;
    MIS_Debug_SetKnowsInfo(DIA_Baron_ReachDestroyedBridge, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_ReachDestroyedBridge, TRUE);
    PlanksIdeasWhereAsked = TRUE;
};

func void MIS_Debug_Apply_DestroyedBridgeCompleted()
{
    PlanksDelivered = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksDelivered, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_BridgeOvercome, TRUE);

    B_TriggerBridgeRepairedByRigger();
    MIS_DestroyedBridge_status = MIS_COMPLETED;
};

func void MIS_Debug_Enter_DestroyedBridge_Barn()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_Clear_DestroyedBridge();
    MIS_Debug_Apply_DestroyedBridgeReached();

    PlanksFoundInBarn = TRUE;
    PlanksFoundInGrotto = FALSE;
    PlanksDelivered = FALSE;

    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_BarnArmorStatus, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, TRUE);

    Baron.aivar[AIV_PARTYMEMBER] = FALSE;
    Rigger.aivar[AIV_PARTYMEMBER] = TRUE;
    Npc_ExchangeRoutine(Baron, "wait_bridge_repair");
    Npc_ExchangeRoutine(Rigger, "wait_near_barn");
    AI_Teleport(Baron, "PATH_FOREST_01");
    AI_Teleport(hero, "SEEK_PLANKS_BARN");
    AI_Teleport(Rigger, "SEEK_PLANKS_BARN");
};

func void MIS_Debug_Apply_DestroyedBridge_BarnPlanks()
{
    MIS_Debug_Apply_DestroyedBridgeReached();

    PlanksFoundInBarn = TRUE;
    PlanksFoundInGrotto = FALSE;

    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksOnCape, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInCapeGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInGrotto, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_BarnArmorStatus, TRUE);

	SetPlanksDelivered();
};

func void MIS_Debug_Apply_DestroyedBridge_GrottoPlanks()
{
    MIS_Debug_Apply_DestroyedBridgeReached();

    PlanksFoundInGrotto = TRUE;
    PlanksFoundInBarn = FALSE;

    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksObserveBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInBarn, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksOnCape, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_GoSeekPlanksInCapeGrotto, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_PlanksFoundInGrotto, TRUE);

	SetPlanksDelivered();
};

func void MIS_Debug_Finish_DestroyedBridge()
{
    MIS_Debug_Apply_DestroyedBridge_BarnPlanks();
	MIS_Debug_Apply_DestroyedBridgeCompleted();
	MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_GrottoArmorStatus, true);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_GrottoArmorFoundAlone, true);
};

func void MIS_Debug_Enter_DestroyedBridge_PlaceActors()
{
	AI_Teleport(hero, "ARRIVAL_PATH_024");
	AI_Teleport(Baron, "ARRIVAL_PATH_22");
	AI_Teleport(Rigger, "ARRIVAL_PATH_22");
};

func void MIS_Debug_Enter_DestroyedBridge()
{
    MIS_Debug_PrepareActors();
    Baron.aivar[AIV_PARTYMEMBER] = TRUE;
    Rigger.aivar[AIV_PARTYMEMBER] = TRUE;
    Npc_ExchangeRoutine(Baron, "to_bridge");
    Npc_ExchangeRoutine(Rigger, "to_bridge");
	FF_ApplyOnceExtGT(MIS_Debug_Enter_DestroyedBridge_PlaceActors, 500, 1);
};

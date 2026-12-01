var int DetourRiggerDown;
var int DetourHeroDown;
var int DetourCampSearchStarted;
var int DetourCampFound;
var int DetourCampBenchWaitCommented;
var int DetourCampPrepared;
var int DetourCampBenchChoiceActive;


instance DIA_Baron_AboveTheAbyssStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 998;
	condition	= DIA_Baron_AboveTheAbyssStatus_Condition;
	information	= DIA_Baron_AboveTheAbyssStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Каков план?";
};

func int DIA_Baron_AboveTheAbyssStatus_Condition()
{
	return (MIS_Detour_status == MIS_ACTIVE);
};

func void DIA_Baron_AboveTheAbyssStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	if (Npc_KnowsInfo(hero, DIA_Baron_RoadRockslideObserve)) {
		AI_Output(self, hero, "DIA_RIGGER_ABOVE_THE_ABYSS_STATUS_DETOUR_00_10"); //Ищите обходной путь. Я пока отдохну тут.
	} else {
		AI_Output(self, hero, "DIA_BARON_ABOVE_THE_ABYSS_STATUS_ROAD_00_10"); //Идем дальше по дороге.
	};
	AI_StopProcessInfos(self);
};

instance DIA_Rigger_AboveTheAbyssStatus (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 998;
	condition	= DIA_Rigger_AboveTheAbyssStatus_Condition;
	information	= DIA_Rigger_AboveTheAbyssStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Ну что?";
};

func int DIA_Rigger_AboveTheAbyssStatus_Condition()
{
	return (MIS_Detour_status == MIS_ACTIVE);
};

func void DIA_Rigger_AboveTheAbyssStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //Ну что?
	if (!Npc_KnowsInfo(hero, DIA_Baron_RoadRockslideObserve))
	{
		AI_Output(self, hero, "DIA_BARON_ABOVE_THE_ABYSS_STATUS_ROAD_01_05"); //Идем вверх по дороге.
	} else if (!DetourRiggerDown) {
		AI_Output(self, hero, "DIA_RIGGER_ABOVE_THE_ABYSS_STATUS_DETOUR_01_05"); //Нужно поискать обход завала. Пойдем.
	} else if (!Npc_KnowsInfo(hero, DIA_Rigger_WreckFirstImpression)) {
		AI_Output(self, hero, "DIA_RIGGER_ABOVE_THE_ABYSS_STATUS_DETOUR_02_05"); //Идем дальше. Нам нужно обогнуть эту скалу.
	} else {
		AI_Output(self, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_05_05"); //Я вернусь назад за бароном. У меня появились к нему некоторые вопросы.
	};
	AI_StopProcessInfos(self);
};

instance DIA_Baron_RoadRockslideObserve (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_RoadRockslideObserve_Condition;
	information	= DIA_Baron_RoadRockslideObserve_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Baron_RoadRockslideObserve_Condition()
{
	if (!BridgeRepaired)
	{
		return FALSE;
	};

	return (Npc_GetDistToWP(Baron, "ROAD_ROCKSLIDE_BARON") < Dist_ReactRoadRockslide);
};

func void DIA_Baron_RoadRockslideObserve_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_00_10"); //Не могу поверить. Не прошло и пяти минут.
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_01_10"); //Эта дорога проклята.
	AI_Output(other, self, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_02_15"); //Наверняка завал можно обойти.
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_03_10"); //Хочется в это верить.
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_04_10"); //Черт, от этой погоды у меня раскалывается голова.
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_05_10"); //Мне надо немного посидеть. Вы пока посмотрите, можно ли как-то обойти этот завал.
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Дорога завалена камнями, дальше не пройти. Барон жалуется на головные боли и явно не готов лезть по камням. Хочет, чтобы мы нашли обходной путь.");
	Npc_ExchangeRoutine(Baron, "road_rockslide_headache");

	TRIA_Next(Rigger);
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_00_15"); //Ты же сможешь перелезть завал?
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_01_05"); //Я мог бы забраться и тут, но часть веревки уже пошла на мост.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_02_05"); //Если корабль сел на рифы, нам понадобится еще, чтобы спуститься к нему.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_03_05"); //Вон там, вроде, есть путь вдоль скал. Проверим?
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Канат тоже не настроен лезть напрямик через обвал - бережет веревку. Предлагает проверить обходной путь в стороне от дороги.");

	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);
	Info_AddChoice(DIA_Baron_RoadRockslideObserve, "Тогда идем искать обходную тропу.", DIA_Baron_RoadRockslideIdeasPath);
	Info_AddChoice(DIA_Baron_RoadRockslideObserve, "Почему ты так бережешь веревку?", DIA_Baron_RoadRockslideIdeasClimb);
};

func void DIA_Baron_RoadRockslideIdeasFinish()
{
	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);
	TRIA_Next(Baron);
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_IDEAS_END_00_10"); //Только без героизма! Я не хочу, чтобы один из вас сорвался в пропасть.
	TRIA_Finish();
	AI_StopProcessInfos(Baron);
	AI_StopProcessInfos(Rigger);

	Npc_ExchangeRoutine(Rigger, "slope_approach");
};

func void DIA_Baron_RoadRockslideIdeasPath()
{
	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);

	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_00_15"); //Тогда идем искать обходную тропу.
	TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_01_05"); //Да, идем. Лучше не рисковать почем зря.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_02_05"); //Только держись подальше от обрыва. На таких тропах земля сама уходит из-под ног.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_03_05"); //Проверим быстро. Если проход есть, вернемся.

	DIA_Baron_RoadRockslideIdeasFinish();
};

func void DIA_Baron_RoadRockslideIdeasClimb()
{
	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);

	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_00_15"); //Почему ты так бережешь веревку?
	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_01_15"); //Мы же можем перелезть завал, а потом забрать их, разве нет?
	TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_02_05"); //Берегу веревку? А ничего, что я берегу и нас всех?
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_03_05"); //Это тебе не скала-монолит. Это завал! Там любая глыба может покатиться дальше, как только ты за нее схватишься.
	AI_RiggerMoral_AddFear(self, 10); // Chapter 1, Detour - fear bite (hero conflict)
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_04_05"); //Я и так чуть не сорвался, пока перелезал ущелье. Нужно отдохнуть.
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Кажется, Канат не в восторге от моего предложения перелезть завал по веревкам. Ладно, ему виднее, поищем обход.");
	TRIA_Next(Baron);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_05_10"); //Он дело говорит. Не тратим силы попусту!
	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_06_15"); //Ладно, ладно, идем сначала поищем путь попроще.

	DIA_Baron_RoadRockslideIdeasFinish();
};

instance DIA_Rigger_SlopeApproach (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 2;
	condition	= DIA_Rigger_SlopeApproach_Condition;
	information	= DIA_Rigger_SlopeApproach_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Rigger_SlopeApproach_Condition()
{
	if (!Npc_KnowsInfo(hero, DIA_Baron_RoadRockslideObserve))
	{
		return FALSE;
	};


	return (Npc_GetDistToWP(hero, "SLOPE_APPROACH_RIGGER") < Dist_WaypointMid);
};

func void DIA_Rigger_SlopeApproach_Info()
{
	AI_Output(self, other, "DIA_RIGGER_SLOPE_APPROACH_00_05"); //Впереди довольно покато!
	AI_Output(self, other, "DIA_RIGGER_SLOPE_APPROACH_01_05"); //Эта осыпь, кажется, наш единственный вариант. Вижу, там снизу можно пробраться дальше.
	AI_Output(hero, self, "DIA_RIGGER_SLOPE_APPROACH_02_15"); //Как бы тут не сорваться со скалы.
	AI_Output(self, other, "DIA_RIGGER_SLOPE_APPROACH_03_05"); //Не боись, не сорвемся! Тут даже веревка не нужна.
	AI_Output(self, other, "DIA_RIGGER_SLOPE_APPROACH_04_05"); //Давай я спущусь первым, а снизу тебя подстрахую.
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Мы вышли к крутому склону, другого пути нет. Канат настроен решительно - значит, будем спускаться.");
	Npc_ExchangeRoutine(self, "slope_below");
	AI_StopProcessInfos(self);
	AI_SetWalkmode(self, NPC_RUN);	
};

func void TRIGGER_SLOPE_RIGGER()
{
	if (DetourRiggerDown)
	{
		return;
	};

	DetourRiggerDown = TRUE;

	Npc_ClearAIQueue(Rigger);

	if (DetourHeroDown) {
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_SECOND_00_05"); //Берегись камней!
	} else {
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_FIRST_00_05"); //Айда! С ветерком!
	};

	if (DetourHeroDown)
	{
		Npc_ExchangeRoutine(Rigger, "detour_ship_observe");
	}
	else
	{
		Npc_ExchangeRoutine(Rigger, "slope_below");
	};
};

func void TRIGGER_SLOPE_HERO()
{
	if (DetourHeroDown)
	{
		return;
	};

	DetourHeroDown = TRUE;

	Npc_ExchangeRoutine(Rigger, "detour_ship_observe");

	if (!Npc_KnowsInfo(hero, DIA_Rigger_SlopeApproach))
	{
		// edge case: player somehow rushed down before any dialogue
		LogOnscreen("rushed the slope early");
		AI_LogToDiary(TOPIC_SEARCH_SHIP, "Я скатился по крутому склону вниз. Похоже, этот мыс можно обойти только так.");
		return;
	};

	if (!DetourRiggerDown)
	{
		Npc_ClearAIQueue(Rigger);
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_HERO_FIRST_00_05"); //Это ты смело! Подожди меня!
	}
	else 
	{
		AI_LogToDiary(TOPIC_SEARCH_SHIP, "Я скатился по крутому склону вслед за Канатом. Надеюсь, здесь и правда найдется обходной путь.");
	};
};

func void StartDetourCampSearch()
{
	if (DetourCampSearchStarted)
	{
		return;
	};

	DetourCampSearchStarted = TRUE;

	Npc_ClearAIQueue(Rigger);
	Npc_ExchangeRoutine(Rigger, "detour_return_for_baron");
};

func void TRIGGER_APPROACH_SHIPWRECK_SCENE()
{
	// Failsafe: shipwreck cutscene should not be skipped even if player run away too fast

	if (DetourCampSearchStarted) { return; };
	if Npc_KnowsInfo(hero, DIA_Rigger_WreckFirstImpression) { return; };

	var int shipwreckDistHero; shipwreckDistHero = Npc_GetDistToWP(hero, "DETOUR_SHIP_OBSERVE_APPROACH");
	var int shipwreckDistRigger; shipwreckDistRigger = Npc_GetDistToWP(Rigger, "DETOUR_SHIP_OBSERVE_APPROACH");
	if (shipwreckDistRigger - shipwreckDistHero > PERC_DIST_DIALOG) {
		LogOnscreen("TRIGGER_APPROACH_SHIPWRECK_SCENE: TP Rigger");
		Npc_ClearAIQueue(Rigger);
		AI_Teleport(Rigger, "DETOUR_SHIP_OBSERVE_APPROACH");
	} else {
		LogOnscreen("TRIGGER_APPROACH_SHIPWRECK_SCENE: Rigger is close");
	};
};

instance DIA_Rigger_WreckFirstImpression (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_WreckFirstImpression_Condition;
	information	= DIA_Rigger_WreckFirstImpression_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_WreckFirstImpression_Condition()
{
	if (DetourCampSearchStarted)
	{
		return FALSE;
	};

	return ((Npc_GetDistToWP(hero, "DETOUR_SHIP_OBSERVE_APPROACH") < Dist_WaypointFar)
		&& (Npc_GetDistToWP(Rigger, "DETOUR_SHIP_OBSERVE_APPROACH") < Dist_WaypointMid));
};

func void DIA_Rigger_WreckFirstImpression_StopCinematicCam()
{
	Wld_SendUntrigger("CAM_DETOUR_SHIP_OBSERVE");
	DiaCAM_Enable();
};

func void DIA_Rigger_WreckFirstImpression_Info()
{
	Wld_SendTrigger("CAM_DETOUR_SHIP_OBSERVE");
	DiaCAM_Disable();

	Log_AddEntry	(TOPIC_SEARCH_SHIP, "Мы нашли корабль. Правда, добраться до него будет сложнее, чем мы думали.");
	Log_SetTopicStatus(TOPIC_SEARCH_SHIP, LOG_SUCCESS);

	AI_GotoWP(Rigger, "DETOUR_SHIP_OBSERVE_RIGGER");
	AI_PointAt(Rigger, "SHIP_WINCH");
	AI_GotoWP(hero, "DETOUR_SHIP_OBSERVE_HERO");
	AI_WaitTillEnd(Rigger, hero);
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_00_05"); //Черт! Это он?
	AI_StopPointAt(Rigger);
	AI_Output(hero, Rigger, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_01_15"); //Такое ни с чем не спутаешь.
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_02_05"); //Да тут пол сотни метров! Это невозможно!
	AI_LogToDiary(TOPIC_GLOBAL, "Мы нашли корабль. Он висит на скале высоко над морем. Как это возможно? Какой же была волна? Так или иначе, Канату придется попотеть, чтобы мы смогли забраться туда.");
	AI_RiggerMoral_AddFear(Rigger, 50); // Chapter 1 to 2 transition: Wreck first view
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_03_05"); //Шторм конечно был, но чтобы так! Это что за волна такая?
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_04_05"); //Добраться до груза будет сложнее, чем я думал.
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_05_05"); //Я вернусь назад за бароном. У меня появились к нему некоторые вопросы.
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_06_05"); //Ты пока пройди вперед, ладно? Погода портится. Нам точно понадобится место для лагеря с крышей над головой.
	AI_LogToDiary(TOPIC_GLOBAL, "Канат возвращается за Бароном, а мне надо найти место для лагеря, пока дождь не усилился.");
	AI_Output(hero, Rigger, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_07_15"); //Хорошо, я поищу, где разбить лагерь.
	AI_Function(Rigger, DIA_Rigger_WreckFirstImpression_StopCinematicCam);
	AI_StopProcessInfos(self);
	FF_ApplyOnce(StartChapterTwo);
};

func void PrepareDetourCamp()
{
	DetourCampPrepared = TRUE;

	Npc_ExchangeRoutine(Baron, "camp_reached_arrival");
	Npc_ExchangeRoutine(Rigger, "camp_reached_arrival");
	Mdl_ApplyOverlayMds	(Baron,"Humans_Tired.mds");
	Mdl_ApplyOverlayMds	(Rigger,"Humans_Tired.mds");

	Wld_SendTrigger("CAMP_FIRE");
};

func void FinishDetour()
{
	MIS_Detour_status = MIS_COMPLETED;

	MIS_Headache_status = MIS_ACTIVE;
	Log_CreateTopic(TOPIC_HEADACHE, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_HEADACHE, LOG_RUNNING);
	Wld_SendTrigger("MOVER_HEADACHE_HERBS_SHOW");
	Log_AddEntry(TOPIC_HEADACHE, "У Барона раскалывается голова. Надо найти ему целебные травы.");

	MIS_Ascent_status = MIS_ACTIVE;
	Log_CreateTopic(TOPIC_ASCENT, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_ASCENT, LOG_RUNNING);
	Log_AddEntry(TOPIC_ASCENT, "Канат осмотрит скалу под кораблем. Сейчас лезть в дождь - самоубийство. Как только он стихнет, надо будет найти способ подняться к кораблю.");

	Npc_ExchangeRoutine(Baron, "headache_camp");
	Npc_ExchangeRoutine(Rigger, "reef_level0");
};

func void TRIGGER_CAMP_FOUND()
{
	if (MIS_Detour_status != MIS_ACTIVE)
    {
        return;
    };

	if (!DetourCampSearchStarted || DetourCampFound || DetourCampPrepared)
	{
		return;
	};

	LogOnscreen("TRIGGER_CAMP_FOUND");
	DetourCampFound = TRUE;
	
	MIS_Rivals_StartMonitor();

	AI_Output(hero, NULL, "DIA_HERO_CAMP_OBSERVE_00_15"); //Можно остановиться под тем навесом.
};

func void TRIGGER_CAMP_FOUND_NEAR()
{
	if (MIS_Detour_status != MIS_ACTIVE)
    {
        return;
    };

	if (DetourCampBenchWaitCommented || DetourCampPrepared)
	{
		return;
	};

	LogOnscreen("TRIGGER_CAMP_FOUND_NEAR");
	MIS_Rivals_StartMonitor();
	DetourCampFound = TRUE;
	DetourCampBenchWaitCommented = TRUE;

	AI_Output(hero, NULL, "DIA_HERO_CAMP_BENCH_WAIT_00_15"); //Неплохое место для лагеря. Может, посидеть, подождать тут остальных?
	AI_LogToDiary(TOPIC_GLOBAL, "Под навесом у дороги - неплохое место для лагеря. Остальные должны вскоре тоже добраться досюда. Подождать ли их прямо здесь? Или пройтись, осмотреть окрестности?");
};

func void TRIGGER_DETOUR_RAIN()
{
	if (MIS_Detour_status != MIS_ACTIVE)
    {
        return;
    };

	if (DetourCampPrepared)
	{
		return;	
	};

	LogOnscreen("TRIGGER_DETOUR_RAIN");
	PrepareDetourCamp();
	StartWorldTimeTransition(TIME_LIGHT_RAIN_H, TIME_LIGHT_RAIN_M, TIME_STORM_PEAK_END_H, TIME_STORM_PEAK_END_M);
	FF_ApplyOnceExtGT(TRIGGER_DETOUR_RAIN_HERO_COMMENT, 12000, 1);
};

func void TRIGGER_DETOUR_RAIN_HERO_COMMENT()
{
	AI_Output(hero, NULL, "DIA_HERO_STARTS_RAINING_00_15"); // Погода портится. Надеюсь, остальные уже добрались до лагеря.
	AI_LogToDiary(TOPIC_GLOBAL, "Погода портится. Я осмотрел окрестности - навес у дороги это лучшее место, чтобы сложить веревки и подготовиться к восхождению. Думаю, они уже добрались дотуда.");
};

func int DETOUR_WAIT_S1()
{
	if ((!DetourCampSearchStarted) || (!DetourCampFound) || (DetourCampPrepared))
	{
		return FALSE;
	};

	DetourCampBenchChoiceActive = TRUE;

	var C_NPC her; her = Hlp_GetNpc(PC_Hero);

	if (Hlp_GetInstanceID(self) == Hlp_GetInstanceID(her))
	{
		Ai_ProcessInfos(her);
	};

	return TRUE;
};

instance DIA_Detour_WaitForOthers (C_INFO)
{
	npc			= PC_Hero;
	nr			= 1;
	condition	= DIA_Detour_WaitForOthers_Condition;
	information	= DIA_Detour_WaitForOthers_Info;
	permanent	= false;
	description	= "Дождаться остальных";
};

func int DIA_Detour_WaitForOthers_Condition()
{
	return DetourCampBenchChoiceActive;
};

func void DIA_Detour_WaitForOthers_Info()
{
	DetourCampBenchChoiceActive = FALSE;
	AI_StopProcessInfos(self);
	AI_StandUpQuick(self);
	PlayVideo("camp_reached.bik");
	SetWorldTimeFrozen(TIME_STORM_PEAK_END_H, TIME_STORM_PEAK_END_M);
	PrepareDetourCamp();
};

instance DIA_Detour_ContinueExploring (C_INFO)
{
	npc			= PC_Hero;
	nr			= 2;
	condition	= DIA_Detour_ContinueExploring_Condition;
	information	= DIA_Detour_ContinueExploring_Info;
	permanent	= TRUE;
	description	= "Встать";
};

func int DIA_Detour_ContinueExploring_Condition()
{
	return DetourCampBenchChoiceActive;
};

func void DIA_Detour_ContinueExploring_Info()
{
	AI_StopProcessInfos(self);
};



var int CampReachedStayHereAsked;
var int CampReachedRiggerGoalAsked;
var int CampReachedHeroGoalAsked;
var int CampReachedReefAsked;
var int CampReachedCargoAsked;
var int CampReachedWreckSurvivorAsked;
var int CampReachedUncomfortableQuestions;


instance DIA_Baron_CampReached (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CampReached_Condition;
	information	= DIA_Baron_CampReached_Info;
	permanent	= FALSE;
	important	= TRUE;
};

func int DIA_Baron_CampReached_Condition()
{
	if ((MIS_Detour_status != MIS_ACTIVE) || (!DetourCampPrepared))
	{
		return FALSE;
	};

	return ((Npc_GetDistToWP(Baron, "CAMP_REACHED_BARON") < Dist_WaypointMid)
		&& (Npc_GetDistToWP(Rigger, "CAMP_REACHED_RIGGER") < Dist_WaypointMid));
};

func void DIA_Baron_CampReached_AddChoices()
{
	AI_TurnToNpc(hero, Baron);
	Info_ClearChoices(DIA_Baron_CampReached);

	Info_AddChoice(DIA_Baron_CampReached, "Все ясно.", DIA_Baron_CampReached_AllClear);

	if (!CampReachedCargoAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Так что за груз мы ищем?", DIA_Baron_CampReached_Cargo);
	};

	if (!CampReachedHeroGoalAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Какие травы тебе нужны?", DIA_Baron_CampReached_HeroGoal);
	};

	if (!CampReachedReefAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Как корабль оказался на скале?", DIA_Baron_CampReached_Reef);
	};

	if (!CampReachedRiggerGoalAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Канат, уверен, что сможешь туда забраться?", DIA_Baron_CampReached_RiggerGoal);
	};

	if (!CampReachedWreckSurvivorAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Как ты узнал, что корабль разбился здесь?", DIA_Baron_CampReached_WreckSurvivor);
	};

	if (!CampReachedStayHereAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Значит, остаемся здесь?", DIA_Baron_CampReached_StayHere);
	};
};

func void DIA_Baron_CampReached_Finish()
{
	Info_ClearChoices(DIA_Baron_CampReached);
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_ENDING_00_10"); //И оставьте меня в покое. Черт, как же трещит голова...

	FinishDetour();
	TRIA_Finish();
	AI_StopProcessInfos(Baron);
};

func void DIA_Baron_CampReached_AfterUncomfortableQuestion()
{
	CampReachedUncomfortableQuestions += 1;

	if (CampReachedUncomfortableQuestions >= 2)
	{
		AI_TurnToNpc(self, other);
		AI_TurnToNpc(other, self);
		AI_Output(self, other, "DIA_BARON_CAMP_REACHED_ENOUGH_QUESTIONS_00_10"); //Довольно. Я не нанимал вас чесать языками. Канат - к скале. Боцман - поищи мне трав от головы.
		DIA_Baron_CampReached_Finish();
		return;
	};

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_Info()
{
	CampReachedStayHereAsked = FALSE;
	CampReachedRiggerGoalAsked = FALSE;
	CampReachedHeroGoalAsked = FALSE;
	CampReachedReefAsked = FALSE;
	CampReachedCargoAsked = FALSE;
	CampReachedWreckSurvivorAsked = FALSE;
	CampReachedUncomfortableQuestions = 0;

	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_TurnToNpc(Rigger, Baron);
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_00_10"); //Думаю, всем и так ясно, что в такую погоду мы туда не полезем. Это верная смерть.
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_01_10"); //Это не значит, что можно расслабиться! Даже если дождь будет идти сутки - мы переждем его.
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_02_10"); //Канат, осмотри скалу у рифа. Только без глупостей.
	AI_WaitTillEnd(self, Rigger);
	AI_TurnToNpc(self, other);

	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_03_05"); //Посмотрю, где можно прокинуть веревки. Камни уже мокрые, но хоть пойму, за что там цепляться.

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_04_10"); //Боцман, к тебе другая просьба. У меня голова раскалывается от этой погоды. Найдешь целебные травы - принесешь мне.
	AI_LogToDiary(TOPIC_GLOBAL, "Мы встали лагерем под старым навесом у дороги. Здесь хотя бы не заливает дождь и можно подготовиться к восхождению. Канат осмотрит скалы под кораблем - в дождь не полезем, но нужно хотя бы оценить подъем. От меня же Барон хочет, чтобы я поискал ему целебных трав - похоже, голова у него разболелась нешуточно.");
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_05_10"); //Есть вопросы?

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_StayHere()
{
	CampReachedStayHereAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_00_15"); //Значит, остаемся здесь?

	TRIA_Next(Rigger);
	AI_TurnToNpc(Baron, Rigger);
	AI_TurnToNpc(hero, Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_01_05"); //Здесь можно скинуть снаряжение и укрыться от дождя.
	
	if MIS_Hunt_status != MIS_FAILED {
		AI_TurnToNpc(Baron, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_02_05"); //И пожарить мясо! Черт, как же хочется жрать.
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_03_10"); //Сначала - дело, мясо потом! Мы не пировать сюда пришли.
		AI_LogToDiary(TOPIC_HUNT, "Под навесом можно развести огонь. Все уже голодны, но раз Барон забрал мясо - ему и готовить. Надеюсь, он хотя бы не испортит мясо.");
	} else {
		// TODO: "no luck on hunt - no meat" phrase
		AI_LogToDiary(TOPIC_HUNT, "Под навесом можно развести огонь. Охота не задалась - хоть погреемся.");
	};
	
	AI_TurnToNpc(self, hero);
	AI_TurnToNpc(hero, Baron);
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_04_10"); //И да, мы остановимся здесь. Крыша, огонь - все что сейчас нужно.

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_RiggerGoal()
{
	CampReachedRiggerGoalAsked = TRUE;
	AI_TurnToNpc(hero, Rigger);
	AI_TurnToNpc(Rigger, hero);
	TRIA_Next(Rigger);
	AI_Output(other, self, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_00_15"); //Канат, уверен, что сможешь туда забраться?

	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_01_05"); //Уверен - это громко сказано.
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_02_05"); //Первый рубеж - это скала, что ближе всего к рифу.
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_03_05"); //Камни, конечно, уже мокрые. Но нужно хотя бы взглянуть на них вблизи.
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_04_05"); //Если там есть хоть один сухой выступ, я его найду!

	TRIA_Next(Baron);
	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_HeroGoal()
{
	CampReachedHeroGoalAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_HERO_GOAL_00_15"); //Какие травы тебе нужны?
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_HERO_GOAL_01_10"); //Целебные. Широкие зеленые листья, горький вкус. Ты видел такие.
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_HERO_GOAL_02_10"); //Не заставляй меня объяснять, как ребенку.
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_HERO_GOAL_03_15"); //Я попробую найти их.

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_AllClear()
{
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_ALL_CLEAR_00_15"); //Все ясно.
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_ALL_CLEAR_01_10"); //Тогда за дело!
	DIA_Baron_CampReached_Finish();
};

func void DIA_Baron_CampReached_Reef()
{
	CampReachedReefAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_REEF_00_15"); //Как корабль оказался на скале?
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_01_10"); //Видимо, волна была огромная и его туда забросило.

	AI_TurnToNpc(Rigger, Baron);
	AI_TurnToNpc(Baron, Rigger);
	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_02_05"); //Слабо в это верится. Я много штормов повидал.
	AI_RiggerMoral_AddFear(self, 10); // Chapter 2, camp fear questions
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_03_05"); //Мачты ломало, борта выворачивало, людей смывало. Но чтобы судно закинуло на скалу?

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_04_10"); //Я знаю не больше вашего! Меня тут не было.
	AI_TurnToNpc(Baron, hero);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_05_10"); //И это - не главное. Главное - добраться до груза.

	DIA_Baron_CampReached_AfterUncomfortableQuestion();
};

func void DIA_Baron_CampReached_Cargo()
{
	CampReachedCargoAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_CARGO_00_15"); //Так что за груз мы ищем?
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_CARGO_01_10"); //Для вашей задачи это сейчас не важно.

	AI_TurnToNpc(Rigger, Baron);
	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_CARGO_02_05"); //Черт, а мне кажется что это ох как важно!

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_CARGO_03_10"); //Я тебе уже все объяснил по пути сюда. И повторяться я не намерен.
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_CARGO_04_10"); //Хочешь больше золота? Ты его получишь, не сомневайся. Но не надо нервировать меня своими комментариями!
	AI_WaitTillEnd(Rigger, self);
	AI_RiggerMoral_AddGreed(Rigger, 10); // chapter 2: camp additional questions

	DIA_Baron_CampReached_AfterUncomfortableQuestion();
};

func void DIA_Baron_CampReached_WreckSurvivor()
{
	CampReachedWreckSurvivorAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_00_15"); //Как ты узнал, что корабль разбился здесь?
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_01_10"); //Если тебе это так важно - один человек из экипажа выжил. Он и указал точку на карте.

	AI_TurnToNpc(Rigger, Baron);
	AI_TurnToNpc(Baron, Rigger);
	TRIA_Next(Rigger);
	AI_RiggerMoral_AddFear(self, 5); // chapter 2: camp additional questions
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_02_05"); //Не представляю, как можно выжить в таком крушении. И где же этот выживший?

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_03_10"); //Его состояние тяжелое. И я не понимаю, зачем вам это вообще знать.

	DIA_Baron_CampReached_AfterUncomfortableQuestion();
};
// ------------------ Debug -------------------

func void MIS_Debug_Clear_Detour()
{
    MIS_Detour_status = MIS_INACTIVE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_RoadRockslideObserve, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_CampReached, FALSE);

    DetourRiggerDown = FALSE;
    DetourHeroDown = FALSE;
    DetourCampSearchStarted = FALSE;
    DetourCampFound = FALSE;
    DetourCampPrepared = FALSE;
    DetourCampBenchChoiceActive = FALSE;

    CampReachedStayHereAsked = FALSE;
    CampReachedRiggerGoalAsked = FALSE;
    CampReachedHeroGoalAsked = FALSE;
    CampReachedReefAsked = FALSE;
    CampReachedCargoAsked = FALSE;
    CampReachedWreckSurvivorAsked = FALSE;
    CampReachedUncomfortableQuestions = 0;
};

func void MIS_Debug_Apply_RoadRockslide()
{
    MIS_Detour_status = MIS_ACTIVE;

    MIS_Debug_SetKnowsInfo(DIA_Baron_RoadRockslideObserve, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_FoolBaron, TRUE);
};

func void MIS_Debug_Apply_WreckReached()
{
    MIS_Debug_Apply_RoadRockslide();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, TRUE);

    DetourRiggerDown = TRUE;
    DetourHeroDown = TRUE;
    DetourCampSearchStarted = TRUE;
    DetourCampFound = FALSE;
    DetourCampPrepared = FALSE;
    DetourCampBenchChoiceActive = FALSE;

    Kapitel = 2;
};

func void MIS_Debug_Finish_Detour()
{
    MIS_Debug_Apply_WreckReached();
    MIS_Debug_SetKnowsInfo(DIA_Baron_CampReached, TRUE);

    DetourCampFound = TRUE;
    DetourCampPrepared = TRUE;
    MIS_Detour_status = MIS_COMPLETED;

	RiggerFoolBaronPlayerAgreed = true;
	MIS_Rivals_StartMonitor();
};

func void MIS_Debug_Enter_CampReached()
{
	MIS_Rivals_StartMonitor();
    MIS_Debug_PrepareActors();
    MIS_Debug_Apply_WreckReached();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_CampReached, FALSE);
    DetourCampFound = TRUE;
	SetWorldTimeFrozen(TIME_STORM_PEAK_END_H, TIME_STORM_PEAK_END_M);
	PrepareDetourCamp();
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "CAMP_REACHED_RIGGER");
};

func void MIS_Debug_Enter_Detour()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_Clear_Detour();
    MIS_Detour_status = MIS_ACTIVE;
    Npc_ExchangeRoutine(Baron, "road_rockslide");
    Npc_ExchangeRoutine(Rigger, "road_rockslide");
    SetWorldTimeFrozen(TIME_LIGHT_RAIN_H, TIME_LIGHT_RAIN_M);
    AI_Teleport(hero, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "ROAD_ROCKSLIDE_RIGGER");
};

func void MIS_Debug_Enter_Slope()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_Apply_RoadRockslide();
    Npc_ExchangeRoutine(Baron, "road_rockslide_headache");
    Npc_ExchangeRoutine(Rigger, "slope_approach");
	SetWorldTimeFrozen(TIME_LIGHT_RAIN_H, TIME_LIGHT_RAIN_M);
    AI_Teleport(hero, "SLOPE_APPROACH_RIGGER");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "SLOPE_APPROACH_RIGGER");
};

func void MIS_Debug_Enter_Wreck()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_Apply_RoadRockslide();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, FALSE);
    DetourRiggerDown = TRUE;
    DetourHeroDown = TRUE;
    Npc_ExchangeRoutine(Baron, "road_rockslide_headache");
    Npc_ExchangeRoutine(Rigger, "detour_ship_observe");
	SetWorldTimeFrozen(TIME_LIGHT_RAIN_H, TIME_LIGHT_RAIN_M);
    AI_Teleport(hero, "DETOUR_SHIP_OBSERVE_APPROACH");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "DETOUR_SHIP_OBSERVE_APPROACH");
};

// ---- 

func void StartChapterTwo()
{
	// Let ZS_Talk finish before StartDetourCampSearch changes Rigger's routine.
	if (!InfoManager_HasFinished())
	|| Npc_IsInState(Rigger, ZS_Talk)
	|| hero.aivar[AIV_INVINCIBLE]
	|| hero.aivar[AIV_IMPORTANT]
	{
		return;
	};

	FF_Remove(StartChapterTwo);
	B_Kapitelwechsel(2);

	if MIS_Hunt_status == MIS_ACTIVE
	{
		Log_SetTopicStatus(TOPIC_HUNT, LOG_OBSOLETE);
		MIS_Debug_Finish_Hunt_Molerat();
	};

	if MIS_DestroyedBridge_status == MIS_ACTIVE
	{
		Log_SetTopicStatus(TOPIC_DESTROYED_BRIDGE, LOG_OBSOLETE);
		MIS_Debug_Apply_DestroyedBridgeCompleted();
	};
	
	if MIS_Detour_status != MIS_ACTIVE
	{
		MIS_Debug_Apply_RoadRockslide();
	};

	StartDetourCampSearch();
};

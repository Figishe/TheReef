var int DetourRiggerDown;
var int DetourHeroDown;
var int DetourCampSearchStarted;
var int DetourCampObserved;
var int DetourCampPrepared;
var int DetourCampBenchChoiceActive;


instance DIA_Baron_AboveTheAbyssStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 99;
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
	nr			= 99;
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
	} else {
		AI_Output(self, hero, "DIA_RIGGER_ABOVE_THE_ABYSS_STATUS_DETOUR_02_05"); //Идем дальше. Нам нужно обогнуть эту скалу.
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

	AI_Output(Baron, hero, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_00_10"); //Не могу поверить. Не прошло и пяти минут.
	AI_Output(Baron, hero, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_01_10"); //Эта дорога проклята.
	AI_Output(hero, Baron, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_02_15"); //Наверняка завал можно обойти.
	AI_Output(Baron, hero, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_03_10"); //Хочется в это верить.
	AI_Output(Baron, hero, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_04_10"); //Черт, от этой погоды у меня раскалывается голова.
	AI_Output(Baron, hero, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_05_10"); //Мне надо немного посидеть. Вы пока посмотрите, можно ли как-то обойти этот завал.
	Npc_ExchangeRoutine(Baron, "road_rockslide_headache");

	TRIA_Next(Rigger);
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, Rigger, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_00_15"); //Ты же сможешь перелезть завал?
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_01_05"); //Я мог бы забраться и тут, но часть веревки уже пошла на мост.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_02_05"); //Если корабль сел на рифы, нам понадобится еще, чтобы спуститься к нему.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_03_05"); //Вон там, вроде, есть путь вдоль скал. Проверим?

	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);
	Info_AddChoice(DIA_Baron_RoadRockslideObserve, "Тогда идем искать обходную тропу.", DIA_Baron_RoadRockslideIdeasPath);
	Info_AddChoice(DIA_Baron_RoadRockslideObserve, "Почему ты так бережешь веревку?", DIA_Baron_RoadRockslideIdeasClimb);
};

func void DIA_Baron_RoadRockslideIdeasFinish()
{
	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);
	TRIA_Finish();
	AI_StopProcessInfos(Baron);
	AI_StopProcessInfos(Rigger);
	AI_Output(Baron, hero, "DIA_BARON_ROAD_ROCKSLIDE_IDEAS_END_00_10"); //Только без героизма! Я не хочу, чтобы один из вас сорвался в пропасть.

	Npc_ExchangeRoutine(Rigger, "slope_approach");
};

func void DIA_Baron_RoadRockslideIdeasPath()
{
	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);

	AI_Output(hero, Rigger, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_00_15"); //Тогда идем искать обходную тропу.
	TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, hero, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_01_05"); //Да, идем. Лучше не рисковать почем зря.
	AI_Output(self, hero, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_02_05"); //Только держись подальше от обрыва. На таких тропах земля сама уходит из-под ног.
	AI_Output(self, hero, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_03_05"); //Проверим быстро. Если проход есть, вернемся.

	DIA_Baron_RoadRockslideIdeasFinish();
};

func void DIA_Baron_RoadRockslideIdeasClimb()
{
	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);

	AI_Output(hero, Rigger, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_00_15"); //Почему ты так бережешь веревку?
	AI_Output(hero, Rigger, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_01_15"); //Мы же можем перелезть завал, а потом забрать их, разве нет?
	TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, hero, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_02_05"); //Берегу веревку? А ничего, что я берегу и нас всех?
	AI_Output(self, hero, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_03_05"); //Это тебе не скала-монолит. Это завал! Там любая глыба может покатиться дальше, как только ты за нее схватишься.
	AI_Output(self, hero, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_04_05"); //Я и так чуть не сорвался, пока перелезал ущелье. Нужно отдохнуть.
	TRIA_Next(Baron);
	AI_TurnToNpc(self, hero);
	AI_Output(self, hero, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_05_10"); //Он дело говорит. Не тратим силы попусту!
	AI_Output(hero, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_06_15"); //Ладно, ладно, идем сначала поищем путь попроще.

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
	Npc_ExchangeRoutine(self, "slope_below");
	AI_StopProcessInfos(self);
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
	if (!Npc_KnowsInfo(hero, DIA_Rigger_SlopeApproach))
	{
		return;
	};

	if (DetourHeroDown)
	{
		return;
	};

	DetourHeroDown = TRUE;

	if (!DetourRiggerDown)
	{
		Npc_ClearAIQueue(Rigger);
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_HERO_FIRST_00_05"); //Это ты смело! Подожди меня!
	};

	if (DetourRiggerDown)
	{
		Npc_ExchangeRoutine(Rigger, "detour_ship_observe");
	}
	else
	{
		Npc_ExchangeRoutine(Rigger, "slope_below");
	};
};


func void StartDetourChapterTwo()
{
	B_Kapitelwechsel(2);
	StartDetourCampSearch();
};

instance DIA_Rigger_WreckFirstImpression (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_WreckFirstImpression_Condition;
	information	= DIA_Rigger_WreckFirstImpression_Info;
	permanent	= FALSE;
	important	= TRUE;
};

func int DIA_Rigger_WreckFirstImpression_Condition()
{
	if ((!DetourHeroDown) || (!DetourRiggerDown) || (DetourCampSearchStarted))
	{
		return FALSE;
	};

	return ((Npc_GetDistToWP(hero, "DETOUR_SHIP_OBSERVE_RIGGER") < Dist_WaypointMid)
		&& (Npc_GetDistToWP(Rigger, "DETOUR_SHIP_OBSERVE_RIGGER") < Dist_WaypointMid));
};

func void DIA_Rigger_WreckFirstImpression_Info()
{
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_00_05"); //Черт! Это он? 
	AI_Output(hero, Rigger, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_01_15"); //Такое ни с чем не спутаешь.
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_02_05"); //Да тут пол сотни метров! Это невозможно!
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_03_05"); //Шторм конечно был, но чтобы так! Это что за волна такая?
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_04_05"); //Добраться до груза будет сложнее, чем я думал.
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_05_05"); //Я вернусь назад за бароном. У меня появились к нему некоторые вопросы.
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_06_05"); //Ты пока пройди вперед, ладно? Погода портится. Нам точно понадобится место для лагеря с крышей над головой.
	AI_Output(hero, Rigger, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_07_15"); //Хорошо, я поищу, где разбить лагерь.
	AI_StopProcessInfos(self);
	AI_Function(self, StartDetourChapterTwo);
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

func void PrepareDetourCamp()
{
	if ((!DetourCampSearchStarted) || (DetourCampPrepared))
	{
		return;
	};

	DetourCampPrepared = TRUE;

	StartWorldTimeTransition(16, 30, 16, 42);
	Npc_ExchangeRoutine(Baron, "camp_reached_arrival");
	Npc_ExchangeRoutine(Rigger, "camp_reached_arrival");
};

func void FinishDetour()
{
	MIS_Detour_status = MIS_COMPLETED;
	MIS_Headache_status = MIS_ACTIVE;

	Npc_ExchangeRoutine(Baron, "headache_camp");
	Npc_ExchangeRoutine(Rigger, "reef_level0");
};

func void TRIGGER_DETOUR_CAMP_OBSERVE()
{
	if ((!DetourCampSearchStarted) || (DetourCampObserved) || (DetourCampPrepared))
	{
		return;
	};

	DetourCampObserved = TRUE;

	AI_Output(hero, NULL, "DIA_HERO_DETOUR_CAMP_OBSERVE_00_15"); //Под навесом можно разбить лагерь. Канат увидит его с тропы. Можно подождать их на скамейке.
};

func void TRIGGER_DETOUR_RAIN()
{
	if ((!DetourCampSearchStarted) || (DetourCampPrepared))
	{
		return;
	};

	PrepareDetourCamp();
	AI_Output(hero, NULL, "DIA_HERO_DETOUR_RAIN_00_15"); //Погода портится. Надеюсь, остальные уже добрались.
};

func int DETOUR_WAIT_S1()
{
	if ((!DetourCampSearchStarted) || (!DetourCampObserved) || (DetourCampPrepared))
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

func int DIA_Detour_WaitForOthers_Condition()
{
	return DetourCampBenchChoiceActive;
};

func void DIA_Detour_WaitForOthers_Info()
{
	DetourCampBenchChoiceActive = FALSE;
	AI_StopProcessInfos(self);
	PrepareDetourCamp();
};

instance DIA_Detour_WaitForOthers (C_INFO)
{
	npc			= PC_Hero;
	nr			= 1;
	condition	= DIA_Detour_WaitForOthers_Condition;
	information	= DIA_Detour_WaitForOthers_Info;
	permanent	= FALSE;
	description	= "Сесть и дождаться остальных";
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Detour()
{
    MIS_Detour_status = MIS_INACTIVE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_RoadRockslideObserve, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, FALSE);

    DetourRiggerDown = FALSE;
    DetourHeroDown = FALSE;
    DetourCampSearchStarted = FALSE;
    DetourCampObserved = FALSE;
    DetourCampPrepared = FALSE;
    DetourCampBenchChoiceActive = FALSE;
};

func void MIS_Debug_Finish_RoadRockslide()
{
    MIS_Debug_Finish_BridgeOvercome();
    MIS_Detour_status = MIS_ACTIVE;

    MIS_Debug_SetKnowsInfo(DIA_Baron_RoadRockslideObserve, TRUE);
};

func void MIS_Debug_Finish_WreckReached()
{
    MIS_Debug_Finish_RoadRockslide();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, TRUE);

    DetourRiggerDown = TRUE;
    DetourHeroDown = TRUE;
    DetourCampSearchStarted = TRUE;
    DetourCampObserved = FALSE;
    DetourCampPrepared = FALSE;
    DetourCampBenchChoiceActive = FALSE;

    Kapitel = 2;
};

func void MIS_Debug_Finish_Detour()
{
    MIS_Debug_Finish_WreckReached();
    MIS_Debug_SetKnowsInfo(DIA_Baron_CampReached, TRUE);

    DetourCampObserved = TRUE;
    DetourCampPrepared = TRUE;

    MIS_Detour_status = MIS_COMPLETED;
    MIS_Headache_status = MIS_ACTIVE;
    SetWorldTimeFrozen(16, 42);
    Npc_ExchangeRoutine(Baron, "headache_camp");
    Npc_ExchangeRoutine(Rigger, "reef_level0");
};

func void MIS_Debug_Enter_RoadRockslide()
{
    MIS_Debug_PrepareActors();
    Npc_ExchangeRoutine(Baron, "road_rockslide");
    Npc_ExchangeRoutine(Rigger, "road_rockslide");
    AI_Teleport(hero, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "ROAD_ROCKSLIDE_RIGGER");
};

func void MIS_Debug_Enter_Slope()
{
    MIS_Debug_PrepareActors();
    Npc_ExchangeRoutine(Baron, "road_rockslide_headache");
    Npc_ExchangeRoutine(Rigger, "slope_approach");
    AI_Teleport(hero, "SLOPE_APPROACH_RIGGER");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "SLOPE_APPROACH_RIGGER");
};

func void MIS_Debug_Enter_SlopeDone()
{
    MIS_Debug_PrepareActors();
    Npc_ExchangeRoutine(Baron, "road_rockslide_headache");
    Npc_ExchangeRoutine(Rigger, "slope_below");
    AI_Teleport(hero, "SLOPE_RIGGER_BELOW");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "SLOPE_RIGGER_BELOW");
};

func void MIS_Debug_Enter_Wreck()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, TRUE);
    DetourRiggerDown = TRUE;
    DetourHeroDown = TRUE;
    Npc_ExchangeRoutine(Baron, "road_rockslide_headache");
    Npc_ExchangeRoutine(Rigger, "detour_ship_observe");
    AI_Teleport(hero, "DETOUR_SHIP_OBSERVE_RIGGER");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "DETOUR_SHIP_OBSERVE_RIGGER");
};

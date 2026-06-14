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
	Info_ClearChoices(DIA_Baron_CampReached);

	if (!CampReachedStayHereAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Значит, остаемся здесь?", DIA_Baron_CampReached_StayHere);
	};

	if (!CampReachedRiggerGoalAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Канат, уверен, что сможешь туда забраться?", DIA_Baron_CampReached_RiggerGoal);
	};

	if (!CampReachedHeroGoalAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Какие травы тебе нужны?", DIA_Baron_CampReached_HeroGoal);
	};

	Info_AddChoice(DIA_Baron_CampReached, "Все ясно.", DIA_Baron_CampReached_AllClear);

	if (!CampReachedReefAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Как корабль оказался на скале?", DIA_Baron_CampReached_Reef);
	};

	if (!CampReachedCargoAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Так что за груз мы ищем?", DIA_Baron_CampReached_Cargo);
	};

	if (!CampReachedWreckSurvivorAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Как ты узнал, что корабль разбился здесь?", DIA_Baron_CampReached_WreckSurvivor);
	};
};

func void DIA_Baron_CampReached_Finish()
{
	Info_ClearChoices(DIA_Baron_CampReached);
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_ENDING_00_10"); //И оставьте меня в покое. Черт, моя голова...

	FinishDetour();
	TRIA_Finish();
	AI_StopProcessInfos(Baron);
};

func void DIA_Baron_CampReached_AfterUncomfortableQuestion()
{
	CampReachedUncomfortableQuestions += 1;

	if (CampReachedUncomfortableQuestions >= 3)
	{
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_ENOUGH_QUESTIONS_00_10"); //Довольно. Я не нанимал вас чесать языками. Канат - к скале. Боцман - за травами.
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

	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_00_10"); //Думаю, всем и так ясно, что в такую погоду мы туда не полезем. Это верная смерть.
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_01_10"); //Это не значит, что можно расслабиться! Даже если дождь будет идти сутки - мы переждем его.
	AI_Output(Baron, Rigger, "DIA_BARON_CAMP_REACHED_02_10"); //Канат, осмотри скалу у рифа. Только без глупостей.

	TRIA_Next(Rigger);
	AI_Output(Rigger, Baron, "DIA_BARON_CAMP_REACHED_03_05"); //Посмотрю, где можно прокинуть веревки. Камни уже мокрые, но хоть пойму, за что там цепляться.

	TRIA_Next(Baron);
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_04_10"); //Боцман, к тебе другая просьба. У меня голова раскалывается от этой погоды. Найдешь целебные травы - принесешь мне.
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_05_10"); //Есть вопросы?

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_StayHere()
{
	CampReachedStayHereAsked = TRUE;
	AI_Output(hero, Baron, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_00_15"); //Значит, остаемся здесь?

	TRIA_Next(Rigger);
	AI_Output(Rigger, hero, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_01_05"); //Здесь можно скинуть снаряжение и укрыться от дождя.
	AI_Output(Rigger, hero, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_02_05"); //И пожарить мясо! Черт, как же хочется жрать.

	TRIA_Next(Baron);
	AI_Output(Baron, Rigger, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_03_10"); //Сначала - дело, мясо потом! Мы не пировать сюда пришли.
	AI_Output(Baron, hero, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_04_10"); //И да, мы остановимся здесь. Крыша, огонь - все что сейчас нужно.

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_RiggerGoal()
{
	CampReachedRiggerGoalAsked = TRUE;
	AI_Output(hero, Rigger, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_00_15"); //Канат, уверен, что сможешь туда забраться?

	TRIA_Next(Rigger);
	AI_Output(Rigger, hero, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_01_05"); //Уверен - это громко сказано.
	AI_Output(Rigger, hero, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_02_05"); //Первый рубеж - это скала, что ближе всего к рифу.
	AI_Output(Rigger, hero, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_03_05"); //Камни, конечно, уже мокрые. Но нужно хотя бы взглянуть на них вблизи.
	AI_Output(Rigger, hero, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_04_05"); //Если там есть хоть один сухой выступ, я его найду!

	TRIA_Next(Baron);
	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_HeroGoal()
{
	CampReachedHeroGoalAsked = TRUE;
	AI_Output(hero, Baron, "DIA_BARON_CAMP_REACHED_HERO_GOAL_00_15"); //Какие травы тебе нужны?
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_HERO_GOAL_01_10"); //Целебные. Широкие зеленые листья, горький вкус. Ты видел такие.
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_HERO_GOAL_02_10"); //Не заставляй меня объяснять, как ребенку.
	AI_Output(hero, Baron, "DIA_BARON_CAMP_REACHED_HERO_GOAL_03_15"); //Я попробую найти их.

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_AllClear()
{
	AI_Output(hero, Baron, "DIA_BARON_CAMP_REACHED_ALL_CLEAR_00_15"); //Все ясно.
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_ALL_CLEAR_01_10"); //Тогда за дело! 
	DIA_Baron_CampReached_Finish();
};

func void DIA_Baron_CampReached_Reef()
{
	CampReachedReefAsked = TRUE;
	AI_Output(hero, Baron, "DIA_BARON_CAMP_REACHED_REEF_00_15"); //Как корабль оказался на скале?
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_REEF_01_10"); //Видимо, волна была огромная и его туда забросило.

	TRIA_Next(Rigger);
	AI_Output(Rigger, hero, "DIA_BARON_CAMP_REACHED_REEF_02_05"); //Слабо в это верится. Я много штормов повидал. 
	AI_Output(Rigger, hero, "DIA_BARON_CAMP_REACHED_REEF_03_05"); //Мачты ломало, борта выворачивало, людей смывало. Но чтобы судно закинуло на скалу?

	TRIA_Next(Baron);
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_REEF_04_10"); //Я знаю не больше вашего! Меня тут не было.
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_REEF_05_10"); //И это - не главное. Главное - добраться до груза.

	DIA_Baron_CampReached_AfterUncomfortableQuestion();
};

func void DIA_Baron_CampReached_Cargo()
{
	CampReachedCargoAsked = TRUE;
	AI_Output(hero, Baron, "DIA_BARON_CAMP_REACHED_CARGO_00_15"); //Так что за груз мы ищем?
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_CARGO_01_10"); //Для вашей задачи это сейчас не важно.

	TRIA_Next(Rigger);
	AI_Output(Rigger, Baron, "DIA_BARON_CAMP_REACHED_CARGO_02_05"); //Черт, а мне кажется что это ох как важно!

	TRIA_Next(Baron);
	AI_Output(Baron, Rigger, "DIA_BARON_CAMP_REACHED_CARGO_03_10"); //Я тебе уже все объяснил по пути сюда. И повторяться я не намерен.
	AI_Output(Baron, Rigger, "DIA_BARON_CAMP_REACHED_CARGO_04_10"); //Хочешь больше золота? Ты его получишь, не сомневайся. Но не надо нервировать меня своими комментариями!

	DIA_Baron_CampReached_AfterUncomfortableQuestion();
};

func void DIA_Baron_CampReached_WreckSurvivor()
{
	CampReachedWreckSurvivorAsked = TRUE;
	AI_Output(hero, Baron, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_00_15"); //Как ты узнал, что корабль разбился здесь?
	AI_Output(Baron, hero, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_01_10"); //Если тебе это так важно - один человек из экипажа выжил. Он и указал точку на карте.

	TRIA_Next(Rigger);
	AI_Output(Rigger, Baron, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_02_05"); //Не представляю, как можно выжить в таком крушении. И где же этот выживший?

	TRIA_Next(Baron);
	AI_Output(Baron, Rigger, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_03_10"); //Его состояние тяжелое. И я не понимаю, зачем вам это вообще знать.

	DIA_Baron_CampReached_AfterUncomfortableQuestion();
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Headache()
{
	MIS_Headache_status = MIS_INACTIVE;
	MIS_Debug_SetKnowsInfo(DIA_Baron_CampReached, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, FALSE);

	CampReachedStayHereAsked = FALSE;
	CampReachedRiggerGoalAsked = FALSE;
	CampReachedHeroGoalAsked = FALSE;
	CampReachedReefAsked = FALSE;
	CampReachedCargoAsked = FALSE;
	CampReachedWreckSurvivorAsked = FALSE;
	CampReachedUncomfortableQuestions = 0;
};

func void MIS_Debug_Finish_Headache()
{
	MIS_Debug_Finish_Detour();
	MIS_Debug_SetKnowsInfo(DIA_Hermit_HerbsAsk, TRUE);
	MIS_Headache_status = MIS_COMPLETED;
};

func void MIS_Debug_Enter_CampReached()
{
	MIS_Debug_PrepareActors();
	DetourCampObserved = TRUE;
	DetourCampPrepared = TRUE;
	SetWorldTimeFrozen(16, 42);
	Npc_ExchangeRoutine(Baron, "camp_reached_arrival");
	Npc_ExchangeRoutine(Rigger, "camp_reached_arrival");
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "CAMP_REACHED_RIGGER");
};

func void MIS_Debug_Enter_Headache()
{
	MIS_Debug_PrepareActors();
	Npc_ExchangeRoutine(Baron, "headache_camp");
	Npc_ExchangeRoutine(Rigger, "reef_level0");
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "REEF_LEVEL0_RIGGER");
};

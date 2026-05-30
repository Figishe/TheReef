var int RiggerFoolBaronAnswered;
var int PathAboveAbyssRiggerDown;
var int PathAboveAbyssHeroDown;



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

instance DIA_Rigger_FoolBaron (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_FoolBaron_Condition;
	information	= DIA_Rigger_FoolBaron_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Rigger_FoolBaron_Condition()
{
	if (!Npc_KnowsInfo(hero, DIA_Baron_RoadRockslideObserve))
	{
		return FALSE;
	};

	if (Npc_GetDistToNpc(Rigger, Baron) < Dist_RiggerFarEnoughFromBaronForPrivate)
	{
		return FALSE;
	};

	return TRUE;
};

func void DIA_Rigger_FoolBaron_Info()
{
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_00_05"); //Слушай, приятель, мне все меньше нравится, как Барон ведет это дело.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_01_05"); //Он знает больше, чем говорит. А мы лезем первыми, пока он там сзади со своим арбалетом наготове.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_02_05"); //Мы и вдвоем доберемся до корабля и заберем все! Зачем он нам?
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_03_15"); //Если ты не понял, он обещал мне свободу. Я не хотел бы остаток жизни провести в шахте, если план сорвется.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_04_05"); //Свободу? Так ты уже не под стражей! Бери свою долю да и все!
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_05_05"); //Зачем тебе пустые обещания? Думаешь, ему есть до тебя дело? Думаешь, тебя не отправят на рудники, когда ты перестанешь быть нужен?

	Info_ClearChoices(DIA_Rigger_FoolBaron);
	Info_AddChoice(DIA_Rigger_FoolBaron, "(СОГЛАСИЕ) Может, ты и прав.", DIA_Rigger_FoolBaronAgree);
	Info_AddChoice(DIA_Rigger_FoolBaron, "(НЕЙТРАЛИТЕТ) Я предпочту синицу в руках.", DIA_Rigger_FoolBaronDecline);
};

func void DIA_Rigger_FoolBaronAgree()
{
	Info_ClearChoices(DIA_Rigger_FoolBaron);
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_AGREE_01_05"); //Я рад, что мы понимаем друг друга.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_AGREE_02_05"); //Не будем делать резких движений. Кто знает? Может, никакого корабля и вовсе нет?
	AI_StopProcessInfos(Rigger);
};

func void DIA_Rigger_FoolBaronDecline()
{
	Info_ClearChoices(DIA_Rigger_FoolBaron);
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_DECLINE_00_15"); //Я предпочту синицу в руках.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_DECLINE_01_05"); //Ладно, я понял твою позицию. Но ты поразмысли над моими словами.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_DECLINE_02_05"); //Ведь твоя синица - это лишь слово барона.
	RiggerFoolBaronAnswered = TRUE;
	AI_StopProcessInfos(Rigger);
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
	if (PathAboveAbyssRiggerDown)
	{
		return;
	};

	PathAboveAbyssRiggerDown = TRUE;

	Npc_ClearAIQueue(Rigger);
	
	if (PathAboveAbyssHeroDown) {
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_SECOND_00_05"); //Берегись камней!
	} else {
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_FIRST_00_05"); //Айда! С ветерком!
	};

	Npc_ExchangeRoutine(Rigger, "slope_below");
};

func void TRIGGER_SLOPE_HERO()
{
	if (!Npc_KnowsInfo(hero, DIA_Rigger_SlopeApproach))
	{
		return;
	};

	if (PathAboveAbyssHeroDown)
	{
		return;
	};

	PathAboveAbyssHeroDown = TRUE;

	if (!PathAboveAbyssRiggerDown)
	{
		Npc_ClearAIQueue(Rigger);
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_HERO_FIRST_00_05"); //Это ты смело! Подожди меня!
	};

	Npc_ExchangeRoutine(Rigger, "slope_below");
};

const string FINAL_OUTRO_HERO_WEATHER_WP = "SHIP_WINCH_HERO_OBSERVE_WEATHER";
var int Final_OutroDeckReady;

func int MIS_Final_IsDialogueFinished()
{
    if !InfoManager_HasFinished() { return false; };
    if hero.aivar[AIV_INVINCIBLE] || hero.aivar[AIV_IMPORTANT] { return false; };
    if !Hlp_IsValidNpc(Rigger) { return true; };
    return !Npc_IsInState(Rigger, ZS_Talk);
};

func void MIS_Final_TransitionToOutro()
{
	Final_BaronKilledBeforeOutro = Npc_IsDead(Baron);
    if Final_BaronKilledBeforeOutro && Npc_IsDead(Rigger)
        && Final_RiggerDestiny == RIGGER_DESTINY_SURVIVED
    {
        Final_RiggerDestiny = RIGGER_DESTINY_KILLED_IN_FIGHT;
    };
	hero.name = "Я"; // restore original name same as in PC_Hero; was modified by MIS_Final_PrepareSpeakerForWinchScene 
	AI_Teleport(hero, "REEFOUTRO");
};

func void MIS_Final_PrintDebugStatus()
{
    var string message;
    message = "Outro: ";

    if Final_EggDecision == EGG_LOWERED {
        message = ConcatStrings(message, "EGG_LOWERED");
    } else if Final_EggDecision == EGG_DROPPED {
        message = ConcatStrings(message, "EGG_DROPPED");
    } else if Final_EggDecision == EGG_STILL_HANGING {
        message = ConcatStrings(message, "EGG_STILL_HANGING");
    };

    if Final_BaronKilledBeforeOutro {
        message = ConcatStrings(message, ", Baron killed");
    } else {
        message = ConcatStrings(message, ", Baron alive");
    };

    if Final_RiggerDestiny != RIGGER_DESTINY_SURVIVED {
        message = ConcatStrings(message, ", Rigger dead");
    } else {
        message = ConcatStrings(message, ", Rigger alive");
    };

    LogOnscreen(message);
};

func void DIA_Hero_ObserveWeatherBaronPlan_Info()
{
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_BARON_PLAN_00_15"); //Ладно, внизу обсудим с остальными. А тут дело сделано.
};

func void DIA_Hero_ObserveWeatherBaronRage_Info()
{
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_BARON_RAGE_00_15"); //А он явно разозлился!
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_BARON_RAGE_01_15"); //Тут уже словами не поможешь. Придется драться.
};

func void MIS_Final_EnableOutroDeckDialogue()
{
    Final_OutroDeckReady = true;
};

func void DIA_Hero_ObserveWeather_Info()
{
	AI_PlayAni(hero, "R_SCRATCHHEAD");
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_COMMENT_00_15"); //Море успокоилось. Сложно поверить, что это сработало.
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_COMMENT_01_15"); //Совпадение?
	AI_PlayAni(hero, "R_SCRATCHLSHOULDER");

	if Final_BaronKilledBeforeOutro
	{
		if Final_RiggerDestiny == RIGGER_DESTINY_SURVIVED
		{
			AI_Function(hero, MIS_Final_EnableOutroDeckDialogue);
		}
		else
		{
			AI_Function(hero, MIS_Final_StartCutscene);
		};
	}
	else if Final_EggDecision == EGG_LOWERED
	{
		DIA_Hero_ObserveWeatherBaronPlan_Info();
	}
	else if Final_EggDecision == EGG_DROPPED{
		DIA_Hero_ObserveWeatherBaronRage_Info();
	};
};

func void MIS_Final_StartWeatherCalmDownCutsceneCamera()
{
	Wld_SendTrigger("CAM_WEATHER_CALM_DOWN");
	DIA_Hero_ObserveWeather_Info();
};

func void MIS_Final_StartWeatherCalmDownCutscene()
{
	LogMessage("MIS_Final_StartWeatherCalmDownCutscene");
	Final_WeatherCalmDownCutsceneStarted = true;
	FF_ApplyOnceExtGT(MIS_Final_StartWeatherCalmDownCutsceneCamera, 100, 1);
	
};

func void MIS_Final_Outro_SpawnDeadRigger()
{
	LogMessage("MIS_Final_Outro_SpawnDeadRigger");
	Wld_InsertNpc(NPC_Rigger, "SHIP_GROTTO_RIGGER_DEAD");
	Rigger = Hlp_GetNpc(NPC_Rigger);
	Npc_ExchangeRoutine(Rigger, "ship_grotto_dead");
	AI_Teleport(Rigger, "SHIP_GROTTO_RIGGER_DEAD");
	B_KillNpc(Rigger);
};

func void MIS_Final_Outro_SpawnAliveRigger()
{
	LogMessage("MIS_Final_Outro_SpawnAliveRigger");
	var string waypoint; waypoint = "SHIP_GROTTO_RIGGER";
	if Final_BaronKilledBeforeOutro
	{
		waypoint = MIS_Final_GetRiggerDeckWaypoint();
	};
	Wld_InsertNpc(NPC_Rigger, waypoint);
	Rigger = Hlp_GetNpc(NPC_Rigger);

	if Final_BaronKilledBeforeOutro {
		Npc_ExchangeRoutine(Rigger, "outro_baron_dead");
	} else if Final_EggDecision == EGG_DROPPED {
		Npc_ExchangeRoutine(Rigger, "outro_climb_up");
	} else {
		Npc_ExchangeRoutine(Rigger, "outro_baron_alive");
	};
};

func void MIS_Final_Outro_SpawnAliveBaron()
{
	LogMessage("MIS_Final_Outro_SpawnAliveBaron");
	Wld_InsertNpc(NPC_Baron, "SHIP_GROTTO_BARON");

	Baron = Hlp_GetNpc(NPC_Baron);

	if Final_EggDecision == EGG_DROPPED { Npc_ExchangeRoutine(Baron, "outro_rage"); }
	else { Npc_ExchangeRoutine(Baron, "outro_calm"); };
};

func void MIS_Final_SpawnOutroCharacters()
{
	if !Final_BaronKilledBeforeOutro {
		MIS_Final_Outro_SpawnAliveBaron();
		if RiggerMoral_IsGreedy() || RiggerMoral_IsScared() {
			LogMessage("Rigger moral was unstable: he is dead now");
			MIS_Final_Outro_SpawnDeadRigger();
			Final_RiggerDestiny = RIGGER_DESTINY_FEEDING_FISH;
			if RiggerMoral_IsGreedy() {
                // reflects Baron's version that Rigger hit him
				Baron.attribute[ATR_HITPOINTS] =
					(Baron.attribute[ATR_HITPOINTS_MAX] * 75) / 100;
			};
		} else { // Rigger is neutral
			LogMessage("Rigger moral was stable: he survived");
			MIS_Final_Outro_SpawnAliveRigger();
		};
	};
};

func void MIS_Final_SetupChainPosition()
{
	if Final_EggDecision == EGG_LOWERED
	{
		Wld_SendTrigger("CHAIN_LOWER");
	}
	else if Final_EggDecision == EGG_DROPPED
	{
		Wld_SendTrigger("CHAIN_DROP");
	};
};

func void MIS_Final_InitOutro()
{
    MIS_Final_PrintDebugStatus();
    if Final_LastCutsceneStarted
    {
        FF_ApplyOnceExtGT(MIS_Final_StartCutsceneCamera, 100, 1);
        return;
    };

	if MIS_Final_IsBaronFightAllowed() {
        MIS_Final_InitBaronFight();
    };

	if !Final_WeatherCalmDownCutsceneStarted
	{
		// The deck waypoint lookup needs the world bindings initialized by INIT_GLOBAL.
		if Final_BaronKilledBeforeOutro && Final_RiggerDestiny == RIGGER_DESTINY_SURVIVED
		{
			MIS_Final_Outro_SpawnAliveRigger();
		};
		MIS_Final_StartWeatherCalmDownCutscene();
	};
};

func void MIS_Final_StartupOutro()
{
	// one time per story
	MIS_Final_SpawnOutroCharacters();
	MIS_Final_SetupChainPosition();
};

func int MIS_Final_OutroRiggerDeathExplained()
{
	return Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadFear)
		|| Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadGreed);
};

func int MIS_Final_OutroRiggerDeathOpinionGiven()
{
	return Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadOpinionGuilty)
		|| Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadOpinionAccident);
};

func int MIS_Final_OutroRiggerRelationshipGiven()
{
	return Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadWasAFriend)
		|| Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadWasATeammate);
};

func int MIS_Final_OutroLoweredConclusionReady()
{
	if Final_EggDecision != EGG_LOWERED { return false; };
	if Final_BaronKilledBeforeOutro { return false; };

	return Npc_KnowsInfo(hero, DIA_Baron_OutroChainLoweredIntro)
		|| Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadNoQuestions)
		|| MIS_Final_OutroRiggerRelationshipGiven();
};

// -----------------------------------------------------------------------------
// Chain was lowered
// -----------------------------------------------------------------------------

instance DIA_Baron_OutroChainLoweredIntro (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroChainLoweredIntro_Condition;
	information = DIA_Baron_OutroChainLoweredIntro_Info;
	permanent = false;
	important = true;
};

func int DIA_Baron_OutroChainLoweredIntro_Condition()
{
	if Npc_GetDistToNpc(self, hero) > PERC_DIST_DIALOG { return false; };
    if Npc_IsDead(Rigger) && !MIS_Final_OutroRiggerDeathExplained() { return false; };
    if MIS_Final_OutroRiggerDeathExplained() { return false; }; // DIA_Baron_OutroChainLoweredIntro_Info starts seamlessly in this case 
	return (Final_EggDecision == EGG_LOWERED);
};

func void DIA_Rigger_OutroChainLoweredRiggerAlive_Info()
{
	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_RIGGER_OUTRO_CHAIN_LOWERED_RIGGER_ALIVE_00_05"); //И что теперь? Просто доставляем его назад?

	TRIA_Next(Baron);
	TRIA_Barrier();
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_OUTRO_CHAIN_LOWERED_RIGGER_ALIVE_01_10"); //Да. И там мы расходимся.
	AI_TurnToNpc(self, hero);

	TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_OUTRO_CHAIN_LOWERED_RIGGER_ALIVE_02_05"); //Отлично. Боцман, давай, теперь нам нужна лодка!
	AI_StopLookAt(self);
};

func void DIA_Baron_OutroChainLoweredIntro_Info()
{
	if !Npc_IsDead(Rigger)
	{
		TRIA_Invite(Rigger);
		TRIA_Start();
	};

	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_LOWERED_INTRO_00_10"); //Отличная работа. Артефакт вровень с водой.
	AI_Output(hero, self, "DIA_BARON_OUTRO_CHAIN_LOWERED_INTRO_01_15"); //Море и правда успокоилось.
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_LOWERED_INTRO_02_10"); //Теперь дело за малым - подгоняй сюда лодку, будем перецеплять его.

	if !Npc_IsDead(Rigger)
	{
		DIA_Rigger_OutroChainLoweredRiggerAlive_Info();
		TRIA_Finish();
	};
};

// -----------------------------------------------------------------------------
// Rigger is dead
// -----------------------------------------------------------------------------

instance DIA_Baron_OutroRiggerDeadFear (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroRiggerDeadFear_Condition;
	information = DIA_Baron_OutroRiggerDeadFear_Info;
	permanent = false;
	important = true;
};

func int DIA_Baron_OutroRiggerDeadFear_Condition()
{
	if Npc_GetDistToNpc(self, hero) > PERC_DIST_DIALOG { return false; };

	return (Final_EggDecision == EGG_LOWERED)
		&& Npc_IsDead(Rigger)
		&& RiggerMoral_IsScared();
};

func void DIA_Baron_OutroRiggerDeadFear_Info()
{
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_FEAR_00_10"); //Он сорвался вниз на камни. Попытался отцепить артефакт от цепи сам.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_FEAR_01_10"); //Не знаю, что взбрело ему в голову. Я пытался его остановить.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_FEAR_02_10"); //Он будто обезумел от страха. Кричал, что морю нужно вернуть долг.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_FEAR_03_10"); //Неудачно схватился за уступ и сорвался.
};

instance DIA_Baron_OutroRiggerDeadGreed (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroRiggerDeadGreed_Condition;
	information = DIA_Baron_OutroRiggerDeadGreed_Info;
	permanent = false;
	important = true;
};

func int DIA_Baron_OutroRiggerDeadGreed_Condition()
{
	if Npc_GetDistToNpc(self, hero) > PERC_DIST_DIALOG { return false; };

	return (Final_EggDecision == EGG_LOWERED)
		&& Npc_IsDead(Rigger)
		&& RiggerMoral_IsGreedy();
};

func void DIA_Baron_OutroRiggerDeadGreed_Info()
{
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_GREED_00_10"); //Он сорвался вниз на камни. Полез прямо к артефакту по скале.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_GREED_01_10"); //Попытался помешать нам, присвоить артефакт себе!
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_GREED_02_10"); //Совсем обезумел от алчности.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_GREED_03_10"); //Я пытался остановить его, но он оглушил меня!
};

instance DIA_Baron_OutroRiggerDeadNoQuestions (C_INFO)
{
	npc = NPC_Baron;
	nr = 2;
	condition = DIA_Baron_OutroRiggerDeadNoQuestions_Condition;
	information = DIA_Baron_OutroRiggerDeadNoQuestions_Info;
	permanent = false;
	important = false;
	description = "(промолчать)";
};

func int DIA_Baron_OutroRiggerDeadNoQuestions_Condition()
{
	return MIS_Final_OutroRiggerDeathExplained()
		&& !Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadQuestion);
};

func void DIA_Baron_OutroRiggerDeadChangeTheme_Info()
{
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_CHANGE_THEME_00_10"); //Так или иначе...
	DIA_Baron_OutroChainLoweredIntro_Info();
};

func void DIA_Baron_OutroRiggerDeadNoQuestions_Info()
{
	DIA_Baron_OutroRiggerDeadChangeTheme_Info();
};

instance DIA_Baron_OutroRiggerDeadQuestion (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroRiggerDeadQuestion_Condition;
	information = DIA_Baron_OutroRiggerDeadQuestion_Info;
	permanent = false;
	important = false;
	description = "Канат мертв?";
};

func int DIA_Baron_OutroRiggerDeadQuestion_Condition()
{
	return MIS_Final_OutroRiggerDeathExplained()
		&& !Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadNoQuestions);
};

func void DIA_Baron_OutroRiggerDeadQuestion_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_QUESTION_00_15"); //Канат мертв?
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_QUESTION_01_10"); //Он мертв. Неудачно схватился за уступ и сорвался.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_QUESTION_02_10"); //Но, так или иначе, он сделал свою работу и мы сможем вернуться назад по веревкам.
};

instance DIA_Baron_OutroRiggerDeadOpinionGuilty (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroRiggerDeadOpinionGuilty_Condition;
	information = DIA_Baron_OutroRiggerDeadOpinionGuilty_Info;
	permanent = false;
	important = false;
	description = "Сделал свою работу и перестал быть нужен?";
};

func int DIA_Baron_OutroRiggerDeadOpinionGuilty_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadQuestion)
		&& !MIS_Final_OutroRiggerDeathOpinionGiven();
};

func void DIA_Baron_OutroRiggerDeadOpinionGuilty_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_GUILTY_00_15"); //Сделал свою работу и перестал быть нужен?
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_GUILTY_01_10"); //Ты обвиняешь меня?
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_GUILTY_02_10"); //Думаешь, я столкнул его на камни?
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_GUILTY_03_10"); //Ты вообще слышал его речи? Он обезумел!
};

instance DIA_Baron_OutroRiggerDeadOpinionAccident (C_INFO)
{
	npc = NPC_Baron;
	nr = 2;
	condition = DIA_Baron_OutroRiggerDeadOpinionAccident_Condition;
	information = DIA_Baron_OutroRiggerDeadOpinionAccident_Info;
	permanent = false;
	important = false;
	description = "Несчастный случай.";
};

func int DIA_Baron_OutroRiggerDeadOpinionAccident_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadQuestion)
		&& !MIS_Final_OutroRiggerDeathOpinionGiven();
};

func void DIA_Baron_OutroRiggerDeadOpinionAccident_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_ACCIDENT_00_15"); //Несчастный случай.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_ACCIDENT_01_10"); //Мы обязательно почтим его память. Но сейчас нам нужно торопиться.
};

instance DIA_Baron_OutroRiggerDeadWasAFriend (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroRiggerDeadWasAFriend_Condition;
	information = DIA_Baron_OutroRiggerDeadWasAFriend_Info;
	permanent = false;
	important = false;
	description = "Он был прежде всего моим другом.";
};

func int DIA_Baron_OutroRiggerDeadWasAFriend_Condition()
{
	return MIS_Final_OutroRiggerDeathOpinionGiven()
		&& !MIS_Final_OutroRiggerRelationshipGiven();
};

func void DIA_Baron_OutroRiggerDeadWasAFriend_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_FRIEND_00_15"); //Он был прежде всего моим другом.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_FRIEND_01_10"); //Мне правда жаль.
	DIA_Baron_OutroRiggerDeadChangeTheme_Info();
};

instance DIA_Baron_OutroRiggerDeadWasATeammate (C_INFO)
{
	npc = NPC_Baron;
	nr = 2;
	condition = DIA_Baron_OutroRiggerDeadWasATeammate_Condition;
	information = DIA_Baron_OutroRiggerDeadWasATeammate_Info;
	permanent = false;
	important = false;
	description = "Он был прежде всего наемником на задании.";
};

func int DIA_Baron_OutroRiggerDeadWasATeammate_Condition()
{
	return MIS_Final_OutroRiggerDeathOpinionGiven()
		&& !MIS_Final_OutroRiggerRelationshipGiven();
};

func void DIA_Baron_OutroRiggerDeadWasATeammate_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_TEAMMATE_00_15"); //Он был прежде всего наемником на задании.
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_TEAMMATE_01_15"); //Принял риски, как и я.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_TEAMMATE_02_10"); //Это так. И ему повезло меньше.
	DIA_Baron_OutroRiggerDeadChangeTheme_Info();
};

// -----------------------------------------------------------------------------
// Chain was dropped
// -----------------------------------------------------------------------------

instance DIA_Baron_OutroChainDroppedRiggerAlive (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroChainDroppedRiggerAlive_Condition;
	information = DIA_Baron_OutroChainDroppedRiggerAlive_Info;
	permanent = false;
	important = true;
};

func int DIA_Baron_OutroChainDroppedRiggerAlive_Condition()
{
	if Npc_GetDistToNpc(self, hero) > BARON_RAGE_DIALOG_DIST { return false; };

	return (Final_EggDecision == EGG_DROPPED)
		&& !Npc_IsDead(Rigger);
};

func void DIA_Baron_OutroChainDroppedRiggerAlive_Info()
{
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_ALIVE_00_10"); //Ты идиот!
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_ALIVE_01_10"); //Артефакт теперь на дне!
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_ALIVE_02_10"); //Ты уже покойник.
	AI_StopProcessInfos(self);
	AI_WaitTillEnd(hero, self);
    AI_DrawWeapon(hero);
	AI_Function(hero, MIS_Final_OutroStartBaronFightWithRigger);
};

instance DIA_Baron_OutroChainDroppedRiggerDead (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroChainDroppedRiggerDead_Condition;
	information = DIA_Baron_OutroChainDroppedRiggerDead_Info;
	permanent = false;
	important = true;
};

func int DIA_Baron_OutroChainDroppedRiggerDead_Condition()
{
	if Npc_GetDistToNpc(self, hero) > BARON_RAGE_DIALOG_DIST { return false; };

	return (Final_EggDecision == EGG_DROPPED)
		&& Npc_IsDead(Rigger);
};

func void DIA_Baron_OutroChainDroppedRiggerDead_Info()
{
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_DEAD_00_10"); //Вы оба! Идиоты!
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_DEAD_01_10"); //Артефакт теперь на дне!
	AI_Output(hero, self, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_DEAD_02_15"); //Где Канат?
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_DEAD_03_10"); //Кормит рыб! И ты сейчас отправишься за ним!
	AI_StopProcessInfos(self);
	AI_WaitTillEnd(hero, self);
    AI_DrawWeapon(hero);
	AI_Function(hero, MIS_Final_OutroStartBaronFightAlone);
};

// -----------------------------------------------------------------------------
// Hero decision
// -----------------------------------------------------------------------------

instance DIA_Baron_OutroHeroDecisionRevenge (C_INFO)
{
	npc = NPC_Baron;
	nr = 2;
	condition = DIA_Baron_OutroHeroDecisionRevenge_Condition;
	information = DIA_Baron_OutroHeroDecisionRevenge_Info;
	permanent = false;
	important = false;
	description = "Ты ответишь за смерть Каната!";
};

func int DIA_Baron_OutroHeroDecisionRevenge_Condition()
{
	return MIS_Final_OutroLoweredConclusionReady()
		&& Npc_IsDead(Rigger);
};

func void DIA_Baron_OutroHeroDecisionRevenge_Info()
{
    AI_DrawWeapon(hero);
	AI_Output(hero, self, "DIA_BARON_OUTRO_HERO_DECISION_REVENGE_00_15"); //Ты ответишь за смерть Каната!
	AI_WaitTillEnd(self, hero);
	AI_Output(self, other, "DIA_BARON_OUTRO_HERO_DECISION_REVENGE_01_10"); //Идиот! Как ты посмел поднять оружие против меня!?
	AI_StopProcessInfos(self);
	AI_WaitTillEnd(hero, self);
	AI_Function(hero, MIS_Final_OutroStartBaronFightAlone);
};

// TODO: Implement outro_hero_decision/self_interest after its dialogue is approved.

instance DIA_Baron_OutroHeroDecisionObey (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroHeroDecisionObey_Condition;
	information = DIA_Baron_OutroHeroDecisionObey_Info;
	permanent = false;
	important = false;
	description = "(ФИНАЛ) Я за лодкой.";
};

func int DIA_Baron_OutroHeroDecisionObey_Condition()
{
	return MIS_Final_OutroLoweredConclusionReady();
};

func void DIA_Baron_OutroHeroDecisionObey_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_HERO_DECISION_OBEY_00_15"); //Я за лодкой.
	AI_Output(hero, self, "DIA_BARON_OUTRO_HERO_DECISION_OBEY_01_15"); //По спокойной воде привести ее сюда - не проблема.
	AI_StopProcessInfos(self);
	AI_WaitTillEnd(hero, self);
	AI_Function(hero, MIS_Final_StartCutscene);
};

// -----------------------------------------------------------------------------
// Baron is dead: the last exchange takes place on the deck of ReefOutro.
// -----------------------------------------------------------------------------

func void MIS_Final_StageOutroDeckAfterFight()
{
    if !MIS_Final_IsDialogueFinished() { return; };
    FF_Remove(MIS_Final_StageOutroDeckAfterFight);

    Npc_ClearAIQueue(Rigger);
    Npc_ExchangeRoutine(Rigger, "outro_baron_dead");
    AI_Teleport(Rigger, MIS_Final_GetRiggerDeckWaypoint());
    AI_Teleport(hero, FINAL_OUTRO_HERO_WEATHER_WP);
    Final_OutroDeckReady = true;
};

instance DIA_Rigger_OutroAssassinationSuccessCrime (C_INFO)
{
    npc = NPC_Rigger;
    nr = 0;
    condition = DIA_Rigger_OutroAssassinationSuccessCrime_Condition;
    information = DIA_Rigger_OutroAssassinationSuccessCrime_Info;
    permanent = false;
    important = true;
};

func int DIA_Rigger_OutroAssassinationSuccessCrime_Condition()
{
    if !LoadedToReefOutro || !Final_OutroDeckReady || Final_LastCutsceneStarted { return false; };

    return (Npc_GetDistToWP(hero, FINAL_OUTRO_HERO_WEATHER_WP) <= Dist_WaypointClose)
        && (Npc_GetDistToWP(self, MIS_Final_GetRiggerDeckWaypoint()) <= Dist_WaypointClose);
};

func void DIA_Rigger_OutroAssassinationSuccessCrime_Info()
{
    DiaCAM_Disable();
    hero.wp = FINAL_OUTRO_HERO_WEATHER_WP;
    AI_AlignToWP(hero);
    AI_AlignToWP(self);
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_00_15"); //Натворили мы дел.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_01_05"); //Барона не найдут. Свидетелей нет. О миссии никто не знает.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_02_15"); //Так меня за прошлые дела в порту снова схватят.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_03_05"); //Ну, значит, в тот порт не пойдем.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_04_05"); //Да и ты натворил-то пустяк такой!
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_05_05"); //Думаешь, будут теперь по всему королевству искать? Да кому ты нужен!
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_06_05"); //Не отправят тебя в долину рудников, не боись!
    AI_StopProcessInfos(self);
    FF_ApplyOnceExt(MIS_Final_StartCutsceneAfterRiggerDialogue, 0, -1);
};

// -----------------------------------------------------------------------------
// Final cutscene
// -----------------------------------------------------------------------------

func void MIS_Final_StartCutsceneInfos()
{
	LogMessage("MIS_Final_StartCutsceneInfos");
	Ai_ProcessInfos(hero);
};

func void MIS_Final_TeleportToCutscene()
{
	LogMessage("MIS_Final_TeleportToCutscene");
	AI_Teleport(hero, "FINAL_OUTRO_01");
	// Hero AI queue cleared after teleporting so add ai task delayed
	FF_ApplyOnceExtGT(MIS_Final_StartCutsceneInfos, 100, 1);
};

func void MIS_Final_StartCutsceneCamera()
{
	LogMessage("MIS_Final_StartCutsceneCamera");
    DiaCAM_Disable();
	Wld_SendTrigger("CAM_FINAL_OUTRO");
	FF_ApplyOnceExtGT(MIS_Final_TeleportToCutscene, 100, 1);
};

func void MIS_Final_StartCutscene()
{
	LogMessage("MIS_Final_StartCutscene");
    if Final_LastCutsceneStarted { return; };
    Final_LastCutsceneStarted = true;
    MIS_Final_status = MIS_COMPLETED;
    FF_Remove(MIS_Final_MonitorBaronFight);
	DiaCAM_Disable();
	FF_ApplyOnceExtGT(MIS_Final_StartCutsceneCamera, 100, 1);
};

func void MIS_Final_StartCutsceneAfterRiggerDialogue()
{
    if !MIS_Final_IsDialogueFinished() { return; };
    FF_Remove(MIS_Final_StartCutsceneAfterRiggerDialogue);
    MIS_Final_StartCutscene();
};

func void MIS_Final_FinishCutscene()
{
	AI_StopProcessInfos(hero);
	DiaCAM_Enable();
	PlayVideo("Credits.bik");
    //ExitGame();
};

instance DIA_FinalCutscene (C_INFO)
{
    npc         = PC_Hero;
    nr          = 1;
    condition   = DIA_FinalCutscene_Condition;
    information = DIA_FinalCutscene_Info;
    permanent   = false;
	important   = true;
	description = "OUTRO";
};

func int DIA_FinalCutscene_Condition()
{
    return Final_LastCutsceneStarted;
};

func void DIA_FinalCutscene_Info()
{
    if Final_BaronKilledBeforeOutro || Final_BaronFightResolved
    {
        AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_BARON_KILLED_00_15"); //Барон мертв.
        AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_BARON_KILLED_01_15"); //Он обещал мне свободу, но все обернулось иначе.
        AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_BARON_KILLED_02_15"); //Да и стоило ли верить его обещаниям?
        if Final_RiggerDestiny != RIGGER_DESTINY_SURVIVED
        {
            if Final_RiggerDestiny == RIGGER_DESTINY_KILLED_IN_FIGHT
            {
                AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_00_15"); //Канат убит. Не пережил бой.
                if RiggerMoral_IsGreedy()
                {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_GREED_00_15"); //Его алчность привела нас к открытому конфликту.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_GREED_01_15"); //Но теперь никакое золото с корабля ему не поможет.
                } else if RiggerMoral_IsScared() {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_FEAR_00_15"); //Его страх перед артефактом оказался сильнее страха открытого конфликта.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_FEAR_01_15"); //Можно ли сказать, что артефакт и погубил его?
                };
            } else if Final_RiggerDestiny == RIGGER_DESTINY_FEEDING_FISH {
                AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_00_15"); //Канат мертв. Как сказал Барон, сорвался со скалы.
                if RiggerMoral_IsGreedy()
                {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_GREED_00_15"); //Он напал на Барона в одиночку? Зачем? Это же глупо.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_GREED_01_15"); //Или все было наоборот?
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_GREED_02_15"); //Так или иначе, теперь золото уже не имеет для него значения.
                } else if RiggerMoral_IsScared() {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_00_15"); //Он правда пытался добраться до цепи по скале? Зачем? Это же глупо.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_01_15"); //Или все было совсем не так?
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_02_15"); //Так или иначе, артефакт действительно оказался для него роковым.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_03_15"); //Самосбывающееся пророчество.
                };
            };
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_00_15"); //Что делать дальше - не вполне ясно.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_01_15"); //Я - последний, кого видели с Бароном. Ко мне будут вопросы.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_02_15"); //Может, попросить ночлега у отшельника?
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_03_15"); //А завтра, лодка есть - как-нибудь выберусь.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_04_15"); //Но это уже совсем другая история...
        } else {
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_00_15"); //Что делать дальше - вопрос открытый.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_01_05"); //Что делать дальше - завтра решим! Темнеет.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_02_05"); //Смотри, уже закат. Либо возвращаемся в лагерь сейчас, либо будем спать на корабле!
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_03_15"); //И ведь правда. То, что будет дальше - это уже совсем другая история...
        };
    } else {
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_MISSION_COMPLETED_00_10"); //Моя миссия была успешна.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_MISSION_COMPLETED_01_10"); //Артефакт снова под контролем, хоть за это и пришлось заплатить немалую цену.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_MISSION_COMPLETED_02_10"); //Корабль. Экипаж.
        if Final_RiggerDestiny != RIGGER_DESTINY_SURVIVED
        {
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_RIGGERS_DEATH_00_10"); //Не все оказались сильны духом. И не все пережили этот день.
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_RIGGERS_DEATH_01_10"); //Артефакт опасен, и события этого вечера еще раз об этом напомнили.
        } else {
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_TEAM_ALIVE_00_10"); //Хоть команда и собиралась в спешке, в нее попали лишь достойные люди.
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_TEAM_ALIVE_01_10"); //Артефакт опасен, но им удалось остаться в здравом рассудке.
        };
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_00_10"); //Стоило осторожнее отнестись к силе артефакта.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_01_10"); //Доставить его в столицу будет непросто с потерей корабля.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_02_10"); //Но это необходимо.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_03_10"); //Король сделал ставку на магию. В чистой силе орки нас превосходят.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_04_10"); //Вся магическая руда, добываемая в королевстве - должна быть доставлена в столицу.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_05_10"); //Любые артефакты, в которых маги видят силу - тоже.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_06_10"); //Мы одержим победу. Не завтра, не через неделю, но одержим!
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_07_10"); //Но это уже совсем другая история...
    };
    AI_Function(hero, MIS_Final_FinishCutscene);
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_FinalOutro()
{
	MIS_Debug_SetKnowsInfo(DIA_FinalCutscene, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_OutroAssassinationSuccessCrime, false);
	Final_OutroDeckReady = false;
	FF_Remove(MIS_Final_StageOutroDeckAfterFight);
	FF_Remove(MIS_Final_StartCutsceneAfterRiggerDialogue);
	FF_Remove(MIS_Final_MonitorBaronFight);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroRiggerDeadFear, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroRiggerDeadGreed, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroRiggerDeadNoQuestions, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroRiggerDeadQuestion, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroRiggerDeadOpinionGuilty, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroRiggerDeadOpinionAccident, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroRiggerDeadWasAFriend, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroRiggerDeadWasATeammate, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroChainLoweredIntro, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroChainDroppedRiggerAlive, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroChainDroppedRiggerDead, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroHeroDecisionRevenge, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_OutroHeroDecisionObey, false);
};

func void MIS_Debug_Clear_Final()
{
	RiggerSelectiveDamage_Deactivate();
	MIS_Final_status = MIS_INACTIVE;
	Final_EggDecision = EGG_STILL_HANGING;
	Final_GrottoTrialogueStarted = false;
	Final_GrottoTrialogueFinished = false;
	Final_BaronKilledBeforeOutro = false;
    Final_BaronFightResolved = false;
    Final_LastCutsceneStarted = false;
	Final_WeatherCalmDownCutsceneStarted = false;
    Final_ShipChainWinch_Repaired = false;
    Final_RiggerDestiny = RIGGER_DESTINY_SURVIVED;
    ShipChainWinch_ChoiceActive = false;
    FF_Remove(MIS_Final_StartWinchScene);
    MIS_Debug_SetKnowsInfo(DIA_CHAIN_Lower, false);
    MIS_Debug_SetKnowsInfo(DIA_CHAIN_Drop, false);
    RiggerMoral_FinalConfrontation = false;
    Final_AssassinationPasswordUsed = false;
    MIS_Debug_SetKnowsInfo(DIA_Rigger_AssassinationSayPassword, false);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_AssassinationBaronDead, false);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_AssassinationSuccessNeutralDrop, false);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_AssassinationSuccessNeutralLower, false);
	MIS_Debug_Clear_FinalOutro();
	MIS_Debug_SetKnowsInfo(DIA_Rigger_Egg, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionBreak, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionTransport, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionStormCause, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggLetsUseWinch, false);
};

func void MIS_Debug_Enter_Final_Grotto()
{
	MIS_Debug_PrepareActors();
	MIS_Debug_Clear_Final();
	Kapitel = 3;
	MIS_Cargo_status = MIS_COMPLETED;
	MIS_Final_status = MIS_ACTIVE;
	Final_EggDecision = EGG_STILL_HANGING;
	RiggerMoral_ShowCurrent();
	Npc_ExchangeRoutine(Baron, "ship_grotto");
	Npc_ExchangeRoutine(Rigger, "ship_grotto");
	SetWorldTimeFrozen(TIME_CH2_END_H, TIME_CH2_END_M);
	CreateInvItems(hero, ItMi_Alchemy_Moleratlubric_01, 1);
	AI_Teleport(hero, "SHIP_GROTTO_HERO");
	AI_Teleport(Baron, "SHIP_GROTTO_BARON");
	AI_Teleport(Rigger, "SHIP_GROTTO_RIGGER");
	Final_GrottoTrialogueStarted = false;
	Final_GrottoTrialogueFinished = false;
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteHermit, true);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_GreedNecklaceFound, true);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_GreedRingFound, true);
};

func void MIS_Debug_Final_Winch_ClearHarpies()
{
	B_KillNpc(Harpie_Ship_10);
	B_KillNpc(Harpie_Ship_9);
	B_KillNpc(Harpie_Ship_8);
};

func void MIS_Debug_Enter_Final_Winch()
{
	MIS_Debug_PrepareActors();
	MIS_Debug_Clear_Final();

	Kapitel = 3;
	MIS_Cargo_status = MIS_COMPLETED;
	MIS_Final_status = MIS_ACTIVE;
	Final_EggDecision = EGG_STILL_HANGING;

	Npc_ExchangeRoutine(Baron, "ship_grotto");
	Npc_ExchangeRoutine(Rigger, "ship_grotto");

	Final_GrottoTrialogueStarted = true;
	Final_GrottoTrialogueFinished = true;
	RiggerMoral_FinalizeConfrontation();

	SetWorldTimeFrozen(TIME_CH2_END_H, TIME_CH2_END_M);

	CreateInvItems(hero, ItMi_Alchemy_Moleratlubric_01, 1);
	MIS_Final_SetChainWinchRepaired();

	AI_Teleport(hero, "SHIP_WINCH_HERO_CLOSE");
	AI_Teleport(Baron, "SHIP_GROTTO_BARON");
	AI_Teleport(Rigger, "SHIP_GROTTO_RIGGER");

	MIS_Debug_Final_Winch_ClearHarpies();

	MIS_Debug_SetKnowsInfo(DIA_Rigger_Egg, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionBreak, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionTransport, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionStormCause, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggLetsUseWinch, true);

    MIS_Final_InitBaronFight();
};

func void MIS_Debug_Finish_Final()
{
	MIS_Final_status = MIS_COMPLETED;
	Final_GrottoTrialogueStarted = true;
	Final_GrottoTrialogueFinished = true;
};

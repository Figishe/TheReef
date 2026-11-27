const string FINAL_OUTRO_HERO_WEATHER_WP = "SHIP_WINCH_HERO_OBSERVE_WEATHER";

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

    if Final_RiggerDestiny == RIGGER_DESTINY_KILLED_IN_FIGHT {
        message = ConcatStrings(message, ", Rigger killed in fight");
	} else if Final_RiggerDestiny == RIGGER_DESTINY_FEEDING_FISH {
		message = ConcatStrings(message, ", Rigger is feeding fish");
    } else {
        message = ConcatStrings(message, ", Rigger survived");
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

func void MIS_Final_FinishWeatherCalmDownCutscene() 
{
	Final_WeatherCalmDownCutsceneActive = false;
};

func void DIA_Hero_ObserveWeather_Info()
{
	AI_PlayAni(hero, "R_SCRATCHHEAD");
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_COMMENT_00_15"); //Море успокоилось. Сложно поверить, что это сработало.
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_COMMENT_01_15"); //Совпадение?
	AI_PlayAni(hero, "R_SCRATCHLSHOULDER");

	if Final_BaronKilledBeforeOutro {
		if Final_RiggerDestiny != RIGGER_DESTINY_SURVIVED {
			// this branch is probably unreachable
			AI_Function(hero, MIS_Final_FinishWeatherCalmDownCutscene);
			AI_Function(hero, MIS_Final_StartCutscene);
			return;
		};
	} else {
		if Final_EggDecision == EGG_LOWERED {
			DIA_Hero_ObserveWeatherBaronPlan_Info();
		} else if Final_EggDecision == EGG_DROPPED {
			DIA_Hero_ObserveWeatherBaronRage_Info();
		};
	}; 

	AI_Function(hero, MIS_Final_FinishWeatherCalmDownCutscene); // after all nested AI calls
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
	Final_WeatherCalmDownCutsceneActive = true;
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
	Wld_InsertNpc(NPC_Rigger, "SHIP_GROTTO_RIGGER");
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
	if Final_BaronKilledBeforeOutro {
		LogMessage("Baron was killed before outro: he is feeding fish now");
        MIS_Final_Outro_SpawnAliveRigger();
	} else {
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

func void MIS_Final_SetupOutroChainPosition()
{
	if Final_EggDecision == EGG_LOWERED
	{
		Wld_SendTrigger("CHAIN_LOWER");
		Wld_SendTrigger("CHAIN_START_SHOW");
		Wld_SendTrigger("CHAIN_MIDDLE_SHOW");
	}
	else if Final_EggDecision == EGG_DROPPED
	{
		Wld_SendTrigger("CHAIN_DROP");
		Wld_SendTrigger("CHAIN_START_HIDE");
		Wld_SendTrigger("CHAIN_MIDDLE_HIDE");
	};
};

const int MOVER_STATE_CLOSED = 2;

func void MIS_Final_RestoreOutroRatlines()
{
    var int moverPtr; moverPtr = MEM_SearchVobByName("MOVER_RATLINES");
    if !moverPtr { return; };

    // ReefOutro has its own mover. Old saves can still have it closed.
    var zCMover mover; mover = MEM_PtrToInst(moverPtr);
    if mover.moverState == MOVER_STATE_CLOSED
    {
        LogMessage("MIS_Final_RestoreOutroRatlines: raising the ladder");
        Wld_SendTrigger("MOVER_RATLINES");
    };
};

func void MIS_Final_InitOutro()
{
    MIS_Final_PrintDebugStatus();
    MIS_Final_RestoreOutroRatlines();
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
		MIS_Final_StartWeatherCalmDownCutscene();
    };
};

func void MIS_Final_StartupOutro()
{
	// one time per story
	MIS_Final_SpawnOutroCharacters();
	MIS_Final_SetupOutroChainPosition();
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
    if !LoadedToReefOutro { return false; };
	if Final_LastCutsceneStarted { return false; };
	if Final_WeatherCalmDownCutsceneActive { return false; };
    return true;
};

func void DIA_Rigger_OutroAssassinationSuccessCrime_Info()
{
    DiaCAM_Disable();

	if Final_EggDecision == EGG_LOWERED {
		AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_LOWERED_00_15"); //Теперь можно подогнать лодку к артефакту.
		AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_LOWERED_01_05"); //Откреплять его с цепи - та еще морока будет!
		AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_LOWERED_02_15"); //Как бы лодку не потопить...
	} else if Final_EggDecision == EGG_DROPPED {
		AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_DROPPED_00_15"); //Артефакт теперь на дне.
		AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_DROPPED_01_05"); //Да и хрен с ним! Одной заботой меньше.
	};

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

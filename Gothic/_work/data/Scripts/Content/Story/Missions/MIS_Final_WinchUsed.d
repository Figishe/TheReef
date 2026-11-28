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
	hero.name = "Ja"; // restore original name same as in PC_Hero; was modified by MIS_Final_PrepareSpeakerForWinchScene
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
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_BARON_PLAN_00_15"); //Dobra, pogadam z reszt¹ na dole. Tutaj skoñczy³em.
};

func void DIA_Hero_ObserveWeatherBaronRage_Info()
{
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_BARON_RAGE_00_15"); //No, wœciek³ siê!
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_BARON_RAGE_01_15"); //Teraz ju¿ go nie przegadam. Trzeba bêdzie walczyæ.
};

func void MIS_Final_FinishWeatherCalmDownCutscene() 
{
	Final_WeatherCalmDownCutsceneActive = false;
};

func void DIA_Hero_ObserveWeather_Info()
{
	AI_PlayAni(hero, "R_SCRATCHHEAD");
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_COMMENT_00_15"); //Morze siê uspokoi³o. Trudno uwierzyæ, ¿e to zadzia³a³o.
	AI_Output(hero, null, "DIA_HERO_OBSERVE_WEATHER_COMMENT_01_15"); //Przypadek?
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
		MIS_Final_StartWeatherCalmDownCutscene();
    };
};

func void MIS_Final_StartupOutro()
{
	// one time per story
	Wld_SendTrigger("MOVER_RATLINES");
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
	AI_Output(self, other, "DIA_RIGGER_OUTRO_CHAIN_LOWERED_RIGGER_ALIVE_00_05"); //I co teraz? Po prostu odstawimy go z powrotem?

	TRIA_Next(Baron);
	TRIA_Barrier();
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_OUTRO_CHAIN_LOWERED_RIGGER_ALIVE_01_10"); //Tak. A potem ka¿dy pójdzie w swoj¹ stronê.
	AI_TurnToNpc(self, hero);

	TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_OUTRO_CHAIN_LOWERED_RIGGER_ALIVE_02_05"); //Œwietnie. No, Bosmanie, teraz przyda nam siê ³ódŸ!
	AI_StopLookAt(self);
};

func void DIA_Baron_OutroChainLoweredIntro_Info()
{
	if !Npc_IsDead(Rigger)
	{
		TRIA_Invite(Rigger);
		TRIA_Start();
	};

	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_LOWERED_INTRO_00_10"); //Œwietna robota. Artefakt jest na wysokoœci lustra wody.
	AI_Output(hero, self, "DIA_BARON_OUTRO_CHAIN_LOWERED_INTRO_01_15"); //Morze naprawdê siê uspokoi³o.
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_LOWERED_INTRO_02_10"); //Teraz zosta³o niewiele. PodprowadŸ tu ³ódŸ, przepniemy artefakt.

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
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_FEAR_00_10"); //Spad³ na ska³y. Próbowa³ sam odczepiæ artefakt od ³añcucha.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_FEAR_01_10"); //Nie wiem, co mu strzeli³o do g³owy. Próbowa³em go powstrzymaæ.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_FEAR_02_10"); //Chyba oszala³ ze strachu. Krzycza³, ¿e trzeba sp³aciæ d³ug wobec morza.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_FEAR_03_10"); //le chwyci³ siê wystêpu skalnego i spad³.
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
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_GREED_00_10"); //Spad³ na ska³y. Wspina³ siê po skale prosto do artefaktu.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_GREED_01_10"); //Próbowa³ nam przeszkodziæ i zagarn¹æ artefakt dla siebie!
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_GREED_02_10"); //Chciwoœæ odebra³a mu rozum.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_GREED_03_10"); //Próbowa³em go powstrzymaæ, ale mnie og³uszy³!
};

instance DIA_Baron_OutroRiggerDeadNoQuestions (C_INFO)
{
	npc = NPC_Baron;
	nr = 2;
	condition = DIA_Baron_OutroRiggerDeadNoQuestions_Condition;
	information = DIA_Baron_OutroRiggerDeadNoQuestions_Info;
	permanent = false;
	important = false;
	description = "(Milcz)";
};

func int DIA_Baron_OutroRiggerDeadNoQuestions_Condition()
{
	return MIS_Final_OutroRiggerDeathExplained()
		&& !Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadQuestion);
};

func void DIA_Baron_OutroRiggerDeadChangeTheme_Info()
{
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_CHANGE_THEME_00_10"); //Tak czy inaczej...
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
	description = "Wêze³ nie ¿yje?";
};

func int DIA_Baron_OutroRiggerDeadQuestion_Condition()
{
	return MIS_Final_OutroRiggerDeathExplained()
		&& !Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadNoQuestions);
};

func void DIA_Baron_OutroRiggerDeadQuestion_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_QUESTION_00_15"); //Wêze³ nie ¿yje?
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_QUESTION_01_10"); //Nie ¿yje. le chwyci³ siê wystêpu skalnego i spad³.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_QUESTION_02_10"); //Tak czy inaczej, zrobi³ swoje i mo¿emy wróciæ po linach.
};

instance DIA_Baron_OutroRiggerDeadOpinionGuilty (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroRiggerDeadOpinionGuilty_Condition;
	information = DIA_Baron_OutroRiggerDeadOpinionGuilty_Info;
	permanent = false;
	important = false;
	description = "Zrobi³ swoje i przesta³ byæ potrzebny?";
};

func int DIA_Baron_OutroRiggerDeadOpinionGuilty_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadQuestion)
		&& !MIS_Final_OutroRiggerDeathOpinionGiven();
};

func void DIA_Baron_OutroRiggerDeadOpinionGuilty_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_GUILTY_00_15"); //Zrobi³ swoje i przesta³ byæ potrzebny?
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_GUILTY_01_10"); //Oskar¿asz mnie?
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_GUILTY_02_10"); //Myœlisz, ¿e zepchn¹³em go na ska³y?
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_GUILTY_03_10"); //S³ysza³eœ w ogóle, co wygadywa³? Oszala³!
};

instance DIA_Baron_OutroRiggerDeadOpinionAccident (C_INFO)
{
	npc = NPC_Baron;
	nr = 2;
	condition = DIA_Baron_OutroRiggerDeadOpinionAccident_Condition;
	information = DIA_Baron_OutroRiggerDeadOpinionAccident_Info;
	permanent = false;
	important = false;
	description = "Nieszczêœliwy wypadek.";
};

func int DIA_Baron_OutroRiggerDeadOpinionAccident_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadQuestion)
		&& !MIS_Final_OutroRiggerDeathOpinionGiven();
};

func void DIA_Baron_OutroRiggerDeadOpinionAccident_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_ACCIDENT_00_15"); //Nieszczêœliwy wypadek.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_OPINION_ACCIDENT_01_10"); //Uczcimy jego pamiêæ. Ale teraz musimy siê spieszyæ.
};

instance DIA_Baron_OutroRiggerDeadWasAFriend (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_OutroRiggerDeadWasAFriend_Condition;
	information = DIA_Baron_OutroRiggerDeadWasAFriend_Info;
	permanent = false;
	important = false;
	description = "Przede wszystkim by³ moim przyjacielem.";
};

func int DIA_Baron_OutroRiggerDeadWasAFriend_Condition()
{
	return MIS_Final_OutroRiggerDeathOpinionGiven()
		&& !MIS_Final_OutroRiggerRelationshipGiven();
};

func void DIA_Baron_OutroRiggerDeadWasAFriend_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_FRIEND_00_15"); //Przede wszystkim by³ moim przyjacielem.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_FRIEND_01_10"); //Naprawdê mi przykro.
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
	description = "Przede wszystkim by³ najemnikiem na s³u¿bie.";
};

func int DIA_Baron_OutroRiggerDeadWasATeammate_Condition()
{
	return MIS_Final_OutroRiggerDeathOpinionGiven()
		&& !MIS_Final_OutroRiggerRelationshipGiven();
};

func void DIA_Baron_OutroRiggerDeadWasATeammate_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_TEAMMATE_00_15"); //Przede wszystkim by³ najemnikiem na s³u¿bie.
	AI_Output(hero, self, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_TEAMMATE_01_15"); //Podj¹³ ryzyko, tak jak ja.
	AI_Output(self, other, "DIA_BARON_OUTRO_RIGGER_DEAD_WAS_A_TEAMMATE_02_10"); //To prawda. Mia³ mniej szczêœcia.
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
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_ALIVE_00_10"); //Ty idioto!
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_ALIVE_01_10"); //Artefakt jest teraz na dnie!
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_ALIVE_02_10"); //Ju¿ po tobie.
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
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_DEAD_00_10"); //Obaj jesteœcie idiotami!
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_DEAD_01_10"); //Artefakt jest teraz na dnie!
	AI_Output(hero, self, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_DEAD_02_15"); //Gdzie jest Wêze³?
	AI_Output(self, other, "DIA_BARON_OUTRO_CHAIN_DROPPED_RIGGER_DEAD_03_10"); //Karmi ryby! Zaraz do niego do³¹czysz!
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
	description = "Odpowiesz za œmieræ Wêz³a!";
};

func int DIA_Baron_OutroHeroDecisionRevenge_Condition()
{
	return MIS_Final_OutroLoweredConclusionReady()
		&& Npc_IsDead(Rigger);
};

func void DIA_Baron_OutroHeroDecisionRevenge_Info()
{
    AI_DrawWeapon(hero);
	AI_Output(hero, self, "DIA_BARON_OUTRO_HERO_DECISION_REVENGE_00_15"); //Odpowiesz za œmieræ Wêz³a!
	AI_WaitTillEnd(self, hero);
	AI_Output(self, other, "DIA_BARON_OUTRO_HERO_DECISION_REVENGE_01_10"); //Idioto! Jak œmiesz podnosiæ na mnie broñ?!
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
	description = "(FINA£) Idê po ³ódŸ.";
};

func int DIA_Baron_OutroHeroDecisionObey_Condition()
{
	return MIS_Final_OutroLoweredConclusionReady();
};

func void DIA_Baron_OutroHeroDecisionObey_Info()
{
	AI_Output(hero, self, "DIA_BARON_OUTRO_HERO_DECISION_OBEY_00_15"); //Idê po ³ódŸ.
	AI_Output(hero, self, "DIA_BARON_OUTRO_HERO_DECISION_OBEY_01_15"); //Na spokojnej wodzie bez trudu j¹ tu sprowadzê.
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
	if !(Npc_IsDead(Baron) || Final_BaronKilledBeforeOutro) { return false; };
	if Final_LastCutsceneStarted { return false; };
	if Final_WeatherCalmDownCutsceneActive { return false; };
    return true;
};

func void DIA_Rigger_OutroAssassinationSuccessCrime_Info()
{
    DiaCAM_Disable();

	if Final_EggDecision == EGG_LOWERED {
		AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_LOWERED_00_15"); //Teraz mo¿na podprowadziæ ³ódŸ do artefaktu.
		AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_LOWERED_01_05"); //Zdjêcie go z ³añcucha to bêdzie niez³a mordêga!
		AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_LOWERED_02_15"); //Obyœmy tylko nie zatopili ³odzi...
	} else if Final_EggDecision == EGG_DROPPED {
		AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_DROPPED_00_15"); //Artefakt jest teraz na dnie.
		AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_COMMENT_EGG_DROPPED_01_05"); //A niech go diabli! Jeden k³opot mniej.
	};

    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_00_15"); //Aleœmy narobili.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_01_05"); //Barona nie znajd¹. Œwiadków nie ma. O misji nikt nie wie.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_02_15"); //A mnie znowu z³api¹ w porcie za to, co tam wczeœniej zrobi³em.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_03_05"); //To do tego portu nie pop³yniemy.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_04_05"); //Zreszt¹ to, co zrobi³eœ, to drobiazg!
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_05_05"); //Myœlisz, ¿e bêd¹ ciê szukaæ po ca³ym królestwie? A komu na tobie zale¿y?
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_06_05"); //Nie poœl¹ ciê do Górniczej Doliny, g³owa do góry!
    AI_StopProcessInfos(self);
    FF_ApplyOnceExt(MIS_Final_StartCutsceneAfterRiggerDialogue, 0, -1);
};

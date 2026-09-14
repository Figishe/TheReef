func void MIS_Final_TransitionToOutro()
{
	Final_BaronKilledBeforeOutro = Npc_IsDead(Baron);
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

    if Npc_IsDead(Rigger) {
        message = ConcatStrings(message, ", Rigger dead");
    } else {
        message = ConcatStrings(message, ", Rigger alive");
    };

    LogOnscreen(message);
};

func void MIS_Final_InitOutro()
{
	// every game load
    MIS_Final_PrintDebugStatus();
	// TODO: Resume the outro cinematic or Baron fight after loading a save.
};

func void MIS_Final_StartupOutro()
{
	// one time per story
	if Final_EggDecision == EGG_LOWERED
	{
		Wld_SendTrigger("CHAIN_LOWER");
	}
	else if Final_EggDecision == EGG_DROPPED
	{
		Wld_SendTrigger("CHAIN_DROP");
	};

	if Final_BaronKilledBeforeOutro
	{
		Wld_InsertNpc(NPC_Rigger, "SHIP_GROTTO_RIGGER");
		Rigger = Hlp_GetNpc(NPC_Rigger);
		// TODO: Implement the Rigger-only outro for both egg decisions.
		// Baron is feeding fish now.
	}
	else
	{
		Wld_InsertNpc(NPC_Baron, "SHIP_GROTTO_BARON");
		Baron = Hlp_GetNpc(NPC_Baron);
        Baron.flags = Baron.flags - (Baron.flags & NPC_FLAG_IMMORTAL);

		if RiggerMoral_IsGreedy() || RiggerMoral_IsScared()
		{
			Wld_InsertNpc(NPC_Rigger, "SHIP_GROTTO_RIGGER_DEAD");
			Rigger = Hlp_GetNpc(NPC_Rigger);
			Npc_ExchangeRoutine(Rigger, "ship_grotto_dead");
			AI_Teleport(Rigger, "SHIP_GROTTO_RIGGER_DEAD");
			B_KillNpc(Rigger);

			if RiggerMoral_IsGreedy()
			{
                // reflects Baron's version that Rigger hit him
				Baron.attribute[ATR_HITPOINTS] =
					(Baron.attribute[ATR_HITPOINTS_MAX] * 75) / 100;
			};
		}
		else
		{
			Wld_InsertNpc(NPC_Rigger, "SHIP_GROTTO_RIGGER");
			Rigger = Hlp_GetNpc(NPC_Rigger);
		};
	};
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

func void MIS_Final_OutroMonitorBaronDefeated()
{
	if !Npc_IsDead(Baron) { return; };

    LogOnscreen("Outro: Baron is dead");
	FF_Remove(MIS_Final_OutroMonitorBaronDefeated);
    AI_Wait(hero, 1);
	AI_Output(hero, null, "DIA_HERO_OUTRO_BARON_DEFEATED_00_15"); //Вот и все.
    AI_Wait(hero, 1);
    AI_Function(hero, MIS_Final_EndGameCutscene);
    
};

func void MIS_Final_OutroBaronAttacksHero()
{
    hero.guild = GIL_ORG;
	Npc_SetPermAttitude(Baron, ATT_HOSTILE);
	Npc_SetTarget(Baron, hero);
	AI_StartState(Baron, ZS_Attack, 0, "");
	FF_ApplyOnceExt(MIS_Final_OutroMonitorBaronDefeated, 250, -1);
};

func void MIS_Final_OutroStartBaronFightWithRigger()
{
    LogOnscreen("Outro: fight 2 vs 1");
    Rigger.guild = GIL_ORG;
    Npc_PercDisable(Rigger, PERC_ASSESSPLAYER);
    Npc_ClearAIQueue(Rigger);
	Npc_SetTarget(Rigger, Baron);
    AI_StartState(Rigger, ZS_Attack, 0, "");
    MIS_Final_OutroBaronAttacksHero();
};

func void MIS_Final_OutroStartBaronFightAlone()
{
    LogOnscreen("Outro: fight 1 vs 1");
    MIS_Final_OutroBaronAttacksHero();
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
	AI_TurnToNpc(Rigger, self);
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_OUTRO_CHAIN_LOWERED_RIGGER_ALIVE_00_05"); //И что теперь? Просто доставляем его назад?

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_LookAtNpc(self, Rigger);
	AI_Output(self, other, "DIA_RIGGER_OUTRO_CHAIN_LOWERED_RIGGER_ALIVE_01_10"); //Да. И там мы расходимся.
    AI_StopLookAt(self);

	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_LookAtNpc(self, hero);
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
		TRIA_Next(Baron);
		TRIA_Wait();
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
	if Npc_GetDistToNpc(self, hero) > PERC_DIST_DIALOG { return false; };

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
	if Npc_GetDistToNpc(self, hero) > PERC_DIST_DIALOG { return false; };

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
	AI_Output(self, other, "DIA_BARON_OUTRO_HERO_DECISION_REVENGE_01_10"); //Идиот! Как ты посмел поднять оружие против меня?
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
	AI_Function(hero, MIS_Final_EndGameCutscene);
};

// -----------------------------------------------------------------------------
// Final cutscene
// -----------------------------------------------------------------------------

var int Final_CutsceneStarted;

func void MIS_Final_ProcessCutsceneInfos()
{
	var C_NPC proxy; proxy = Hlp_GetNpc(Final_StorytellerProxy);
	if !Hlp_IsValidNpc(proxy) { return; };
	if Npc_GetDistToNpc(proxy, hero) > PERC_DIST_DIALOG { return; };

	FF_Remove(MIS_Final_ProcessCutsceneInfos);
	Ai_ProcessInfos(proxy);
};

func void MIS_Final_InsertCutsceneProxy()
{
	Wld_InsertNpc(Final_StorytellerProxy, "FINAL_OUTRO_01");
	FF_ApplyExtGT(MIS_Final_ProcessCutsceneInfos, 100, -1);
};

func void MIS_Final_TeleportToCutscene()
{
	AI_Teleport(hero, "FINAL_OUTRO_01");
	FF_ApplyOnceExtGT(MIS_Final_InsertCutsceneProxy, 100, 1);
};

func void MIS_Final_StartCutsceneCamera()
{
	Wld_SendTrigger("CAM_FINAL_OUTRO");
	FF_ApplyOnceExtGT(MIS_Final_TeleportToCutscene, 100, 1);
};

func void MIS_Final_EndGameCutscene()
{
	DiaCAM_Disable();
	Final_CutsceneStarted = true;
	FF_ApplyOnceExtGT(MIS_Final_StartCutsceneCamera, 100, 1);
    //PlayVideo("Credits.bik");
    //ExitGame();
};

func void MIS_Final_FinishCutscene()
{
	var C_NPC proxy; proxy = Hlp_GetNpc(Final_StorytellerProxy);
	AI_StopProcessInfos(proxy);
	DiaCAM_Enable();
};

instance Final_StorytellerProxy (Npc_Default)
{	
	name =							"Рассказчик";
	npctype =						npctype_Main;
	guild =							GIL_NONE;      
	level =							1000;
	voice =							7;
	id =							107;
	
	Mdl_SetVisual		(self,"HUMANS.MDS");
	Mdl_ApplyOverlayMds	(self,"Humans_Tired.mds");

	Mdl_SetModelScale		(self, 0.01, 0.6, 0.01);
	
	self.aivar[AIV_IMPORTANT] = TRUE;
	self.aivar[AIV_INVINCIBLE] = TRUE;
	
	fight_tactic	=	FAI_HUMAN_COWARD;                           
	senses = SENSE_SEE|SENSE_HEAR|SENSE_SMELL;
	daily_routine = Rtn_start_107;
};

func void Rtn_start_107 ()
{
	TA_Min	(self,23,00,06,00,ZS_DialogueProxy,"FINAL_OUTRO_01");
	TA_Min	(self,23,00,06,00,ZS_DialogueProxy,"FINAL_OUTRO_01");
};

instance DIA_FinalCutscene (C_INFO)
{
    npc         = Final_StorytellerProxy;
    nr          = 1;
    condition   = DIA_FinalCutscene_Condition;
    information = DIA_FinalCutscene_Info;
    permanent   = false;
	important   = true;
	description = "OUTRO";
};

func int DIA_FinalCutscene_Condition()
{
    return Final_CutsceneStarted;
};

func void DIA_FinalCutscene_Info()
{
	TRIA_Start();

	AI_Output(other, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?

	AI_Output(self, other, "DIA_BARON_CRIMINAL_08_15"); //Дайте мне все объяснить! Я не преступник!
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_00_15"); //Дальше морем не пройти - самоубийство.
	AI_Output(self, other, "DIA_BARON_CRIMINAL_08_15"); //Дайте мне все объяснить! Я не преступник!
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_00_15"); //Дальше морем не пройти - самоубийство.
	AI_Output(self, other, "DIA_BARON_CRIMINAL_08_15"); //Дайте мне все объяснить! Я не преступник!
	AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_00_15"); //Дальше морем не пройти - самоубийство.

	AI_Output(other, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	AI_Output(other, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	
	TRIA_Finish();
	AI_Function(hero, MIS_Final_FinishCutscene);
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_FinalOutro()
{
	FF_Remove(MIS_Final_OutroMonitorBaronDefeated);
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
	MIS_Final_status = MIS_INACTIVE;
	Final_EggDecision = EGG_STILL_HANGING;
	Final_GrottoTrialogueStarted = false;
	Final_GrottoTrialogueFinished = false;
	Final_BaronKilledBeforeOutro = false;
	MIS_Debug_Clear_FinalOutro();
	MIS_Debug_SetKnowsInfo(DIA_Rigger_Egg, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionNature, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionShape, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionBreak, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionPower, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggCallbackSecrecy, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_EggCallbackSailorLetter, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionTransport, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionStormKnown, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionStormUnknown, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggLetsUseWinch, false);
};

func void MIS_Debug_Enter_Final_Grotto(var int greedScore, var int fearScore)
{
	MIS_Debug_PrepareActors();
	MIS_Debug_Clear_Final();
	Kapitel = 3;
	MIS_Cargo_status = MIS_COMPLETED;
	MIS_Final_status = MIS_ACTIVE;
	Final_EggDecision = EGG_STILL_HANGING;
	RiggerMoral_GreedScore = greedScore;
	RiggerMoral_FearScore = fearScore;
	DisplayRiggerMoral(RiggerMoral_GetPercent());
	Npc_ExchangeRoutine(Baron, "ship_grotto");
	Npc_ExchangeRoutine(Rigger, "ship_grotto");
	SetWorldTimeFrozen(19, 00);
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

func void MIS_Debug_Enter_Final_Winch()
{
	MIS_Debug_PrepareActors();
	MIS_Debug_Clear_Final();
	Kapitel = 3;
	MIS_Cargo_status = MIS_COMPLETED;
	MIS_Final_status = MIS_ACTIVE;
	Final_EggDecision = EGG_STILL_HANGING;
	DisplayRiggerMoral(RiggerMoral_GetPercent());
	Npc_ExchangeRoutine(Baron, "ship_grotto");
	Npc_ExchangeRoutine(Rigger, "ship_grotto");
	Final_GrottoTrialogueStarted = true;
	Final_GrottoTrialogueFinished = true;
	SetWorldTimeFrozen(19, 00);
	CreateInvItems(hero, ItMi_Alchemy_Moleratlubric_01, 1);
	AI_Teleport(hero, "SHIP_WINCH_HERO");
	AI_Teleport(Baron, "SHIP_GROTTO_BARON");
	AI_Teleport(Rigger, "SHIP_GROTTO_RIGGER");
	MIS_Debug_SetKnowsInfo(DIA_Rigger_Egg, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionNature, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionShape, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionBreak, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionPower, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggCallbackSecrecy, true);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_EggCallbackSailorLetter, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionTransport, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionStormKnown, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggQuestionStormUnknown, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_EggLetsUseWinch, true);
};

func void MIS_Debug_Finish_Final()
{
	MIS_Final_status = MIS_COMPLETED;
	Final_GrottoTrialogueStarted = true;
	Final_GrottoTrialogueFinished = true;
};

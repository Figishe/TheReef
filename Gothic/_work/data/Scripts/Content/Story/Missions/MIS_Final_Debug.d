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

// -----------------------------------------------------------------------------
// Mission state
// -----------------------------------------------------------------------------

const int RIVALS_LEGEND_NONE = 0;
const int RIVALS_LEGEND_TRUTH = 1;
const int RIVALS_LEGEND_LOOTING = 2;
const int RIVALS_LEGEND_NAIVE = 3;
const int RIVALS_LEGEND_SURVIVORS = 4;
const int RIVALS_LEGEND_ALONE = 5;

const int RIVALS_RESULT_NONE = 0;
const int RIVALS_RESULT_EARLY_DEFEAT = 1;
const int RIVALS_RESULT_CAMP_DEFEAT = 2;
const int RIVALS_RESULT_RETREATED = 3;
const int RIVALS_RESULT_BARON_CROSSBOW = 4;

var int RivalsLegend;
var int RivalsConflict;
var int RivalsFightActive;
var int RivalsMovedToSpy;
var int RivalsNegotiationPrepared;
var int RivalsResult;


// -----------------------------------------------------------------------------
// Routines and shared helpers
// -----------------------------------------------------------------------------

func void Rtn_rivals_spy_105()
{
	TA_Stand(00,00, 23,00, "VAGRANT_SPY_01");
	TA_Stand(23,00, 24,00, "VAGRANT_SPY_01");
};

func void Rtn_rivals_spy_106()
{
	TA_Stand(00,00, 23,00, "VAGRANT_SPY_02");
	TA_Stand(23,00, 24,00, "VAGRANT_SPY_02");
};

func void Rtn_rivals_camp_105()
{
	TA_Stand(00,00, 23,00, "CAMP_HARPIE_01");
	TA_Stand(23,00, 24,00, "CAMP_HARPIE_01");
};

func void Rtn_rivals_camp_106()
{
	TA_Stand(00,00, 23,00, "CAMP_HARPIE_03");
	TA_Stand(23,00, 24,00, "CAMP_HARPIE_03");
};

func void Rtn_rivals_retired_105()
{
	TA_Stand(00,00, 23,00, "VAGRANT_01");
	TA_Stand(23,00, 24,00, "VAGRANT_01");
};

func void Rtn_rivals_retired_106()
{
	TA_Stand(00,00, 23,00, "VAGRANT_02");
	TA_Stand(23,00, 24,00, "VAGRANT_02");
};

func int MIS_Rivals_BaronHasCrossbow()
{
	return Npc_HasItems(Baron, ItRw_Crossbow_Baron) > 0;
};

func int MIS_Rivals_Met()
{
	return Npc_KnowsInfo(hero, DIA_Vagrant1_RivalsFirstMeet)
		|| Npc_KnowsInfo(hero, DIA_Vagrant1_RivalsSpyFirstMeet)
		|| Npc_KnowsInfo(hero, DIA_Vagrant1_RivalsSpySecondMeet)
		|| RivalsNegotiationPrepared
		|| Npc_KnowsInfo(hero, DIA_Baron_RivalsNegotiate)
		|| (RivalsResult != RIVALS_RESULT_NONE);
};

func int MIS_Rivals_SpyMet()
{
	return Npc_KnowsInfo(hero, DIA_Vagrant1_RivalsSpyFirstMeet)
		|| Npc_KnowsInfo(hero, DIA_Vagrant1_RivalsSpySecondMeet);
};

func int MIS_Rivals_NegotiationStarted()
{
	return Npc_KnowsInfo(hero, DIA_Baron_RivalsNegotiate);
};

func int MIS_Rivals_BaronWarned()
{
	return Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyPeaceful)
		|| Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyAggressive);
};

func int MIS_Rivals_BothAlive()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	return !Npc_IsDead(Vagrant1) && !Npc_IsDead(Vagrant2);
};

func int MIS_Rivals_BothDead()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	return Npc_IsDead(Vagrant1) && Npc_IsDead(Vagrant2);
};

func void MIS_Rivals_SetPermanentHostile()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	RivalsConflict = true;

	if !Npc_IsDead(Vagrant1)
	{
		Npc_SetPermAttitude(Vagrant1, ATT_HOSTILE);
	};

	if !Npc_IsDead(Vagrant2)
	{
		Npc_SetPermAttitude(Vagrant2, ATT_HOSTILE);
	};
};

func void MIS_Rivals_SetTemporaryNeutral()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	if !Npc_IsDead(Vagrant1)
	{
		Npc_SetTempAttitude(Vagrant1, ATT_NEUTRAL);
	};

	if !Npc_IsDead(Vagrant2)
	{
		Npc_SetTempAttitude(Vagrant2, ATT_NEUTRAL);
	};
};

func void MIS_Rivals_RetireCurrentNpc()
{
	self.senses_range = 0;
	Npc_ExchangeRoutine(self, "rivals_retired");
};

func void MIS_Rivals_SendAway(var C_NPC slf, var string waypoint)
{
	Npc_ClearAIQueue(slf);
	Npc_SetTempAttitude(slf, ATT_NEUTRAL);
	AI_SetWalkmode(slf, NPC_RUN);
	AI_GotoWP(slf, waypoint);
	AI_Function(slf, MIS_Rivals_RetireCurrentNpc);
};

func void MIS_Rivals_ResolveEarlyDefeat()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	MIS_Rivals_SetPermanentHostile();
	RivalsResult = RIVALS_RESULT_EARLY_DEFEAT;
	RivalsFightActive = false;

	if !Npc_IsDead(Vagrant1)
	{
		MIS_Rivals_SendAway(Vagrant1, "VAGRANT_01");
	};

	if !Npc_IsDead(Vagrant2)
	{
		MIS_Rivals_SendAway(Vagrant2, "VAGRANT_02");
	};
};

func void MIS_Rivals_Monitor()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	if (RivalsResult != RIVALS_RESULT_NONE)
	{
		FF_Remove(MIS_Rivals_Monitor);
		return;
	};

	if !RivalsConflict
	{
		if Npc_IsDead(Vagrant1)
		|| Npc_IsDead(Vagrant2)
		|| (Npc_GetTempAttitude(Vagrant1, hero) == ATT_HOSTILE)
		|| (Npc_GetTempAttitude(Vagrant2, hero) == ATT_HOSTILE)
		{
			MIS_Rivals_SetPermanentHostile();
			RivalsFightActive = true;
		};
	};

	if RivalsConflict && !RivalsFightActive
	{
		if Npc_IsInState(Vagrant1, ZS_Attack)
		|| Npc_IsInState(Vagrant2, ZS_Attack)
		{
			RivalsFightActive = true;
		};
	};

	if !RivalsFightActive
	{
		return;
	};

	if MIS_Rivals_NegotiationStarted()
	{
		if Npc_IsDead(Vagrant1) && Npc_IsDead(Vagrant2)
		{
			RivalsResult = RIVALS_RESULT_CAMP_DEFEAT;
			RivalsFightActive = false;
		};
		return;
	};

	if Npc_IsDead(Vagrant1) || Npc_IsDead(Vagrant2)
	{
		MIS_Rivals_ResolveEarlyDefeat();
		return;
	};

	if !Npc_IsInState(Vagrant1, ZS_Attack)
	&& !Npc_IsInState(Vagrant2, ZS_Attack)
	&& (Npc_GetDistToNpc(Vagrant1, hero) > HAI_DIST_ABORT_RANGED)
	&& (Npc_GetDistToNpc(Vagrant2, hero) > HAI_DIST_ABORT_RANGED)
	{
		RivalsFightActive = false;
	};
};

func void MIS_Rivals_StartMonitor()
{
	FF_ApplyOnceExt(MIS_Rivals_Monitor, 250, -1);
};

func void MIS_Rivals_StartInitialFight()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	MIS_Rivals_SetPermanentHostile();
	RivalsFightActive = true;
	MIS_Rivals_StartMonitor();

	Npc_SetTarget(Vagrant1, hero);
	Npc_SetTarget(Vagrant2, hero);
	AI_StartState(Vagrant1, ZS_Attack, 0, "");
	AI_StartState(Vagrant2, ZS_Attack, 0, "");
};

func void MIS_Rivals_StartCampFight()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	MIS_Rivals_SetPermanentHostile();
	RivalsFightActive = true;
	RivalsNegotiationPrepared = false;
	MIS_Rivals_StartMonitor();

	Npc_SetTarget(Vagrant1, Baron);
	Npc_SetTarget(Vagrant2, hero);
	Npc_SetTarget(Baron, Vagrant1);

	AI_StartState(Vagrant1, ZS_Attack, 0, "");
	AI_StartState(Vagrant2, ZS_Attack, 0, "");
	AI_StartState(Baron, ZS_Attack, 0, "");
};


// -----------------------------------------------------------------------------
// First meeting on the cape
// -----------------------------------------------------------------------------

instance DIA_Vagrant1_RivalsFirstMeet (C_INFO)
{
	npc = NPC_VagrantLeader;
	nr = 1;
	condition = DIA_Vagrant1_RivalsFirstMeet_Condition;
	information = DIA_Vagrant1_RivalsFirstMeet_Info;
	permanent = false;
	important = true;
};

func int DIA_Vagrant1_RivalsFirstMeet_Condition()
{
	if MIS_Rivals_Met() || RivalsMovedToSpy
	{
		return false;
	};

	return (MIS_Detour_status == MIS_ACTIVE) || (MIS_Ascent_status == MIS_ACTIVE);
};

func void DIA_Vagrant1_RivalsFirstMeet_AddChoices()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "Я не с корабля. Но как раз вот хочу добраться до него.", DIA_Vagrant1_RivalsHeroLegendReach);
	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "Я не с корабля. Так, случайно здесь оказался.", DIA_Vagrant1_RivalsHeroLegendNaive);
	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "Да, мне удалось уцелеть при крушении.", DIA_Vagrant1_RivalsHeroLegendSurvived);
};

func void DIA_Vagrant1_RivalsFirstMeet_Info()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	MIS_Rivals_StartMonitor();

	TRIA_Invite(Vagrant2);
	TRIA_Start();

	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_00_07"); //Постой-ка! Вот это да, а я думал тут никого и нет.
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_FIRST_MEET_01_15"); //Честно говоря, я тоже так думал.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_02_07"); //А мы...

	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_03_12"); //А мы охотимся тут! Места тут дикие, зверья много непуганного.

	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_04_07"); //Мы-то когда сюда двинули - видим, корабль на скале!
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_05_07"); //А ты, что ли, выживший с корабля?

	DIA_Vagrant1_RivalsFirstMeet_AddChoices();
};

func void DIA_Vagrant1_RivalsHeroLegendReach()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_REACH_00_15"); //Я не с корабля. Но как раз вот хочу добраться до него.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_REACH_01_07"); //До корабля? Думаешь разграбить его, так?

	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "Мы тут с миссией. Нам нужно попасть на корабль и вернуть с него важный груз.", DIA_Vagrant1_RivalsHeroLegendTruth);
	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "На корабле нетронутый груз. Почему бы и нет.", DIA_Vagrant1_RivalsHeroLegendLooting);
};

func void DIA_Vagrant1_RivalsHeroLegendTruth()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_TRUTH;

	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_00_15"); //Мы тут с миссией. Нам нужно попасть на корабль и вернуть с него важный груз.
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_01_12"); //Мы?
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_02_07"); //С миссией, говоришь? И что за груз такой?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_03_15"); //Да я и сам не знаю деталей, если честно.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_04_07"); //Ну ты даешь!
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_05_07"); //Ладно, не хочешь рассказывать - не надо.
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_06_12"); //Хватит болтать. Нужно идти на зверя.

	TRIA_Next(Vagrant1);
	TRIA_Finish();
};

func void DIA_Vagrant1_RivalsHeroLegendLooting()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_LOOTING;

	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_00_15"); //На корабле нетронутый груз. Почему бы и нет.
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_01_12"); //И как же ты доберешься до него? Он же на скалах.
	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_02_15"); //С нами канатчик. Он уж проложит путь.
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_03_07"); //Так ты не один?
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_04_12"); //Вы мародеры? У груза ведь есть владелец.
	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_05_15"); //Владелец уже на дне морском кормит рыб.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_06_12"); //Ну ты даешь!

	TRIA_Next(Vagrant1);
	TRIA_Finish();
};

func void DIA_Vagrant1_RivalsAttackHeroInCamp()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_00_07"); //Вот так, значит?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_01_07"); //Ну что?
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_02_12"); //Пора кончать с этим.

	TRIA_Next(Vagrant1);
	TRIA_Finish();
	AI_Function(hero, MIS_Rivals_StartInitialFight);
};

func void DIA_Vagrant1_RivalsHeroLegendNaive()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_NAIVE;
	RivalsConflict = true;

	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_00_15"); //Я не с корабля. Так, случайно здесь оказался.
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_01_12"); //Случайно? Здесь?
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_02_07"); //Сюда случайно не забредают.
	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_03_15"); //Значит, мне особенно повезло.
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_04_12"); //Это как посмотреть.

	DIA_Vagrant1_RivalsAttackHeroInCamp();
};

func void DIA_Vagrant1_RivalsHeroLegendSurvived()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_00_15"); //Да, мне удалось уцелеть при крушении.
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_01_07"); //И ни царапины! Вот это удача!
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_02_12"); //А что случилось-то с кораблем?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_03_15"); //Так вон шторм какой был! Нас и забросило на рифы.
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_04_07"); //И сколько ваших еще выжило?

	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "Выживших много. Повезло, что корабль не развалился прямо в воде.", DIA_Vagrant1_RivalsHeroLegendWreckMoreSurvivors);
	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "А выжил я один. Повезло мне.", DIA_Vagrant1_RivalsHeroLegendWreckOnlySurvivor);
};

func void DIA_Vagrant1_RivalsHeroLegendWreckMoreSurvivors()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_SURVIVORS;

	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_00_15"); //Выживших много. Повезло, что корабль не развалился прямо в воде.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_01_07"); //И где же остальные?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_02_15"); //Остались в лагере. Я пошел вперед осмотреться.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_03_12"); //Помощь нужна?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_04_15"); //Мы сами справимся. Все не так плохо.

	TRIA_Finish();
};

func void DIA_Vagrant1_RivalsHeroLegendWreckOnlySurvivor()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_ALONE;
	RivalsConflict = true;

	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_00_15"); //А выжил я один. Повезло мне.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_01_07"); //Один-одинешенек?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_02_15"); //Как видишь.
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_03_12"); //Да ты само везение!
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_04_07"); //И никто не знает, что ты здесь?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_05_15"); //А тебе какая разница?

	DIA_Vagrant1_RivalsAttackHeroInCamp();
};


// -----------------------------------------------------------------------------
// Optional comments for Hermit, Baron, and Rigger
// -----------------------------------------------------------------------------

instance DIA_Hermit_RivalsHermitComment (C_INFO)
{
	npc = NPC_Hermit;
	nr = 1;
	condition = DIA_Hermit_RivalsHermitComment_Condition;
	information = DIA_Hermit_RivalsHermitComment_Info;
	permanent = false;
	important = false;
	description = "Недалеко на мысу встали охотники.";
};

func int DIA_Hermit_RivalsHermitComment_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Vagrant1_RivalsFirstMeet)
		&& !RivalsConflict;
};

func void DIA_Hermit_RivalsHermitComment_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_00_15"); //Недалеко на мысу встали охотники.
	AI_Output(self, other, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_01_04"); //Охотников тут не бывает.
	AI_Output(hero, self, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_02_15"); //Говорят, пришли, потому что местность дикая и зверья много.
	AI_Output(self, other, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_03_04"); //Люди всякое говорят. А ты слушай больше!
	AI_Output(self, other, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_04_04"); //Как знал - сбегутся на корабль этот. Как знал ведь!
};

func int DIA_Rivals_Hidden_Condition()
{
	return false;
};

instance DIA_Baron_RivalsNotifyPeaceful (C_INFO)
{
	npc = NPC_Baron;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Baron_RivalsNotifyPeaceful_Info;
	permanent = false;
};

instance DIA_Baron_RivalsNotifySpy (C_INFO)
{
	npc = NPC_Baron;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Baron_RivalsNotifySpy_Info;
	permanent = false;
};

instance DIA_Baron_RivalsNotifyAggressiveDefeated (C_INFO)
{
	npc = NPC_Baron;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Baron_RivalsNotifyAggressiveDefeated_Info;
	permanent = false;
};

instance DIA_Baron_RivalsNotifyAggressive (C_INFO)
{
	npc = NPC_Baron;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Baron_RivalsNotifyAggressive_Info;
	permanent = false;
};

func int MIS_Rivals_HasBaronComment()
{
	if MIS_Rivals_NegotiationStarted()
	{
		return false;
	};

	if !Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyPeaceful)
	&& !Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyAggressive)
	&& MIS_Rivals_Met()
	{
		return true;
	};

	if Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyAggressive)
	&& !Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyAggressiveDefeated)
	&& (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT)
	{
		return true;
	};

	if !Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifySpy)
	&& MIS_Rivals_SpyMet()
	&& MIS_Rivals_BaronWarned()
	&& !RivalsConflict
	{
		return true;
	};

	return false;
};

instance DIA_Baron_RivalsComments (C_INFO)
{
	npc = NPC_Baron;
	nr = 10;
	condition = DIA_Baron_RivalsComments_Condition;
	information = DIA_Baron_RivalsComments_Info;
	permanent = true;
	important = false;
	description = "Насчёт бродяг...";
};

func int DIA_Baron_RivalsComments_Condition()
{
	return MIS_Rivals_HasBaronComment();
};

func void DIA_Baron_RivalsComments_AddChoices()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);

	if !Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyPeaceful)
	&& !Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyAggressive)
	{
		if RivalsConflict
		{
			Info_AddChoice(DIA_Baron_RivalsComments, "Я встретил двух бродяг на мысу.", DIA_Baron_RivalsNotifyAggressive_Info);
		}
		else
		{
			Info_AddChoice(DIA_Baron_RivalsComments, "Я встретил двух охотников.", DIA_Baron_RivalsNotifyPeaceful_Info);
		};
	};

	if Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyAggressive)
	&& !Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifyAggressiveDefeated)
	&& (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT)
	{
		Info_AddChoice(DIA_Baron_RivalsComments, "Они нас не побеспокоят. Я позаботился об этом.", DIA_Baron_RivalsNotifyAggressiveDefeated_Info);
	};

	if !Npc_KnowsInfo(hero, DIA_Baron_RivalsNotifySpy)
	&& MIS_Rivals_SpyMet()
	&& MIS_Rivals_BaronWarned()
	&& !RivalsConflict
	{
		Info_AddChoice(DIA_Baron_RivalsComments, "Охотники наблюдают за нами.", DIA_Baron_RivalsNotifySpy_Info);
	};

	Info_AddChoice(DIA_Baron_RivalsComments, DIALOG_BACK, DIA_Baron_RivalsComments_Back);
};

func void DIA_Baron_RivalsComments_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_COMMENT_MORE_00_15"); //Насчет бродяг...
	DIA_Baron_RivalsComments_AddChoices();
};

func void DIA_Baron_RivalsComments_Back()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_StopProcessInfos(self);
};

func void DIA_Baron_RivalsNotifyPeaceful_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNotifyPeaceful, true);
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_00_15"); //Я встретил двух охотников.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_01_10"); //Охотников? Откуда здесь охотники?
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_02_15"); //Не знаю, с запада пришли?
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_03_10"); //Нам тут лишние глаза не нужны. Оставь их в покое.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_04_10"); //Если попробуют сунуться к кораблю - придется объяснить им, что их тут не ждут.

	DIA_Baron_RivalsComments_AddChoices();
};

func void DIA_Baron_RivalsNotifySpy_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNotifySpy, true);
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_00_15"); //Охотники наблюдают за нами.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_01_10"); //Какого хрена им нужно?
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_02_15"); //Говорят, идут по следу глорха.
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_03_15"); //Но между делом и посматривают, как Канат лезет.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_04_10"); //Ничего хорошего для нас. Как минимум - лишние глаза. А может и сами они мародеры.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_05_10"); //Я вот больше во второе верю. Будь начеку.

	DIA_Baron_RivalsComments_AddChoices();
};

func void DIA_Baron_RivalsNotifyAggressiveDefeated_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNotifyAggressiveDefeated, true);
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_00_15"); //Они нас не побеспокоят. Я позаботился об этом.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_01_10"); //Ты? В одиночку одолел двоих?
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_02_15"); //Это было непросто, но тут уж либо они, либо я.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_03_10"); //Надеюсь, ты не морочишь мне голову выдумками.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_04_10"); //Но если все и правда так - это вызывает уважение.

	DIA_Baron_RivalsComments_AddChoices();
};

func void DIA_Baron_RivalsNotifyAggressive_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNotifyAggressive, true);
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_00_15"); //Я встретил двух бродяг на мысу.
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_01_15"); //Они пытались вызнать о корабле, а потом напали на меня.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_02_10"); //Кто бы мог подумать? Мародеры уже здесь.

	if (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT)
	{
		AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_00_15"); //Они нас не побеспокоят. Я позаботился об этом.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_01_10"); //Ты? В одиночку одолел двоих?
		AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_02_15"); //Это было непросто, но тут уж либо они, либо я.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_03_10"); //Надеюсь, ты не морочишь мне голову выдумками.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_04_10"); //Но если все и правда так - это вызывает уважение.
		MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNotifyAggressiveDefeated, true);
	}
	else
	{
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_00_10"); //И ты сбежал?
		AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_01_15"); //Их было двое.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_02_10"); //Надеюсь, ты теперь понимаешь, что разгуливать тут одному не стоит.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_03_10"); //А если они сунутся ближе - придется их встретить с оружием наготове.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_04_10"); //Дорога просматривается хорошо. Тут они не проскочат незаметно.
	};

	DIA_Baron_RivalsComments_AddChoices();
};

instance DIA_Rigger_RivalsNotifyPeaceful (C_INFO)
{
	npc = NPC_Rigger;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Rigger_RivalsNotifyPeaceful_Info;
	permanent = false;
};

instance DIA_Rigger_RivalsNotifyAggressiveDefeated (C_INFO)
{
	npc = NPC_Rigger;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Rigger_RivalsNotifyAggressiveDefeated_Info;
	permanent = false;
};

instance DIA_Rigger_RivalsNotifyAggressive (C_INFO)
{
	npc = NPC_Rigger;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Rigger_RivalsNotifyAggressive_Info;
	permanent = false;
};

instance DIA_Rigger_RivalsCommentSurvivors (C_INFO)
{
	npc = NPC_Rigger;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Rigger_RivalsCommentSurvivors_Info;
	permanent = false;
};

instance DIA_Rigger_RivalsCommentTruth (C_INFO)
{
	npc = NPC_Rigger;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Rigger_RivalsCommentTruth_Info;
	permanent = false;
};

instance DIA_Rigger_RivalsCommentBaron (C_INFO)
{
	npc = NPC_Rigger;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Rigger_RivalsCommentBaron_Info;
	permanent = false;
};

instance DIA_Rigger_RivalsCrossbowComment (C_INFO)
{
	npc = NPC_Rigger;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Rigger_RivalsCrossbowComment_Info;
	permanent = false;
};

instance DIA_Rigger_RivalsKilledCampComment (C_INFO)
{
	npc = NPC_Rigger;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Rigger_RivalsKilledCampComment_Info;
	permanent = false;
};

instance DIA_Rigger_RivalsRetiredComment (C_INFO)
{
	npc = NPC_Rigger;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Rigger_RivalsRetiredComment_Info;
	permanent = false;
};

func int MIS_Rivals_HasRiggerComment()
{
	if !MIS_Rivals_NegotiationStarted()
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsNotifyPeaceful)
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsNotifyAggressive)
	&& MIS_Rivals_Met()
	{
		return true;
	};

	if Npc_KnowsInfo(hero, DIA_Rigger_RivalsNotifyAggressive)
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsNotifyAggressiveDefeated)
	&& (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT)
	{
		return true;
	};

	if !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCommentSurvivors)
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCommentTruth)
	&& ((RivalsLegend == RIVALS_LEGEND_SURVIVORS)
	 || (RivalsLegend == RIVALS_LEGEND_TRUTH)
	 || (RivalsLegend == RIVALS_LEGEND_LOOTING))
	{
		return true;
	};

	if !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCommentBaron)
	&& MIS_Rivals_BaronWarned()
	&& !RivalsConflict
	&& !MIS_Rivals_NegotiationStarted()
	{
		return true;
	};

	if !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCrossbowComment)
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsKilledCampComment)
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsRetiredComment)
	&& ((RivalsResult == RIVALS_RESULT_CAMP_DEFEAT)
	 || (RivalsResult == RIVALS_RESULT_RETREATED)
	 || (RivalsResult == RIVALS_RESULT_BARON_CROSSBOW))
	{
		return true;
	};

	return false;
};

instance DIA_Rigger_RivalsCommentMore (C_INFO)
{
	npc = NPC_Rigger;
	nr = 10;
	condition = DIA_Rigger_RivalsCommentMore_Condition;
	information = DIA_Rigger_RivalsCommentMore_Info;
	permanent = true;
	important = false;
	description = "Насчёт бродяг...";
};

func int DIA_Rigger_RivalsCommentMore_Condition()
{
	return MIS_Rivals_HasRiggerComment();
};

func void DIA_Rigger_RivalsCommentMore_AddChoices()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);

	if !MIS_Rivals_NegotiationStarted()
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsNotifyPeaceful)
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsNotifyAggressive)
	{
		if RivalsConflict
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Я встретил двух бродяг на мысу.", DIA_Rigger_RivalsNotifyAggressive_Info);
		}
		else
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Я встретил двух охотников на мысу.", DIA_Rigger_RivalsNotifyPeaceful_Info);
		};
	};

	if Npc_KnowsInfo(hero, DIA_Rigger_RivalsNotifyAggressive)
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsNotifyAggressiveDefeated)
	&& (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT)
	{
		Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Они больше нас не потревожат.", DIA_Rigger_RivalsNotifyAggressiveDefeated_Info);
	};

	if !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCommentSurvivors)
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCommentTruth)
	&& (RivalsLegend == RIVALS_LEGEND_SURVIVORS)
	{
		Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Я прикинулся выжившим с корабля.", DIA_Rigger_RivalsCommentSurvivors_Info);
	};

	if !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCommentSurvivors)
	&& !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCommentTruth)
	&& ((RivalsLegend == RIVALS_LEGEND_TRUTH) || (RivalsLegend == RIVALS_LEGEND_LOOTING))
	{
		Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Спрашивали, сколько людей со мной.", DIA_Rigger_RivalsCommentTruth_Info);
	};

	if !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCommentBaron)
	&& MIS_Rivals_BaronWarned()
	&& !RivalsConflict
	&& !MIS_Rivals_NegotiationStarted()
	{
		Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Барон велел оставить их в покое.", DIA_Rigger_RivalsCommentBaron_Info);
	};

	if !Npc_KnowsInfo(hero, DIA_Rigger_RivalsCrossbowComment)
	&& (RivalsResult == RIVALS_RESULT_BARON_CROSSBOW)
	{
		Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Барон застрелил их.", DIA_Rigger_RivalsCrossbowComment_Info);
	};

	if !Npc_KnowsInfo(hero, DIA_Rigger_RivalsKilledCampComment)
	&& (RivalsResult == RIVALS_RESULT_CAMP_DEFEAT)
	{
		Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Мы прикончили их.", DIA_Rigger_RivalsKilledCampComment_Info);
	};

	if !Npc_KnowsInfo(hero, DIA_Rigger_RivalsRetiredComment)
	&& (RivalsResult == RIVALS_RESULT_RETREATED)
	{
		Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Они предпочли убраться подальше.", DIA_Rigger_RivalsRetiredComment_Info);
	};

	Info_AddChoice(DIA_Rigger_RivalsCommentMore, DIALOG_BACK, DIA_Rigger_RivalsCommentMore_Back);
};

func void DIA_Rigger_RivalsCommentMore_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_COMMENT_MORE_00_15"); //Насчет бродяг...
	DIA_Rigger_RivalsCommentMore_AddChoices();
};

func void DIA_Rigger_RivalsCommentMore_Back()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_StopProcessInfos(self);
};

func void DIA_Rigger_RivalsNotifyPeaceful_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsNotifyPeaceful, true);
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_00_15"); //Я встретил двух охотников на мысу.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_01_05"); //И на кого они охотятся? На корабельные сундуки?
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_02_15"); //Думаешь, они тоже на корабль пришли лезть?
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_03_05"); //А ты сам подумай, что дороже - пара волчьих шкур или золото из трюма?

	DIA_Rigger_RivalsCommentMore_AddChoices();
};

func void DIA_Rigger_RivalsNotifyAggressiveDefeated_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsNotifyAggressiveDefeated, true);
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_00_15"); //Они больше нас не потревожат.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_01_05"); //Ты что, убил их?
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_02_05"); //Ладно, не хочу знать.

	DIA_Rigger_RivalsCommentMore_AddChoices();
};

func void DIA_Rigger_RivalsNotifyAggressive_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsNotifyAggressive, true);
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_00_15"); //Я встретил двух бродяг на мысу.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_01_15"); //Хотели разузнать больше о крушении, а потом напали на меня!
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_02_05"); //Ясно! Тоже пришли за добычей с корабля.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_03_05"); //И что? Ты сбежал?

	if (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT)
	{
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_04_15"); //Почему сбежал? Не сбежал.
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_00_15"); //Они больше нас не потревожат.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_01_05"); //Ты что, убил их?
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_02_05"); //Ладно, не хочу знать.
		MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsNotifyAggressiveDefeated, true);
	}
	else
	{
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_00_15"); //Их было двое. А ты бы не сбежал?
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_01_05"); //Сбежал бы тоже.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_02_05"); //Но вот что теперь с этим делать? Ходить да оглядываться?
		AI_PlayAni(self, "R_SCRATCHHEAD");
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_03_05"); //Я знаю, что теперь! У нас же барон любит командовать.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_04_05"); //Вот пусть он теперь и решает этот вопрос.
	};

	DIA_Rigger_RivalsCommentMore_AddChoices();
};

func void DIA_Rigger_RivalsCommentSurvivors_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsCommentSurvivors, true);
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_00_15"); //Я прикинулся выжившим с корабля.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_01_15"); //Поверили. Спрашивали, сколько людей выжило.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_02_05"); //Значит, прикидывают, сколько голов стоит между ними и кораблем.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_03_15"); //Я сказал, что выживших много.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_04_05"); //Разумно. Может, побоятся соваться ближе.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_05_05"); //Еще тут их не хватало.

	DIA_Rigger_RivalsCommentMore_AddChoices();
};

func void DIA_Rigger_RivalsCommentTruth_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsCommentTruth, true);
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_00_15"); //Спрашивали, сколько людей со мной.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_01_05"); //Значит, прикидывают, сколько голов стоит между ними и кораблем.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_02_15"); //Я сказал, что я не один.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_03_05"); //Может, это немного поумерит их пыл.

	DIA_Rigger_RivalsCommentMore_AddChoices();
};

func void DIA_Rigger_RivalsCommentBaron_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsCommentBaron, true);
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_BARON_00_15"); //Барон велел оставить их в покое.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_BARON_01_05"); //Не хочет наживать еще одну проблему. Его можно понять.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_BARON_02_15"); //А ты что думаешь?

	if HarpiesAttackedCamp
	{
		AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_OPINION_GO_FIRST_00_05"); //Думаю, становится жарковато. Теперь еще ходить да оглядываться.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_OPINION_GO_FIRST_01_05"); //То гарпии, то эти, "охотники". Что дальше?
	}
	else
	{
		AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_OPINION_BARON_GUARDS_00_05"); //Не знаю. Барон там сидит в лагере и ничего полезного не делает.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_OPINION_BARON_GUARDS_01_05"); //Вот пусть он лучше арбалет держит наготове!
	};

	DIA_Rigger_RivalsCommentMore_AddChoices();
};

func void DIA_Rigger_RivalsCrossbowComment_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsCrossbowComment, true);
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_CROSSBOW_COMMENT_00_15"); //Барон застрелил их.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_CROSSBOW_COMMENT_01_05"); //Вот же жуть. Не знаю, кого мне больше стоило опасаться.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_CROSSBOW_COMMENT_02_05"); //Двух незнакомцев или одного "хорошего знакомого" с арбалетом.

	DIA_Rigger_RivalsCommentMore_AddChoices();
};

func void DIA_Rigger_RivalsKilledCampComment_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsKilledCampComment, true);
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_00_15"); //Мы прикончили их.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_01_15"); //Они решили прийти к нам в лагерь и требовать свою долю.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_02_15"); //Переговоры прошли... весьма эмоционально.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_03_05"); //Честно скажу, не думал, что в этой глуши хоть кто-то будет кроме нас.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_04_05"); //День еще не закончился, а тут уже два трупа. Жуть.

	DIA_Rigger_RivalsCommentMore_AddChoices();
};

func void DIA_Rigger_RivalsRetiredComment_Info()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsRetiredComment, true);
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_00_15"); //Они предпочли убраться подальше.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_01_15"); //Сначала пришли в лагерь, чтобы требовать свою долю. Только потом осознали, что перевес сил не в их пользу.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_02_15"); //Барон вынудил их сложить оружие и убраться подальше.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_03_05"); //Да уж. Но хотя бы без кровопролития.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_04_05"); //Надеюсь, они не устроят нам засаду на пути назад.

	DIA_Rigger_RivalsCommentMore_AddChoices();
};


// -----------------------------------------------------------------------------
// Spy position and ambush
// -----------------------------------------------------------------------------

func void MIS_Rivals_MoveToSpy()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	if RivalsMovedToSpy || (RivalsResult != RIVALS_RESULT_NONE)
	{
		return;
	};

	if Npc_IsDead(Vagrant1) || Npc_IsDead(Vagrant2)
	{
		MIS_Rivals_ResolveEarlyDefeat();
		return;
	};

	RivalsMovedToSpy = true;
	MIS_Rivals_StartMonitor();

	Npc_ExchangeRoutine(Vagrant1, "rivals_spy");
	Npc_ExchangeRoutine(Vagrant2, "rivals_spy");
	AI_Teleport(Vagrant1, "VAGRANT_SPY_01");
	AI_Teleport(Vagrant2, "VAGRANT_SPY_02");
};

instance DIA_Vagrant1_RivalsSpyFirstMeet (C_INFO)
{
	npc = NPC_VagrantLeader;
	nr = 1;
	condition = DIA_Vagrant1_RivalsSpyFirstMeet_Condition;
	information = DIA_Vagrant1_RivalsSpyFirstMeet_Info;
	permanent = false;
	important = true;
};

func int DIA_Vagrant1_RivalsSpyFirstMeet_Condition()
{
	return RivalsMovedToSpy
		&& !Npc_KnowsInfo(hero, DIA_Vagrant1_RivalsFirstMeet)
		&& !RivalsConflict
		&& (RivalsResult == RIVALS_RESULT_NONE);
};

func void DIA_Vagrant1_RivalsSpyFirstMeet_Info()
{
	MIS_Rivals_StartMonitor();

	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_00_07"); //Ты что тут делаешь?
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_01_15"); //Я бы спросил то же самое.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_02_07"); //Мы тут охотимся.
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_03_15"); //Так далеко?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_04_07"); //Места тут хорошие, зверья много. Трофеи хорошо брать.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_05_07"); //А ты, видно, из мародеров. На корабль лезете?

	Info_ClearChoices(DIA_Vagrant1_RivalsSpyFirstMeet);
	Info_AddChoice(DIA_Vagrant1_RivalsSpyFirstMeet, "Да, лезем.", DIA_Vagrant1_RivalsSpyFirstMeetHonest);
	Info_AddChoice(DIA_Vagrant1_RivalsSpyFirstMeet, "Не твоё дело.", DIA_Vagrant1_RivalsSpyFirstMeetBrave);
};

func void DIA_Vagrant1_RivalsSpyLegendSnappers()
{
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_LEGEND_SNAPPERS_00_07"); //Шел бы ты мимо. Спугнешь нам всю дичь.
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_LEGEND_SNAPPERS_01_15"); //А на кого вы тут охотитесь?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_LEGEND_SNAPPERS_02_07"); //На глорхов. Я бы на твоем месте держался подальше.
};

func void DIA_Vagrant1_RivalsSpyFirstMeetHonest()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_00_15"); //Да, лезем.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_01_07"); //Вот так, значит, наживаетесь на чужой трагедии?
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_02_15"); //Тебе ли судить?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_03_07"); //Да мне и правда плевать.
	DIA_Vagrant1_RivalsSpyLegendSnappers();
};

func void DIA_Vagrant1_RivalsSpyFirstMeetBrave()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_00_15"); //Не твое дело.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_01_07"); //Как грубо! Тебе язык подкоротить?

	Info_AddChoice(DIA_Vagrant1_RivalsSpyFirstMeet, "Попробуй, если смелый.", DIA_Vagrant1_RivalsSpyFirstMeetBraveFight);
	Info_AddChoice(DIA_Vagrant1_RivalsSpyFirstMeet, "Не надо.", DIA_Vagrant1_RivalsSpyFirstMeetBraveIgnore);
};

func void DIA_Vagrant1_RivalsSpyFirstMeetBraveFight()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_FIGHT_00_15"); //Попробуй, если смелый.
	RivalsConflict = true;
	AI_EquipBestMeleeWeapon(hero);
	AI_DrawWeapon(hero);
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Rivals_StartInitialFight);
};

func void DIA_Vagrant1_RivalsSpyFirstMeetBraveIgnore()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_00_15"); //Не надо.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_01_07"); //Чего тогда быкуешь? Я же сам вижу, что вы на корабль лезете.
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_02_15"); //И?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_03_07"); //И ничего.
	DIA_Vagrant1_RivalsSpyLegendSnappers();
};

instance DIA_Vagrant1_RivalsSpySecondMeet (C_INFO)
{
	npc = NPC_VagrantLeader;
	nr = 1;
	condition = DIA_Vagrant1_RivalsSpySecondMeet_Condition;
	information = DIA_Vagrant1_RivalsSpySecondMeet_Info;
	permanent = false;
	important = true;
};

func int DIA_Vagrant1_RivalsSpySecondMeet_Condition()
{
	return RivalsMovedToSpy
		&& Npc_KnowsInfo(hero, DIA_Vagrant1_RivalsFirstMeet)
		&& !RivalsConflict
		&& (RivalsResult == RIVALS_RESULT_NONE);
};

func void DIA_Vagrant1_RivalsSpySecondMeet_Info()
{
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_2ND_MEET_00_07"); //Снова ты? Чего высматриваешь?
	DIA_Vagrant1_RivalsSpyLegendSnappers();
};

instance DIA_Vagrant2_RivalsSpyWatchAscent (C_INFO)
{
	npc = NPC_VagrantArcher;
	nr = 1;
	condition = DIA_Vagrant2_RivalsSpyWatchAscent_Condition;
	information = DIA_Vagrant2_RivalsSpyWatchAscent_Info;
	permanent = false;
	important = false;
	description = "Что видно?";
};

func int DIA_Vagrant2_RivalsSpyWatchAscent_Condition()
{
	return RivalsMovedToSpy
		&& MIS_Rivals_SpyMet()
		&& !RivalsConflict
		&& (RivalsResult == RIVALS_RESULT_NONE);
};

func void DIA_Vagrant2_RivalsSpyWatchAscent_Info()
{
	AI_Output(hero, self, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_00_15"); //Что видно?
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_01_12"); //Видно, как один умник лезет к кораблю по веревкам.

	if (RivalsLegend == RIVALS_LEGEND_SURVIVORS)
	{
		AI_Output(self, other, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_02_12"); //Выходит, ты никакой не выживший с корабля.
		AI_Output(self, other, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_03_12"); //А корабль вы задумали разграбить.
	}
	else if ((RivalsLegend == RIVALS_LEGEND_TRUTH)
	      || (RivalsLegend == RIVALS_LEGEND_LOOTING))
	{
		AI_Output(self, other, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_04_12"); //Выходит, вы неплохо подготовились.
	};

};


// -----------------------------------------------------------------------------
// Final negotiations at the camp
// -----------------------------------------------------------------------------

func void MIS_Rivals_BaronKillsLeader()
{
	B_KillNpc(NPC_VagrantLeader);
};

func void MIS_Rivals_BaronKillsArcher()
{
	B_KillNpc(NPC_VagrantArcher);
};

func void MIS_Rivals_PrepareNegotiation()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	if RivalsNegotiationPrepared
	|| MIS_Rivals_NegotiationStarted()
	|| (RivalsResult != RIVALS_RESULT_NONE)
	{
		return;
	};

	if Npc_IsDead(Vagrant1) || Npc_IsDead(Vagrant2)
	{
		MIS_Rivals_ResolveEarlyDefeat();
		return;
	};

	MIS_Rivals_SetTemporaryNeutral();
	Npc_ClearAIQueue(Vagrant1);
	Npc_ClearAIQueue(Vagrant2);
	Npc_ExchangeRoutine(Vagrant1, "rivals_camp");
	Npc_ExchangeRoutine(Vagrant2, "rivals_camp");
	AI_Teleport(Vagrant1, "CAMP_HARPIE_01");
	AI_Teleport(Vagrant2, "CAMP_HARPIE_03");

	if RivalsConflict && MIS_Rivals_BaronWarned() && MIS_Rivals_BaronHasCrossbow()
	{
		RivalsResult = RIVALS_RESULT_BARON_CROSSBOW;
		AI_Function(Vagrant1, MIS_Rivals_BaronKillsLeader);
		AI_Function(Vagrant2, MIS_Rivals_BaronKillsArcher);
		return;
	};

	RivalsNegotiationPrepared = true;
};

instance DIA_Baron_RivalsNegotiateHeroGuiltyRage (C_INFO)
{
	npc = NPC_Baron;
	condition = DIA_Rivals_Hidden_Condition;
	information = DIA_Baron_RivalsNegotiateHeroGuiltyRage_Info;
	permanent = false;
};

instance DIA_Baron_RivalsNegotiate (C_INFO)
{
	npc = NPC_Baron;
	nr = 0;
	condition = DIA_Baron_RivalsNegotiate_Condition;
	information = DIA_Baron_RivalsNegotiate_Info;
	permanent = false;
	important = true;
};

func int DIA_Baron_RivalsNegotiate_Condition()
{
	return RivalsNegotiationPrepared
		&& MIS_Rivals_BothAlive();
};

func void MIS_Rivals_FinishRetreat()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	RivalsResult = RIVALS_RESULT_RETREATED;
	RivalsNegotiationPrepared = false;
	MIS_Rivals_SendAway(Vagrant1, "VAGRANT_01");
	MIS_Rivals_SendAway(Vagrant2, "VAGRANT_02");
	AI_Output(Baron, hero, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_06_10"); //Пусть только посмеют...
	AI_RemoveWeapon(Baron);
};

func void DIA_Baron_RivalsNegotiateCrossbow()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_EquipBestRangedWeapon(self);
	AI_DrawWeapon(self);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_00_10"); //Может, болт в горле научит тебя хорошим манерам?
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_01_07"); //Спокойно, спокойно...
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_02_12"); //Давайте просто разойдемся с миром.
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_03_07"); //Понял я, понял, не целься в меня из этой штуки.
	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_04_10"); //Я долго ждать не буду. Проваливайте!
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_05_10"); //Еще раз здесь появитесь - и вы покойники!

	TRIA_Finish();
	AI_StopProcessInfos(Baron);
	AI_Function(hero, MIS_Rivals_FinishRetreat);
};

func void DIA_Baron_RivalsNegotiateMelee()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_MELEE_00_10"); //Я долго ждать не буду. Проваливайте!
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_MELEE_01_07"); //Мы не хотим крови. Но твоя важная рожа просто нарывается!

	TRIA_Next(Baron);
	TRIA_Finish();
	AI_StopProcessInfos(Baron);
	AI_Function(hero, MIS_Rivals_StartCampFight);
};

func void DIA_Baron_RivalsNegotiateBaronNo()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_00_10"); //Ни о каких долях речи быть не может.
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_01_07"); //Я что, неясно выразился?
	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_02_10"); //Ты хоть понимаешь, с кем говоришь, щенок?
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_03_12"); //Спокойно, мы не хотим крови!

	if MIS_Rivals_BaronHasCrossbow()
	{
		DIA_Baron_RivalsNegotiateCrossbow();
	}
	else
	{
		DIA_Baron_RivalsNegotiateMelee();
	};
};

func void DIA_Baron_RivalsNegotiateHeroGuiltyPayment()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_PAYMENT_00_10"); //Так и что вам нужно?
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_PAYMENT_01_07"); //Вы лезете на корабль. И уже почти добрались до него.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_PAYMENT_02_07"); //Скажем так: вы нам - скромную долю, а мы забываем о той досадной неприятности.
	DIA_Baron_RivalsNegotiateBaronNo();
};

func void DIA_Baron_RivalsNegotiateLootShare()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_00_10"); //Так и что вы хотите?
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_01_12"); //Мы просто шли проверять свои ловушки.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_02_12"); //А у вас тут прямо восхождение на этот корабль.
	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_03_07"); //Мы пришли договориться. Тут все-таки наши угодья.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_04_07"); //Вы на корабль-то заберетесь. Но ведь все равно не сможете утащить все ценное сами.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_05_07"); //Отдайте нам скромную долю, и мы пойдем своей дорогой.
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_06_12"); //Да, и вы нас больше не увидите.
	DIA_Baron_RivalsNegotiateBaronNo();
};

func void DIA_Baron_RivalsNegotiateHeroGuiltyAgree()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);

	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_AGREE_00_15"); //Это правда. И раз они сами явились - могу повторить.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_AGREE_01_07"); //Повторить? А что же ты в первый раз сбежал?
	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_AGREE_02_10"); //Твое умение найти лишних неприятностей меня поражает.
	DIA_Baron_RivalsNegotiateHeroGuiltyPayment();
};

func void DIA_Baron_RivalsNegotiateHeroGuiltyDisagree()
{
	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_DISAGREE_00_15"); //Зачем бы я мог лезть в неравный бой? Все было иначе.
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_DISAGREE_01_15"); //Это они напали на меня. Решили, что я один и свидетелей не будет.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_DISAGREE_02_07"); //Брехня!
	DIA_Baron_RivalsNegotiateHeroGuiltyPayment();
};

func void DIA_Baron_RivalsNegotiateHeroGuiltyRage_Info()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNegotiateHeroGuiltyRage, true);
	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	AI_EquipBestMeleeWeapon(other);
	AI_DrawWeapon(other);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_00_15"); //Скоро ты будешь просить о пощаде.
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_01_15"); //Посмотрим, чего ты стоишь в честном бою, трус.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_02_07"); //Наглая тварь! Что ты о себе возомнил?
	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_03_12"); //Это ты зря.

	TRIA_Next(Baron);
	TRIA_Finish();
	AI_StopProcessInfos(Baron);
	AI_Function(hero, MIS_Rivals_StartCampFight);
};

func void DIA_Baron_RivalsNegotiate_Info()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_VagrantLeader);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_VagrantArcher);

	TRIA_Invite(Vagrant1);
	TRIA_Invite(Vagrant2);
	TRIA_Start();

	if RivalsConflict
	{
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_HERO_GUILTY_00_10"); //Они говорят, ты напал на них. Это правда?
		TRIA_Next(Vagrant2);
		AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_HERO_GUILTY_01_12"); //Да, это был он!
		TRIA_Next(Vagrant1);
		AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_HERO_GUILTY_02_07"); //Пришел к нам в лагерь и набросился на нас.

		Info_ClearChoices(DIA_Baron_RivalsNegotiate);
		Info_AddChoice(DIA_Baron_RivalsNegotiate, "Это правда. И раз они сами явились - могу повторить.", DIA_Baron_RivalsNegotiateHeroGuiltyAgree);
		Info_AddChoice(DIA_Baron_RivalsNegotiate, "Скоро ты будешь просить о пощаде.", DIA_Baron_RivalsNegotiateHeroGuiltyRage_Info);
		Info_AddChoice(DIA_Baron_RivalsNegotiate, "Зачем бы я мог лезть в неравный бой? Всё было иначе.", DIA_Baron_RivalsNegotiateHeroGuiltyDisagree);
	}
	else
	{
		DIA_Baron_RivalsNegotiateLootShare();
	};
};


// -----------------------------------------------------------------------------
// Quest endings
// -----------------------------------------------------------------------------

instance DIA_Baron_RivalsDefeatedAfterCamp (C_INFO)
{
	npc = NPC_Baron;
	nr = 0;
	condition = DIA_Baron_RivalsDefeatedAfterCamp_Condition;
	information = DIA_Baron_RivalsDefeatedAfterCamp_Info;
	permanent = false;
	important = true;
};

func int DIA_Baron_RivalsDefeatedAfterCamp_Condition()
{
	return (RivalsResult == RIVALS_RESULT_CAMP_DEFEAT);
};

func void DIA_Baron_RivalsDefeatedEnding()
{
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_ENDING_00_10"); //Да, они точно тут не охотились. Очевидно, пришли за грузом с корабля.
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_ENDING_01_10"); //Я надеюсь, что теперь уж никто не пойдет по нашим следам.
};

func void DIA_Baron_RivalsDefeatedAfterCamp_Info()
{
	if Npc_KnowsInfo(hero, DIA_Baron_RivalsNegotiateHeroGuiltyRage)
	{
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_HERO_RAGE_00_10"); //На этот раз повезло! Но какого черта ты их спровоцировал?
		AI_Output(hero, self, "DIA_BARON_RIVALS_DEFEATED_HERO_RAGE_01_15"); //Если драки не избежать, то...
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_HERO_RAGE_02_10"); //Знаю я, знаю! Можешь не продолжать.
	}
	else
	{
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_BARON_RAGE_00_10"); //Сраные мародеры! На что они только надеялись?
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_BARON_RAGE_01_10"); //Отдать им долю? Их доля - висеть на петле. Жаль, что я этого не увижу.
	};

	DIA_Baron_RivalsDefeatedEnding();
};

instance DIA_Baron_RivalsDefeatedCrossbow (C_INFO)
{
	npc = NPC_Baron;
	nr = 0;
	condition = DIA_Baron_RivalsDefeatedCrossbow_Condition;
	information = DIA_Baron_RivalsDefeatedCrossbow_Info;
	permanent = false;
	important = true;
};

func int DIA_Baron_RivalsDefeatedCrossbow_Condition()
{
	return (RivalsResult == RIVALS_RESULT_BARON_CROSSBOW)
		&& MIS_Rivals_BothDead();
};

func void DIA_Baron_RivalsDefeatedCrossbow_Info()
{
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_00_10"); //Эти проходимцы пытались обойти меня.
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_01_10"); //Как бы не так!
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_02_10"); //Пришлось выпустить пару болтов.
	AI_Output(hero, self, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_03_15"); //Жуть какая.
	DIA_Baron_RivalsDefeatedEnding();
};


// -----------------------------------------------------------------------------
// Debug reset
// -----------------------------------------------------------------------------

func void MIS_Debug_Clear_Rivals()
{
	FF_Remove(MIS_Rivals_Monitor);

	RivalsLegend = RIVALS_LEGEND_NONE;
	RivalsConflict = false;
	RivalsFightActive = false;
	RivalsMovedToSpy = false;
	RivalsNegotiationPrepared = false;
	RivalsResult = RIVALS_RESULT_NONE;

	MIS_Debug_SetKnowsInfo(DIA_Vagrant1_RivalsFirstMeet, false);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_RivalsHermitComment, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsComments, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNotifyPeaceful, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNotifySpy, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNotifyAggressiveDefeated, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNotifyAggressive, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsCommentMore, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsNotifyPeaceful, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsNotifyAggressiveDefeated, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsNotifyAggressive, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsCommentSurvivors, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsCommentTruth, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsCommentBaron, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsCrossbowComment, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsKilledCampComment, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsRetiredComment, false);
	MIS_Debug_SetKnowsInfo(DIA_Vagrant1_RivalsSpyFirstMeet, false);
	MIS_Debug_SetKnowsInfo(DIA_Vagrant1_RivalsSpySecondMeet, false);
	MIS_Debug_SetKnowsInfo(DIA_Vagrant2_RivalsSpyWatchAscent, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNegotiate, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNegotiateHeroGuiltyRage, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsDefeatedAfterCamp, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsDefeatedCrossbow, false);
};

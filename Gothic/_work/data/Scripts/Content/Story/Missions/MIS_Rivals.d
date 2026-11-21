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
const int RIVALS_RESULT_EARLY_DEFEAT_BY_PC = 1;
const int RIVALS_RESULT_CAMP_DEFEAT = 2;
const int RIVALS_RESULT_RETREATED = 3;
const int RIVALS_RESULT_SHOT_BY_BARON = 4;
const int RIVALS_RESULT_EARLY_DEFEAT_BY_BARON = 5;

var int RivalsLegend;
var int RivalsConflict;
var int RivalsHeroStartedCampFight;
var int RivalsMovedToSpy;
var int RivalsNegotiationPrepared;
var int RivalsResult;

var int RivalsBaronEarlyDefeatCommentDone;
var int RivalsBaronSpyCommentDone;

var int RivalsRiggerEarlyDefeatCommentDone;
var int RivalsRiggerLegendCommentDone;
var int RivalsRiggerBaronCommentDone;
var int RivalsRiggerFinalCommentDone;

// -----------------------------------------------------------------------------
// Shared helpers
// -----------------------------------------------------------------------------

func int MIS_Rivals_BaronHasCrossbow()
{
	return Npc_HasItems(Baron, ItRw_Crossbow_Baron) > 0;
};

func int MIS_Rivals_Met()
{
	return Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsFirstMeet)
		|| Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsSpyFirstMeet)
		|| RivalsConflict
		|| Npc_KnowsInfo(hero, DIA_Baron_RivalsNegotiate)
		|| (RivalsResult != RIVALS_RESULT_NONE);
};

func int MIS_Rivals_SpyMet()
{
	return Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsSpyFirstMeet)
		|| Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsSpySecondMeet);
};

func int MIS_Rivals_NegotiationStarted()
{
	return Npc_KnowsInfo(hero, DIA_Baron_RivalsNegotiate);
};

func int MIS_Rivals_BothAlive()
{

	return !Npc_IsDead(VagrantLeader) && !Npc_IsDead(VagrantArcher);
};

func int MIS_Rivals_BothDead()
{

	return Npc_IsDead(VagrantLeader) && Npc_IsDead(VagrantArcher);
};

func void MIS_Rivals_SetPermanentHostile()
{
	RivalsConflict = true;
	Npc_SetPermAttitude(VagrantLeader, ATT_HOSTILE);
	Npc_SetPermAttitude(VagrantArcher, ATT_HOSTILE);
	Wld_SetGuildAttitude(GIL_ORG, ATT_HOSTILE, GIL_EBR);
	Wld_SetGuildAttitude(GIL_EBR, ATT_HOSTILE, GIL_ORG);
};

func void MIS_Rivals_SetTemporaryNeutral()
{
	Wld_SetGuildAttitude(GIL_EBR, ATT_NEUTRAL, GIL_ORG);
	Wld_SetGuildAttitude(GIL_ORG, ATT_NEUTRAL, GIL_EBR);

	if !Npc_IsDead(VagrantLeader)
	{
		Npc_SetTempAttitude(VagrantLeader, ATT_NEUTRAL);
	};

	if !Npc_IsDead(VagrantArcher)
	{
		Npc_SetTempAttitude(VagrantArcher, ATT_NEUTRAL);
	};
};

func void MIS_Rivals_CancelTemporaryNeutral()
{
	Wld_SetGuildAttitude(GIL_EBR, ATT_HOSTILE, GIL_ORG);
	Wld_SetGuildAttitude(GIL_ORG, ATT_HOSTILE, GIL_EBR);
};

func void MIS_Rivals_RestoreGuildAttitudes()
{
	if RivalsNegotiationPrepared && (RivalsResult == RIVALS_RESULT_NONE)
	{
		MIS_Rivals_SetTemporaryNeutral();
	}
	else if RivalsConflict
	{
		MIS_Rivals_CancelTemporaryNeutral();
	};
};

func void MIS_Rivals_Retire(var C_NPC slf)
{
	B_DropWeapon(self);
	Npc_ExchangeRoutine(slf, "rivals_retired");
	Npc_ClearAIQueue(slf);
	AI_ContinueRoutine(slf);
	slf.level = 0; // to be scared of hero (see C_AmIWeaker check)
};

func void MIS_Rivals_ResolveEarlyDefeat()
{
	MIS_Rivals_SetPermanentHostile();
	if RivalsBaronKilledVagrant
	{
		LogOnscreen("Rivals: early defeat by Baron");
		RivalsResult = RIVALS_RESULT_EARLY_DEFEAT_BY_BARON;
	}
	else
	{
		LogOnscreen("Rivals: early defeat by PC");
		RivalsResult = RIVALS_RESULT_EARLY_DEFEAT_BY_PC;
	};

	if !Npc_IsDead(VagrantLeader)
	{
		MIS_Rivals_Retire(VagrantLeader);
	};

	if !Npc_IsDead(VagrantArcher)
	{
		MIS_Rivals_Retire(VagrantArcher);
	};
};

func void MIS_Rivals_Monitor()
{

	if (MIS_Rivals_Status == MIS_COMPLETED)
	{
		FF_Remove(MIS_Rivals_Monitor);
		return;
	};

	// conflict started by a generic reason (not by dialogue, mb by hero itself)
	if Npc_IsDead(VagrantLeader)
		|| Npc_IsDead(VagrantArcher)
		|| (Npc_GetTempAttitude(VagrantLeader, hero) == ATT_HOSTILE)
		|| (Npc_GetTempAttitude(VagrantArcher, hero) == ATT_HOSTILE)
	{
		if !RivalsConflict
		{
			LogOnscreen("Rivals: now hostile!");
		};
		if MIS_Rivals_Status != MIS_ACTIVE
		{
			MIS_Rivals_Status = MIS_ACTIVE;
			Log_CreateTopic(TOPIC_RIVALS, LOG_MISSION);
			Log_SetTopicStatus(TOPIC_RIVALS, LOG_RUNNING);
			AI_LogToDiary(TOPIC_RIVALS, "У корабля объявились двое чужаков. Такие понимают только грубую силу - переговоры бессмысленны. Надо предупредить Барона.");
		};
		MIS_Rivals_SetPermanentHostile();
	};

	if (RivalsResult == RIVALS_RESULT_CAMP_DEFEAT) && MIS_Rivals_BothDead()
	&& !Npc_IsDead(Baron) && !Npc_IsDead(hero)
	&& InfoManager_HasFinished()
	&& !Npc_IsInState(Baron, ZS_Attack)
	&& !Npc_IsInState(Baron, ZS_Talk)
	{
		B_CheckForImportantInfoNear(Baron, hero);
	};

	if (RivalsResult == RIVALS_RESULT_NONE)
	&& (Npc_IsDead(VagrantLeader) || Npc_IsDead(VagrantArcher))
	{
		if MIS_Rivals_NegotiationStarted() || RivalsNegotiationPrepared
		{
			LogOnscreen("Rivals: camp defeat");
			RivalsResult = RIVALS_RESULT_CAMP_DEFEAT;
		}
		else
		{
			MIS_Rivals_ResolveEarlyDefeat();
		};
	};
};

func void MIS_Rivals_StartMonitor()
{
	FF_ApplyOnceExt(MIS_Rivals_Monitor, 250, -1);
};

func void MIS_Rivals_StartInitialFight()
{
	MIS_Rivals_SetPermanentHostile();
	Npc_SetTarget(VagrantLeader, hero);
	Npc_SetTarget(VagrantArcher, hero);
	AI_Wait(VagrantLeader, 1.0);
	AI_Wait(VagrantArcher, 1.0);
	AI_StartState(VagrantLeader, ZS_Attack, 0, "");
	AI_StartState(VagrantArcher, ZS_Attack, 0, "");
};

func void MIS_Rivals_StartInitialFightDelayed()
{
	FF_ApplyOnce(MIS_Rivals_WaitForAggroDialogueEnd);
};

func void MIS_Rivals_WaitForAggroDialogueEnd()
{
	if !InfoManager_HasFinished() { return; };	
	FF_Remove(MIS_Rivals_WaitForAggroDialogueEnd);
	MIS_Rivals_StartInitialFight();
};

func void MIS_Rivals_BaronStartsCampFight()
{

	MIS_Rivals_SetPermanentHostile();
	RivalsNegotiationPrepared = false;

	Npc_SetTarget(VagrantLeader, Baron);
	Npc_SetTarget(VagrantArcher, hero);
	Npc_SetTarget(Baron, VagrantLeader);

	AI_StartState(VagrantLeader, ZS_Attack, 0, "");
	AI_StartState(VagrantArcher, ZS_Attack, 0, "");
	AI_StartState(Baron, ZS_Attack, 0, "");
};

func void MIS_Rivals_HeroStartsCampFight()
{

	MIS_Rivals_SetPermanentHostile();
	RivalsNegotiationPrepared = false;

	Npc_SetTarget(VagrantLeader, hero);
	Npc_SetTarget(VagrantArcher, hero);
	Npc_SetTarget(Baron, VagrantArcher);

	AI_StartState(VagrantLeader, ZS_Attack, 0, "");
	AI_StartState(VagrantArcher, ZS_Attack, 0, "");
	AI_StartState(Baron, ZS_Attack, 0, "");
};


instance DIA_VagrantLeader_EXIT (C_INFO)
{
	npc			= NPC_VagrantLeader;
	nr			= 999;
	condition	= DIA_EXIT_DefaultCondition;
	information	= DIA_EXIT_DefaultInfo;
	permanent	= true;
	description = DIALOG_ENDE;
};                     

instance DIA_VagrantArcher_EXIT (C_INFO)
{
	npc			= NPC_VagrantArcher;
	nr			= 999;
	condition	= DIA_EXIT_DefaultCondition;
	information	= DIA_EXIT_DefaultInfo;
	permanent	= true;
	description = DIALOG_ENDE;
};    


// -----------------------------------------------------------------------------
// First meeting on the cape
// -----------------------------------------------------------------------------

instance DIA_VagrantLeader_RivalsFirstMeet (C_INFO)
{
	npc = NPC_VagrantLeader;
	nr = 1;
	condition = DIA_VagrantLeader_RivalsFirstMeet_Condition;
	information = DIA_VagrantLeader_RivalsFirstMeet_Info;
	permanent = false;
	important = true;
};

func int DIA_VagrantLeader_RivalsFirstMeet_Condition()
{
	return !RivalsMovedToSpy && MIS_Rivals_BothAlive();
};

func void DIA_VagrantLeader_RivalsFirstMeet_AddChoices()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Я не с корабля. Но как раз вот хочу добраться до него.", DIA_VagrantLeader_RivalsHeroLegendReach);
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Я не с корабля. Так, случайно здесь оказался.", DIA_VagrantLeader_RivalsHeroLegendNaive);
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Да, мне удалось уцелеть при крушении.", DIA_VagrantLeader_RivalsHeroLegendSurvived);
};

func void DIA_VagrantLeader_RivalsFirstMeet_Info()
{
	MIS_Rivals_Status = MIS_ACTIVE;


	AI_TurnToNpc(VagrantArcher, hero);
	TRIA_Invite(VagrantArcher);
	TRIA_Start();

	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_00_07"); //Постой-ка! Вот это да, а я думал тут никого и нет.
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_FIRST_MEET_01_15"); //Честно говоря, я тоже так думал.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_02_07"); //А мы...

	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_03_12"); //А мы охотимся тут! Места тут дикие, зверья много непуганного.

	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_04_07"); //Мы-то когда сюда двинули - видим, корабль на скале!
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_05_07"); //А ты, что ли, выживший с корабля?
	Log_CreateTopic(TOPIC_RIVALS, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_RUNNING);
	AI_LogToDiary(TOPIC_RIVALS, "На мысу встретил двоих. Говорят, что охотятся. Xотели вызнать, не с корабля ли я. Надо предупредить Барона.");

	DIA_VagrantLeader_RivalsFirstMeet_AddChoices();
};

func void DIA_VagrantLeader_RivalsHeroLegendReach()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_REACH_00_15"); //Я не с корабля. Но как раз вот хочу добраться до него.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_REACH_01_07"); //До корабля? Думаешь разграбить его, так?

	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Мы тут с миссией.", DIA_VagrantLeader_RivalsHeroLegendTruth);
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Почему бы и нет.", DIA_VagrantLeader_RivalsHeroLegendLooting);
};

func void DIA_VagrantLeader_RivalsHeroLegendTruth()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_TRUTH;

	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_00_15"); //Мы тут с миссией. Нам нужно попасть на корабль и вернуть с него важный груз.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_01_12"); //Мы?
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_02_07"); //С миссией, говоришь? И что за груз такой?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_03_15"); //Да я и сам не знаю деталей, если честно.
	AI_LogToDiary(TOPIC_RIVALS, "Я сказал им правду - что я тут не один и что у нас тайная миссия. И что я и сам не знаю всех деталей. Как ни странно, их устроил такой ответ.");
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_04_07"); //Ну ты даешь!
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_05_07"); //Ладно, не хочешь рассказывать - не надо.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_06_12"); //Хватит болтать. Нужно идти на зверя.

	TRIA_Next(VagrantLeader);
	TRIA_Finish();
	AI_StopProcessInfos(self);
};

func void DIA_VagrantLeader_RivalsHeroLegendLooting()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_LOOTING;

	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_00_15"); //На корабле нетронутый груз. Почему бы и нет.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_01_12"); //И как же ты доберешься до него? Он же на скалах.
	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_02_15"); //С нами канатчик. Он уж проложит путь.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_03_07"); //Так ты не один?
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_04_12"); //Вы мародеры? У груза ведь есть владелец.
	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_05_15"); //Владелец уже на дне морском кормит рыб.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_06_12"); //Ну ты даешь!
	AI_LogToDiary(TOPIC_RIVALS, "Я прикинулся мародером. Лучше так, чем рассказывать про тайную миссию, о которой я и сам знаю не сильно больше.");

	TRIA_Next(VagrantLeader);
	TRIA_Finish();
	AI_StopProcessInfos(self);
};

func void DIA_VagrantLeader_RivalsAttackHeroInCamp()
{

	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_00_07"); //Вот так, значит?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_01_07"); //Ну что?
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_02_12"); //Пора кончать с этим.
	TRIA_Finish();
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Rivals_StartInitialFightDelayed);
};

func void DIA_VagrantLeader_RivalsHeroLegendNaive()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_NAIVE;

	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_00_15"); //Я не с корабля. Так, случайно здесь оказался.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_01_12"); //Случайно? Здесь?
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_02_07"); //Сюда случайно не забредают.
	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_03_15"); //Значит, мне особенно повезло.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_04_12"); //Это как посмотреть.
	AI_LogToDiary(TOPIC_RIVALS, "Я прикинулся дурачком. Сказал, что просто мимо проходил. А они, похоже, готовы напасть на первого встречного.");

	DIA_VagrantLeader_RivalsAttackHeroInCamp();
};

func void DIA_VagrantLeader_RivalsHeroLegendSurvived()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_00_15"); //Да, мне удалось уцелеть при крушении.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_01_07"); //И ни царапины! Вот это удача!
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_02_12"); //А что случилось-то с кораблем?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_03_15"); //Так вон шторм какой был! Нас и забросило на рифы.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_04_07"); //И сколько ваших еще выжило?

	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Выживших много.", DIA_VagrantLeader_RivalsHeroLegendWreckMoreSurvivors);
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "А выжил я один.", DIA_VagrantLeader_RivalsHeroLegendWreckOnlySurvivor);
};

func void DIA_VagrantLeader_RivalsHeroLegendWreckMoreSurvivors()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_SURVIVORS;

	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_00_15"); //Выживших много. Повезло, что корабль не развалился прямо в воде.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_01_07"); //И где же остальные?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_02_15"); //Остались в лагере. Я пошел вперед осмотреться.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_03_12"); //Помощь нужна?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_04_15"); //Мы сами справимся. Все не так плохо.
	AI_LogToDiary(TOPIC_RIVALS, "Я прикинулся одним из выживших с корабля. Пусть лучше думают, что они не одни тут.");

	TRIA_Finish();
	AI_StopProcessInfos(self);
};

func void DIA_VagrantLeader_RivalsHeroLegendWreckOnlySurvivor()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_ALONE;

	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_00_15"); //А выжил я один. Повезло мне.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_01_07"); //Один-одинешенек?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_02_15"); //Как видишь.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_03_12"); //Да ты само везение!
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_04_07"); //И никто не знает, что ты здесь?
	AI_LogToDiary(TOPIC_RIVALS, "Я прикинулся единственным выжившим с корабля. Похоже, зря.");
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_05_15"); //А тебе какая разница?

	DIA_VagrantLeader_RivalsAttackHeroInCamp();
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
	return MIS_Rivals_Status == MIS_ACTIVE 
	       && (Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsFirstMeet) || Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsSpySecondMeet))
		   && !!RivalsConflict;
};

func void DIA_Hermit_RivalsHermitComment_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_00_15"); //Недалеко на мысу встали охотники.
	AI_Output(self, other, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_01_04"); //Охотников тут не бывает.
	AI_Output(hero, self, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_02_15"); //Говорят, пришли, потому что местность дикая и зверья много.
	AI_Output(self, other, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_03_04"); //Люди всякое говорят. А ты слушай больше!
	AI_Output(self, other, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_04_04"); //Как знал - сбегутся на корабль этот. Как знал ведь!
	AI_LogToDiary(TOPIC_RIVALS, "Отшельник говорит, что охотников в этих краях не бывает. Считает, что сбежались на корабль за добычей.");
};

func int MIS_Rivals_BaronInitialReportTold()
{
	return Npc_KnowsInfo(hero, DIA_Baron_RivalsInitialPeaceful)
		|| Npc_KnowsInfo(hero, DIA_Baron_RivalsInitialAggressive);
};

instance DIA_Baron_RivalsInitialPeaceful (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_RivalsInitialPeaceful_Condition;
	information = DIA_Baron_RivalsNotifyPeaceful;
	permanent = false;
	important = false;
	description = "Я встретил двух охотников.";
};

func int DIA_Baron_RivalsInitialPeaceful_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	return MIS_Rivals_Status == MIS_ACTIVE
	    && !MIS_Rivals_NegotiationStarted()
		&& !MIS_Rivals_BaronInitialReportTold()
		&& MIS_Rivals_Met()
		&& !RivalsConflict;
};

instance DIA_Baron_RivalsInitialAggressive (C_INFO)
{
	npc = NPC_Baron;
	nr = 1;
	condition = DIA_Baron_RivalsInitialAggressive_Condition;
	information = DIA_Baron_RivalsNotifyAggressive;
	permanent = false;
	important = false;
	description = "Я встретил двух бродяг.";
};

func int DIA_Baron_RivalsInitialAggressive_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	return MIS_Rivals_Status == MIS_ACTIVE
	    && !MIS_Rivals_NegotiationStarted()
		&& !MIS_Rivals_BaronInitialReportTold()
		&& MIS_Rivals_Met()
		&& RivalsConflict;
};

instance DIA_Baron_RivalsComments (C_INFO)
{
	npc = NPC_Baron;
	nr = 10;
	condition = DIA_Baron_RivalsComments_Condition;
	information = DIA_Baron_RivalsComments_Info;
	permanent = true;
	important = false;
	description = "Насчет бродяг...";
};

func int DIA_Baron_RivalsComments_CheckChoices(var int addChoices)
{
	var int hasChoices;
	hasChoices = false;

	if addChoices
	{
		Info_ClearChoices(DIA_Baron_RivalsComments);
		Info_AddChoice(DIA_Baron_RivalsComments, DIALOG_BACK, DIA_Baron_RivalsComments_Back);
	};

	if !RivalsBaronEarlyDefeatCommentDone
	&& (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_PC)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Baron_RivalsComments, "Они нас не побеспокоят.", DIA_Baron_RivalsNotifyAggressiveDefeated);
		};
	};

	if !RivalsBaronSpyCommentDone
	&& MIS_Rivals_SpyMet()
	&& !RivalsConflict
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Baron_RivalsComments, "Они наблюдают за нами.", DIA_Baron_RivalsNotifySpy);
		};
	};

	return hasChoices;
};

func int DIA_Baron_RivalsComments_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	return MIS_Rivals_BaronInitialReportTold() && MIS_Rivals_Status == MIS_ACTIVE
		&& DIA_Baron_RivalsComments_CheckChoices(false);
};

func void DIA_Baron_RivalsComments_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_COMMENT_MORE_00_15"); //Насчет бродяг...
	DIA_Baron_RivalsComments_CheckChoices(true);
};

func void DIA_Baron_RivalsComments_Back()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
};

func void DIA_Baron_RivalsNotifyPeaceful()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_00_15"); //Я встретил двух охотников.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_01_10"); //Охотников? Откуда здесь охотники?
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_02_15"); //Не знаю, с запада пришли?
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_03_10"); //Нам тут лишние глаза не нужны. Оставь этих бродяг в покое.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_04_10"); //Если попробуют сунуться к кораблю - придется объяснить им, что их тут не ждут.
	AI_LogToDiary(TOPIC_RIVALS, "Я рассказал Барону об охотниках. Он велел оставить их в покое, по крайней мере до момента, пока они сами не сунутся к кораблю.");

};

func void DIA_Baron_RivalsNotifySpy()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_00_15"); //Они наблюдают за нами.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_01_10"); //Какого хрена им нужно?
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_02_15"); //Говорят, идут по следу глорха.
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_03_15"); //Но между делом и посматривают, как Канат лезет.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_04_10"); //Ничего хорошего для нас. Как минимум - лишние глаза. А может и сами они мародеры.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_05_10"); //Я вот больше во второе верю. Будь начеку.
	AI_LogToDiary(TOPIC_RIVALS, "Барон тоже думает, что эти двое - мародеры, пришедшие разграбить корабль. Теперь они знают, где Канат прокладывает путь. Стоит смотреть в оба.");

	RivalsBaronSpyCommentDone = true;
};

func void DIA_Baron_RivalsNotifyAggressiveDefeated()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_00_15"); //Они нас не побеспокоят. Я позаботился об этом.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_01_10"); //Ты? В одиночку одолел двоих?
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_02_15"); //Это было непросто, но тут уж либо они, либо я.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_03_10"); //Надеюсь, ты не морочишь мне голову выдумками.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_04_10"); //Но если все и правда так - это вызывает уважение.
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_SUCCESS);
	AI_LogToDiary(TOPIC_RIVALS, "Я справился с бродягами сам и доложил об этом Барону. Одной заботой меньше.");

	RivalsBaronEarlyDefeatCommentDone = true;
	MIS_Rivals_Status = MIS_COMPLETED;
};

func void DIA_Baron_RivalsNotifyAggressive()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_00_15"); //Я встретил двух бродяг.
	if Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsFirstMeet) || Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsSpyFirstMeet)
	{
		AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_01_15"); //Они пытались вызнать о корабле, а потом напали на меня.
	};
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_02_15"); //В общем, я с ними не поладил. Завязалась драка.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_03_10"); //Кто бы мог подумать? Мародеры уже здесь.
	if (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_PC)
	{
		DIA_Baron_RivalsNotifyAggressiveDefeated();
	}
	else
	{
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_00_10"); //И ты сбежал?
		AI_Output(other, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_01_15"); //Их было двое.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_02_10"); //Надеюсь, ты теперь понимаешь, что разгуливать тут одному не стоит.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_03_10"); //А если они сунутся ближе - придется их встретить с оружием наготове.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_04_10"); //Дорога просматривается хорошо. Тут они не проскочат незаметно.
		AI_LogToDiary(TOPIC_RIVALS, "Я предупредил Барона о драке. Он присмотрит за дорогой к лагерю. Если бродяги сунутся к кораблю - встретим с оружием.");
	};

};

func int MIS_Rivals_RiggerInitialReportTold()
{
	return Npc_KnowsInfo(hero, DIA_Rigger_RivalsInitialPeaceful)
		|| Npc_KnowsInfo(hero, DIA_Rigger_RivalsInitialAggressive);
};

instance DIA_Rigger_RivalsInitialPeaceful (C_INFO)
{
	npc = NPC_Rigger;
	nr = 1;
	condition = DIA_Rigger_RivalsInitialPeaceful_Condition;
	information = DIA_Rigger_RivalsNotifyPeaceful;
	permanent = false;
	important = false;
	description = "Я встретил двух охотников.";
};

func int DIA_Rigger_RivalsInitialPeaceful_Condition()
{
	return !MIS_Rivals_NegotiationStarted()
		&& !MIS_Rivals_RiggerInitialReportTold()
		&& MIS_Rivals_Met()
		&& !RivalsConflict;
};

instance DIA_Rigger_RivalsInitialAggressive (C_INFO)
{
	npc = NPC_Rigger;
	nr = 1;
	condition = DIA_Rigger_RivalsInitialAggressive_Condition;
	information = DIA_Rigger_RivalsNotifyAggressive;
	permanent = false;
	important = false;
	description = "Я встретил двух бродяг.";
};

func int DIA_Rigger_RivalsInitialAggressive_Condition()
{
	return !MIS_Rivals_NegotiationStarted()
		&& !MIS_Rivals_RiggerInitialReportTold()
		&& MIS_Rivals_Met()
		&& RivalsConflict;
};

instance DIA_Rigger_RivalsCommentMore (C_INFO)
{
	npc = NPC_Rigger;
	nr = 10;
	condition = DIA_Rigger_RivalsCommentMore_Condition;
	information = DIA_Rigger_RivalsCommentMore_Info;
	permanent = true;
	important = false;
	description = "Насчет бродяг...";
};

func int DIA_Rigger_RivalsCommentMore_CheckChoices(var int addChoices)
{
	if (RivalsRiggerEarlyDefeatCommentDone || RivalsRiggerFinalCommentDone) { return false; };

	var int hasChoices;
	hasChoices = false;

	if addChoices
	{
		Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
		Info_AddChoice(DIA_Rigger_RivalsCommentMore, DIALOG_BACK, DIA_Rigger_RivalsCommentMore_Back);
	};

	if (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_PC)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Они больше нас не потревожат.", DIA_Rigger_RivalsNotifyAggressiveDefeated);
		};
	};

	if !RivalsRiggerLegendCommentDone
	&& (RivalsLegend == RIVALS_LEGEND_SURVIVORS)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Я прикинулся выжившим с корабля.", DIA_Rigger_RivalsCommentSurvivors);
		};
	};

	if !RivalsRiggerLegendCommentDone
	&& ((RivalsLegend == RIVALS_LEGEND_TRUTH) || (RivalsLegend == RIVALS_LEGEND_LOOTING))
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Спрашивали, сколько людей со мной.", DIA_Rigger_RivalsCommentTruth);
		};
	};

	if !RivalsRiggerBaronCommentDone
	&& MIS_Rivals_BaronInitialReportTold()
	&& !RivalsConflict
	&& !MIS_Rivals_NegotiationStarted()
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Барон велел оставить их в покое.", DIA_Rigger_RivalsCommentBaron);
		};
	};

	if (RivalsResult == RIVALS_RESULT_SHOT_BY_BARON)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Барон застрелил их.", DIA_Rigger_RivalsCrossbowComment);
		};
	};

	if (RivalsResult == RIVALS_RESULT_CAMP_DEFEAT)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Мы прикончили их.", DIA_Rigger_RivalsKilledCampComment);
		};
	};

	if (RivalsResult == RIVALS_RESULT_RETREATED)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Они предпочли убраться подальше.", DIA_Rigger_RivalsRetiredComment);
		};
	};

	return hasChoices;
};

func int DIA_Rigger_RivalsCommentMore_Condition()
{
	if Npc_KnowsInfo(hero, DIA_Rigger_Egg) { return false; }; // chapter 3 focus, too late
	return MIS_Rivals_RiggerInitialReportTold()
		&& DIA_Rigger_RivalsCommentMore_CheckChoices(false);
};

func void DIA_Rigger_RivalsCommentMore_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_COMMENT_MORE_00_15"); //Насчет бродяг...
	DIA_Rigger_RivalsCommentMore_CheckChoices(true);
};

func void DIA_Rigger_RivalsCommentMore_Back()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
};

func void DIA_Rigger_RivalsNotifyPeaceful()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_00_15"); //Я встретил двух охотников.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_01_05"); //И на кого они охотятся? На корабельные сундуки?
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_02_15"); //Думаешь, они просто бродяги и тоже на корабль пришли лезть?
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_03_05"); //А ты сам подумай, что дороже - пара волчьих шкур или золото из трюма?

};

func void DIA_Rigger_RivalsNotifyAggressiveDefeated()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_00_15"); //Они больше нас не потревожат.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_01_05"); //Ты что, убил их?
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_02_05"); //Ладно, не хочу знать.

	RivalsRiggerEarlyDefeatCommentDone = true;
};

func void DIA_Rigger_RivalsNotifyAggressive()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);

	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_00_15"); //Я встретил двух бродяг.
	if Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsFirstMeet) || Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsSpyFirstMeet)
	{
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_01_15"); //Хотели разузнать больше о крушении, а потом напали на меня!
	};
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_02_15"); //В общем, я с ними не поладил. Завязалась драка.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_03_05"); //Ясно! Тоже пришли за добычей с корабля.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_04_05"); //И что? Ты сбежал?

	if (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_PC)
	{
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_05_15"); //Почему сбежал? Не сбежал.
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_00_15"); //Они больше нас не потревожат.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_01_05"); //Ты что, убил их?
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_02_05"); //Ладно, не хочу знать.
		RivalsRiggerEarlyDefeatCommentDone = true;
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

};

func void DIA_Rigger_RivalsCommentSurvivors()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_00_15"); //Я прикинулся выжившим с корабля.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_01_15"); //Поверили. Спрашивали, сколько людей выжило.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_02_05"); //Значит, прикидывают, сколько голов стоит между ними и кораблем.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_03_15"); //Я сказал, что выживших много.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_04_05"); //Разумно. Может, побоятся соваться ближе.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_05_05"); //Еще тут их не хватало.

	RivalsRiggerLegendCommentDone = true;
	DIA_Rigger_RivalsCommentMore_CheckChoices(true);
};

func void DIA_Rigger_RivalsCommentTruth()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_00_15"); //Спрашивали, сколько людей со мной.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_01_05"); //Значит, прикидывают, сколько голов стоит между ними и кораблем.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_02_15"); //Я сказал, что я не один.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_03_05"); //Может, это немного поумерит их пыл.

	RivalsRiggerLegendCommentDone = true;
	DIA_Rigger_RivalsCommentMore_CheckChoices(true);
};

func void DIA_Rigger_RivalsCommentBaron()
{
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

	RivalsRiggerBaronCommentDone = true;
	DIA_Rigger_RivalsCommentMore_CheckChoices(true);
};

func void DIA_Rigger_RivalsCrossbowComment()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_CROSSBOW_COMMENT_00_15"); //Барон застрелил их.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_CROSSBOW_COMMENT_01_05"); //Вот же жуть. Не знаю, кого мне больше стоило опасаться.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_CROSSBOW_COMMENT_02_05"); //Двух незнакомцев или одного "хорошего знакомого" с арбалетом.

	RivalsRiggerFinalCommentDone = true;
};

func void DIA_Rigger_RivalsKilledCampComment()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_00_15"); //Мы прикончили их.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_01_15"); //Они решили прийти к нам в лагерь и требовать свою долю.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_02_15"); //Переговоры прошли... весьма эмоционально.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_03_05"); //Честно скажу, не думал, что в эту глушь хоть кто-то доберется кроме нас.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_04_05"); //День еще не закончился, а тут уже два трупа. Жуть.

	RivalsRiggerFinalCommentDone = true;
};

func void DIA_Rigger_RivalsRetiredComment()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_00_15"); //Они предпочли убраться подальше.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_01_15"); //Сначала пришли в лагерь, чтобы требовать свою долю. Только потом осознали, что перевес сил не в их пользу.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_02_15"); //Барон вынудил их сложить оружие и убраться подальше.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_03_05"); //Да уж. Но хотя бы без кровопролития.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_04_05"); //Надеюсь, они не устроят нам засаду на пути назад.

	RivalsRiggerFinalCommentDone = true;
};


// -----------------------------------------------------------------------------
// Spy position and ambush
// -----------------------------------------------------------------------------

func void MIS_Rivals_MoveToSpy()
{

	if RivalsMovedToSpy || (RivalsResult != RIVALS_RESULT_NONE)
	{
		return;
	};

	if !MIS_Rivals_BothAlive()
	{
		return;
	};

	RivalsMovedToSpy = true;
	
	Npc_ExchangeRoutine(VagrantLeader, "rivals_spy");
	Npc_ExchangeRoutine(VagrantArcher, "rivals_spy");
	AI_Teleport(VagrantLeader, "VAGRANT_SPY_01");
	AI_Teleport(VagrantArcher, "VAGRANT_SPY_02");
};

instance DIA_VagrantLeader_RivalsSpyFirstMeet (C_INFO)
{
	npc = NPC_VagrantLeader;
	nr = 1;
	condition = DIA_VagrantLeader_RivalsSpyFirstMeet_Condition;
	information = DIA_VagrantLeader_RivalsSpyFirstMeet_Info;
	permanent = false;
	important = true;
};

func int DIA_VagrantLeader_RivalsSpyFirstMeet_Condition()
{
	return RivalsMovedToSpy
	    && MIS_Rivals_BothAlive()
		&& !Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsFirstMeet)
		&& !RivalsConflict
		&& (RivalsResult == RIVALS_RESULT_NONE);
};

func void DIA_VagrantLeader_RivalsSpyFirstMeet_Info()
{
	MIS_Rivals_Status = MIS_ACTIVE;

	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_00_07"); //Ты что тут делаешь?
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_01_15"); //Я бы спросил то же самое.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_02_07"); //Мы тут охотимся.
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_03_15"); //Так далеко?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_04_07"); //Место тут хорошее, зверья много. Трофеи хорошо брать.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_05_07"); //А ты, видно, из мародеров. На корабль лезете?
	Log_CreateTopic(TOPIC_RIVALS, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_RUNNING);
	AI_LogToDiary(TOPIC_RIVALS, "Встретил двух охотников. Они уже заметили, что мы лезем к кораблю. Пришли сюда за той же добычей?");

	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	Info_AddChoice(DIA_VagrantLeader_RivalsSpyFirstMeet, "Да, лезем.", DIA_VagrantLeader_RivalsSpyFirstMeetHonest);
	Info_AddChoice(DIA_VagrantLeader_RivalsSpyFirstMeet, "Не твое дело.", DIA_VagrantLeader_RivalsSpyFirstMeetBrave);
};

func void DIA_VagrantLeader_RivalsSpyLegendSnappers()
{
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_LEGEND_SNAPPERS_00_07"); //Шел бы ты мимо. Спугнешь нам всю дичь.
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_LEGEND_SNAPPERS_01_15"); //А на кого вы тут охотитесь?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_LEGEND_SNAPPERS_02_07"); //На глорхов. Я бы на твоем месте держался подальше.
	AI_StopProcessInfos(self);
};

func void DIA_VagrantLeader_RivalsSpyFirstMeetHonest()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_00_15"); //Да, лезем.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_01_07"); //Вот так, значит, наживаетесь на чужой трагедии?
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_02_15"); //Тебе ли судить?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_03_07"); //Да мне и правда плевать.
	DIA_VagrantLeader_RivalsSpyLegendSnappers();
};

func void DIA_VagrantLeader_RivalsSpyFirstMeetBrave()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_00_15"); //Не твое дело.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_01_07"); //Как грубо! Тебе язык подкоротить?

	Info_AddChoice(DIA_VagrantLeader_RivalsSpyFirstMeet, "Попробуй, если смелый.", DIA_VagrantLeader_RivalsSpyFirstMeetBraveFight);
	Info_AddChoice(DIA_VagrantLeader_RivalsSpyFirstMeet, "Не надо.", DIA_VagrantLeader_RivalsSpyFirstMeetBraveIgnore);
};

func void DIA_VagrantLeader_RivalsSpyFirstMeetBraveFight()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_FIGHT_00_15"); //Попробуй, если смелый.
	AI_DrawWeapon(hero);
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Rivals_StartInitialFightDelayed);
};

func void DIA_VagrantLeader_RivalsSpyFirstMeetBraveIgnore()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_00_15"); //Не надо.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_01_07"); //Чего тогда быкуешь? Я же сам вижу, что вы на корабль лезете.
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_02_15"); //И?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_03_07"); //И ничего.
	DIA_VagrantLeader_RivalsSpyLegendSnappers();
};

instance DIA_VagrantLeader_RivalsSpySecondMeet (C_INFO)
{
	npc = NPC_VagrantLeader;
	nr = 1;
	condition = DIA_VagrantLeader_RivalsSpySecondMeet_Condition;
	information = DIA_VagrantLeader_RivalsSpySecondMeet_Info;
	permanent = false;
	important = true;
};

func int DIA_VagrantLeader_RivalsSpySecondMeet_Condition()
{
	return RivalsMovedToSpy
		&& Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsFirstMeet)
		&& !RivalsConflict
		&& !RivalsNegotiationPrepared
		&& (RivalsResult == RIVALS_RESULT_NONE);
};

func void DIA_VagrantLeader_RivalsSpySecondMeet_Info()
{
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_2ND_MEET_00_07"); //Снова ты? Чего высматриваешь?
	AI_LogToDiary(TOPIC_RIVALS, "Эти двое теперь встали совсем близко к лагерю. Говорят, что охотятся на глорхов.");
	DIA_VagrantLeader_RivalsSpyLegendSnappers();
};

instance DIA_VagrantArcher_RivalsSpyWatchAscent (C_INFO)
{
	npc = NPC_VagrantArcher;
	nr = 1;
	condition = DIA_VagrantArcher_RivalsSpyWatchAscent_Condition;
	information = DIA_VagrantArcher_RivalsSpyWatchAscent_Info;
	permanent = false;
	important = false;
	description = "Что видно?";
};

func int DIA_VagrantArcher_RivalsSpyWatchAscent_Condition()
{
	return RivalsMovedToSpy
		&& !RivalsConflict
		&& Npc_GetDistToWP(self, "VAGRANT_SPY_02") < Dist_WaypointMid
		&& (RivalsResult == RIVALS_RESULT_NONE);
};

func void DIA_VagrantArcher_RivalsSpyWatchAscent_Info()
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

	AI_StopProcessInfos(self);
};


// -----------------------------------------------------------------------------
// Final negotiations at the camp
// -----------------------------------------------------------------------------

func void MIS_Rivals_PrepareNegotiation()
{

	if RivalsNegotiationPrepared
	|| MIS_Rivals_NegotiationStarted()
	|| (RivalsResult != RIVALS_RESULT_NONE)
	{
		return;
	};

	if Npc_IsDead(VagrantLeader) || Npc_IsDead(VagrantArcher)
	{
		return;
	};

	MIS_Rivals_SetTemporaryNeutral();

	if RivalsConflict && MIS_Rivals_BaronInitialReportTold() && MIS_Rivals_BaronHasCrossbow()
	{
		RivalsResult = RIVALS_RESULT_SHOT_BY_BARON;
		Npc_ExchangeRoutine(VagrantLeader, "shot");
		Npc_ExchangeRoutine(VagrantArcher, "shot");
		B_KillNpc(NPC_VagrantLeader);
		B_KillNpc(NPC_VagrantArcher);
		return;
	};

	Npc_ExchangeRoutine(VagrantLeader, "rivals_camp");
	Npc_ExchangeRoutine(VagrantArcher, "rivals_camp");
	AI_Teleport(VagrantLeader, "CAMP_VAGRANT_01");
	AI_Teleport(VagrantArcher, "CAMP_VAGRANT_02");
	RivalsNegotiationPrepared = true;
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
		&& MIS_Rivals_BothAlive()
		&& Npc_GetDistToNpc(VagrantLeader, Baron) <= PERC_DIST_DIALOG
		&& Npc_GetDistToNpc(VagrantArcher, Baron) <= PERC_DIST_DIALOG;
};

func void MIS_Rivals_RepairBaronRanged()
{
	if !Npc_HasItems(self, ItRw_Crossbow_Baron)
	|| Npc_HasEquippedRangedWeapon(self)
	|| Npc_HasReadiedRangedWeapon(self)
	{
		return;
	};

	if !Npc_GetInvItem(self, ItRw_Crossbow_Baron)
	{
		return;
	};

	item.flags = item.flags & ~ITEM_ACTIVE_LEGO;
	CALL_PtrParam(MEM_InstToPtr(item));
	CALL__thiscall(MEM_InstToPtr(self), oCNpc__EquipWeapon);

	MEM_Info(ConcatStrings("[RIVALS] Baron ranged repair equipped=", IntToString(Npc_GetRangedWeapon(self))));
};

func void MIS_Rivals_TRIA_NextBaron()
{
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Function(self, MIS_Rivals_RepairBaronRanged);
	TRIA_Wait();
};

func void MIS_Rivals_FinishRetreat()
{

	RivalsResult = RIVALS_RESULT_RETREATED;
	MIS_Rivals_Status = MIS_COMPLETED;
	RivalsNegotiationPrepared = false;
	MIS_Rivals_Retire(VagrantLeader);
	MIS_Rivals_Retire(VagrantArcher);
	Npc_ClearAIQueue(Baron);
	if !Npc_HasReadiedRangedWeapon(Baron) {
		AI_ReadyRangedWeapon(Baron);
	};
	
	AI_Output(Baron, null, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_02_10"); //Еще раз здесь появитесь - и вы покойники!
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_SUCCESS);
	AI_LogToDiary(TOPIC_RIVALS, "Барон выставил бродяг из лагеря под прицелом арбалета. Надеюсь, у них хватит ума не возвращаться.");
	AI_Wait(Baron, 5);
	AI_Output(Baron, null, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_03_10"); //Пусть только посмеют...
	AI_RemoveWeapon(Baron);
	AI_Function(Baron, MIS_Rivals_CancelTemporaryNeutral);
};

var int RivalsRetreatDialogueEnded;

func void MIS_Rivals_WaitForRetreatDialogueEnd()
{
	if (!InfoManager_HasFinished())
	|| TRIA_Running
	|| Npc_IsInState(Baron, ZS_Talk)
	|| hero.aivar[AIV_INVINCIBLE]
	|| hero.aivar[AIV_IMPORTANT]
	{
		RivalsRetreatDialogueEnded = false;
		return;
	};

	if !RivalsRetreatDialogueEnded
	{
		RivalsRetreatDialogueEnded = true;
		return;
	};

	RivalsRetreatDialogueEnded = false;
	FF_Remove(MIS_Rivals_WaitForRetreatDialogueEnd);
	MIS_Rivals_FinishRetreat();
};

func void DIA_Baron_RivalsNegotiateCrossbow()
{
	MIS_Rivals_TRIA_NextBaron();
	AI_TurnToNpc(self, VagrantLeader);
	AI_TurnToNpc(VagrantLeader, self);
	AI_TurnToNpc(VagrantArcher, self);
	AI_Function(self, DiaCAM_Update);
	AI_ReadyRangedWeapon(self);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_00_10"); //Может, болт в горле научит тебя хорошим манерам?
	AI_WaitTillEnd(VagrantLeader, self);
	AI_Output(VagrantLeader, self, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_01_07"); //Спокойно, спокойно...
	AI_WaitTillEnd(self, VagrantLeader);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_01_10"); //Я долго ждать не буду. Проваливайте!
	TRIA_Finish();
	AI_StopProcessInfos(self);

	RivalsRetreatDialogueEnded = false;
	FF_ApplyOnce(MIS_Rivals_WaitForRetreatDialogueEnd);
};

func void DIA_Baron_RivalsNegotiateMelee()
{

	MIS_Rivals_TRIA_NextBaron();
	AI_TurnToNpc(self, VagrantLeader);
	AI_TurnToNpc(VagrantLeader, self);
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_MELEE_01_07"); //Мы не хотим крови. Но твоя важная рожа просто нарывается!
	MIS_Rivals_TRIA_NextBaron();
	AI_DrawWeapon(self);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_MELEE_00_10"); //Я долго ждать не буду. Проваливайте!
	TRIA_Finish();
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Rivals_BaronStartsCampFight);
};

func void DIA_Baron_RivalsNegotiateBaronNo()
{

	MIS_Rivals_TRIA_NextBaron();
	AI_TurnToNpc(self, VagrantLeader);
	AI_TurnToNpc(VagrantLeader, self);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_00_10"); //Ни о каких долях речи быть не может.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_01_07"); //Я что, неясно выразился?
	MIS_Rivals_TRIA_NextBaron();
	AI_Function(self, DiaCAM_Update);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_02_10"); //Ты хоть понимаешь, с кем говоришь, щенок?
	TRIA_Next(VagrantArcher);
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

	MIS_Rivals_TRIA_NextBaron();
	AI_TurnToNpc(self, VagrantLeader);
	AI_TurnToNpc(VagrantLeader, self);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_PAYMENT_00_10"); //Так и что вам нужно?
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_PAYMENT_01_07"); //Вы лезете на корабль. И уже почти добрались до него.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_PAYMENT_02_07"); //Скажем так: вы нам - скромную долю, а мы забываем о той досадной неприятности.
	DIA_Baron_RivalsNegotiateBaronNo();
};

func void DIA_Baron_RivalsNegotiateLootShare()
{
	TRIA_Next(VagrantArcher);
	TRIA_Wait();
	AI_TurnToNpc(self, VagrantArcher); // tria swap magic (turn to Baron)
	AI_TurnToNpc(VagrantArcher, self); // tria swap magic (Baron turns to VagrantArcher)
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_01_12"); //Мы просто шли проверять свои ловушки.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_02_12"); //А у вас тут прямо восхождение на этот корабль.
	MIS_Rivals_TRIA_NextBaron();
	AI_TurnToNpc(self, VagrantLeader);
	AI_TurnToNpc(VagrantLeader, self);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_00_10"); //Так и что вы хотите?
	TRIA_Next(VagrantLeader);
	TRIA_Wait();
	AI_TurnToNpc(self, VagrantLeader); // tria swap magic (turn to Baron)
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_03_07"); //Мы пришли договориться. Тут все-таки наши угодья.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_04_07"); //Вы на корабль-то заберетесь. Но ведь все равно не сможете утащить все ценное сами.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_05_07"); //Отдайте нам скромную долю, и мы пойдем своей дорогой.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_06_12"); //Да, и вы нас больше не увидите.
	AI_LogToDiary(TOPIC_RIVALS, "Охотники явились в лагерь требовать долю с корабля. Так вот за какой дичью они сюда пришли!");
	DIA_Baron_RivalsNegotiateBaronNo();
};

func void DIA_Baron_RivalsNegotiateHeroGuiltyRage()
{
	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	RivalsHeroStartedCampFight = true;

	TRIA_Next(VagrantLeader);
	TRIA_Barrier();
	AI_TurnToNpc(hero, self);
	AI_TurnToNpc(self, hero);
	AI_TurnToNpc(VagrantArcher, hero);
	AI_TurnToNpc(Baron, hero);
	AI_DrawWeapon(hero);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_00_15"); //Скоро ты будешь просить о пощаде.
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_01_15"); //Посмотрим, чего ты стоишь в честном бою, трус.
	AI_LogToDiary(TOPIC_RIVALS, "Похоже, они не поняли с первого раза. Значит, будут молить о пощаде. В честном бою у них нет шансов.");
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_02_07"); //Наглая тварь! Что ты о себе возомнил?

	TRIA_Finish();
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Rivals_HeroStartsCampFight);
};

func void DIA_Baron_RivalsNegotiateHeroGuiltyAgree()
{

	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	AI_TurnToNpc(hero, self);
	AI_TurnToNpc(self, hero);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_AGREE_00_15"); //Это правда. И раз они сами явились - могу повторить.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_AGREE_01_07"); //Повторить? А что же ты в первый раз сбежал?
	MIS_Rivals_TRIA_NextBaron();
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_AGREE_02_10"); //Твое умение найти лишних неприятностей меня поражает.
	DIA_Baron_RivalsNegotiateHeroGuiltyRage();
};

func void DIA_Baron_RivalsNegotiateHeroGuiltyDisagree()
{
	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	AI_TurnToNpc(hero, self);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_DISAGREE_00_15"); //Зачем бы я мог лезть в неравный бой? Все было иначе.
	AI_TurnToNpc(hero, Baron);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_DISAGREE_01_15"); //Это они напали на меня. Решили, что я один и свидетелей не будет.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_DISAGREE_02_07"); //Брехня!
	DIA_Baron_RivalsNegotiateHeroGuiltyPayment();
};

func void DIA_Baron_RivalsNegotiateHeroGuilty()
{
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_HERO_GUILTY_00_10"); //Они говорят, ты напал на них. Это правда?
	TRIA_Next(VagrantArcher);
	AI_TurnToNpc(self, hero);
	AI_PointAtNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_HERO_GUILTY_01_12"); //Да, это был он!
	AI_StopPointAt(self);
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_HERO_GUILTY_02_07"); //Пришел к нам в лагерь и набросился на нас.
	AI_LogToDiary(TOPIC_RIVALS, "Они заявились к нам в лагерь и теперь рассказывают Барону, что я напал на них первым.");

	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	Info_AddChoice(DIA_Baron_RivalsNegotiate, "Это правда. И раз они сами явились - могу повторить.", DIA_Baron_RivalsNegotiateHeroGuiltyAgree);
	Info_AddChoice(DIA_Baron_RivalsNegotiate, "Зачем бы я мог лезть в неравный бой? Все было иначе.", DIA_Baron_RivalsNegotiateHeroGuiltyDisagree);
};

func void DIA_Baron_RivalsNegotiate_Info()
{
	if MIS_Rivals_Status != MIS_ACTIVE
	{
		MIS_Rivals_Status = MIS_ACTIVE;
		Log_CreateTopic(TOPIC_RIVALS, LOG_MISSION);
		Log_SetTopicStatus(TOPIC_RIVALS, LOG_RUNNING);
		AI_LogToDiary(TOPIC_RIVALS, "Когда я подошел к лагерю - там Барон говорил с двумя незнакомцами. Какие-то бродяги.");
	};
	
	AI_EquipBestMeleeWeapon(Baron);
	AI_EquipBestRangedWeapon(Baron);

	TRIA_Invite(VagrantLeader);
	TRIA_Invite(VagrantArcher);
	TRIA_Start();

	if RivalsConflict {	
		DIA_Baron_RivalsNegotiateHeroGuilty();
	} else {
		DIA_Baron_RivalsNegotiateLootShare();
	};
};


// -----------------------------------------------------------------------------
// Quest endings
// -----------------------------------------------------------------------------

instance DIA_Baron_RivalsDefeatedEnding (C_INFO)
{
	npc = NPC_Baron;
	nr = 0;
	condition = DIA_Baron_RivalsDefeatedEnding_Condition;
	information = DIA_Baron_RivalsDefeatedEnding_Info;
	permanent = false;
	important = true;
};

func int DIA_Baron_RivalsDefeatedEnding_Condition()
{
	return ((RivalsResult == RIVALS_RESULT_CAMP_DEFEAT) && MIS_Rivals_BothDead())
		|| (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_BARON);
};

func void DIA_Baron_RivalsDefeatedEnding_Conclusion()
{
	// TODO: what if initial report was never told to Baron?
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_ENDING_00_10"); //Да, они точно тут не охотились. Очевидно, пришли за грузом с корабля.
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_ENDING_01_10"); //Я надеюсь, что теперь уж никто не пойдет по нашим следам.
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_SUCCESS);
	MIS_Rivals_Status = MIS_COMPLETED;
};

func void DIA_Baron_RivalsDefeatedEnding_Info()
{
	if RivalsHeroStartedCampFight || (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_BARON)
	{
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_HERO_RAGE_00_10"); //На этот раз повезло! Но какого черта ты их спровоцировал?
		AI_Output(hero, self, "DIA_BARON_RIVALS_DEFEATED_HERO_RAGE_01_15"); //Если драки не избежать, то...
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_HERO_RAGE_02_10"); //Знаю я, знаю! Можешь не продолжать.
		AI_LogToDiary(TOPIC_RIVALS, "С бродягами покончено. Драки было не избежать.");
	}
	else
	{
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_BARON_RAGE_00_10"); //Сраные мародеры! На что они только надеялись?
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_BARON_RAGE_01_10"); //Отдать им долю? Их доля - висеть на петле. Жаль, что я этого не увижу.
		AI_LogToDiary(TOPIC_RIVALS, "С бродягами покончено. Барон явно не был настроен вести переговоры.");
	};

	DIA_Baron_RivalsDefeatedEnding_Conclusion();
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
	return (RivalsResult == RIVALS_RESULT_SHOT_BY_BARON)
		&& MIS_Rivals_BothDead();
};

func void DIA_Baron_RivalsDefeatedCrossbow_Info()
{
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_00_10"); //Эти проходимцы пытались обойти меня.
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_01_10"); //Как бы не так!
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_02_10"); //Пришлось выпустить пару болтов.
	AI_Output(hero, self, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_03_15"); //Жуть какая.
	AI_LogToDiary(TOPIC_RIVALS, "С бродягами покончено. Барон застрелил их из арбалета на подходе к лагерю.");
	DIA_Baron_RivalsDefeatedEnding_Conclusion();
};


// -----------------------------------------------------------------------------
// Debug reset
// -----------------------------------------------------------------------------

func void MIS_Debug_Clear_Rivals()
{
	FF_Remove(MIS_Rivals_Monitor);
	FF_Remove(MIS_Rivals_WaitForRetreatDialogueEnd);
	RivalsRetreatDialogueEnded = false;

	RivalsLegend = RIVALS_LEGEND_NONE;
	RivalsConflict = false;
	RivalsHeroStartedCampFight = false;
	RivalsMovedToSpy = false;
	RivalsNegotiationPrepared = false;
	RivalsResult = RIVALS_RESULT_NONE;
	MIS_Rivals_Status = MIS_INACTIVE;

	RivalsBaronEarlyDefeatCommentDone = false;
	RivalsBaronKilledVagrant = false;
	RivalsBaronSpyCommentDone = false;
	RivalsRiggerEarlyDefeatCommentDone = false;
	RivalsRiggerLegendCommentDone = false;
	RivalsRiggerBaronCommentDone = false;
	RivalsRiggerFinalCommentDone = false;

	MIS_Debug_SetKnowsInfo(DIA_VagrantLeader_RivalsFirstMeet, false);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_RivalsHermitComment, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsInitialPeaceful, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsInitialAggressive, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsInitialPeaceful, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsInitialAggressive, false);
	MIS_Debug_SetKnowsInfo(DIA_VagrantLeader_RivalsSpyFirstMeet, false);
	MIS_Debug_SetKnowsInfo(DIA_VagrantLeader_RivalsSpySecondMeet, false);
	MIS_Debug_SetKnowsInfo(DIA_VagrantArcher_RivalsSpyWatchAscent, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNegotiate, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsDefeatedEnding, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsDefeatedCrossbow, false);
};

func void MIS_Debug_Enter_RivalsNegotiation_Conflict()
{
	MIS_Debug_Clear_Rivals();

	RivalsLegend = RIVALS_LEGEND_NONE;
	RivalsConflict = true;
	RivalsMovedToSpy = true;
	MIS_Rivals_Status = MIS_ACTIVE;
	MIS_Debug_SetKnowsInfo(DIA_VagrantLeader_RivalsFirstMeet, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsInitialAggressive, true);

	MIS_Rivals_StartMonitor();
	MIS_Rivals_PrepareNegotiation();
	AI_Teleport(hero, "CAMP_REACHED_BARON");
};

func void MIS_Debug_Enter_RivalsNegotiation_Peaceful()
{
	MIS_Debug_Clear_Rivals();

	RivalsLegend = RIVALS_LEGEND_TRUTH;
	RivalsConflict = false;
	RivalsMovedToSpy = true;
	MIS_Rivals_Status = MIS_ACTIVE;
	MIS_Debug_SetKnowsInfo(DIA_VagrantLeader_RivalsFirstMeet, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsInitialPeaceful, true);

	MIS_Rivals_StartMonitor();
	MIS_Rivals_PrepareNegotiation();
	AI_Teleport(hero, "CAMP_REACHED_BARON");
};

func void MIS_Debug_Finish_Rivals()
{
	FF_Remove(MIS_Rivals_Monitor);

	RivalsLegend = RIVALS_LEGEND_TRUTH;
	RivalsConflict = true;
	RivalsHeroStartedCampFight = false;
	RivalsMovedToSpy = true;
	RivalsNegotiationPrepared = true;
	RivalsResult = RIVALS_RESULT_CAMP_DEFEAT;
	MIS_Rivals_Status = MIS_COMPLETED;

	RivalsBaronEarlyDefeatCommentDone = false;
	RivalsBaronSpyCommentDone = true;
	RivalsRiggerEarlyDefeatCommentDone = false;
	RivalsRiggerLegendCommentDone = true;
	RivalsRiggerBaronCommentDone = false;
	RivalsRiggerFinalCommentDone = false;

	MIS_Debug_SetKnowsInfo(DIA_VagrantLeader_RivalsFirstMeet, true);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_RivalsHermitComment, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsInitialPeaceful, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsInitialAggressive, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsInitialPeaceful, false);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_RivalsInitialAggressive, false);
	MIS_Debug_SetKnowsInfo(DIA_VagrantLeader_RivalsSpyFirstMeet, false);
	MIS_Debug_SetKnowsInfo(DIA_VagrantLeader_RivalsSpySecondMeet, true);
	MIS_Debug_SetKnowsInfo(DIA_VagrantArcher_RivalsSpyWatchAscent, false);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsNegotiate, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsDefeatedEnding, true);
	MIS_Debug_SetKnowsInfo(DIA_Baron_RivalsDefeatedCrossbow, false);
};

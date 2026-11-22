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
			AI_LogToDiary(TOPIC_RIVALS, "Przy statku pojawi³o siê dwóch obcych. Tacy rozumiej¹ tylko si³ê, wiêc nie ma sensu z nimi rozmawiaæ. Muszê ostrzec Barona.");
		};
		MIS_Rivals_SetPermanentHostile();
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
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Nie jestem z tego statku. Ale w³aœnie próbujê siê na niego dostaæ.", DIA_VagrantLeader_RivalsHeroLegendReach);
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Nie jestem z tego statku. Trafi³em tu przypadkiem.", DIA_VagrantLeader_RivalsHeroLegendNaive);
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Tak, uda³o mi siê prze¿yæ katastrofê.", DIA_VagrantLeader_RivalsHeroLegendSurvived);
};

func void DIA_VagrantLeader_RivalsFirstMeet_Info()
{
	MIS_Rivals_Status = MIS_ACTIVE;


	AI_TurnToNpc(VagrantArcher, hero);
	TRIA_Invite(VagrantArcher);
	TRIA_Start();

	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_00_07"); //Stój no! A to dopiero. Myœla³em, ¿e nikogo tu nie ma.
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_FIRST_MEET_01_15"); //Szczerze mówi¹c, te¿ tak myœla³em.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_02_07"); //A my...

	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_03_12"); //A my tu polujemy! Dzika okolica, zwierzyny pe³no, a ludzi siê jeszcze nie boi.

	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_04_07"); //Jak tu szliœmy, patrzymy, a tu statek na skale!
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_05_07"); //A ty co, ocala³eœ z tego statku?
	Log_CreateTopic(TOPIC_RIVALS, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_RUNNING);
	AI_LogToDiary(TOPIC_RIVALS, "Na cyplu spotka³em dwóch ludzi. Mówi¹, ¿e poluj¹. Próbowali siê dowiedzieæ, czy jestem ze statku. Muszê ostrzec Barona.");

	DIA_VagrantLeader_RivalsFirstMeet_AddChoices();
};

func void DIA_VagrantLeader_RivalsHeroLegendReach()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_REACH_00_15"); //Nie jestem z tego statku. Ale w³aœnie próbujê siê na niego dostaæ.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_REACH_01_07"); //Na statek? Chcesz go ograbiæ, co?

	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Mamy tu zadanie.", DIA_VagrantLeader_RivalsHeroLegendTruth);
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Czemu nie.", DIA_VagrantLeader_RivalsHeroLegendLooting);
};

func void DIA_VagrantLeader_RivalsHeroLegendTruth()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_TRUTH;

	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_00_15"); //Mamy tu zadanie. Musimy dostaæ siê na statek i odzyskaæ wa¿ny ³adunek.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_01_12"); //My?
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_02_07"); //Zadanie, powiadasz? A co to za ³adunek?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_03_15"); //Szczerze mówi¹c, sam nie znam szczegó³ów.
	AI_LogToDiary(TOPIC_RIVALS, "Powiedzia³em im prawdê, ¿e nie jestem tu sam i ¿e mamy tajne zadanie. Sam zreszt¹ nie znam wszystkich szczegó³ów. O dziwo, ta odpowiedŸ im wystarczy³a.");
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_04_07"); //No, piêknie!
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_05_07"); //Dobra, nie chcesz mówiæ, to nie mów.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_06_12"); //Dosyæ gadania. Czas ruszyæ na zwierzynê.

	TRIA_Next(VagrantLeader);
	TRIA_Finish();
	AI_StopProcessInfos(self);
};

func void DIA_VagrantLeader_RivalsHeroLegendLooting()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_LOOTING;

	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_00_15"); //£adunek na statku jest nietkniêty. Czemu nie.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_01_12"); //I jak siê do niego dostaniesz? Przecie¿ statek tkwi na ska³ach.
	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_02_15"); //Jest z nami powroŸnik. On znajdzie sposób, ¿eby siê tam dostaæ.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_03_07"); //To nie jesteœ sam?
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_04_12"); //Jesteœcie szabrownikami? Przecie¿ ten ³adunek ma w³aœciciela.
	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_05_15"); //W³aœciciel ju¿ karmi ryby na dnie morza.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_LOOTING_06_12"); //No, piêknie!
	AI_LogToDiary(TOPIC_RIVALS, "Poda³em siê za szabrownika. Lepsze to ni¿ opowiadanie o tajnym zadaniu, o którym sam niewiele wiêcej wiem.");

	TRIA_Next(VagrantLeader);
	TRIA_Finish();
	AI_StopProcessInfos(self);
};

func void DIA_VagrantLeader_RivalsAttackHeroInCamp()
{

	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_00_07"); //A wiêc tak?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_01_07"); //No i co?
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_02_12"); //Czas z tym skoñczyæ.
	TRIA_Finish();
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Rivals_StartInitialFightDelayed);
};

func void DIA_VagrantLeader_RivalsHeroLegendNaive()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_NAIVE;

	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_00_15"); //Nie jestem z tego statku. Trafi³em tu przypadkiem.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_01_12"); //Przypadkiem? Tutaj?
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_02_07"); //Tutaj nikt nie trafia przypadkiem.
	AI_Output(other, self, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_03_15"); //To musia³em mieæ wyj¹tkowe szczêœcie.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_HERO_LEGEND_NAIVE_04_12"); //Jak na to spojrzeæ.
	AI_LogToDiary(TOPIC_RIVALS, "Uda³em g³upka. Powiedzia³em, ¿e tylko têdy przechodzi³em. Wygl¹da na to, ¿e zaatakowaliby pierwszego lepszego przechodnia.");

	DIA_VagrantLeader_RivalsAttackHeroInCamp();
};

func void DIA_VagrantLeader_RivalsHeroLegendSurvived()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_00_15"); //Tak, uda³o mi siê prze¿yæ katastrofê.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_01_07"); //I ani zadrapania! Ale masz szczêœcie!
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_02_12"); //A co siê w³aœciwie sta³o ze statkiem?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_03_15"); //Taki sztorm by³! Rzuci³o nas na rafê.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_04_07"); //A ilu was jeszcze prze¿y³o?

	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Wielu prze¿y³o.", DIA_VagrantLeader_RivalsHeroLegendWreckMoreSurvivors);
	Info_AddChoice(DIA_VagrantLeader_RivalsFirstMeet, "Tylko ja prze¿y³em.", DIA_VagrantLeader_RivalsHeroLegendWreckOnlySurvivor);
};

func void DIA_VagrantLeader_RivalsHeroLegendWreckMoreSurvivors()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_SURVIVORS;

	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_00_15"); //Wielu prze¿y³o. Ca³e szczêœcie, ¿e statek siê nie rozpad³, póki by³ na wodzie.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_01_07"); //A gdzie reszta?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_02_15"); //Zostali w obozie. Poszed³em przodem siê rozejrzeæ.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_03_12"); //Potrzebujecie pomocy?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_04_15"); //Sami sobie poradzimy. Nie jest tak Ÿle.
	AI_LogToDiary(TOPIC_RIVALS, "Poda³em siê za jednego z rozbitków. Niech myœl¹, ¿e jest nas tu wiêcej.");

	TRIA_Finish();
	AI_StopProcessInfos(self);
};

func void DIA_VagrantLeader_RivalsHeroLegendWreckOnlySurvivor()
{

	Info_ClearChoices(DIA_VagrantLeader_RivalsFirstMeet);
	RivalsLegend = RIVALS_LEGEND_ALONE;

	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_00_15"); //Tylko ja prze¿y³em. Mia³em szczêœcie.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_01_07"); //Ca³kiem sam?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_02_15"); //Jak widzisz.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_03_12"); //Ale z ciebie szczêœciarz!
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_04_07"); //I nikt nie wie, ¿e tu jesteœ?
	AI_LogToDiary(TOPIC_RIVALS, "Poda³em siê za jedynego ocala³ego ze statku. Chyba niepotrzebnie.");
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_05_15"); //A co ciê to obchodzi?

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
	description = "Niedaleko, na cyplu, rozbili siê myœliwi.";
};

func int DIA_Hermit_RivalsHermitComment_Condition()
{
	return MIS_Rivals_Status == MIS_ACTIVE 
	       && (Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsFirstMeet) || Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsSpySecondMeet))
		   && !!RivalsConflict;
};

func void DIA_Hermit_RivalsHermitComment_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_00_15"); //Niedaleko, na cyplu, rozbili siê myœliwi.
	AI_Output(self, other, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_01_04"); //Myœliwych tu nie bywa.
	AI_Output(hero, self, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_02_15"); //Mówi¹, ¿e przyszli, bo okolica dzika i zwierzyny du¿o.
	AI_Output(self, other, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_03_04"); //Ludzie ró¿ne rzeczy mówi¹. A ty ³ykasz wszystko, co ci powiedz¹!
	AI_Output(self, other, "DIA_HERMIT_RIVALS_HERMIT_COMMENT_04_04"); //Wiedzia³em, ¿e siê zlec¹ do tego statku. Wiedzia³em!
	AI_LogToDiary(TOPIC_RIVALS, "Pustelnik mówi, ¿e w tych stronach nie bywa myœliwych. Uwa¿a, ¿e przyszli po ³up ze statku.");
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
	description = "Spotka³em dwóch myœliwych.";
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
	description = "Spotka³em dwóch w³óczêgów.";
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
	description = "Co do w³óczêgów...";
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
			Info_AddChoice(DIA_Baron_RivalsComments, "Nie bêd¹ nam przeszkadzaæ.", DIA_Baron_RivalsNotifyAggressiveDefeated);
		};
	};

	if !RivalsBaronSpyCommentDone
	&& MIS_Rivals_SpyMet()
	&& !RivalsConflict
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Baron_RivalsComments, "Obserwuj¹ nas.", DIA_Baron_RivalsNotifySpy);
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
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_COMMENT_MORE_00_15"); //Co do w³óczêgów...
	DIA_Baron_RivalsComments_CheckChoices(true);
};

func void DIA_Baron_RivalsComments_Back()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
};

func void DIA_Baron_RivalsNotifyPeaceful()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_00_15"); //Spotka³em dwóch myœliwych.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_01_10"); //Myœliwych? Sk¹d tu siê wziêli?
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_02_15"); //Nie wiem, mo¿e przyszli z zachodu?
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_03_10"); //Nie potrzebujemy tu wœcibskich oczu. Zostaw tych w³óczêgów w spokoju.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_PEACEFUL_04_10"); //Jeœli spróbuj¹ siê dobraæ do statku, trzeba im bêdzie wyjaœniæ, ¿e nikt tu na nich nie czeka.
	AI_LogToDiary(TOPIC_RIVALS, "Opowiedzia³em Baronowi o myœliwych. Kaza³ zostawiæ ich w spokoju, przynajmniej dopóki sami nie spróbuj¹ siê dostaæ na statek.");

};

func void DIA_Baron_RivalsNotifySpy()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_00_15"); //Obserwuj¹ nas.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_01_10"); //Czego oni, do cholery, chc¹?
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_02_15"); //Mówi¹, ¿e tropi¹ zêbacza.
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_03_15"); //Ale przy okazji patrz¹, jak Wêze³ siê wspina.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_04_10"); //Nic dobrego dla nas. W najlepszym razie wœcibscy gapie. A mo¿e sami s¹ szabrownikami.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_SPY_05_10"); //Stawiam na to drugie. Miej siê na bacznoœci.
	AI_LogToDiary(TOPIC_RIVALS, "Baron te¿ s¹dzi, ¿e ci dwaj to szabrownicy, którzy przyszli ograbiæ statek. Wiedz¹ ju¿, którêdy Wêze³ wytycza drogê. Trzeba mieæ oczy szeroko otwarte.");

	RivalsBaronSpyCommentDone = true;
};

func void DIA_Baron_RivalsNotifyAggressiveDefeated()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_00_15"); //Nie bêd¹ nam przeszkadzaæ. Zadba³em o to.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_01_10"); //Ty? Sam pokona³eœ dwóch?
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_02_15"); //£atwo nie by³o, ale w grê wchodzi³o moje ¿ycie.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_03_10"); //Mam nadziejê, ¿e nie karmisz mnie bajkami.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_DEFEATED_04_10"); //Ale jeœli naprawdê tak by³o, to zas³ugujesz na szacunek.
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_SUCCESS);
	AI_LogToDiary(TOPIC_RIVALS, "Sam rozprawi³em siê z w³óczêgami i zda³em z tego sprawê Baronowi. O jeden k³opot mniej.");

	RivalsBaronEarlyDefeatCommentDone = true;
	MIS_Rivals_Status = MIS_COMPLETED;
};

func void DIA_Baron_RivalsNotifyAggressive()
{
	Info_ClearChoices(DIA_Baron_RivalsComments);
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_00_15"); //Spotka³em dwóch w³óczêgów.
	if Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsFirstMeet) || Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsSpyFirstMeet)
	{
		AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_01_15"); //Próbowali mnie wypytaæ o statek, a potem mnie zaatakowali.
	};
	AI_Output(hero, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_02_15"); //Krótko mówi¹c, nie dogadaliœmy siê. Dosz³o do bójki.
	AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_03_10"); //Kto by pomyœla³? Szabrownicy ju¿ tu s¹.
	if (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_PC)
	{
		DIA_Baron_RivalsNotifyAggressiveDefeated();
	}
	else
	{
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_00_10"); //I uciek³eœ?
		AI_Output(other, self, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_01_15"); //By³o ich dwóch.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_02_10"); //Mam nadziejê, ¿e teraz rozumiesz, czemu lepiej nie w³óczyæ siê tu samemu.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_03_10"); //A jeœli siê tu zbli¿¹, powitamy ich z broni¹ w rêku.
		AI_Output(self, other, "DIA_BARON_RIVALS_NOTIFY_BARON_AGGRESSIVE_RUNAWAY_04_10"); //Drogê st¹d dobrze widaæ. Nie przemkn¹ niezauwa¿eni.
		AI_LogToDiary(TOPIC_RIVALS, "Ostrzeg³em Barona i opowiedzia³em mu o bójce. Bêdzie mia³ oko na drogê do obozu. Jeœli w³óczêdzy spróbuj¹ siê dostaæ na statek, przywitamy ich z broni¹ w rêku.");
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
	description = "Spotka³em dwóch myœliwych.";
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
	description = "Spotka³em dwóch w³óczêgów.";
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
	description = "Co do w³óczêgów...";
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
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Ju¿ nam nie bêd¹ przeszkadzaæ.", DIA_Rigger_RivalsNotifyAggressiveDefeated);
		};
	};

	if !RivalsRiggerLegendCommentDone
	&& (RivalsLegend == RIVALS_LEGEND_SURVIVORS)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Poda³em siê za rozbitka.", DIA_Rigger_RivalsCommentSurvivors);
		};
	};

	if !RivalsRiggerLegendCommentDone
	&& ((RivalsLegend == RIVALS_LEGEND_TRUTH) || (RivalsLegend == RIVALS_LEGEND_LOOTING))
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Pytali, ilu ludzi jest ze mn¹.", DIA_Rigger_RivalsCommentTruth);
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
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Baron kaza³ zostawiæ ich w spokoju.", DIA_Rigger_RivalsCommentBaron);
		};
	};

	if (RivalsResult == RIVALS_RESULT_SHOT_BY_BARON)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Baron ich zastrzeli³.", DIA_Rigger_RivalsCrossbowComment);
		};
	};

	if (RivalsResult == RIVALS_RESULT_CAMP_DEFEAT)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Wykoñczyliœmy ich.", DIA_Rigger_RivalsKilledCampComment);
		};
	};

	if (RivalsResult == RIVALS_RESULT_RETREATED)
	{
		hasChoices = true;
		if addChoices
		{
			Info_AddChoice(DIA_Rigger_RivalsCommentMore, "Woleli siê st¹d wynieœæ.", DIA_Rigger_RivalsRetiredComment);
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
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_COMMENT_MORE_00_15"); //Co do w³óczêgów...
	DIA_Rigger_RivalsCommentMore_CheckChoices(true);
};

func void DIA_Rigger_RivalsCommentMore_Back()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
};

func void DIA_Rigger_RivalsNotifyPeaceful()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_00_15"); //Spotka³em dwóch myœliwych.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_01_05"); //A na co poluj¹? Na skrzynie ze statku?
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_02_15"); //Myœlisz, ¿e to zwykli w³óczêdzy i te¿ chc¹ siê dostaæ na statek?
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_PEACEFUL_03_05"); //Sam pomyœl, co jest wiêcej warte: parê wilczych skór czy z³oto z ³adowni?

};

func void DIA_Rigger_RivalsNotifyAggressiveDefeated()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_00_15"); //Ju¿ nam nie bêd¹ przeszkadzaæ.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_01_05"); //Co, zabi³eœ ich?
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_02_05"); //Dobra, wolê nie wiedzieæ.

	RivalsRiggerEarlyDefeatCommentDone = true;
};

func void DIA_Rigger_RivalsNotifyAggressive()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);

	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_00_15"); //Spotka³em dwóch w³óczêgów.
	if Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsFirstMeet) || Npc_KnowsInfo(hero, DIA_VagrantLeader_RivalsSpyFirstMeet)
	{
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_01_15"); //Chcieli siê czegoœ dowiedzieæ o katastrofie, a potem mnie zaatakowali!
	};
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_02_15"); //Krótko mówi¹c, nie dogadaliœmy siê. Dosz³o do bójki.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_03_05"); //Jasne! Te¿ przyszli po ³up ze statku.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_04_05"); //I co? Uciek³eœ?

	if (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_PC)
	{
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_05_15"); //Sk¹d ci to przysz³o do g³owy? Nie uciek³em.
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_00_15"); //Ju¿ nam nie bêd¹ przeszkadzaæ.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_01_05"); //Co, zabi³eœ ich?
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_DEFEATED_02_05"); //Dobra, wolê nie wiedzieæ.
		RivalsRiggerEarlyDefeatCommentDone = true;
	}
	else
	{
		AI_Output(hero, self, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_00_15"); //By³o ich dwóch. Ty byœ nie uciek³?
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_01_05"); //Te¿ bym uciek³.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_02_05"); //Tylko co teraz? Mamy siê wiecznie ogl¹daæ za siebie?
		AI_PlayAni(self, "R_SCRATCHHEAD");
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_03_05"); //Ju¿ wiem! Przecie¿ nasz Baron tak lubi rozkazywaæ.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_NOTIFY_RIGGER_AGGRESSIVE_RUNAWAY_04_05"); //To niech on siê tym zajmie.
	};

};

func void DIA_Rigger_RivalsCommentSurvivors()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_00_15"); //Poda³em siê za rozbitka.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_01_15"); //Uwierzyli. Pytali, ilu ludzi prze¿y³o.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_02_05"); //Czyli licz¹, ile g³ów stoi miêdzy nimi a statkiem.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_03_15"); //Powiedzia³em, ¿e wielu prze¿y³o.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_04_05"); //S³usznie. Mo¿e teraz strach ich obleci i nie podejd¹ bli¿ej.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_SURVIVORS_05_05"); //Tylko ich tu brakowa³o.

	RivalsRiggerLegendCommentDone = true;
	DIA_Rigger_RivalsCommentMore_CheckChoices(true);
};

func void DIA_Rigger_RivalsCommentTruth()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_00_15"); //Pytali, ilu ludzi jest ze mn¹.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_01_05"); //Czyli licz¹, ile g³ów stoi miêdzy nimi a statkiem.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_02_15"); //Powiedzia³em, ¿e nie jestem sam.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_TRUTH_03_05"); //Mo¿e to trochê ostudzi ich zapa³.

	RivalsRiggerLegendCommentDone = true;
	DIA_Rigger_RivalsCommentMore_CheckChoices(true);
};

func void DIA_Rigger_RivalsCommentBaron()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_BARON_00_15"); //Baron kaza³ zostawiæ ich w spokoju.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_BARON_01_05"); //Nie chce sobie dok³adaæ k³opotów. Mo¿na go zrozumieæ.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_RIGGER_COMMENT_BARON_02_15"); //A ty co myœlisz?

	if HarpiesAttackedCamp
	{
		AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_OPINION_GO_FIRST_00_05"); //Myœlê, ¿e robi siê gor¹co. Teraz jeszcze trzeba siê ogl¹daæ za siebie.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_OPINION_GO_FIRST_01_05"); //Najpierw harpie, teraz ci „myœliwi”. Co dalej?
	}
	else
	{
		AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_OPINION_BARON_GUARDS_00_05"); //Nie wiem. Baron siedzi w obozie i na nic siê nie przydaje.
		AI_Output(self, other, "DIA_RIGGER_RIVALS_RIGGER_OPINION_BARON_GUARDS_01_05"); //Niech chocia¿ trzyma kuszê w pogotowiu!
	};

	RivalsRiggerBaronCommentDone = true;
	DIA_Rigger_RivalsCommentMore_CheckChoices(true);
};

func void DIA_Rigger_RivalsCrossbowComment()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_CROSSBOW_COMMENT_00_15"); //Baron ich zastrzeli³.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_CROSSBOW_COMMENT_01_05"); //A¿ ciarki przechodz¹. Sam nie wiem, kogo bardziej powinienem siê baæ.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_CROSSBOW_COMMENT_02_05"); //Dwóch obcych czy jednego „dobrego znajomego” z kusz¹.

	RivalsRiggerFinalCommentDone = true;
};

func void DIA_Rigger_RivalsKilledCampComment()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_00_15"); //Wykoñczyliœmy ich.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_01_15"); //Przyszli do naszego obozu i za¿¹dali czêœci ³upu.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_02_15"); //Negocjacje by³y... doœæ burzliwe.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_03_05"); //Szczerze mówi¹c, nie s¹dzi³em, ¿e ktokolwiek poza nami dotrze w tak¹ g³uszê.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_KILLED_CAMP_COMMENT_04_05"); //Dzieñ siê jeszcze nie skoñczy³, a tu ju¿ dwa trupy. Okropnoœæ.

	RivalsRiggerFinalCommentDone = true;
};

func void DIA_Rigger_RivalsRetiredComment()
{
	Info_ClearChoices(DIA_Rigger_RivalsCommentMore);
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_00_15"); //Woleli siê st¹d wynieœæ.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_01_15"); //Najpierw przyszli do obozu po swoj¹ czêœæ ³upu. Dopiero potem zrozumieli, ¿e przewaga jest po naszej stronie.
	AI_Output(hero, self, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_02_15"); //Baron zmusi³ ich do z³o¿enia broni i przepêdzi³.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_03_05"); //No tak. Przynajmniej oby³o siê bez rozlewu krwi.
	AI_Output(self, other, "DIA_RIGGER_RIVALS_DEFEATED_RETIRED_COMMENT_04_05"); //Oby tylko nie urz¹dzili na nas zasadzki w drodze powrotnej.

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

	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_00_07"); //Co tu robisz?
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_01_15"); //Móg³bym zapytaæ o to samo.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_02_07"); //Polujemy tu.
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_03_15"); //Tak daleko?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_04_07"); //Dobre miejsce, zwierzyny pe³no. Jest po co zapolowaæ.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_05_07"); //A tyœ pewnie jeden z szabrowników. Wspinacie siê na statek?
	Log_CreateTopic(TOPIC_RIVALS, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_RUNNING);
	AI_LogToDiary(TOPIC_RIVALS, "Spotka³em dwóch myœliwych. Zauwa¿yli ju¿, ¿e próbujemy dostaæ siê na statek. Czy przyszli po ten sam ³up?");

	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	Info_AddChoice(DIA_VagrantLeader_RivalsSpyFirstMeet, "Tak, wspinamy siê.", DIA_VagrantLeader_RivalsSpyFirstMeetHonest);
	Info_AddChoice(DIA_VagrantLeader_RivalsSpyFirstMeet, "Nie twój interes.", DIA_VagrantLeader_RivalsSpyFirstMeetBrave);
};

func void DIA_VagrantLeader_RivalsSpyLegendSnappers()
{
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_LEGEND_SNAPPERS_00_07"); //IdŸ dalej. Sp³oszysz nam ca³¹ zwierzynê.
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_LEGEND_SNAPPERS_01_15"); //A na co tu polujecie?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_LEGEND_SNAPPERS_02_07"); //Na zêbacze. Na twoim miejscu trzyma³bym siê z daleka.
	AI_StopProcessInfos(self);
};

func void DIA_VagrantLeader_RivalsSpyFirstMeetHonest()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_00_15"); //Tak, wspinamy siê.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_01_07"); //Czyli dorabiacie siê na cudzym nieszczêœciu?
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_02_15"); //A tobie co do tego?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_HONEST_03_07"); //A tak naprawdê to mnie to gówno obchodzi.
	DIA_VagrantLeader_RivalsSpyLegendSnappers();
};

func void DIA_VagrantLeader_RivalsSpyFirstMeetBrave()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_00_15"); //Nie twój interes.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_01_07"); //Co za maniery! Skróciæ ci jêzyk?

	Info_AddChoice(DIA_VagrantLeader_RivalsSpyFirstMeet, "Spróbuj, jeœli masz odwagê.", DIA_VagrantLeader_RivalsSpyFirstMeetBraveFight);
	Info_AddChoice(DIA_VagrantLeader_RivalsSpyFirstMeet, "Daj spokój.", DIA_VagrantLeader_RivalsSpyFirstMeetBraveIgnore);
};

func void DIA_VagrantLeader_RivalsSpyFirstMeetBraveFight()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_FIGHT_00_15"); //Spróbuj, jeœli masz odwagê.
	AI_DrawWeapon(hero);
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Rivals_StartInitialFightDelayed);
};

func void DIA_VagrantLeader_RivalsSpyFirstMeetBraveIgnore()
{
	Info_ClearChoices(DIA_VagrantLeader_RivalsSpyFirstMeet);
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_00_15"); //Daj spokój.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_01_07"); //To po co siê stawiasz? Przecie¿ sam widzê, ¿e wspinacie siê na statek.
	AI_Output(hero, self, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_02_15"); //I?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_1ST_MEET_BRAVE_IGNORE_03_07"); //I nic.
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
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_SPY_2ND_MEET_00_07"); //Znowu ty? Czego wypatrujesz?
	AI_LogToDiary(TOPIC_RIVALS, "Ci dwaj rozbili siê teraz tu¿ przy obozie. Twierdz¹, ¿e poluj¹ na zêbacze.");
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
	description = "Co widaæ?";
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
	AI_Output(hero, self, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_00_15"); //Co widaæ?
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_01_12"); //Jak jeden spryciarz wspina siê po linach do statku.

	if (RivalsLegend == RIVALS_LEGEND_SURVIVORS)
	{
		AI_Output(self, other, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_02_12"); //Czyli ¿aden z ciebie rozbitek.
		AI_Output(self, other, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_03_12"); //A statek zamierzacie ograbiæ.
	}
	else if ((RivalsLegend == RIVALS_LEGEND_TRUTH)
	      || (RivalsLegend == RIVALS_LEGEND_LOOTING))
	{
		AI_Output(self, other, "DIA_VAGRANT2_RIVALS_SPY_WATCH_ASCENT_04_12"); //Widzê, ¿e nieŸle siê przygotowaliœcie.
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
	
	AI_Output(Baron, null, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_02_10"); //Jeszcze raz siê tu poka¿ecie, a bêdziecie trupami!
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_SUCCESS);
	AI_LogToDiary(TOPIC_RIVALS, "Baron przepêdzi³ w³óczêgów z obozu, mierz¹c do nich z kuszy. Oby mieli doœæ rozumu, ¿eby nie wracaæ.");
	AI_Wait(Baron, 5);
	AI_Output(Baron, null, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_03_10"); //Niech no tylko spróbuj¹...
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
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_00_10"); //Mo¿e be³t w gardle nauczy ciê dobrych manier?
	AI_WaitTillEnd(VagrantLeader, self);
	AI_Output(VagrantLeader, self, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_01_07"); //Spokojnie, spokojnie...
	AI_WaitTillEnd(self, VagrantLeader);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_CROSSBOW_01_10"); //Nie bêdê d³ugo czeka³. Wynocha!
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
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_MELEE_01_07"); //Nie chcemy rozlewu krwi. Ale ta twoja nadêta gêba a¿ siê prosi o guza!
	MIS_Rivals_TRIA_NextBaron();
	AI_DrawWeapon(self);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_MELEE_00_10"); //Nie bêdê d³ugo czeka³. Wynocha!
	TRIA_Finish();
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Rivals_BaronStartsCampFight);
};

func void DIA_Baron_RivalsNegotiateBaronNo()
{

	MIS_Rivals_TRIA_NextBaron();
	AI_TurnToNpc(self, VagrantLeader);
	AI_TurnToNpc(VagrantLeader, self);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_00_10"); //O ¿adnym podziale nie ma mowy.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_01_07"); //Nie wyrazi³em siê jasno?
	MIS_Rivals_TRIA_NextBaron();
	AI_Function(self, DiaCAM_Update);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_02_10"); //Ty wiesz, z kim rozmawiasz, szczeniaku?
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_BARON_NO_03_12"); //Spokojnie, nie chcemy rozlewu krwi!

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
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_PAYMENT_00_10"); //Wiêc czego chcecie?
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_PAYMENT_01_07"); //Wspinacie siê na statek. I ju¿ prawie tam jesteœcie.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_PAYMENT_02_07"); //Powiedzmy tak: dacie nam skromn¹ czêœæ ³upu, a my zapomnimy o tym niemi³ym zdarzeniu.
	DIA_Baron_RivalsNegotiateBaronNo();
};

func void DIA_Baron_RivalsNegotiateLootShare()
{
	TRIA_Next(VagrantArcher);
	TRIA_Wait();
	AI_TurnToNpc(self, VagrantArcher); // tria swap magic (turn to Baron)
	AI_TurnToNpc(VagrantArcher, self); // tria swap magic (Baron turns to VagrantArcher)
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_01_12"); //Szliœmy tylko sprawdziæ nasze sid³a.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_02_12"); //A tu proszê, wspinacie siê na statek.
	MIS_Rivals_TRIA_NextBaron();
	AI_TurnToNpc(self, VagrantLeader);
	AI_TurnToNpc(VagrantLeader, self);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_00_10"); //Wiêc czego chcecie?
	TRIA_Next(VagrantLeader);
	TRIA_Wait();
	AI_TurnToNpc(self, VagrantLeader); // tria swap magic (turn to Baron)
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_03_07"); //Przyszliœmy siê dogadaæ. To w koñcu nasze ³owisko.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_04_07"); //Na statek siê dostaniecie. Ale sami i tak nie wyniesiecie wszystkiego, co ma jak¹œ wartoœæ.
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_05_07"); //Dajcie nam skromn¹ czêœæ ³upu, a pójdziemy swoj¹ drog¹.
	TRIA_Next(VagrantArcher);
	AI_Output(self, other, "DIA_VAGRANT2_RIVALS_NEGOTIATE_LOOT_SHARE_06_12"); //Tak, i wiêcej nas nie zobaczycie.
	AI_LogToDiary(TOPIC_RIVALS, "Myœliwi przyszli do obozu ¿¹daæ czêœci ³upu ze statku. A wiêc na tak¹ zwierzynê polowali!");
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
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_00_15"); //Zaraz bêdziesz b³aga³ o litoœæ.
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_01_15"); //Zobaczymy, ile jesteœ wart w uczciwej walce, tchórzu.
	AI_LogToDiary(TOPIC_RIVALS, "Chyba za pierwszym razem nie zrozumieli. Bêd¹ b³agaæ o litoœæ. W uczciwej walce nie maj¹ szans.");
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_RAGE_02_07"); //Ty bezczelna œwinio! Za kogo siê masz?

	TRIA_Finish();
	AI_StopProcessInfos(self);
	AI_Function(hero, MIS_Rivals_HeroStartsCampFight);
};

func void DIA_Baron_RivalsNegotiateHeroGuiltyAgree()
{

	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	AI_TurnToNpc(hero, self);
	AI_TurnToNpc(self, hero);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_AGREE_00_15"); //To prawda. A skoro sami przyszli, mogê to powtórzyæ.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_AGREE_01_07"); //Powtórzyæ? A czemu za pierwszym razem uciek³eœ?
	MIS_Rivals_TRIA_NextBaron();
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_AGREE_02_10"); //Zadziwia mnie twój talent do pakowania siê w k³opoty.
	DIA_Baron_RivalsNegotiateHeroGuiltyRage();
};

func void DIA_Baron_RivalsNegotiateHeroGuiltyDisagree()
{
	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	AI_TurnToNpc(hero, self);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_DISAGREE_00_15"); //Po co mia³bym siê pchaæ do nierównej walki? By³o inaczej.
	AI_TurnToNpc(hero, Baron);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_DISAGREE_01_15"); //To oni mnie zaatakowali. Uznali, ¿e jestem sam i nie bêdzie œwiadków.
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_NEGOTIATE_HERO_GUILTY_DISAGREE_02_07"); //Bzdura!
	DIA_Baron_RivalsNegotiateHeroGuiltyPayment();
};

func void DIA_Baron_RivalsNegotiateHeroGuilty()
{
	AI_TurnToNpc(self, hero);
	AI_TurnToNpc(VagrantLeader, Baron);
	AI_TurnToNpc(VagrantArcher, Baron);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_HERO_GUILTY_00_10"); //Mówi¹, ¿e ich zaatakowa³eœ. To prawda?
	TRIA_Next(VagrantArcher);
	AI_TurnToNpc(self, hero);
	AI_PointAtNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_HERO_GUILTY_01_12"); //Tak, to by³ on!
	AI_StopPointAt(self);
	TRIA_Next(VagrantLeader);
	AI_Output(self, other, "DIA_BARON_RIVALS_NEGOTIATE_HERO_GUILTY_02_07"); //Przyszed³ do naszego obozu i rzuci³ siê na nas.
	AI_LogToDiary(TOPIC_RIVALS, "Zjawili siê w naszym obozie i opowiadaj¹ teraz Baronowi, ¿e to ja ich pierwszy zaatakowa³em.");

	Info_ClearChoices(DIA_Baron_RivalsNegotiate);
	Info_AddChoice(DIA_Baron_RivalsNegotiate, "To prawda. A skoro sami przyszli, mogê to powtórzyæ.", DIA_Baron_RivalsNegotiateHeroGuiltyAgree);
	Info_AddChoice(DIA_Baron_RivalsNegotiate, "Po co mia³bym siê pchaæ do nierównej walki? By³o inaczej.", DIA_Baron_RivalsNegotiateHeroGuiltyDisagree);
};

func void DIA_Baron_RivalsNegotiate_Info()
{
	if MIS_Rivals_Status != MIS_ACTIVE
	{
		MIS_Rivals_Status = MIS_ACTIVE;
		Log_CreateTopic(TOPIC_RIVALS, LOG_MISSION);
		Log_SetTopicStatus(TOPIC_RIVALS, LOG_RUNNING);
		AI_LogToDiary(TOPIC_RIVALS, "Kiedy dotar³em do obozu, Baron rozmawia³ z dwoma nieznajomymi. Jacyœ w³óczêdzy.");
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
	return (RivalsResult == RIVALS_RESULT_CAMP_DEFEAT)
		|| (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_BARON);
};

func void DIA_Baron_RivalsDefeatedEnding_Conclusion()
{
	// TODO: what if initial report was never told to Baron?
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_ENDING_00_10"); //Tak, na pewno nie polowali. Przyszli po ³adunek ze statku, to jasne.
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_ENDING_01_10"); //Mam nadziejê, ¿e teraz ju¿ nikt nie pójdzie naszym œladem.
	Log_SetTopicStatus(TOPIC_RIVALS, LOG_SUCCESS);
	MIS_Rivals_Status = MIS_COMPLETED;
};

func void DIA_Baron_RivalsDefeatedEnding_Info()
{
	if RivalsHeroStartedCampFight || (RivalsResult == RIVALS_RESULT_EARLY_DEFEAT_BY_BARON)
	{
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_HERO_RAGE_00_10"); //Tym razem siê uda³o! Ale po jak¹ cholerê ich sprowokowa³eœ?
		AI_Output(hero, self, "DIA_BARON_RIVALS_DEFEATED_HERO_RAGE_01_15"); //Jeœli nie da siê unikn¹æ walki, to...
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_HERO_RAGE_02_10"); //Wiem, wiem! Daruj sobie resztê.
		AI_LogToDiary(TOPIC_RIVALS, "Z w³óczêgami skoñczone. Bójki nie da³o siê unikn¹æ.");
	}
	else
	{
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_BARON_RAGE_00_10"); //Pieprzeni szabrownicy! Na co oni liczyli?
		AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_BARON_RAGE_01_10"); //Podzieliæ siê z nimi? Im siê nale¿y stryczek. Szkoda, ¿e tego nie zobaczê.
		AI_LogToDiary(TOPIC_RIVALS, "Z w³óczêgami skoñczone. Baron najwyraŸniej nie mia³ ochoty na negocjacje.");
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
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_00_10"); //Te ³ajdaki próbowa³y mnie obejœæ.
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_01_10"); //Niedoczekanie ich!
	AI_Output(self, other, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_02_10"); //Trzeba by³o pos³aæ parê be³tów.
	AI_Output(hero, self, "DIA_BARON_RIVALS_DEFEATED_CROSSBOW_03_15"); //Okropnoœæ.
	AI_LogToDiary(TOPIC_RIVALS, "Z w³óczêgami skoñczone. Baron zastrzeli³ ich z kuszy, gdy podchodzili do obozu.");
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
	AI_Teleport(hero, "VAGRANT_SHOT_02");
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
	AI_Teleport(hero, "VAGRANT_SHOT_02");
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

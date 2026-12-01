var int DetourRiggerDown;
var int DetourHeroDown;
var int DetourCampSearchStarted;
var int DetourCampFound;
var int DetourCampBenchWaitCommented;
var int DetourCampPrepared;
var int DetourCampBenchChoiceActive;


instance DIA_Baron_AboveTheAbyssStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 998;
	condition	= DIA_Baron_AboveTheAbyssStatus_Condition;
	information	= DIA_Baron_AboveTheAbyssStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Jaki jest plan?";
};

func int DIA_Baron_AboveTheAbyssStatus_Condition()
{
	return (MIS_Detour_status == MIS_ACTIVE);
};

func void DIA_Baron_AboveTheAbyssStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Jaki jest plan?
	if (Npc_KnowsInfo(hero, DIA_Baron_RoadRockslideObserve)) {
		AI_Output(self, hero, "DIA_RIGGER_ABOVE_THE_ABYSS_STATUS_DETOUR_00_10"); //Poszukajcie obejœcia. Ja tu chwilê odpocznê.
	} else {
		AI_Output(self, hero, "DIA_BARON_ABOVE_THE_ABYSS_STATUS_ROAD_00_10"); //Idziemy dalej drog¹.
	};
	AI_StopProcessInfos(self);
};

instance DIA_Rigger_AboveTheAbyssStatus (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 998;
	condition	= DIA_Rigger_AboveTheAbyssStatus_Condition;
	information	= DIA_Rigger_AboveTheAbyssStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "No i co?";
};

func int DIA_Rigger_AboveTheAbyssStatus_Condition()
{
	return (MIS_Detour_status == MIS_ACTIVE);
};

func void DIA_Rigger_AboveTheAbyssStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //No i co?
	if (!Npc_KnowsInfo(hero, DIA_Baron_RoadRockslideObserve))
	{
		AI_Output(self, hero, "DIA_BARON_ABOVE_THE_ABYSS_STATUS_ROAD_01_05"); //Idziemy drog¹ pod górê.
	} else if (!DetourRiggerDown) {
		AI_Output(self, hero, "DIA_RIGGER_ABOVE_THE_ABYSS_STATUS_DETOUR_01_05"); //Trzeba znaleŸæ drogê naoko³o. ChodŸ.
	} else if (!Npc_KnowsInfo(hero, DIA_Rigger_WreckFirstImpression)) {
		AI_Output(self, hero, "DIA_RIGGER_ABOVE_THE_ABYSS_STATUS_DETOUR_02_05"); //Idziemy dalej. Musimy obejœæ tê ska³ê.
	} else {
		AI_Output(self, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_05_05"); //Wrócê po Barona. Mam do niego parê pytañ.
	};
	AI_StopProcessInfos(self);
};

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

	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_00_10"); //Nie do wiary. Nawet piêæ minut nie minê³o.
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_01_10"); //Ta droga jest przeklêta.
	AI_Output(other, self, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_02_15"); //Na pewno da siê jakoœ obejœæ rumowisko.
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_03_10"); //Oby.
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_04_10"); //Cholera, od tej pogody g³owa mi pêka.
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_OBSERVE_05_10"); //Muszê trochê posiedzieæ. SprawdŸcie w tym czasie, czy da siê jakoœ obejœæ rumowisko.
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Kamienie zasypa³y drogê. Dalej nie przejdziemy. Baron skar¿y siê na ból g³owy i nie ma si³y wspinaæ siê po g³azach. Chce, ¿ebyœmy znaleŸli obejœcie.");
	Npc_ExchangeRoutine(Baron, "road_rockslide_headache");

	TRIA_Next(Rigger);
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_00_15"); //Dasz radê przejœæ gór¹ przez te g³azy?
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_01_05"); //Móg³bym siê tu wspi¹æ, ale czêœæ liny posz³a ju¿ na most.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_02_05"); //Jeœli statek osiad³ na rafie, bêdziemy potrzebowaæ reszty, ¿eby do niego zejœæ.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB_03_05"); //Tam chyba da siê przejœæ wzd³u¿ ska³. Sprawdzimy?
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Wêze³ te¿ nie zamierza prze³aziæ przez rumowisko. Oszczêdza linê. Proponuje poszukaæ przejœcia z dala od drogi.");

	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);
	Info_AddChoice(DIA_Baron_RoadRockslideObserve, "To chodŸmy poszukaæ œcie¿ki naoko³o.", DIA_Baron_RoadRockslideIdeasPath);
	Info_AddChoice(DIA_Baron_RoadRockslideObserve, "Czemu tak oszczêdzasz linê?", DIA_Baron_RoadRockslideIdeasClimb);
};

func void DIA_Baron_RoadRockslideIdeasFinish()
{
	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);
	TRIA_Next(Baron);
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(self, other, "DIA_BARON_ROAD_ROCKSLIDE_IDEAS_END_00_10"); //Tylko bez bohaterstwa! Nie chcê, ¿eby któryœ z was polecia³ w przepaœæ.
	TRIA_Finish();
	AI_StopProcessInfos(Baron);
	AI_StopProcessInfos(Rigger);

	Npc_ExchangeRoutine(Rigger, "slope_approach");
};

func void DIA_Baron_RoadRockslideIdeasPath()
{
	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);

	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_00_15"); //To chodŸmy poszukaæ œcie¿ki naoko³o.
	TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_01_05"); //Tak, chodŸmy. Nie ma co ryzykowaæ bez potrzeby.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_02_05"); //Tylko trzymaj siê z dala od urwiska. Na takich œcie¿kach ziemia sama ucieka spod nóg.
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_PATH_03_05"); //Szybko sprawdzimy. Jeœli jest przejœcie, wrócimy.

	DIA_Baron_RoadRockslideIdeasFinish();
};

func void DIA_Baron_RoadRockslideIdeasClimb()
{
	Info_ClearChoices(DIA_Baron_RoadRockslideObserve);

	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_00_15"); //Czemu tak oszczêdzasz linê?
	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_01_15"); //Przecie¿ mo¿emy przejœæ gór¹, a potem œci¹gn¹æ liny, prawda?
	TRIA_Next(Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_02_05"); //Oszczêdzam linê? A mo¿e po prostu dbam o nas wszystkich?
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_03_05"); //To nie lita ska³a, tylko rumowisko! Ka¿dy g³az mo¿e siê stoczyæ, kiedy tylko siê go chwycisz.
	AI_RiggerMoral_AddFear(self, 10); // Chapter 1, Detour - fear bite (hero conflict)
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_04_05"); //Ju¿ raz o ma³o nie spad³em, kiedy prze³azi³em przez w¹wóz. Muszê odpocz¹æ.
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Wêz³owi chyba nie spodoba³ siê mój pomys³, ¿eby pokonaæ rumowisko po linach. Dobra, on wie lepiej. Poszukamy obejœcia.");
	TRIA_Next(Baron);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_05_10"); //Ma racjê. Nie traæmy si³ na darmo!
	AI_Output(other, self, "DIA_RIGGER_ROAD_ROCKSLIDE_IDEAS_CLIMB2_06_15"); //Dobra, dobra. Poszukajmy najpierw ³atwiejszej drogi.

	DIA_Baron_RoadRockslideIdeasFinish();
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
	AI_Output(self, other, "DIA_RIGGER_SLOPE_APPROACH_00_05"); //Dalej robi siê stromo!
	AI_Output(self, other, "DIA_RIGGER_SLOPE_APPROACH_01_05"); //Chyba nie mamy innego wyjœcia ni¿ zejœæ po tym piargu. Na dole widzê przejœcie.
	AI_Output(hero, self, "DIA_RIGGER_SLOPE_APPROACH_02_15"); //¯ebyœmy tylko st¹d nie spadli.
	AI_Output(self, other, "DIA_RIGGER_SLOPE_APPROACH_03_05"); //Bez obaw, nic nam nie bêdzie! Tu nawet lina niepotrzebna.
	AI_Output(self, other, "DIA_RIGGER_SLOPE_APPROACH_04_05"); //Zejdê pierwszy i ubezpieczê ciê z do³u.
	AI_LogToDiary(TOPIC_SEARCH_SHIP, "Dotarliœmy do stromego zbocza. Innej drogi nie ma. Wêze³ jest zdecydowany, wiêc schodzimy.");
	Npc_ExchangeRoutine(self, "slope_below");
	AI_StopProcessInfos(self);
	AI_SetWalkmode(self, NPC_RUN);	
};

func void TRIGGER_SLOPE_RIGGER()
{
	if (DetourRiggerDown)
	{
		return;
	};

	DetourRiggerDown = TRUE;

	Npc_ClearAIQueue(Rigger);

	if (DetourHeroDown) {
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_SECOND_00_05"); //Uwa¿aj na kamienie!
	} else {
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_FIRST_00_05"); //No to z górki!
	};

	if (DetourHeroDown)
	{
		Npc_ExchangeRoutine(Rigger, "detour_ship_observe");
	}
	else
	{
		Npc_ExchangeRoutine(Rigger, "slope_below");
	};
};

func void TRIGGER_SLOPE_HERO()
{
	if (DetourHeroDown)
	{
		return;
	};

	DetourHeroDown = TRUE;

	Npc_ExchangeRoutine(Rigger, "detour_ship_observe");

	if (!Npc_KnowsInfo(hero, DIA_Rigger_SlopeApproach))
	{
		// edge case: player somehow rushed down before any dialogue
		LogOnscreen("rushed the slope early");
		AI_LogToDiary(TOPIC_SEARCH_SHIP, "Zsun¹³em siê po stromym zboczu. Chyba tylko têdy mo¿na obejœæ cypel.");
		return;
	};

	if (!DetourRiggerDown)
	{
		Npc_ClearAIQueue(Rigger);
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_HERO_FIRST_00_05"); //Odwa¿nie! Poczekaj na mnie!
	}
	else 
	{
		AI_LogToDiary(TOPIC_SEARCH_SHIP, "Zsun¹³em siê po stromym zboczu za Wêz³em. Oby naprawdê da³o siê têdy przejœæ.");
	};
};

func void StartDetourCampSearch()
{
	if (DetourCampSearchStarted)
	{
		return;
	};

	DetourCampSearchStarted = TRUE;

	Npc_ClearAIQueue(Rigger);
	Npc_ExchangeRoutine(Rigger, "detour_return_for_baron");
};

func void TRIGGER_APPROACH_SHIPWRECK_SCENE()
{
	// Failsafe: shipwreck cutscene should not be skipped even if player run away too fast

	if (DetourCampSearchStarted) { return; };
	if Npc_KnowsInfo(hero, DIA_Rigger_WreckFirstImpression) { return; };

	var int shipwreckDistHero; shipwreckDistHero = Npc_GetDistToWP(hero, "DETOUR_SHIP_OBSERVE_APPROACH");
	var int shipwreckDistRigger; shipwreckDistRigger = Npc_GetDistToWP(Rigger, "DETOUR_SHIP_OBSERVE_APPROACH");
	if (shipwreckDistRigger - shipwreckDistHero > PERC_DIST_DIALOG) {
		LogOnscreen("TRIGGER_APPROACH_SHIPWRECK_SCENE: TP Rigger");
		Npc_ClearAIQueue(Rigger);
		AI_Teleport(Rigger, "DETOUR_SHIP_OBSERVE_APPROACH");
	} else {
		LogOnscreen("TRIGGER_APPROACH_SHIPWRECK_SCENE: Rigger is close");
	};
};

instance DIA_Rigger_WreckFirstImpression (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_WreckFirstImpression_Condition;
	information	= DIA_Rigger_WreckFirstImpression_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_WreckFirstImpression_Condition()
{
	if (DetourCampSearchStarted)
	{
		return FALSE;
	};

	return ((Npc_GetDistToWP(hero, "DETOUR_SHIP_OBSERVE_APPROACH") < Dist_WaypointFar)
		&& (Npc_GetDistToWP(Rigger, "DETOUR_SHIP_OBSERVE_APPROACH") < Dist_WaypointMid));
};

func void DIA_Rigger_WreckFirstImpression_StopCinematicCam()
{
	Wld_SendUntrigger("CAM_DETOUR_SHIP_OBSERVE");
	DiaCAM_Enable();
};

func void DIA_Rigger_WreckFirstImpression_Info()
{
	Wld_SendTrigger("CAM_DETOUR_SHIP_OBSERVE");
	DiaCAM_Disable();

	Log_AddEntry	(TOPIC_SEARCH_SHIP, "ZnaleŸliœmy statek. Trudniej bêdzie siê do niego dostaæ, ni¿ s¹dziliœmy.");
	Log_SetTopicStatus(TOPIC_SEARCH_SHIP, LOG_SUCCESS);

	AI_GotoWP(Rigger, "DETOUR_SHIP_OBSERVE_RIGGER");
	AI_PointAt(Rigger, "SHIP_WINCH");
	AI_GotoWP(hero, "DETOUR_SHIP_OBSERVE_HERO");
	AI_WaitTillEnd(Rigger, hero);
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_00_05"); //Cholera! To ten statek?
	AI_StopPointAt(Rigger);
	AI_Output(hero, Rigger, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_01_15"); //Nie sposób go pomyliæ z niczym innym.
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_02_05"); //To z piêædziesi¹t metrów! Nie ma mowy!
	AI_LogToDiary(TOPIC_GLOBAL, "ZnaleŸliœmy statek. Wisi na skale wysoko nad morzem. Jak to mo¿liwe? Co to musia³a byæ za fala? Tak czy inaczej, Wêze³ nieŸle siê natrudzi, ¿ebyœmy mogli siê tam dostaæ.");
	AI_RiggerMoral_AddFear(Rigger, 50); // Chapter 1 to 2 transition: Wreck first view
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_03_05"); //Sztorm by³, jasne, ale ¿eby a¿ tak? Co to musia³a byæ za fala?
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_04_05"); //Trudniej bêdzie dostaæ siê do ³adunku, ni¿ myœla³em.
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_05_05"); //Wrócê po Barona. Mam do niego parê pytañ.
	AI_Output(Rigger, hero, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_06_05"); //Ty idŸ trochê dalej, dobra? Pogoda siê psuje. Przyda nam siê miejsce na obóz z dachem nad g³ow¹.
	AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ wraca po Barona, a ja muszê znaleŸæ miejsce na obóz, zanim deszcz siê nasili.");
	AI_Output(hero, Rigger, "DIA_RIGGER_WRECK_FIRST_IMPRESSION_07_15"); //Dobra, poszukam miejsca na obóz.
	AI_Function(Rigger, DIA_Rigger_WreckFirstImpression_StopCinematicCam);
	AI_StopProcessInfos(self);
	FF_ApplyOnce(StartChapterTwo);
};

func void PrepareDetourCamp()
{
	DetourCampPrepared = TRUE;

	Npc_ExchangeRoutine(Baron, "camp_reached_arrival");
	Npc_ExchangeRoutine(Rigger, "camp_reached_arrival");
	Mdl_ApplyOverlayMds	(Baron,"Humans_Tired.mds");
	Mdl_ApplyOverlayMds	(Rigger,"Humans_Tired.mds");

	Wld_SendTrigger("CAMP_FIRE");
};

func void FinishDetour()
{
	MIS_Detour_status = MIS_COMPLETED;

	MIS_Headache_status = MIS_ACTIVE;
	Log_CreateTopic(TOPIC_HEADACHE, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_HEADACHE, LOG_RUNNING);
	Wld_SendTrigger("MOVER_HEADACHE_HERBS_SHOW");
	Log_AddEntry(TOPIC_HEADACHE, "Barona strasznie boli g³owa. Muszê mu znaleŸæ zio³a uzdrawiaj¹ce.");

	MIS_Ascent_status = MIS_ACTIVE;
	Log_CreateTopic(TOPIC_ASCENT, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_ASCENT, LOG_RUNNING);
	Log_AddEntry(TOPIC_ASCENT, "Wêze³ obejrzy ska³ê pod statkiem. Wspinaczka w deszczu to samobójstwo. Kiedy przestanie padaæ, trzeba bêdzie znaleŸæ drogê na górê.");

	Npc_ExchangeRoutine(Baron, "headache_camp");
	Npc_ExchangeRoutine(Rigger, "reef_level0");
};

func void TRIGGER_CAMP_FOUND()
{
	if (MIS_Detour_status != MIS_ACTIVE)
    {
        return;
    };

	if (!DetourCampSearchStarted || DetourCampFound || DetourCampPrepared)
	{
		return;
	};

	LogOnscreen("TRIGGER_CAMP_FOUND");
	DetourCampFound = TRUE;
	
	MIS_Rivals_StartMonitor();

	AI_OutputSVM_Overlay(hero, NULL, "$HeroCampObserve");
};

func void TRIGGER_CAMP_FOUND_NEAR()
{
	if (MIS_Detour_status != MIS_ACTIVE)
    {
        return;
    };

	if (DetourCampBenchWaitCommented || DetourCampPrepared)
	{
		return;
	};

	LogOnscreen("TRIGGER_CAMP_FOUND_NEAR");
	MIS_Rivals_StartMonitor();
	DetourCampFound = TRUE;
	DetourCampBenchWaitCommented = TRUE;

	AI_OutputSVM_Overlay(hero, NULL, "$HeroCampBenchWait");
	AI_LogToDiary(TOPIC_GLOBAL, "Wiata przy drodze nadaje siê na obóz. Reszta powinna tu nied³ugo dotrzeæ. Poczekaæ tutaj czy przejœæ siê i obejrzeæ okolicê?");
};

func void TRIGGER_DETOUR_RAIN()
{
	if (MIS_Detour_status != MIS_ACTIVE)
    {
        return;
    };

	if (DetourCampPrepared)
	{
		return;	
	};

	LogOnscreen("TRIGGER_DETOUR_RAIN");
	PrepareDetourCamp();
	StartWorldTimeTransition(TIME_LIGHT_RAIN_H, TIME_LIGHT_RAIN_M, TIME_STORM_PEAK_END_H, TIME_STORM_PEAK_END_M);
	FF_ApplyOnceExtGT(TRIGGER_DETOUR_RAIN_HERO_COMMENT, 12000, 1);
};

func void TRIGGER_DETOUR_RAIN_HERO_COMMENT()
{
	AI_OutputSVM_Overlay(hero, NULL, "$HeroStartsRaining");
	AI_LogToDiary(TOPIC_GLOBAL, "Pogoda siê psuje. Obejrza³em okolicê. Wiata przy drodze to najlepsze miejsce, ¿eby z³o¿yæ liny i przygotowaæ siê do wspinaczki. Reszta pewnie ju¿ tam dotar³a.");
};

func int DETOUR_WAIT_S1()
{
	if ((!DetourCampSearchStarted) || (!DetourCampFound) || (DetourCampPrepared))
	{
		return FALSE;
	};

	DetourCampBenchChoiceActive = TRUE;

	var C_NPC her; her = Hlp_GetNpc(PC_Hero);

	if (Hlp_GetInstanceID(self) == Hlp_GetInstanceID(her))
	{
		Ai_ProcessInfos(her);
	};

	return TRUE;
};

instance DIA_Detour_WaitForOthers (C_INFO)
{
	npc			= PC_Hero;
	nr			= 1;
	condition	= DIA_Detour_WaitForOthers_Condition;
	information	= DIA_Detour_WaitForOthers_Info;
	permanent	= false;
	description	= "Poczekaj na resztê";
};

func int DIA_Detour_WaitForOthers_Condition()
{
	return DetourCampBenchChoiceActive;
};

func void DIA_Detour_WaitForOthers_Info()
{
	DetourCampBenchChoiceActive = FALSE;
	AI_StopProcessInfos(self);
	AI_StandUpQuick(self);
	PlayVideo("camp_reached.bik");
	SetWorldTimeFrozen(TIME_STORM_PEAK_END_H, TIME_STORM_PEAK_END_M);
	PrepareDetourCamp();
};

instance DIA_Detour_ContinueExploring (C_INFO)
{
	npc			= PC_Hero;
	nr			= 2;
	condition	= DIA_Detour_ContinueExploring_Condition;
	information	= DIA_Detour_ContinueExploring_Info;
	permanent	= TRUE;
	description	= "Wstañ";
};

func int DIA_Detour_ContinueExploring_Condition()
{
	return DetourCampBenchChoiceActive;
};

func void DIA_Detour_ContinueExploring_Info()
{
	AI_StopProcessInfos(self);
};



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
	AI_TurnToNpc(hero, Baron);
	Info_ClearChoices(DIA_Baron_CampReached);

	Info_AddChoice(DIA_Baron_CampReached, "Wszystko jasne.", DIA_Baron_CampReached_AllClear);

	if (!CampReachedCargoAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Wiêc jakiego ³adunku szukamy?", DIA_Baron_CampReached_Cargo);
	};

	if (!CampReachedHeroGoalAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Jakich zió³ potrzebujesz?", DIA_Baron_CampReached_HeroGoal);
	};

	if (!CampReachedReefAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Jak statek znalaz³ siê na skale?", DIA_Baron_CampReached_Reef);
	};

	if (!CampReachedRiggerGoalAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "WêŸle, na pewno dasz radê tam wejœæ?", DIA_Baron_CampReached_RiggerGoal);
	};

	if (!CampReachedWreckSurvivorAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Sk¹d wiedzia³eœ, ¿e statek rozbi³ siê akurat tutaj?", DIA_Baron_CampReached_WreckSurvivor);
	};

	if (!CampReachedStayHereAsked)
	{
		Info_AddChoice(DIA_Baron_CampReached, "Czyli zostajemy tutaj?", DIA_Baron_CampReached_StayHere);
	};
};

func void DIA_Baron_CampReached_Finish()
{
	Info_ClearChoices(DIA_Baron_CampReached);
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_ENDING_00_10"); //I dajcie mi spokój. Cholera, jak mi g³owa pêka...

	FinishDetour();
	TRIA_Finish();
	AI_StopProcessInfos(Baron);
};

func void DIA_Baron_CampReached_AfterUncomfortableQuestion()
{
	CampReachedUncomfortableQuestions += 1;

	if (CampReachedUncomfortableQuestions >= 2)
	{
		AI_TurnToNpc(self, other);
		AI_TurnToNpc(other, self);
		AI_Output(self, other, "DIA_BARON_CAMP_REACHED_ENOUGH_QUESTIONS_00_10"); //Doœæ. Nie p³acê wam za gadanie. WêŸle, idŸ obejrzeæ ska³ê. Bosmanie, poszukaj mi zió³ na g³owê.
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

	AI_TurnToNpc(Rigger, Baron);
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_00_10"); //Chyba dla wszystkich jest jasne, ¿e przy takiej pogodzie tam nie wejdziemy. To pewna œmieræ.
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_01_10"); //Ale to nie znaczy, ¿e mo¿emy odpuœciæ! Choæby la³o ca³¹ dobê, przeczekamy.
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_02_10"); //WêŸle, obejrzyj ska³ê przy rafie. Tylko bez g³upot.
	AI_WaitTillEnd(self, Rigger);
	AI_TurnToNpc(self, other);

	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_03_05"); //Sprawdzê, gdzie da siê zaczepiæ liny. Ska³y ju¿ mokre, ale przynajmniej zobaczê, czego mo¿na siê chwyciæ.

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_04_10"); //Bosmanie, do ciebie mam inn¹ proœbê. G³owa mi pêka od tej pogody. Znajdziesz zio³a uzdrawiaj¹ce, to mi je przynieœ.
	AI_LogToDiary(TOPIC_GLOBAL, "Rozbiliœmy obóz pod star¹ wiat¹ przy drodze. Przynajmniej jest tu sucho i mo¿na siê przygotowaæ do wspinaczki. Wêze³ obejrzy ska³y pod statkiem. W deszczu siê nie wspinamy, ale warto sprawdziæ podejœcie. Baron prosi, ¿ebym znalaz³ mu zio³a uzdrawiaj¹ce. Porz¹dnie rozbola³a go g³owa.");
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_05_10"); //Jakieœ pytania?

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_StayHere()
{
	CampReachedStayHereAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_00_15"); //Czyli zostajemy tutaj?

	TRIA_Next(Rigger);
	AI_TurnToNpc(Baron, Rigger);
	AI_TurnToNpc(hero, Rigger);
	AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_01_05"); //Tu mo¿emy zrzuciæ sprzêt i schowaæ siê przed deszczem.
	
	if MIS_Hunt_status != MIS_FAILED {
		AI_TurnToNpc(Baron, Rigger);
		AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_02_05"); //I upiec miêso! Cholera, ale bym coœ ze¿ar³.
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_03_10"); //Najpierw robota, miêso potem! Nie przyszliœmy tu ucztowaæ.
		AI_LogToDiary(TOPIC_HUNT, "Pod wiat¹ mo¿na rozpaliæ ogieñ. Wszyscy ju¿ g³odni, ale skoro Baron zabra³ miêso, niech je przyrz¹dzi. Oby go tylko nie zepsu³.");
	} else {
		// TODO: "no luck on hunt - no meat" phrase
		AI_LogToDiary(TOPIC_HUNT, "Pod wiat¹ mo¿na rozpaliæ ogieñ. Polowanie siê nie uda³o, to przynajmniej siê ogrzejemy.");
	};
	
	AI_TurnToNpc(self, hero);
	AI_TurnToNpc(hero, Baron);
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_STAY_HERE_04_10"); //Tak, zostajemy. Dach i ogieñ, tyle nam teraz trzeba.

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_RiggerGoal()
{
	CampReachedRiggerGoalAsked = TRUE;
	AI_TurnToNpc(hero, Rigger);
	AI_TurnToNpc(Rigger, hero);
	TRIA_Next(Rigger);
	AI_Output(other, self, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_00_15"); //WêŸle, na pewno dasz radê tam wejœæ?

	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_01_05"); //„Na pewno” to za du¿o powiedziane.
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_02_05"); //Najpierw trzeba siê dostaæ na ska³ê najbli¿ej rafy.
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_03_05"); //Ska³y oczywiœcie ju¿ mokre. Ale trzeba przynajmniej obejrzeæ je z bliska.
	AI_Output(self, other, "DIA_RIGGER_CAMP_REACHED_RIGGER_GOAL_04_05"); //Jeœli jest tam choæ jeden suchy wystêp, znajdê go!

	TRIA_Next(Baron);
	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_HeroGoal()
{
	CampReachedHeroGoalAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_HERO_GOAL_00_15"); //Jakich zió³ potrzebujesz?
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_HERO_GOAL_01_10"); //Uzdrawiaj¹cych. Szerokie zielone liœcie, gorzki smak. Widzia³eœ takie.
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_HERO_GOAL_02_10"); //Nie ka¿ mi t³umaczyæ jak dziecku.
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_HERO_GOAL_03_15"); //Spróbujê je znaleŸæ.

	DIA_Baron_CampReached_AddChoices();
};

func void DIA_Baron_CampReached_AllClear()
{
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_ALL_CLEAR_00_15"); //Wszystko jasne.
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_ALL_CLEAR_01_10"); //To do roboty!
	DIA_Baron_CampReached_Finish();
};

func void DIA_Baron_CampReached_Reef()
{
	CampReachedReefAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_REEF_00_15"); //Jak statek znalaz³ siê na skale?
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_01_10"); //NajwyraŸniej wrzuci³a go tam ogromna fala.

	AI_TurnToNpc(Rigger, Baron);
	AI_TurnToNpc(Baron, Rigger);
	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_02_05"); //Jakoœ trudno mi w to uwierzyæ. Widzia³em niejeden sztorm.
	AI_RiggerMoral_AddFear(self, 10); // Chapter 2, camp fear questions
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_03_05"); //£ama³o maszty, wyrywa³o burty, zmywa³o ludzi z pok³adu. Ale ¿eby ca³y statek rzuci³o na ska³ê?

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_04_10"); //Nie wiem wiêcej od was! Nie by³o mnie tutaj.
	AI_TurnToNpc(Baron, hero);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_REEF_05_10"); //Zreszt¹ najwa¿niejsze jest to, ¿eby dotrzeæ do ³adunku.

	DIA_Baron_CampReached_AfterUncomfortableQuestion();
};

func void DIA_Baron_CampReached_Cargo()
{
	CampReachedCargoAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_CARGO_00_15"); //Wiêc jakiego ³adunku szukamy?
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_CARGO_01_10"); //Do roboty ta wiedza wam teraz niepotrzebna.

	AI_TurnToNpc(Rigger, Baron);
	TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_CARGO_02_05"); //Cholera, a moim zdaniem ta wiedza bardzo by siê przyda³a!

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_CARGO_03_10"); //Ju¿ ci wszystko wyjaœni³em po drodze. Nie zamierzam siê powtarzaæ.
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_CARGO_04_10"); //Chcesz wiêcej z³ota? Dostaniesz, bez obaw. Tylko daruj sobie te uwagi, dzia³aj¹ mi na nerwy!
	AI_WaitTillEnd(Rigger, self);
	AI_RiggerMoral_AddGreed(Rigger, 10); // chapter 2: camp additional questions

	DIA_Baron_CampReached_AfterUncomfortableQuestion();
};

func void DIA_Baron_CampReached_WreckSurvivor()
{
	CampReachedWreckSurvivorAsked = TRUE;
	AI_TurnToNpc(self, other);
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_00_15"); //Sk¹d wiedzia³eœ, ¿e statek rozbi³ siê akurat tutaj?
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_01_10"); //Skoro tak ci na tym zale¿y, jeden cz³onek za³ogi prze¿y³. To on wskaza³ miejsce na mapie.

	AI_TurnToNpc(Rigger, Baron);
	AI_TurnToNpc(Baron, Rigger);
	TRIA_Next(Rigger);
	AI_RiggerMoral_AddFear(self, 5); // chapter 2: camp additional questions
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_02_05"); //Nie wiem, jak mo¿na prze¿yæ tak¹ katastrofê. Gdzie jest ten cz³owiek?

	TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_CAMP_REACHED_WRECK_SURVIVOR_03_10"); //Jest w ciê¿kim stanie. I nie rozumiem, do czego wam w ogóle ta wiedza.

	DIA_Baron_CampReached_AfterUncomfortableQuestion();
};
// ------------------ Debug -------------------

func void MIS_Debug_Clear_Detour()
{
    MIS_Detour_status = MIS_INACTIVE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_RoadRockslideObserve, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_CampReached, FALSE);

    DetourRiggerDown = FALSE;
    DetourHeroDown = FALSE;
    DetourCampSearchStarted = FALSE;
    DetourCampFound = FALSE;
    DetourCampPrepared = FALSE;
    DetourCampBenchChoiceActive = FALSE;

    CampReachedStayHereAsked = FALSE;
    CampReachedRiggerGoalAsked = FALSE;
    CampReachedHeroGoalAsked = FALSE;
    CampReachedReefAsked = FALSE;
    CampReachedCargoAsked = FALSE;
    CampReachedWreckSurvivorAsked = FALSE;
    CampReachedUncomfortableQuestions = 0;
};

func void MIS_Debug_Apply_RoadRockslide()
{
    MIS_Detour_status = MIS_ACTIVE;

    MIS_Debug_SetKnowsInfo(DIA_Baron_RoadRockslideObserve, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_FoolBaron, TRUE);
};

func void MIS_Debug_Apply_WreckReached()
{
    MIS_Debug_Apply_RoadRockslide();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, TRUE);

    DetourRiggerDown = TRUE;
    DetourHeroDown = TRUE;
    DetourCampSearchStarted = TRUE;
    DetourCampFound = FALSE;
    DetourCampPrepared = FALSE;
    DetourCampBenchChoiceActive = FALSE;

    Kapitel = 2;
};

func void MIS_Debug_Finish_Detour()
{
    MIS_Debug_Apply_WreckReached();
    MIS_Debug_SetKnowsInfo(DIA_Baron_CampReached, TRUE);

    DetourCampFound = TRUE;
    DetourCampPrepared = TRUE;
    MIS_Detour_status = MIS_COMPLETED;

	RiggerFoolBaronPlayerAgreed = true;
	MIS_Rivals_StartMonitor();
};

func void MIS_Debug_Enter_CampReached()
{
	MIS_Rivals_StartMonitor();
    MIS_Debug_PrepareActors();
    MIS_Debug_Apply_WreckReached();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_CampReached, FALSE);
    DetourCampFound = TRUE;
	SetWorldTimeFrozen(TIME_STORM_PEAK_END_H, TIME_STORM_PEAK_END_M);
	PrepareDetourCamp();
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "CAMP_REACHED_RIGGER");
};

func void MIS_Debug_Enter_Detour()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_Clear_Detour();
    MIS_Detour_status = MIS_ACTIVE;
    Npc_ExchangeRoutine(Baron, "road_rockslide");
    Npc_ExchangeRoutine(Rigger, "road_rockslide");
    SetWorldTimeFrozen(TIME_LIGHT_RAIN_H, TIME_LIGHT_RAIN_M);
    AI_Teleport(hero, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "ROAD_ROCKSLIDE_RIGGER");
};

func void MIS_Debug_Enter_Slope()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_Apply_RoadRockslide();
    Npc_ExchangeRoutine(Baron, "road_rockslide_headache");
    Npc_ExchangeRoutine(Rigger, "slope_approach");
	SetWorldTimeFrozen(TIME_LIGHT_RAIN_H, TIME_LIGHT_RAIN_M);
    AI_Teleport(hero, "SLOPE_APPROACH_RIGGER");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "SLOPE_APPROACH_RIGGER");
};

func void MIS_Debug_Enter_Wreck()
{
    MIS_Debug_PrepareActors();
    MIS_Debug_Apply_RoadRockslide();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_SlopeApproach, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_WreckFirstImpression, FALSE);
    DetourRiggerDown = TRUE;
    DetourHeroDown = TRUE;
    Npc_ExchangeRoutine(Baron, "road_rockslide_headache");
    Npc_ExchangeRoutine(Rigger, "detour_ship_observe");
	SetWorldTimeFrozen(TIME_LIGHT_RAIN_H, TIME_LIGHT_RAIN_M);
    AI_Teleport(hero, "DETOUR_SHIP_OBSERVE_APPROACH");
    AI_Teleport(Baron, "ROAD_ROCKSLIDE_BARON");
    AI_Teleport(Rigger, "DETOUR_SHIP_OBSERVE_APPROACH");
};

// ---- 

func void StartChapterTwo()
{
	// Let ZS_Talk finish before StartDetourCampSearch changes Rigger's routine.
	if (!InfoManager_HasFinished())
	|| Npc_IsInState(Rigger, ZS_Talk)
	|| hero.aivar[AIV_INVINCIBLE]
	|| hero.aivar[AIV_IMPORTANT]
	{
		return;
	};

	FF_Remove(StartChapterTwo);
	B_Kapitelwechsel(2);

	if MIS_Hunt_status == MIS_ACTIVE
	{
		Log_SetTopicStatus(TOPIC_HUNT, LOG_OBSOLETE);
		MIS_Debug_Finish_Hunt_Molerat();
	};

	if MIS_DestroyedBridge_status == MIS_ACTIVE
	{
		Log_SetTopicStatus(TOPIC_DESTROYED_BRIDGE, LOG_OBSOLETE);
		MIS_Debug_Apply_DestroyedBridgeCompleted();
	};
	
	if MIS_Detour_status != MIS_ACTIVE
	{
		MIS_Debug_Apply_RoadRockslide();
	};

	StartDetourCampSearch();
};

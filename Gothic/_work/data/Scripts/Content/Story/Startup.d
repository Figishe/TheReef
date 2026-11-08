func void INIT_GLOBAL()
{
	PrintDebug("INIT_GLOBAL");

    MEM_InitAll();
    InitVobVisibility();
    InitTheReefDebugConfig();

    LeGo_Init(
        LeGo_HookEngine |
        LeGo_View |
        LeGo_FrameFunctions |
        LeGo_Render |
        LeGo_Gamestate |
        LeGo_Trialoge |
		LeGo_ConsoleCommands
    );

    InitRfMapCoordinates();
    InitProjectileTriggerCollisionFix();
    InitCorpseDespawnProtection();
    InitUndying();
    InitDialogueSubtitles();
    InitFogZoneVisibility();
    InitInstantDeath();
    InitRiggerUndying();
    InitRiggerSelectiveDamage();
    InitRangedFightAnimations();
	CC_Register(CC_GotoStory, "goto story", "Apply TheReef story checkpoint");
	CC_Register(CC_GotoTime, "goto time", "Apply TheReef world time (frozen)");
	CC_Register(CC_RiggerMoral, "rigger moral", "Change Rigger moral score");

    RestoreWorldTimeControl();

	B_InitMonsterAttitudes ();
	B_InitGuildAttitudes();
	Wld_SetGuildAttitude(GIL_EBR, ATT_HOSTILE, GIL_ORG);
	Wld_SetGuildAttitude(GIL_ORG, ATT_NEUTRAL, GIL_EBR);
	Wld_SetGuildAttitude(GIL_SLD, ATT_HOSTILE, GIL_ORG);
	Wld_SetGuildAttitude(GIL_ORG, ATT_NEUTRAL, GIL_SLD);
	B_InitNpcGlobals();
};	

func void STARTUP_REEFINTRO ()	
{
	PrintDebug("STARTUP_REEFINTRO");
	Wld_InsertNpc(NPC_Guard,"WP_BALCONY_03");
	Wld_InsertNpc(NPC_Baron,"WP_BALCONY_04");
	Wld_InsertNpc(NPC_Rigger,"BAY_RIGGER");
};

func void INIT_REEFINTRO ()	
{
	PrintDebug("INIT_REEFINTRO");
	INIT_GLOBAL();
	SetWorldTimeFrozen(TIME_PREDAWN_H, TIME_PREDAWN_M);
	FF_ApplyExt(StoryDebug_ApplyConfiguredCheckpoint, 0, 1);
};

func void STARTUP_REEFCOAST ()	
{
	ArrivedToReefCoast = TRUE;

	Dist_ReactBridgeDestroyed = 350;
	Dist_ReactRoadRockslide = 500;
	Dist_ReactGoSeekPlanksOnCape = 1500;
	Dist_ReactGoSeekPlanksInBarn = 1200;
	Dist_ReactGoSeekPlanksInForest = 1200;
	Dist_ReactGoSeekPlanksInArrivalBay = 700;
	Dist_ReactGoSeekPlanksFarAway = 22000;
	Dist_RiggerFarEnoughFromBaronForPrivate = 7500;
	Dist_WaypointClose = 300;
	Dist_WaypointMid = 600;
	Dist_WaypointFar = 1000;

	HermitMutterTheme = MUTTER_SHIPWRECK;

	Wld_SetTime(TIME_DAWN_H, TIME_DAWN_M);
	
	Wld_InsertNpc(NPC_Baron,"ARRIVAL_BARON");
	Wld_InsertNpc(NPC_Rigger,"ARRIVAL_RIGGER");
	Wld_InsertNpc(NPC_Hermit,"HERMIT_BENCH");
	Wld_InsertNpc(NPC_VagrantLeader,"VAGRANT_01");
	Wld_InsertNpc(NPC_VagrantArcher,"VAGRANT_02");

	SPAWN_CHAPTER1();
	SPAWN_CHAPTER_1_5(); // after bridge repair
	SPAWN_CHAPTER2();
	SPAWN_CHAPTER3();
};

// Older saves already have mission state but no journal topics. Restore current goals quietly.
func void ReefDiary_RestoreChapterOne()
{
    if (ReefDiary_ChapterOneInitialized || Kapitel > 1 || !Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
    {
        return;
    };

    ReefDiary_ChapterOneInitialized = true;
    ReefDiary_SetStatus(TOPIC_GLOBAL, LOG_RUNNING);
    Log_AddEntry(TOPIC_GLOBAL, "Барон обещал снять с меня обвинения за помощь. Он ищет ценный груз с разбитого корабля и пока держит при себе, что там везли.");

    ReefDiary_SetStatus(TOPIC_SEARCH_SHIP, LOG_RUNNING);
    if (Npc_KnowsInfo(hero, DIA_Baron_RoadRockslideObserve))
    {
        Log_AddEntry(TOPIC_SEARCH_SHIP, "Старую дорогу завалило. Надо проверить с Канатом тропу вдоль скал.");
    }
    else
    {
        Log_AddEntry(TOPIC_SEARCH_SHIP, "Надо идти на запад по старой дороге и найти разбитый корабль.");
    };

    if (MIS_DestroyedBridge_status == MIS_ACTIVE)
    {
        ReefDiary_SetStatus(TOPIC_DESTROYED_BRIDGE, LOG_RUNNING);
        if (BridgeRepaired)
        {
            Log_AddEntry(TOPIC_DESTROYED_BRIDGE, "Канат навел веревочный мост. Теперь можно перебраться через ущелье.");
        }
        else if (PlanksDelivered)
        {
            Log_AddEntry(TOPIC_DESTROYED_BRIDGE, "Доски у моста. Канат готовит переправу.");
        }
        else if (PlanksFoundInBarn || PlanksFoundInGrotto)
        {
            Log_AddEntry(TOPIC_DESTROYED_BRIDGE, "Я нашел доски. Надо отнести их с Канатом к мосту.");
        }
        else if (Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge))
        {
            Log_AddEntry(TOPIC_DESTROYED_BRIDGE, "Канат может навести веревочный мост. Надо найти сухие доски.");
        }
        else
        {
            Log_AddEntry(TOPIC_DESTROYED_BRIDGE, "Мост обвалился. Надо решить, как перебраться через ущелье.");
        };
    };

    if (MIS_Hunt_status == MIS_ACTIVE)
    {
        ReefDiary_SetStatus(TOPIC_HUNT, LOG_RUNNING);
        if (Hunt_Butcher_Done)
        {
            Log_AddEntry(TOPIC_HUNT, "С добычей разобрались. Надо отнести мясо Барону у моста.");
        }
        else
        {
            Log_AddEntry(TOPIC_HUNT, "Пока Канат готовит переправу, нужно помочь Барону добыть мясо.");
        };
    }
    else if (MIS_Hunt_status == MIS_COMPLETED)
    {
        ReefDiary_SetStatus(TOPIC_HUNT, LOG_RUNNING);
        Log_AddEntry(TOPIC_HUNT, "Я отдал мясо Барону. На стоянке можно будет его поджарить.");
    };
};

func void INIT_REEFCOAST ()	
{
	INIT_GLOBAL();
	ReefDiary_RestoreChapterOne();
	FF_ApplyExt(StoryDebug_ApplyConfiguredCheckpoint, 0, 1);
};

func void STARTUP_TESTREEFCOAST ()	
{
	STARTUP_REEFCOAST();
	Dist_ReactBridgeDestroyed = 350;
	Dist_ReactRoadRockslide = 400;
	Dist_ReactGoSeekPlanksOnCape = 500;
	Dist_ReactGoSeekPlanksInBarn = 500;
	Dist_ReactGoSeekPlanksInForest = 400;
	Dist_ReactGoSeekPlanksInArrivalBay = 400;
	Dist_ReactGoSeekPlanksFarAway = 5000;
	Dist_RiggerFarEnoughFromBaronForPrivate = 1500;
};

func void INIT_TESTREEFCOAST ()	
{
    INIT_REEFCOAST();
};

func void STARTUP_REEFOUTRO ()	
{
	LoadedToReefOutro = true;
	Wld_SetTime(TIME_CH2_END_H, TIME_CH2_END_M);
	MIS_Final_StartupOutro();
};

func void INIT_REEFOUTRO ()	
{
    INIT_GLOBAL();
	SetWorldTimeFrozen(TIME_CH2_END_H, TIME_CH2_END_M);
	MIS_Final_InitOutro();
};

func void STARTUP_TESTREEFOUTRO ()	
{
	STARTUP_REEFOUTRO();
};

func void INIT_TESTREEFOUTRO ()	
{
    INIT_REEFOUTRO();
};

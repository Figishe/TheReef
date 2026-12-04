func string CC_DiaCAM(var string param)
{
    param = STR_Upper(param);

    if (Hlp_StrCmp(param, " ENABLE")) {
        DiaCAM_Enable();
        return "Dialogue camera enabled";
    };

    if (Hlp_StrCmp(param, " DISABLE")) {
        DiaCAM_Disable();
        return "Dialogue camera disabled";
    };

    return ConcatStrings(ConcatStrings("Dialogue camera: ", Debug_GetDiaCAMStatus()), ". Usage: diacam <enable|disable>");
};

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
	CC_Register(CC_DiaCAM, "diacam", "Enable or disable the dialogue camera");

    RestoreWorldTimeControl();

	B_InitMonsterAttitudes ();
	B_InitGuildAttitudes();
	Wld_SetGuildAttitude(GIL_EBR, ATT_HOSTILE, GIL_ORG);
	Wld_SetGuildAttitude(GIL_ORG, ATT_NEUTRAL, GIL_EBR);
	Wld_SetGuildAttitude(GIL_SLD, ATT_HOSTILE, GIL_ORG);
	Wld_SetGuildAttitude(GIL_ORG, ATT_NEUTRAL, GIL_SLD);
	B_InitNpcGlobals();
};	

func void STARTUP_MINEVALLEY_FRIENDSSPOT ()	
{
	PrintDebug("STARTUP_MINEVALLEY_FRIENDSSPOT");
	Wld_InsertNpc(PC_Thief,"TRIA_DIEGO");
	Wld_InsertNpc(PC_Psionic,"TRIA_LESTER");
};

func void INIT_MINEVALLEY_FRIENDSSPOT ()	
{
	PrintDebug("INIT_MINEVALLEY_FRIENDSSPOT");
	INIT_GLOBAL();
	SetWorldTimeFrozen(TIME_PREDAWN_H, TIME_PREDAWN_M);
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
	if (Gamestate != Gamestate_Loaded) {
		SetWorldTimeFrozen(TIME_PREDAWN_H, TIME_PREDAWN_M);
	};
	FF_ApplyExt(StoryDebug_ApplyConfiguredCheckpoint, 0, 1);
};

func void STARTUP_REEFCOAST ()	
{
	if (DepartedForReef && !ArrivedToReefCoast) {
		PlayVideo("arrival.bik");
	};
	ArrivedToReefCoast = TRUE;

	Dist_ReactBridgeDestroyed = 1000;
	Dist_ReactRoadRockslide = 500;
	Dist_ReactGoSeekPlanksOnCape = 1500;
	Dist_ReactGoSeekPlanksInBarn = 1200;
	Dist_ReactGoSeekPlanksInForest = 3250;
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

func void INIT_REEFCOAST ()	
{
	INIT_GLOBAL();
	// Gothic 1 restores the instance NPC type when loading a save.
	if MIS_Final_IsBaronFightAllowed()
	{
		MIS_Final_InitBaronFight();
	};
	MIS_Rivals_RestoreGuildAttitudes();
	// Keep the Arrival cave groups from aggroing each other on spawn.
	Wld_SetGuildAttitude(GIL_MINECRAWLER, ATT_NEUTRAL, GIL_GOBBO);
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
	PlayVideo("weather_calm_down.bik");
	LoadedToReefOutro = true;
	Wld_SetTime(TIME_CH2_END_H, TIME_CH2_END_M);
	MIS_Final_StartupOutro();
};

func void INIT_REEFOUTRO ()	
{
    INIT_GLOBAL();
	SetWorldTimeFrozen(TIME_CH2_END_H, TIME_CH2_END_M);
	MIS_Final_InitOutro();
	MIS_Final_FinishWeatherCalmDownCutscene(); // fix games saved right in the middle of calm down ai queue
};

func void STARTUP_TESTREEFOUTRO ()	
{
	STARTUP_REEFOUTRO();
};

func void INIT_TESTREEFOUTRO ()	
{
    INIT_REEFOUTRO();
};

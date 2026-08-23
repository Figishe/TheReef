func void INIT_GLOBAL()
{
	PrintDebug("INIT_GLOBAL");

    MEM_InitAll();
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

    InitUndying();
    InitRiggerUndying();
	CC_Register(CC_GotoStory, "goto story", "Apply TheReef story checkpoint");
	CC_Register(CC_GotoTime, "goto time", "Apply TheReef world time (frozen)");
	CC_Register(CC_RiggerMoral, "rigger moral", "Change Rigger moral score");

    LogOnscreenEnabled = TRUE;  // Disable on release
    RestoreWorldTimeControl();
};

//-------- eigentliche Startup des Spiels --------
func void INIT_WORLD ()
{
    B_InitMonsterAttitudes ();
};

func void STARTUP_WORLD ()
{
	//die folgende Zeile gilt nur, bis die INIT_...-Funktionen von Ulf unterst�tzt werden.
	INIT_WORLD					();
	// Intro cinematic was here
};

/********************************************************
*                                                       *
*												        *
*					ENDE STARTUP WORLD					*
*												        *
*					ENDE STARTUP WORLD					*
*                                                       *
*					ENDE STARTUP WORLD					*
*                                                       *
*					ENDE STARTUP WORLD					*
*                                                       *
*					ENDE STARTUP WORLD					*
*                                                       *
*                                                       *
********************************************************/		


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
	SetWorldTimeFrozen(5,00);
    B_InitMonsterAttitudes ();
	B_InitGuildAttitudes();
	B_InitNpcGlobals();
	Wld_SendTrigger ("WAVES");
};


func void SPAWN_CHAPTER1()
{
	Wld_InsertNpc(Firewaran, "ARRIVAL_BEACH_05");
	Wld_InsertNpc(Firewaran, "ARRIVAL_BEACH_05");
	Wld_InsertNpc(Firewaran, "ARRIVAL_BEACH_05");

	Wld_InsertNpc(BlackGobboMace, "ARRIVAL_PATH_02");
	Wld_InsertNpc(BlackGobboMace, "ARRIVAL_PATH_02");
	Wld_InsertNpc(BlackGobboMace, "ARRIVAL_PATH_02");
	Wld_InsertNpc(BlackGobboMace, "ARRIVAL_PATH_02");

	Wld_InsertNpc(Bloodfly, "ARRIVAL_PATH_07");
	Wld_InsertNpc(Bloodfly, "ARRIVAL_PATH_07");
	Wld_InsertNpc(Bloodfly, "ARRIVAL_PATH_07");

	Wld_InsertNpc(Bloodfly, "CAPE_PATH_07");
	Wld_InsertNpc(Bloodfly, "CAPE_PATH_07");
	Wld_InsertNpc(Bloodfly, "CAPE_PATH_07");

	Wld_InsertNpc(Wolf, "CAPE_PATH_14");
	Wld_InsertNpc(Wolf, "CAPE_PATH_14");
	
	Wld_InsertNpc(Waran, "ARRIVAL_PATH_17");
	Wld_InsertNpc(Waran, "ARRIVAL_PATH_17");

	Wld_InsertNpc(GreenGobboClub, "BARN_01");
	Wld_InsertNpc(GreenGobboClub, "BARN_02");
	Wld_InsertNpc(GreenGobboClub, "BARN_03");
	Wld_InsertNpc(GreenGobboClub, "BARN_01");

	Wld_InsertNpc(YoungLurker, "CAPE_BAY_002");

	Wld_InsertNpc(GreenGobboSword, "CAPE_PATH_27");
	Wld_InsertNpc(GreenGobboClub, "CAPE_PATH_27");
	Wld_InsertNpc(GreenGobboClub, "CAPE_PATH_27");
	Wld_InsertNpc(GreenGobboClub, "CAPE_PATH_27");
	Wld_InsertNpc(GreenGobboClub, "CAPE_PATH_27");

	Wld_InsertNpc(Waran, "CAPE_PATH_32");
	Wld_InsertNpc(Waran, "CAPE_PATH_32");
	Wld_InsertNpc(Waran, "CAPE_PATH_32");

	Wld_InsertNpc(Bloodfly, "CAPE_PATH_42");
	Wld_InsertNpc(Bloodfly, "CAPE_PATH_42");
	Wld_InsertNpc(Bloodfly, "CAPE_PATH_42");

	Wld_InsertNpc(YoungLurker, "CAPE_GROTTO_05");

	Wld_InsertNpc(Wolf, "FOREST_22");
	Wld_InsertNpc(Wolf, "FOREST_26");
	Wld_InsertNpc(Wolf, "FOREST_22");

	Wld_InsertNpc(Bloodfly, "FOREST_033");
	Wld_InsertNpc(Bloodfly, "FOREST_033");
	Wld_InsertNpc(Bloodfly, "FOREST_033");

	Wld_InsertNpc(Bloodfly, "FOREST_042");
	Wld_InsertNpc(Bloodfly, "FOREST_042");

	Wld_InsertNpc(Bloodfly, "PATH_FOREST_14");
	Wld_InsertNpc(Bloodfly, "PATH_FOREST_14");
	Wld_InsertNpc(Bloodfly, "PATH_FOREST_14");

	Wld_InsertNpc(Wolf, "FOREST_13");
	Wld_InsertNpc(Wolf, "FOREST_13");
	Wld_InsertNpc(Wolf, "FOREST_13");
	Wld_InsertNpc(Wolf, "FOREST_13");
	Wld_InsertNpc(Wolf, "FOREST_13");

	Wld_InsertNpc(Wolf, "FOREST_029");
	Wld_InsertNpc(Wolf, "FOREST_029");

	Wld_InsertNpc(Wolf, "FOREST_035");
	Wld_InsertNpc(Wolf, "FOREST_035");

	Wld_InsertNpc(Waran, "FOREST_061");
	Wld_InsertNpc(Waran, "FOREST_061");

	Wld_InsertNpc(Bloodfly, "FOREST_074");
	Wld_InsertNpc(Bloodfly, "FOREST_074");

	Wld_InsertNpc(Waran, "FOREST_078");
	Wld_InsertNpc(Waran, "FOREST_078");

	Wld_InsertNpc(YoungLurker, "FOREST_082");

	Wld_InsertNpc(Bloodfly, "FOREST_18");
	Wld_InsertNpc(Bloodfly, "FOREST_18");
	Wld_InsertNpc(Bloodfly, "FOREST_18");

	Wld_InsertNpc(Bloodfly, "FOREST_08");
	Wld_InsertNpc(Bloodfly, "FOREST_08");
	Wld_InsertNpc(Bloodfly, "FOREST_08");

	Wld_InsertNpc(YoungLurker, "FOREST_POND_01");
	Wld_InsertNpc(YoungLurker, "FOREST_POND_01");
	Wld_InsertNpc(Bloodfly, "FOREST_POND_02");
	Wld_InsertNpc(Bloodfly, "FOREST_POND_02");
	Wld_InsertNpc(Bloodfly, "FOREST_POND_02");
	Wld_InsertNpc(Bloodfly, "FOREST_POND_02");

	Wld_InsertNpc(Waran, "FOREST_POND_013");
	Wld_InsertNpc(Waran, "FOREST_POND_012");

	Wld_InsertNpc(Snapper, "FOREST_CANYON_005");
	Wld_InsertNpc(Snapper, "FOREST_CANYON_006");
	Wld_InsertNpc(Snapper, "FOREST_CANYON_007");
	Wld_InsertNpc(Snapper, "FOREST_CANYON_008");
	
	Wld_InsertNpc(Bloodfly, "FOREST_CANYON_012");
	Wld_InsertNpc(Bloodfly, "FOREST_CANYON_012");
	Wld_InsertNpc(Bloodfly, "FOREST_CANYON_011");

	Wld_InsertNpc(Waran, "FOREST_CANYON_027");

	
	Wld_InsertNpc(YoungLurker, "FOREST_POND_07");

	Wld_InsertNpc(Waran, "ROAD_PATH_BACK_GROVE_17");
	Wld_InsertNpc(Waran, "ROAD_PATH_BACK_GROVE_17");
	Wld_InsertNpc(Waran, "ROAD_PATH_BACK_GROVE_17");

	Wld_InsertNpc(Snapper, "ROAD_PATH_BACK_GROVE_04");
	Wld_InsertNpc(Snapper, "ROAD_PATH_BACK_GROVE_04");
	Wld_InsertNpc(Snapper, "ROAD_PATH_BACK_GROVE_04");

	Wld_InsertNpc(Bloodfly, "ROAD_PATH_BACK_GROVE_02");
	Wld_InsertNpc(Bloodfly, "ROAD_PATH_BACK_GROVE_02");
	Wld_InsertNpc(Bloodfly, "ROAD_PATH_BACK_GROVE_02");

	Wld_InsertNpc(GreenGobboClub, "ROAD_PATH_BACK_09");
	Wld_InsertNpc(GreenGobboClub, "ROAD_PATH_BACK_09");
	Wld_InsertNpc(GreenGobboClub, "ROAD_PATH_BACK_09");

	Wld_InsertNpc(GreenGobboSword, "ROCK_ABOVE_ARRIVAL_015");
	Wld_InsertNpc(GreenGobboSword, "ROCK_ABOVE_ARRIVAL_016");
	Wld_InsertNpc(GreenGobboSword, "ROCK_ABOVE_ARRIVAL_016");

	Wld_InsertNpc(Minecrawler, "CAVE_ARRIVA_007");
	Wld_InsertNpc(Minecrawler, "CAVE_ARRIVA_005");
	Wld_InsertNpc(Minecrawler, "CAVE_ARRIVA_023");

	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_022");
	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_022");
	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_022");

	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_013");
	Wld_InsertNpc(GreenGobboClub, "CAVE_ARRIVA_013");
	Wld_InsertNpc(GreenGobboClub, "CAVE_ARRIVA_013");
	Wld_InsertNpc(GreenGobboClub, "CAVE_ARRIVA_013");
	Wld_InsertNpc(GreenGobboClub, "CAVE_ARRIVA_013");

	Wld_InsertNpc(GreenGobboClub, "CAVE_ARRIVA_026");
	Wld_InsertNpc(GreenGobboClub, "CAVE_ARRIVA_026");
	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_026");

	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_001");
	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_001");
	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_001");
	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_002");
	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_002");
	Wld_InsertNpc(GreenGobboSword, "CAVE_ARRIVA_002");

	Wld_InsertNpc(Wolf, "ROAD_PATH_BACK_GROVE_12");
};

func void SPAWN_CHAPTER_1_5()
{
	Wld_InsertNpc(Waran, "ROAD_PATH_OBA_05");
	Wld_InsertNpc(Waran, "ROAD_PATH_OBA_05");
	Wld_InsertNpc(Waran, "ROAD_PATH_OBA_04");
	
	Wld_InsertNpc(Wolf, "ROAD_PATH_OBA_10");
	Wld_InsertNpc(Wolf, "ROAD_PATH_OBA_13");
	Wld_InsertNpc(Wolf, "ROAD_PATH_OBA_12");

	Wld_InsertNpc(Scavenger, "DETOUR_PATH_OBA_11");
	Wld_InsertNpc(Scavenger, "DETOUR_PATH_OBA_11");
	Wld_InsertNpc(Scavenger, "DETOUR_PATH_OBA_11");
	Wld_InsertNpc(Scavenger, "DETOUR_PATH_OBA_11");
	Wld_InsertNpc(Scavenger, "DETOUR_PATH_OBA_11");

	Wld_InsertNpc(Waran, "DETOUR_PATH_OBA_16");
	Wld_InsertNpc(Waran, "DETOUR_PATH_OBA_16");
	Wld_InsertNpc(Waran, "DETOUR_PATH_OBA_16");


	Wld_InsertNpc(BlackGobboMace, "DETOUR_CLIFF_04");
	Wld_InsertNpc(GreenGobboClub, "DETOUR_CLIFF_04");
	Wld_InsertNpc(GreenGobboSword, "DETOUR_CLIFF_04");
	Wld_InsertNpc(GreenGobboSword, "DETOUR_CLIFF_04");

	Wld_InsertNpc(GreenGobboClub, "BARN_MEADOW_005");
	Wld_InsertNpc(GreenGobboClub, "BARN_MEADOW_005");
	Wld_InsertNpc(GreenGobboClub, "BARN_MEADOW_005");

	Wld_InsertNpc(Snapper, "BARN_MEADOW_022");
	Wld_InsertNpc(Snapper, "BARN_MEADOW_022");


	Wld_InsertNpc(Bloodfly, "ROCK_ABOVE_ARRIVAL_020");
	Wld_InsertNpc(Bloodfly, "ROCK_ABOVE_ARRIVAL_020");

	Wld_InsertNpc(Waran, "ROCK_ABOVE_ARRIVAL_050");

	Wld_InsertNpc(Snapper, "BARN_MEADOW_034");
	Wld_InsertNpc(Snapper, "BARN_MEADOW_034");

	Wld_InsertNpc(Snapper, "BARN_MEADOW_025");
	Wld_InsertNpc(Snapper, "BARN_MEADOW_025");
	Wld_InsertNpc(Snapper, "BARN_MEADOW_025");
	Wld_InsertNpc(Snapper, "BARN_MEADOW_025");
	

	Wld_InsertNpc(GreenGobboClub, "ROCK_ABOVE_ARRIVAL_032");
	Wld_InsertNpc(GreenGobboClub, "ROCK_ABOVE_ARRIVAL_032");
	Wld_InsertNpc(GreenGobboClub, "ROCK_ABOVE_ARRIVAL_032");
	Wld_InsertNpc(GreenGobboSword, "ROCK_ABOVE_ARRIVAL_032");
	Wld_InsertNpc(GreenGobboSword, "ROCK_ABOVE_ARRIVAL_032");


	Wld_InsertNpc(YoungTroll, "ROCK_ABOVE_ARRIVAL_049");
	Wld_InsertNpc(GreenGobboClub, "ROCK_ABOVE_ARRIVAL_049");
	Wld_InsertNpc(GreenGobboClub, "ROCK_ABOVE_ARRIVAL_049");
	Wld_InsertNpc(GreenGobboClub, "ROCK_ABOVE_ARRIVAL_049");
	Wld_InsertNpc(GreenGobboClub, "ROCK_ABOVE_ARRIVAL_049");
	Wld_InsertNpc(GreenGobboClub, "ROCK_ABOVE_ARRIVAL_049");
	Wld_InsertNpc(GreenGobboClub, "ROCK_ABOVE_ARRIVAL_049");
};

func void SPAWN_CHAPTER2()
{
	//  ---------------------- DETOUR ----------------------

	Wld_InsertNpc(Scavenger, "DETOUR_WRECK_010");
	Wld_InsertNpc(Scavenger, "DETOUR_WRECK_010");
	Wld_InsertNpc(Scavenger, "DETOUR_WRECK_010");

	Wld_InsertNpc(Wolf, "DETOUR_WRECK_015");
	Wld_InsertNpc(Wolf, "DETOUR_WRECK_015");
	
	Wld_InsertNpc(Scavenger, "DETOUR_WRECK_033");
	Wld_InsertNpc(Scavenger, "DETOUR_WRECK_033");
	Wld_InsertNpc(Scavenger, "DETOUR_WRECK_033");

	Wld_InsertNpc(GreenGobboClub, "DETOUR_WRECK_023");
	Wld_InsertNpc(GreenGobboSword, "DETOUR_WRECK_023");
	Wld_InsertNpc(GreenGobboSword, "DETOUR_WRECK_023");
	Wld_InsertNpc(GreenGobboSword, "DETOUR_WRECK_023");
	Wld_InsertNpc(GreenGobboSword, "DETOUR_WRECK_023");

	Wld_InsertNpc(Waran, "DETOUR_FORT_003");
	Wld_InsertNpc(Waran, "DETOUR_FORT_003");

	Wld_InsertNpc(Scavenger, "DETOUR_CAMP_037");
	Wld_InsertNpc(Scavenger, "DETOUR_CAMP_037");
	Wld_InsertNpc(Scavenger, "DETOUR_CAMP_037");
	Wld_InsertNpc(Scavenger, "DETOUR_CAMP_037");

	Wld_InsertNpc(GreenGobboSword, "DETOUR_CAMP_040");
	Wld_InsertNpc(GreenGobboSword, "DETOUR_CAMP_040");
	Wld_InsertNpc(GreenGobboClub, "DETOUR_CAMP_039");
	Wld_InsertNpc(GreenGobboClub, "DETOUR_CAMP_039");
	Wld_InsertNpc(BlackGobboMace, "DETOUR_CAMP_039");

	//  ---------------------- ASCENT ----------------------

	Wld_InsertNpc(Bloodfly, "ASCENT0_PATH_09");
	Wld_InsertNpc(Bloodfly, "ASCENT0_PATH_09");

	Wld_InsertNpc(Waran, "ASCENT0_PATH_18");
	Wld_InsertNpc(Waran, "ASCENT0_PATH_18");
	Wld_InsertNpc(Waran, "ASCENT0_PATH_19");

	Wld_InsertNpc(Lurker, "FP_ROAM_ASCENT0_010");

	//  ---------------------- FORT ----------------------

	Wld_InsertNpc(Harpie_Fort_1, "FORT_HARPIE_01");
	Wld_InsertNpc(Harpie_Fort_2, "FORT_HARPIE_02");
	Wld_InsertNpc(Harpie_Fort_3, "FORT_HARPIE_03");

	Wld_InsertNpc(Firewaran, "FORT_005");
	Wld_InsertNpc(Firewaran, "FORT_005");

	Wld_InsertNpc(BlackGobboMace, "FORT_019");
	Wld_InsertNpc(BlackGobboMace, "FORT_019");
	Wld_InsertNpc(BlackGobboMace, "FORT_020");
	Wld_InsertNpc(BlackGobboMace, "FORT_020");
	Wld_InsertNpc(BlackGobboMace, "FORT_020");

	Wld_InsertNpc(BlackGobboMace, "ROAD_FORT_022");
	Wld_InsertNpc(BlackGobboMace, "ROAD_FORT_022");
	Wld_InsertNpc(BlackGobboMace, "ROAD_FORT_022");	

	Wld_InsertNpc(Meatbug, "FORT_012");
	Wld_InsertNpc(Meatbug, "FORT_012");
	Wld_InsertNpc(Meatbug, "FORT_012");

	Wld_InsertNpc(Snapper, "ROAD_FORT_013");
	Wld_InsertNpc(Snapper, "ROAD_FORT_013");
	Wld_InsertNpc(Snapper, "ROAD_FORT_013");

	Wld_InsertNpc(Snapper, "ROAD_ABOVE_FORT_016");
	Wld_InsertNpc(Snapper, "ROAD_ABOVE_FORT_016");
	Wld_InsertNpc(Snapper, "ROAD_ABOVE_FORT_016");
	Wld_InsertNpc(Snapper, "ROAD_ABOVE_FORT_015");
	Wld_InsertNpc(Snapper, "ROAD_ABOVE_FORT_015");
	Wld_InsertNpc(Snapper, "ROAD_ABOVE_FORT_015");

	//  ---------------------- CAMP ----------------------

	Wld_InsertNpc(Scavenger, "CAMP_CLIFF_020");
	Wld_InsertNpc(Scavenger, "CAMP_CLIFF_020");
	Wld_InsertNpc(Scavenger, "CAMP_CLIFF_020");

	Wld_InsertNpc(Waran, "CAMP_CLIFF_029");
	Wld_InsertNpc(Waran, "CAMP_CLIFF_029");
	Wld_InsertNpc(Waran, "CAMP_CLIFF_030");
	Wld_InsertNpc(Waran, "CAMP_CLIFF_030");
	Wld_InsertNpc(Waran, "CAMP_CLIFF_034");
	Wld_InsertNpc(Waran, "CAMP_CLIFF_034");

	//  ---------------------- LAKE ----------------------

	Wld_InsertNpc(Lurker, "LAKE_HERMIT_007");
	Wld_InsertNpc(Lurker, "LAKE_HERMIT_007");

	Wld_InsertNpc(Lurker, "LAKE_HERMIT_030");

	Wld_InsertNpc(Firewaran_WindCatcher, "LAKE_HERMIT_001");

	Wld_InsertNpc(Bloodfly, "LAKE_HERMIT_014");
	Wld_InsertNpc(Bloodfly, "LAKE_HERMIT_014");
	Wld_InsertNpc(Bloodfly, "LAKE_HERMIT_014");
	Wld_InsertNpc(Bloodfly, "LAKE_HERMIT_014");

	Wld_InsertNpc(Lurker, "LAKE_HERMIT_CAVE_007");
	Wld_InsertNpc(Bloodfly, "LAKE_HERMIT_CAVE_007");
	Wld_InsertNpc(Bloodfly, "LAKE_HERMIT_CAVE_007");
	Wld_InsertNpc(Bloodfly, "LAKE_HERMIT_CAVE_007");

	Wld_InsertNpc(Snapper, "LAKE_HERMIT_CLIFF_003");
	Wld_InsertNpc(Snapper, "LAKE_HERMIT_CLIFF_003");
	Wld_InsertNpc(Snapper, "LAKE_HERMIT_CLIFF_003");
	
	//  ---------------------- CAPE ----------------------

	Wld_InsertNpc(Waran, "CH2_CAPE_018");
	Wld_InsertNpc(Waran, "CH2_CAPE_005");
	Wld_InsertNpc(Waran, "CH2_CAPE_019");
	Wld_InsertNpc(Waran, "CH2_CAPE_019");
	Wld_InsertNpc(Waran, "CH2_CAPE_016");
	Wld_InsertNpc(Waran, "CH2_CAPE_016");

	Wld_InsertNpc(Scavenger, "CH2_CAPE_027");
	Wld_InsertNpc(Scavenger, "CH2_CAPE_027");
	Wld_InsertNpc(Scavenger, "CH2_CAPE_023");

	Wld_InsertNpc(Wolf, "CH2_CAPE_UPPER_006");
	Wld_InsertNpc(Wolf, "CH2_CAPE_UPPER_006");
	Wld_InsertNpc(Wolf, "CH2_CAPE_UPPER_006");

	Wld_InsertNpc(Wolf, "CH2_CAPE_UPPER_008");
	Wld_InsertNpc(Wolf, "CH2_CAPE_UPPER_008");
	
	Wld_InsertNpc(Wolf, "CH2_CAPE_UPPER_004");
	
	Wld_InsertNpc(Scavenger, "HILL_CH2_CAPE_002");
	Wld_InsertNpc(Scavenger, "HILL_CH2_CAPE_003");
	Wld_InsertNpc(Scavenger, "HILL_CH2_CAPE_004");
	Wld_InsertNpc(Scavenger, "HILL_CH2_CAPE_004");


	Wld_InsertNpc(Waran, "FERN_ROCK_027");
	Wld_InsertNpc(Waran, "FERN_ROCK_026");
	Wld_InsertNpc(Waran, "FERN_ROCK_006");
	Wld_InsertNpc(Waran, "FERN_ROCK_006");
	Wld_InsertNpc(Waran, "FERN_ROCK_006");
	Wld_InsertNpc(Waran, "FERN_ROCK_001");
	Wld_InsertNpc(Waran, "FERN_ROCK_001");
	Wld_InsertNpc(Waran, "FERN_ROCK_001");
	
	//  ---------------------- HERMIT ----------------------

	Wld_InsertNpc(Scavenger, "FOREST_ABOVE_HERMIT_019");
	Wld_InsertNpc(Scavenger, "FOREST_ABOVE_HERMIT_019");
	Wld_InsertNpc(Scavenger, "FOREST_ABOVE_HERMIT_020");
	Wld_InsertNpc(Scavenger, "FOREST_ABOVE_HERMIT_020");

	Wld_InsertNpc(Wolf, "FOREST_ABOVE_HERMIT_003");
	Wld_InsertNpc(Wolf, "FOREST_ABOVE_HERMIT_004");
	Wld_InsertNpc(Wolf, "FOREST_ABOVE_HERMIT_015");
	Wld_InsertNpc(Wolf, "FOREST_ABOVE_HERMIT_015");

	Wld_InsertNpc(Wolf, "FOREST_ABOVE_HERMIT_007");
	Wld_InsertNpc(Wolf, "FOREST_ABOVE_HERMIT_007");
	Wld_InsertNpc(Wolf, "FOREST_ABOVE_HERMIT_008");
	
	Wld_InsertNpc(Bloodfly, "FOREST_ABOVE_HERMIT_008");
	Wld_InsertNpc(Bloodfly, "FOREST_ABOVE_HERMIT_008");
	Wld_InsertNpc(Bloodfly, "FOREST_ABOVE_HERMIT_009");
	Wld_InsertNpc(Bloodfly, "FOREST_ABOVE_HERMIT_009");

	Wld_InsertNpc(Snapper, "HERMIT_WASTELAND_018");
	Wld_InsertNpc(Snapper, "HERMIT_WASTELAND_018");
	Wld_InsertNpc(Snapper, "HERMIT_WASTELAND_019");
	Wld_InsertNpc(Snapper, "HERMIT_WASTELAND_019");
	Wld_InsertNpc(Snapper, "HERMIT_WASTELAND_020");

	Wld_InsertNpc(Scavenger, "ROAD_TO_HERMIT_MEADOW_009");
	Wld_InsertNpc(Scavenger, "ROAD_TO_HERMIT_MEADOW_009");
	Wld_InsertNpc(Scavenger, "ROAD_TO_HERMIT_MEADOW_009");

	Wld_InsertNpc(Scavenger, "ROAD_TO_HERMIT_MEADOW_005");
	Wld_InsertNpc(Scavenger, "ROAD_TO_HERMIT_MEADOW_005");

	Wld_InsertNpc(Waran, "ROAD_TO_HERMIT_MEADOW_016");
	Wld_InsertNpc(Waran, "ROAD_TO_HERMIT_MEADOW_016");
	Wld_InsertNpc(Waran, "ROAD_TO_HERMIT_MEADOW_016");
	

};

func void SPAWN_CHAPTER3()
{
	Wld_InsertNpc(Harpie_Ship_1, "SHIP_HARPIE_001");
	Wld_InsertNpc(Harpie_Ship_2, "SHIP_HARPIE_002");
	Wld_InsertNpc(Harpie_Ship_3, "SHIP_HARPIE_003");
	Wld_InsertNpc(Harpie_Ship_4, "SHIP_HARPIE_004");
	Wld_InsertNpc(Harpie_Ship_5, "SHIP_HARPIE_005");
	Wld_InsertNpc(Harpie_Ship_6, "SHIP_HARPIE_006");
	Wld_InsertNpc(Harpie_Ship_7, "SHIP_HARPIE_007");
};


func void STARTUP_REEFCOAST ()	
{
	ArrivedToReefCoast = TRUE;

	Dist_ReactBridgeDestroyed = 350;
	Dist_ReactRoadRockslide = 500;
	Dist_ReactGoSeekPlanksOnCape = 1200;
	Dist_ReactGoSeekPlanksInBarn = 1200;
	Dist_ReactGoSeekPlanksInForest = 1200;
	Dist_ReactGoSeekPlanksInArrivalBay = 700;
	Dist_ReactGoSeekPlanksFarAway = 22000;
	Dist_RiggerFarEnoughFromBaronForPrivate = 7500;
	Dist_WaypointClose = 300;
	Dist_WaypointMid = 600;
	Dist_WaypointFar = 1000;

	HermitMutterTheme = MUTTER_SHIPWRECK;

	Wld_SetTime(5,10);
	
	Wld_InsertNpc(NPC_Baron,"ARRIVAL_BARON");
	Wld_InsertNpc(NPC_Rigger,"ARRIVAL_RIGGER");
	Wld_InsertNpc(NPC_Hermit,"HERMIT_BENCH");
	Wld_InsertNpc(NPC_Vagrant1,"VAGRANT_01");
	Wld_InsertNpc(NPC_Vagrant2,"VAGRANT_02");

	SPAWN_CHAPTER1();
	SPAWN_CHAPTER_1_5(); // after bridge repair
	SPAWN_CHAPTER2();
	SPAWN_CHAPTER3();
};

func void INIT_REEFCOAST ()	
{
	INIT_GLOBAL();
    B_InitMonsterAttitudes ();
	B_InitGuildAttitudes();
	B_InitNpcGlobals();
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


/**********************************************************
*                                                         *
*												          *
*						ENDE 						      *
*												          *
*						ENDE 						      *
*												          *
*						ENDE 						      *
*												          *
*						ENDE 						      *
*												          *
*						ENDE	 					      *
*												          *
*												          *
**********************************************************/




//-------- eigentliche Startup des Spiels --------
func void INIT_WORLD ()
{
    B_InitMonsterAttitudes ();
};

func void STARTUP_WORLD ()
{
	//die folgende Zeile gilt nur, bis die INIT_...-Funktionen von Ulf unterstützt werden.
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
	Wld_SetTime(5,00);
	Wld_InsertNpc(NPC_Guard,"WP_BALCONY_03");
	Wld_InsertNpc(NPC_Baron,"WP_BALCONY_04");
	Wld_InsertNpc(NPC_Rigger,"BAY_RIGGER");
};

func void INIT_REEFINTRO ()	
{
    B_InitMonsterAttitudes ();
	B_InitGuildAttitudes();
	B_InitNpcGlobals();
	Wld_SendTrigger ("WAVES");
};


func void STARTUP_REEFCOAST ()	
{
	ArrivedToReefCoast = TRUE;

	Dist_ReactBridgeDestroyed = 1200;
	Dist_ReactGoSeekPlanksOnCape = 1200;
	Dist_ReactGoSeekPlanksInBarn = 1200;
	Dist_ReactGoSeekPlanksInForest = 1200;
	Dist_ReactGoSeekPlanksInArrivalBay = 1200;
	Dist_ReactGoSeekPlanksFarAway = 15000;
	Dist_RiggerFarEnoughFromBaronForPrivate = 10000;

	Wld_SetTime(5,10);
	
	Wld_InsertNpc(NPC_Baron,"ARRIVAL_BARON");
	Wld_InsertNpc(NPC_Rigger,"ARRIVAL_RIGGER");

	Npc_ExchangeRoutine(Baron, "arrival"); 
	Npc_ExchangeRoutine(Rigger, "arrival"); 

	AI_ContinueRoutine(Baron);
	AI_ContinueRoutine(Rigger);
};

func void INIT_REEFCOAST ()	
{
    B_InitMonsterAttitudes ();
	B_InitGuildAttitudes();
	B_InitNpcGlobals();
};

func void STARTUP_TESTREEFCOAST ()	
{
	STARTUP_REEFCOAST();
	Dist_ReactBridgeDestroyed = 350;
	Dist_ReactGoSeekPlanksOnCape = 500;
	Dist_ReactGoSeekPlanksInBarn = 500;
	Dist_ReactGoSeekPlanksInForest = 600;
	Dist_ReactGoSeekPlanksInArrivalBay = 400;
	Dist_ReactGoSeekPlanksFarAway = 5000;
	Dist_RiggerFarEnoughFromBaronForPrivate = 3000;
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
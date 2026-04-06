//-------- eigentliche Startup des Spiels --------
FUNC VOID INIT_WORLD ()
{
    B_InitMonsterAttitudes ();
};

FUNC VOID STARTUP_WORLD ()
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


FUNC VOID STARTUP_REEFINTRO ()	
{
	Wld_SetTime(5,00);
	Wld_InsertNpc(NPC_Guard,"WP_BALCONY_03");
	Wld_InsertNpc(NPC_Baron,"WP_BALCONY_04");
	Wld_InsertNpc(NPC_Rigger,"BAY_RIGGER");
};

FUNC VOID INIT_REEFINTRO ()	
{
    B_InitMonsterAttitudes ();
	B_InitGuildAttitudes();
	Wld_SendTrigger ("WAVES");
};


FUNC VOID STARTUP_REEFCOAST ()	
{
	Wld_SetTime(5,20);
};

FUNC VOID INIT_REEFCOAST ()	
{
    B_InitMonsterAttitudes ();
	B_InitGuildAttitudes();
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
const int BARON_GUIDE_HURRY_COOLDOWN = 8000;
var int BaronGuideNextHurryAt;

func void B_GuidePC_Baron_SayHurryUp()
{
	var int hurryPhraseVariant;
	hurryPhraseVariant += 1;

	if (hurryPhraseVariant >= 5)
	{
		hurryPhraseVariant = 0;
	};

	if (TimerGT() < BaronGuideNextHurryAt)
	{
		return;
	};

	if Hlp_Random(100) > 25 // %
	{
		return;
	};

	BaronGuideNextHurryAt = TimerGT() + BARON_GUIDE_HURRY_COOLDOWN;

	if (hurryPhraseVariant == 0)
	{
		AI_Output (self, NULL, "DIA_BARON_BARON_HURRY_UP_00_10"); //ChodŸ tu!
	}
	else if (hurryPhraseVariant == 1)
	{
		AI_Output (self, NULL, "DIA_BARON_BARON_HURRY_UP_01_10"); //Szybciej!
	}
	else if (hurryPhraseVariant == 2)
	{
		AI_Output (self, NULL, "DIA_BARON_BARON_HURRY_UP_02_10"); //Gdzie siê podziewasz?
	}
	else if (hurryPhraseVariant == 3)
	{
		AI_Output (self, NULL, "DIA_BARON_BARON_HURRY_UP_03_10"); //Naprzód!
	}
	else if (hurryPhraseVariant == 4)
	{
		AI_Output (self, NULL, "DIA_BARON_BARON_HURRY_UP_04_10"); //Czekam!
	};
};


//////////////////////////////////////////////////////////////////////////
//	B_GuidePC_AssessPlayer
//	======================
//	Checkt während dem Laufen die Distanz zum Spieler.
//////////////////////////////////////////////////////////////////////////
func void B_GuidePC_Baron_AssessPlayer ()
{
	PrintDebugNpc		(PD_TA_CHECK,	"B_GuidePC_Baron_AssessPlayer");
	PrintGlobals		(PD_TA_CHECK);

	if (Npc_GetDistToNpc(self, hero) > PERC_DIST_DIALOG)
	{
		if (Npc_GetDistToWP(hero, self.wp) < Npc_GetDistToWP(self, self.wp))
		{
			PrintDebugNpc	(PD_TA_CHECK,	"...guided one advanced further, no wait!");
			return;
		};

		PrintDebugNpc	(PD_TA_CHECK,	"...hurry up!");
		B_FullStop		(self);
		B_SmartTurnToNpc(self,	hero);
		B_GuidePC_Baron_SayHurryUp();
	}
	else if (Npc_CanSeeNpc(self, hero))
	{
		B_CheckForImportantInfo(self, hero);
	};
};

func void B_GuidePC_Baron_AssessEnemy()
{
	PrintDebugNpc			(PD_ZS_FRAME, "B_GuidePC_Baron_AssessEnemy" );
	PrintGlobals			(PD_ZS_CHECK);
	if (Npc_CanSeeNpcFreeLOS( self, other))
	{
		if (other.guild == GIL_WARAN)
		{
			PrintDebugNpc		(PD_ZS_CHECK,	"... 'enemy' ist Monster/Orc!" );
	
			if	(Npc_GetDistToNpc(self, other) < 2000)
			&&	C_NpcIsDangerousMonster(self,other)
			{
				B_FullStop		(self);
				AI_StartState	(self, ZS_AssessMonster, 0, "");
				return;
			};
		}
		else
		{
			B_AssessEnemy(); // default bhv
			return; 
		};

	};
};

//////////////////////////////////////////////////////////////////////////
//	B_GuidePC_AssessCall
//	====================
//	Spielt einfach eine Heran-Wink-Animation ab.
//////////////////////////////////////////////////////////////////////////
func void B_GuidePC_Baron_AssessCall ()
{
	PrintDebugNpc		(PD_ZS_FRAME,	"B_GuidePC_AssessCall");		

	AI_TurnToNpc		(self,	other);
	AI_PlayAni			(self,	"T_COMEOVERHERE");
};

//////////////////////////////////////////////////////////////////////////
//	ZS_GuidePC
//	==========
//	Ein TA-Zustand, der zum angegebenen Waypoint geht, aber auf den SC
//	wartet, falls dieser zu weit zurückfällt.
//////////////////////////////////////////////////////////////////////////
func void ZS_GuidePC_Baron ()
{
	PrintDebugNpc		(PD_TA_FRAME,	"ZS_GuidePC_Baron");
	BaronGuideNextHurryAt = TimerGT() + BARON_GUIDE_HURRY_COOLDOWN;
	
	//  Wahrnehmungen aktiv 
	Npc_PercEnable  	(self, 	PERC_ASSESSENEMY		,	B_GuidePC_Baron_AssessEnemy			);
	Npc_PercEnable  	(self, 	PERC_ASSESSPLAYER		,	B_GuidePC_Baron_AssessPlayer		);
	Npc_SetPercTime		(self,	1);
	self.senses_range	 = 3000;
	self.senses			 = SENSE_SMELL|SENSE_SEE|SENSE_HEAR;
	
	// Wahrnehmungen passiv
	Npc_PercEnable  	(self, 	PERC_ASSESSWARN			, 	B_AssessWarn 		 	 	);
	Npc_PercEnable  	(self,	PERC_ASSESSDAMAGE		,	ZS_ReactToDamage			);
	Npc_PercEnable  	(self, 	PERC_ASSESSMAGIC		,	B_AssessMagic				);
	Npc_PercEnable  	(self, 	PERC_ASSESSMURDER		,	ZS_AssessMurder				);
	Npc_PercEnable  	(self, 	PERC_ASSESSDEFEAT		,	ZS_AssessDefeat				);
	Npc_PercEnable  	(self, 	PERC_ASSESSFIGHTSOUND	,	B_AssessFightSound			);
	Npc_PercEnable  	(self, 	PERC_ASSESSTALK			,	B_AssessTalk 					);
	Npc_PercEnable  	(self, 	PERC_ASSESSCALL			,	B_GuidePC_Baron_AssessCall		);
};

func int ZS_GuidePC_Baron_Loop ()
{
	PrintDebugNpc		(PD_TA_LOOP,	"ZS_GuidePC_Baron_Loop");
	PrintGlobals		(PD_TA_CHECK);

	var int distToWpSelf;
	var int distToWpHero;
	var int heroAdvancedFurther;

	if B_CheckForImportantInfoNear(self, hero)
	{
		return LOOP_CONTINUE;
	};

	distToWpSelf = Npc_GetDistToWP(self,self.wp);
	distToWpHero = Npc_GetDistToWP(hero,self.wp);
	heroAdvancedFurther = (distToWpSelf - distToWpHero > PERC_DIST_DIALOG);


	var int distStayAtFinalPoint; distStayAtFinalPoint = PERC_DIST_DIALOG;
	if Hlp_StrCmp(self.wp, "SHIP_BLOCKED_DOOR_INSIDE_BARON")
	{
		distStayAtFinalPoint = 2; // @HACK: fix Baron stuck below the target WP on ship level 1
	};

	// --- Hero is stuck behind
	if (Npc_GetDistToNpc(self, hero) > PERC_DIST_DIALOG  && !heroAdvancedFurther)
	{
		B_GuidePC_Baron_AssessPlayer();
	}
	// --- Goal not reached 
	else if (distToWpSelf > distStayAtFinalPoint)
	{
		PrintDebugNpc	(PD_TA_CHECK,	"...Ziel noch zu weit entfernt!");
		if	!C_BodyStateContains(self, BS_SWIM)
		{
			AI_SetWalkmode	(self,	NPC_RUN);
		};
		AI_StopLookAt	(self);
		AI_GotoWP		(self,	self.wp);
	}
	// --- Goal reached
	else
	{
		B_SmartTurnToNpc(self,	hero);
		B_GuidePC_Baron_AssessPlayer();
	};

	AI_Wait				(self,	1);		
	return				LOOP_CONTINUE;
};
	
func int ZS_GuidePC_Baron_End ()
{	
	PrintDebugNpc		(PD_TA_FRAME,	"ZS_GuidePC_Baron_End");
	BaronGuideNextHurryAt = 0;

	//-------- aktive Wahrnehmungen wieder auf Default zurückstellen -------
	self.senses_range	 = hero.senses_range;
	self.senses			 = hero.senses;
};

func void ZS_FollowPC_SearchPlanks()
{
	PrintDebugNpc		(PD_TA_FRAME,	"ZS_FollowPC_SearchPlanks");
	
	//  Wahrnehmungen aktiv 
	Npc_PercEnable  	(self, 	PERC_ASSESSENEMY,	B_AssessEnemy);
	Npc_PercEnable  	(self, 	PERC_ASSESSPLAYER,	B_FollowPC_SearchPlanks_AssessSC);
	Npc_SetPercTime		(self,	1);
	self.senses =		SENSE_SEE|SENSE_HEAR|SENSE_SMELL;
	
	// * Wahrnehmungen passiv *
	Npc_PercEnable  	(self,	PERC_ASSESSDAMAGE		,	ZS_ReactToDamage	);
	Npc_PercEnable  	(self,	PERC_ASSESSCASTER		,	B_AssessCaster		);
	Npc_PercEnable  	(self, 	PERC_ASSESSMAGIC		,	B_AssessMagic		);
	Npc_PercEnable  	(self, 	PERC_ASSESSMURDER		,	ZS_AssessMurder		);
	Npc_PercEnable  	(self, 	PERC_ASSESSDEFEAT		,	ZS_AssessDefeat		);
	Npc_PercEnable  	(self, 	PERC_ASSESSFIGHTSOUND	,	B_AssessFightSound	);
	Npc_PercEnable  	(self, 	PERC_ASSESSTALK			,	B_AssessTalk 		);
	Npc_PercEnable  	(self, 	PERC_MOVEMOB			,	B_MoveMob			);			
};

func int ZS_FollowPC_SearchPlanks_Loop()
{
	PrintDebugNpc		(PD_TA_LOOP,	"ZS_FollowPC_SearchPlanks_Loop");
	PrintGlobals		(PD_MST_DETAIL);

	if B_CheckForImportantInfoNear(self, hero)
	{
		return LOOP_CONTINUE;
	};

	// Snap to WPs while following to simplify NPC search when unloaded
	var int wpSnapDist; wpSnapDist = 2000;
	if Npc_GetDistToWP(self, "SEEK_PLANKS_CAPE") < wpSnapDist
	{
		Npc_ExchangeRoutine(self, "seek_planks_SEEK_PLANKS_CAPE");
	}
	else if Npc_GetDistToWP(self, "BRIDGE") < wpSnapDist
	{
		Npc_ExchangeRoutine(self, "seek_planks_BRIDGE_RIGGER");
	}
	else if Npc_GetDistToWP(self, "SEEK_PLANKS_OBSERVE_BARN") < wpSnapDist
	{
		Npc_ExchangeRoutine(self, "seek_planks_SEEK_PLANKS_OBSERVE_BARN");
	};

	if (C_Rigger_SearchPlanksTooFar(PLANKS_TOOFAR_STOP_TOLERANCE))
	{
		PrintDebugNpc		(PD_TA_LOOP,	"C_Rigger_SearchPlanksTooFar");

		if (Npc_GetStateTime(self) > 1)
		{
			AI_TurnToNpc(self, hero);
			Npc_SetStateTime (self, 0);
		};
		
		return LOOP_CONTINUE;
	};

	//-------- SC-Meister folgen ! --------
	if (Npc_GetDistToNpc(self,hero) > 300)
	{
		if	!C_BodyStateContains(self, BS_SWIM)
		{	
			AI_SetWalkmode	(self,	NPC_RUN);
		};
		AI_GotoNpc		(self,	hero);
	}
	else
	{
		B_SmartTurnToNpc(self,	hero);
	};
	
	AI_Wait				(self,	1);
	return				LOOP_CONTINUE;
};

func void ZS_FollowPC_SearchPlanks_End()
{
	PrintDebugNpc		(PD_TA_FRAME,	"ZS_FollowPC_SearchPlanks_End");

	self.senses =		hero.senses;

};


func void B_FollowPC_SearchPlanks_AssessSC()
{
	var int distTooFarJustWarn;
	distTooFarJustWarn = 500;

	var int waitPhraseVariant;

	PrintDebugNpc		(PD_TA_FRAME,	"B_FollowPC_AssessSC");

	if (Npc_GetDistToNpc(self,hero) < HAI_DIST_FOLLOWPC)
	{
		PrintDebugNpc	(PD_TA_CHECK,	"...SC-Meister jetzt nahe genug!");
		B_FullStop		(self);
	};

	if (C_Rigger_SearchPlanksTooFar(PLANKS_TOOFAR_STOP_TOLERANCE))
	{
		Npc_ClearAIQueue (self);
		AI_StandUp (self);
	};

	if (Npc_CheckInfo(self,1))
	{
		if (C_Rigger_SearchPlanksTooFar(PLANKS_TOOFAR_COMMENT_TOLERANCE) && Npc_GetDistToNpc (self, hero) >= distTooFarJustWarn)
		{
			PrintDebugNpc	(PD_TA_CHECK,	"...far enough to just call");

			waitPhraseVariant += 1;
			if (waitPhraseVariant >= 5)
			{
				waitPhraseVariant = 0;
			};

			if (waitPhraseVariant == 0)
			{
				AI_Output (self, NULL, "DIA_RIGGER_PLANKS_TOO_FAR_ALERT_00_05"); //Zaczekaj!
			}
			else if (waitPhraseVariant == 1)
			{
				AI_Output (self, NULL, "DIA_RIGGER_PLANKS_TOO_FAR_ALERT_01_05"); //Zaczekaj!
			}
			else if (waitPhraseVariant == 2)
			{
				AI_Output (self, NULL, "DIA_RIGGER_PLANKS_TOO_FAR_ALERT_02_05"); //Zaczekaj!
			}
			else if (waitPhraseVariant == 3)
			{
				AI_Output (self, NULL, "DIA_RIGGER_PLANKS_TOO_FAR_ALERT_03_05"); //Zaczekaj!
			}
			else if (waitPhraseVariant == 4)
			{
				AI_Output (self, NULL, "DIA_RIGGER_PLANKS_TOO_FAR_ALERT_04_05"); //Zaczekaj!
			};
			
			return;
		}
		else
		{
			PrintDebugNpc	(PD_TA_CHECK,	"...close enough to start dialog");
			hero.aivar		[AIV_IMPORTANT] = TRUE;
			B_FullStop		(other);
			B_FullStop		(self);
			AI_StartState	(self,	ZS_Talk, 0, "");
			return;
		};
	};
};

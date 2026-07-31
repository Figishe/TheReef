func void ZS_Attack ()
{	
	PrintDebugNpc		(PD_ZS_FRAME, "ZS_Attack" );		
	C_ZSInit			();

	PrintGlobals		(PD_ZS_FRAME);
	Npc_PercEnable  	(self,	PERC_ASSESSMURDER,			B_CombatAssessMurder	);	
	Npc_PercEnable  	(self,	PERC_ASSESSDEFEAT,			B_CombatAssessDefeat	);
	Npc_PercEnable  	(self,	PERC_ASSESSDAMAGE,			B_CombatReactToDamage	);
	Npc_PercEnable  	(self, 	PERC_ASSESSSURPRISE	,		ZS_AssessSurprise		);
	Npc_PercEnable  	(self, 	PERC_ASSESSMAGIC,			B_AssessMagic			);			
	Npc_PercEnable		(self,	PERC_ASSESSREMOVEWEAPON	,	B_CombatRemoveWeapon	);
	Npc_PercEnable		(self,	PERC_ASSESSENTERROOM	,	B_CombatAssessEnterRoom	);
	Npc_PercEnable		(self,	PERC_CATCHTHIEF			,	B_CombatCatchThief		);
    
	Npc_GetTarget		(self);
	B_WhirlAround		(self,	other);
	B_SelectWeapon		(self,	other);
    AI_SetWalkmode 		(self,	NPC_RUN);				// Walkmode for the state

	if C_GetAttackReason(self) == AIV_AR_NONE
	{
		B_SetAttackReason		(self,	AIV_AR_DEFAULT);
	};
};

func int ZS_Attack_Loop()
{
	PrintDebugNpc		(PD_ZS_LOOP,	"ZS_Attack_Loop");		

	Npc_GetTarget		(self);
	PrintGlobals		(PD_ZS_DETAIL);
		
	//-------- If enemy is unconscious or dead... --------
	if (C_NpcIsDown(other) || !Hlp_IsValidNpc(other))
	{
		PrintDebugNpc				(PD_ZS_CHECK,	"...Target is incapacitated or invalid!");

		Npc_PerceiveAll				(self);		// necessary, because Npc_GetNextTarget() relies on the list of recently perceived VOBs
		self.aivar[AIV_LASTTARGET] = Hlp_GetInstanceID(other);
		if (Npc_GetNextTarget(self))			// Caution: deletes 'other' if no new target found
		{
			if	(Hlp_IsValidNpc(other)
			&&	!C_NpcIsDown(other)
			&&	Npc_CanSeeNpcFreeLOS(self,other)
			&&	!C_OtherIsToleratedEnemy(self,other))	// otherwise do not include ignored enemies in the selection
			{
				PrintDebugString	(PD_ZS_CHECK, "...new target found: ", other.name);
			}
			else
			{
				PrintDebugNpc		(PD_ZS_CHECK, "...no new target available!");
				return 				LOOP_END;
			};
		}
		else
		{
			PrintDebugNpc			(PD_ZS_CHECK, "...NO new target found!");
			return 					LOOP_END;
		};
	};

	if (Npc_GetStateTime(self) > 2)
	{
		//-------- Melee distance too large? --------
		if ((!Npc_IsInFightMode(self, 	FMODE_FAR)	&&	!Npc_IsInFightMode(self,	FMODE_MAGIC))
		&&	(!Npc_IsInFightMode(other,	FMODE_FAR)	&&	!Npc_IsInFightMode(other,	FMODE_MAGIC))	)
		{
			PrintDebugNpc		(PD_ZS_CHECK,	"...NEITHER NPC nor enemy carry ranged weapons!" );
		
			if ( (Npc_GetDistToNpc(self, other)>HAI_DIST_ABORT_MELEE) && (self.aivar[AIV_LASTHITBYRANGEDWEAPON]==FALSE) )
			{
				PrintDebugNpc			(PD_ZS_CHECK,	"...Enemy outside melee range & last hit not by a ranged weapon!");
					
				B_FullStop 				(self);
				PrintGlobals			(PD_ZS_CHECK);
				if (C_NpcIsHuman(other))
				{
					B_AssessAndMemorize (NEWS_DEFEAT,NEWS_SOURCE_WITNESS, self, self, other);
					
					if (Npc_GetPermAttitude (self, other) != ATT_HOSTILE) //MH: otherwise SVM triggers!
					{
						AI_PointAtNpc		(self,	other);
						B_Say				(self,	other,	"$RUNCOWARD");	
						AI_StopPointAt		(self);
					};
				};
				return 					LOOP_END;
			};
		}
	
		//-------- Ranged distance too large? --------
		else
		{	
			PrintDebugNpc				(PD_ZS_CHECK,	"...either NPC or enemy CARRIES ranged weapons!" );
		
			if (Npc_GetDistToNpc(self, other) > HAI_DIST_ABORT_RANGED)
			{
				PrintDebugNpc			(PD_ZS_CHECK,	"...Enemy outside ranged range!" );
				B_FullStop 				(self);
				return 					LOOP_END;
			};
		};	
		
		//-------- Is player enemy running away for too long? --------
		var int countPursuitCycles;									// 2nd counter next to StateTime for aborting pursuit after time
		countPursuitCycles = countPursuitCycles + 1;	
		if (Npc_IsPlayer(other)
		&&	(C_BodyStateContains(other,BS_RUN) || C_BodyStateContains(other,BS_JUMP))
		&&	!Npc_IsInFightMode(self,FMODE_FAR)
		&&	!Npc_IsInFightMode(self,FMODE_MAGIC)
		&&	(C_GetAttackReason(self)!=AIV_AR_INTRUDER) )
		{
			if (countPursuitCycles > HAI_TIME_FOLLOW) 				// pursue for a few ZS_Attack_Loops
			{
				PrintDebugNpc			(PD_ZS_CHECK, "...Enemy has been running away for too long!" );
				B_FullStop 				(self);
				if (C_NpcIsHuman(other))
				{
					B_AssessAndMemorize (NEWS_DEFEAT,NEWS_SOURCE_WITNESS, self, self, other);
					
					if (Npc_GetPermAttitude (self, other) != ATT_HOSTILE) //MH: otherwise SVM triggers!
					{
						AI_PointAtNpc		(self,	other);
						B_Say				(self,	other,	"$RUNCOWARD");	
						AI_StopPointAt		(self);
					};
					
					AI_Wait				(self,	5);
				};
				return					LOOP_END;
			};
		}
		else
		{
			countPursuitCycles = 0;
		};
	
		//-------- Ranged LOS check with delay --------
        var int countLosDelay;
        
        if (Npc_IsInFightMode(self, FMODE_FAR) || Npc_IsInFightMode(self, FMODE_MAGIC))
        {
            if (!Npc_CanSeeNpcFreeLOS(self, other))
            {
                // Increment static delay counter (approx. 3-5 seconds depending on AI ticks)
                countLosDelay = countLosDelay + 1; 
                
                if (countLosDelay > 3) 
                {
					PrintDebugNpc			(PD_ZS_CHECK, "...Enemy has been hidden for too long!" );
                    // Instead of forcing movement while aiming, we abort the current attack state.
                    // The engine's native perception (AssessEnemy) will trigger again immediately 
                    // if the enemy is still nearby, forcing the NPC to move normally and reposition.
                    Npc_ClearAIQueue(self);
                    B_FullStop(self);
                    countLosDelay = 0;
                    
                    return LOOP_END;
                };
            }
            else
            {
                // LOS restored, reset delay immediately
                countLosDelay = 0;
            };
        };
		
        //-------- Selection/Change of the correct weapon --------
		PrintGlobals					(PD_ZS_DETAIL);
		Npc_ClearAIQueue				(self);						// in case FAI moves accumulate faster than they can be processed.
		B_SelectWeapon					(self,	other);	
		AI_SetWalkmode 					(self,	NPC_RUN);			// in case an AI_Standup() happens due to the weapon change!
		Npc_SetStateTime				(self, 	0);
	};

	/* -------- actually starting the FAI -------- */
	if (other.aivar[AIV_INVINCIBLE]==FALSE) 					//MH: set to True during dialogue, i.e. pursued PC can talk without being attacked by NPC
	{
		AI_Attack			(self);
	}
	else
	{
		AI_Wait				(self,	0.5);
	};
			
	//-------- Attempt flight? --------
	if	(self.npctype==NPCTYPE_AMBIENT)
	||	(self.npctype==NPCTYPE_OW_AMBIENT)
	||	(self.npctype==NPCTYPE_MINE_AMBIENT)
	||	(self.fight_Tactic == FAI_HUMAN_COWARD)
	{
		if ( (self.fight_Tactic == FAI_HUMAN_COWARD) && (self.attribute[ATR_HITPOINTS] < (self.attribute[ATR_HITPOINTS_MAX] / 2) ) )
		{
			PrintDebugNpc(PD_ZS_CHECK, "...coward flees!" );
			AI_StartState( self, ZS_Flee, 0, "" );			
		};
		if ( (self.fight_Tactic == FAI_HUMAN_STRONG) && (self.attribute[ATR_HITPOINTS] < (self.attribute[ATR_HITPOINTS_MAX] / 4 * 3) ) )
		{
			PrintDebugNpc(PD_ZS_CHECK, "...strong flees!" );
			AI_StartState( self, ZS_Flee, 0, "" );
		};	  
		if ( (self.fight_Tactic == FAI_HUMAN_MAGE) && (self.attribute[ATR_MANA] < (self.attribute[ATR_MANA_MAX] / 5)) )
		{
			PrintDebugNpc(PD_ZS_CHECK, "...mage flees!" );
			AI_StartState( self, ZS_Flee, 0, "" );
		};
		if ( (self.fight_Tactic == FAI_HUMAN_RANGED) && (self.attribute[ATR_HITPOINTS] < (self.attribute[ATR_HITPOINTS_MAX] / 3)) )
		{
			PrintDebugNpc(PD_ZS_CHECK, "...ranged fighter flees!" );
			AI_StartState( self, ZS_Flee, 0, "" );
		};
	};

	return				LOOP_CONTINUE;
};

func void ZS_Attack_End()
{	
	PrintDebugNpc			(PD_ZS_FRAME, "ZS_Attack_End" );		
	B_Undying_HealAfterCombat(self);
	
	other = Hlp_GetNpc(self.aivar[AIV_LASTTARGET]);			//SN: 'other' is sometimes deleted by an unsuccessful Npc_GetNextTarget()!

	PrintGlobals			(PD_ZS_CHECK);
	
	/* ---- Is the enemy "only" unconscious...  ---- */
	if ( Npc_IsInState(other, ZS_Unconscious)
	&& !C_NpcIsUndying(other)
	&& (self.fight_tactic != FAI_HUMAN_RANGED))
	{
		PrintDebugNpc		(PD_ZS_CHECK, "...Target unconscious/magically sleeping and NPC is not a pure ranged fighter!" );

		if (Npc_GetAttitude (self,	other) == ATT_FRIENDLY)
		{
			B_RemoveWeapon	(self);
			B_Say			(self, 	other,	"$LETSFORGETOURLITTLEFIGHT");
			C_StopLookAt	(self);
			AI_StartState	(self,	ZS_HealSelf,	1,	"");
		};

		if ((Npc_GetPermAttitude(self, other) == ATT_HOSTILE)
		||	((C_GetAttackReason(self) == AIV_AR_INTRUDER) && Npc_HasNews(self, NEWS_DEFEAT,self, other)))
		{
		    // ---- ... he will be "finished" if he is an enemy or intruder... ---- 
			PrintDebugNpc	(PD_ZS_CHECK, "...Hostile/Intruder is being finished" );
			B_FullStop		(self);
			PrintGlobals	(PD_ZS_CHECK);
			AI_FinishingMove(self,	other);						
			AI_Wait			(self,	1);
		} 
		else 
		{
			// ---- ... or advised not to try that again ---- 
			PrintDebugNpc	(PD_ZS_CHECK, "...Not hostile" );
			B_Say			(self, other, "$NEVERTRYTHATAGAIN" );		
		};		
	};
	
	//-------- Post-processing --------
	B_RemoveWeapon			(self);
	C_StopLookAt			(self);
	B_ResetTempAttitude		(self);
	B_SetAttackReason		(self,	AIV_AR_NONE);
	if (other.aivar[AIV_GUARDPASSAGE_STATUS] == AIV_GPS_PUNISH)
	{
		other.aivar[AIV_GUARDPASSAGE_STATUS] = AIV_GPS_FIRSTWARN;
	};
	
	//-------- Looting! --------
	if (!C_NpcIsBoss(self) && C_NpcIsHuman(other) && (Npc_IsInState(other, ZS_Unconscious) || Npc_IsDead(other) || Npc_IsInState(other, ZS_MagicSleep)) ) 
	{
		if (self.fight_tactic != FAI_HUMAN_RANGED)
		{
			PrintDebugNpc	(PD_ZS_CHECK,	"...Looting conditions met!");
			AI_StartState	(self, ZS_AssessBody, 1, "");
			return;
		};
	};

	//-------- Healing! --------
	AI_StartState			(self,	ZS_HealSelf,	1,	"");
};

//------------------------------------------------------------------------------------------------------
// The last chance to abort the fight
//
// Condition:
//	- Reason for attack: Disobeying the request "Put weapon away!"
//	- NPC not yet injured
//------------------------------------------------------------------------------------------------------
func void B_CombatRemoveWeapon ()
{
	PrintDebugNpc				(PD_ZS_FRAME, "B_CombatRemoveWeapon");
	
	if (Npc_WasInState(self,ZS_AssessFighter) || Npc_WasInState(self,ZS_AssessFighterWait))	// Attack reason is disobeying "Put weapon away"?...
	{
		PrintDebugNpc			(PD_ZS_CHECK,	"...Attack reason: Weapon not put away!");
		if (self.attribute[ATR_HITPOINTS]==self.attribute[ATR_HITPOINTS_MAX])				// ...and if the NPC has not been hit yet...
		{
			PrintDebugNpc		(PD_ZS_CHECK,	"...NPC uninjured!");
			B_FullStop			(self);
			B_ResetTempAttitude	(self);	
			B_AssessRemoveWeapon();															// ...then the NPC barely aborts the fight!
		};
	};
};	

//------------------------------------------------------------------------------------------------------
// The last chance to abort the fight
//
// Condition:
//	- Reason for attack: did not leave the room quickly enough after a warning
//	- NPC not yet injured
//	- PC must not have stolen anything yet
//------------------------------------------------------------------------------------------------------
func void B_CombatAssessEnterRoom ()
{
	PrintDebugNpc				(PD_ZS_FRAME, "B_CombatAssessEnterRoom");
	if (Wld_GetPlayerPortalGuild() == GIL_NONE
	&&	!Npc_HasNews(self, NEWS_THEFT, other, self))
	{
		PrintDebugNpc			(PD_ZS_CHECK,	"...PC has left the NPC's room and has not stolen anything yet!");

		if (self.attribute[ATR_HITPOINTS]==self.attribute[ATR_HITPOINTS_MAX])				// ...and if the NPC has not been hit yet...
		{
			PrintDebugNpc		(PD_ZS_CHECK,	"...NPC uninjured!");
			B_FullStop			(self);
			B_ResetTempAttitude	(self);	
			B_AssessRemoveWeapon();															// ...then the NPC barely aborts the fight!
		};
	};
};

//------------------------------------------------------------------------------------------------------
// The player steals while the NPC is fighting
//
// Condition:
//	- Player steals from me
//	- this makes everything else unimportant
//	
//------------------------------------------------------------------------------------------------------
func void B_CombatCatchThief ()
{
	PrintDebugNpc				(PD_ZS_FRAME, "B_CombatAssessTheft");
	
	B_AssessAndMemorize	( NEWS_THEFT, NEWS_SOURCE_WITNESS, self, other, self);
	B_FullStop 			( self);
	B_WhirlAround 		( self, other);
	B_SayOverlay 	( self, other, "$DIRTYTHIEF");
	Npc_SetTarget	( self, other);
	AI_StartState	( self, ZS_Attack, 0, "");
};
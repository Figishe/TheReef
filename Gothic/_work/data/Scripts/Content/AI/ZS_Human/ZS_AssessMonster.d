//////////////////////////////////////////////////////////////////////////
//	ZS_AssessMonster
//	================
//	This state is started by
//
//	- B_AssessEnemy			-> NPC spots hostile monster
//	- B_AssessFighter		-> NPC spots monster in fight mode (applies to all!)
//	- B_AssessFightSound	-> NPC hears monster fighting
//	- B_AssessWarn			-> NPC is warned about monster (ATTENTION: Not revised yet!)
//	- B_ObserveIntruder		-> NPC is surprised by monster
//
//	The following conditions are also required:
//
//	- The monster is aggressive and would attack the NPC!
//	- The monster is within 'HAI_DIST_ASSESS_MONSTER'
//
//	The following happens:
//	1. 	If NPC is a guard, he attacks immediately
//	1. 	If NPC belongs to a boss guild, he attacks immediately
//	2.	If NPC belongs to a worker guild, he compares the strength
//		of the monster with his own
//		->	NPC stronger: Draw weapon and wait until the monster is within
//			attack range 'HAI_DIST_ATTACK_MONSTER', then
//			attack. 
//		->	Monster stronger: NPC flees immediately!
//////////////////////////////////////////////////////////////////////////
func void ZS_AssessMonster	()
{
	PrintDebugNpc			(PD_ZS_FRAME, "ZS_AssessMonster" );
	C_ZSInit				();

	Npc_PercEnable  		(self, 	PERC_ASSESSMAGIC		,	B_AssessMagic		);		
	Npc_PercEnable  		(self, 	PERC_ASSESSTALK			,	B_RefuseTalk		);		
	Npc_PercEnable  		(self, 	PERC_ASSESSSURPRISE		,	ZS_AssessSurprise	);
	Npc_SetPercTime			(self, 	0.5);
	PrintGlobals			(PD_ZS_CHECK);
	
	
	
	//######## Is NPC a GUARD or BOSS? ########
	if ( C_NpcIsGuard(self) || C_NpcIsGuardArcher(self) || C_NpcIsBoss(self) )
	{
		PrintDebugNpc	(PD_ZS_CHECK, "...NPC is GUARD(Melee/Ranged) or BOSS!" );
		
		B_FullStop		(self);
		B_SayOverlay	(self,	NULL,	"$DieMonster");
		
		
		Npc_SetTarget	(self,	other);
		AI_StartState	(self,	ZS_Attack, 0, "");
		return;
	}	

	//######## ...NPC is a WORKER? ########
	else
	{
		PrintDebugNpc		(PD_ZS_CHECK, 	" ...NPC is neither GUARD nor BOSS!");
		
		if (C_AmIStronger	(self,	other))
		{
			PrintDebugNpc	(PD_ZS_CHECK, 	" ...but still stronger than the monster!");
			B_FullStop		(self);
			B_DrawWeapon	(self,	other);	// so already in combat readiness
			return;							// ...and check distance to monster (off to the loop!)
		}
		else
		{
			PrintDebugNpc	(PD_ZS_CHECK, 	" ...and on top of that, weaker than the monster!");
			B_FullStop		(self);
			B_WhirlAround	(self,	other);
			Npc_SetTarget	(self,	other);
			B_SayOverlay	(self,	NULL,	"$ShitWhatAMonster");
			
			Npc_GetTarget	( self);
			AI_StartState	(self,	ZS_Flee,	0, "");
		};	
	};
};

func int ZS_AssessMonster_Loop ()
{
	PrintDebugNpc			(PD_ZS_LOOP,	"ZS_AssessMonster_Loop");

	var int distance;		distance = Npc_GetDistToNpc(self, other);
	
	//-------- Selection/Change of the correct weapon --------
	if (Npc_GetStateTime	(self) > 1)
	{
		PrintDebugNpc		(PD_ZS_CHECK, "...1 second in the loop -> Weapon check!");
		B_SmartTurnToNpc	(self,	other);
		B_SelectWeapon		(self,	other);
		Npc_SetStateTime	(self, 	0);
	};
	
	//-------- Ranged weapon ready? --------
	if (Npc_IsInFightMode(self, FMODE_FAR) || Npc_IsInFightMode(self, FMODE_MAGIC))
	{
		Npc_SetTarget	(self,	other);
		AI_StartState	(self,	ZS_Attack, 0, "");		//...then also attack from observation distance
	};

	//-------- Monster too close? --------
	if (distance < HAI_DIST_ATTACK_MONSTER)
	{
		PrintDebugNpc		(PD_ZS_CHECK, "...Monster has come too close now!");
		Npc_SetTarget		(self,	other);
		B_SayOverlay		(self,	NULL,	"$DieMonster");
		AI_StartState		(self,	ZS_Attack, 0, "");
	}
	
	//-------- Monster far enough away again? --------
	else if (distance > HAI_DIST_ABORT_ASSESS_MONSTER )	
	{
		PrintDebugNpc		(PD_ZS_CHECK, "...Monster is far enough away again!");
		return				LOOP_END;
	}
	
	//-------- Monster incapacitated? --------
	else if (C_NpcIsDown(other))	
	{
		PrintDebugNpc		(PD_ZS_CHECK, "...Monster incapacitated!");
		return				LOOP_END;
	}
	
	//-------- Continue loop --------
	else
	{
		return				LOOP_CONTINUE;
	};
};

func void ZS_AssessMonster_End ()
{
	PrintDebugNpc			(PD_ZS_FRAME, "ZS_AssessMonster_End" );

	B_RemoveWeapon			(self);
	AI_ContinueRoutine		(self);
};
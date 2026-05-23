//////////////////////////////////////////////////////////////////////////
//	ZS_AssessEnemy
//	==============
//	Is jumped to by:
//
//	- B_AssessEnemy
//	- ZS_AssessWarn			(if hostile to the one warned about)
//	- ZS_CatchThief			(now hostile to the thief)
//	- ZS_ReactToDamage		(attacker is a human)
//	- ZS_Talk				(if hostile to the speaker)
//
//	Requirements:
//
//	- Enemy is a human!
//
//	The following happens:
//
//	1.	If the NPC is a stronger guard/boss/worker		-> Attack
//	2.	If the NPC is a weaker/defeated guard/boss		-> Call comrades -> Attack
//	3.	If the NPC is a weaker/defeated worker			-> Call guards -> Flee
//
//////////////////////////////////////////////////////////////////////////
//	ToDo
//	----
//	- Integrate new case "Call Comrades" into ZS_AssessWarn!
//	- ZS_AssessWarn: refactor from ZS_ to B_AssessEnemy!
//	- ZS_CatchThief: refactor from ZS_ to B_AssessEnemy!
//////////////////////////////////////////////////////////////////////////
func void ZS_AssessEnemy ()
{		
	PrintDebugNpc			(PD_ZS_FRAME,	"ZS_AssessEnemy");
	C_ZSInit				();

	Npc_PercEnable  		(self,	PERC_ASSESSMAGIC	,	B_AssessMagic				);
	Npc_PercEnable  		(self,	PERC_ASSESSMURDER	,	B_CombatAssessMurder		);
	Npc_PercEnable  		(self,	PERC_ASSESSDEFEAT	,	B_CombatAssessDefeat		);
	Npc_PercEnable  		(self,	PERC_CATCHTHIEF		,	ZS_CatchThief				);
	Npc_PercEnable  		(self, 	PERC_ASSESSSURPRISE	,	ZS_AssessSurprise			);

	B_FullStop 				(self);
	B_WhirlAround			(self,	other);
	
	//######## NPC is GUARD or BOSS ########
	if	C_NpcIsGuard(self)
	||	C_NpcIsGuardArcher(self)
	||	C_NpcIsBoss(self)
	||	(self.npctype==NPCTYPE_FRIEND)	//these are never allowed to flee!
	{
		//---- NPC additionally calls for help! ----
		if (C_AmIWeaker(self,other) || (Npc_IsPlayer(other) && self.aivar[AIV_WASDEFEATEDBYSC]) )
		{
			B_CallComrades	();
		};
		
		//---- NPC attacks! ----
		if (Npc_IsPlayer(other))
		{
			B_DrawWeapon	(self,	other);
			AI_StartState	(self,	ZS_ProclaimAndPunish,	0,	"");
			return;
		}
		else
		{
			Npc_SetTarget	(self,	other);
			AI_StartState	(self,	ZS_Attack,	0,	"");
			return;
		};
	}
	
	//######## NPC is WORKER ########
	else
	{
		//---- Flee? ----
		if ( (Npc_IsPlayer(other) && self.aivar[AIV_WASDEFEATEDBYSC]) || C_AmIWeaker(self,other) )
		{
			B_CallGuards	();
			AI_StartState	(self,	ZS_Flee,	0,	"");
			return;
		}

		//---- NPC fights! ----
		else 
		{
			if (Npc_IsPlayer(other))
			{
				B_DrawWeapon(self,	other);
				AI_StartState(self,	ZS_ProclaimAndPunish,	0,	"");
				return;
			}
			else
			{
				Npc_SetTarget(self,	other);
				AI_StartState(self,	ZS_Attack,	0,	"");
				return;
			};
		};
	};	
};
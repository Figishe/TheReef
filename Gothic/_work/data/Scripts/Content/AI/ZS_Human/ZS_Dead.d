func void ZS_Dead ()
{	
	if (C_NpcIsUndying(self))
	{
		B_Undying_ProtectUnconscious(self);
		AI_StartState(self, ZS_Unconscious, 1, "");
		return;
	};

	PrintDebugNpc	(PD_ZS_FRAME, "ZS_Dead" );		
	PrintGlobals	(PD_ZS_CHECK);

	C_ZSInit();

	self.aivar[AIV_PLUNDERED] = FALSE;
	
	//-------- Erfahrungspunkte für den Spieler ? --------
	//SN: VORSICHT, auch in B_MagicHurtNpc() vorhanden!
	if	Npc_IsPlayer   (other)
	||	(C_NpcIsHuman  (other) && other.aivar[AIV_PARTYMEMBER])
	||	(C_NpcIsMonster(other) && other.aivar[AIV_MM_PARTYMEMBER])
	{
		B_DeathXP(other);	// vergibt XP an SC
	};
	
	if	C_NpcIsMonster(self)
	{
		B_GiveDeathInv (); 	// für Monster
	};
	B_CheckDeadMissionNPCs (self, other);
	B_Respawn (self); 	
};

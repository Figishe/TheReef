func void TRIGGER_OUT_OF_BOUNDS()
{
    var C_NPC her; her = Hlp_GetNpc(PC_Hero);

	if (Hlp_GetInstanceID(self) == Hlp_GetInstanceID(her))
	{
        LogOnscreen("Antistuck: PC");
		AI_Teleport(self, Baron.wp);
	} else if self.Npctype == NPCTYPE_FRIEND {
        LogMessage(ConcatStrings("Antistuck: NPC ", self.name));
        Npc_ClearAIQueue(self);
        AI_Teleport(self, self.wp);
    };
};
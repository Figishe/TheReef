func void TRIGGER_OUT_OF_BOUNDS()
{
    var C_NPC her; her = Hlp_GetNpc(PC_Hero);

	if (Hlp_GetInstanceID(self) == Hlp_GetInstanceID(her))
	{
        LogOnscreen("Antistuck: PC");
		AI_Teleport(self, Baron.wp);
	} else if self.guild < GIL_SEPERATOR_HUM {
        LogMessage(ConcatStrings("Antistuck: Human NPC ", self.name));
        Npc_ClearAIQueue(self);
        AI_Teleport(self, self.wp);
    };
};
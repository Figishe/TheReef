func void AI_ReadFakeNote(var C_NPC actor, var float waitTime)
{
	AI_StandUp(actor);

	CreateInvItem (actor, Fakescroll);
    AI_UseItemToState (actor, Fakescroll, 1);
    AI_Wait (actor, waitTime);
    AI_UseItemToState (actor, Fakescroll, -1);
};
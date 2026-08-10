func void AI_UseFakeItem(var C_NPC actor, var float waitTime, var int item)
{
	AI_StandUp(actor);

	CreateInvItem (actor, item);
    AI_UseItemToState (actor, item, 1);
    AI_Wait (actor, waitTime);
    AI_UseItemToState (actor, item, -1);
};

func void AI_ReadFakeScroll(var C_NPC actor, var float waitTime)
{
    AI_UseFakeItem(actor, waitTime, Fakescroll);
};

func void AI_ReadFakeMap(var C_NPC actor, var float waitTime)
{
    AI_UseFakeItem(actor, waitTime, FakeMap);
};

func void AI_ReadFakeBook(var C_NPC actor, var float waitTime)
{
    AI_UseFakeItem(actor, waitTime, FakeBook);
};
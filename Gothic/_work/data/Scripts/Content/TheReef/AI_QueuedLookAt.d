// EV_LOOKAT is an overlay inserted at the front of the EventManager list.
// Create it only when the ordinary AI queue reaches this callback.
func void _AI_QueuedLookAtNpc(var int targetPtr)
{
    var c_npc target; target = MEM_PtrToInst(targetPtr);
    AI_LookAtNpc(self, target);
};

func void AI_QueuedLookAtNpc(var c_npc actor, var c_npc target)
{
    // AI_Function supplies actor as self and clears other. Preserve the target's
    // physical object across dialogue callbacks and deferred TRIA swaps.
    AI_Function_I(actor, _AI_QueuedLookAtNpc, MEM_InstToPtr(target));
};

func void _AI_QueuedLookAt(var string targetName)
{
    AI_LookAt(self, targetName);
};

func void AI_QueuedLookAt(var c_npc actor, var string targetName)
{
    AI_Function_S(actor, _AI_QueuedLookAt, targetName);
};

func int GetWaypointPtrByName(var string wpName) 
{
    var zCWaynet wayNet; wayNet = MEM_PtrToInst(MEM_World.wayNet);
    var int listNode; listNode = wayNet.wplist_next;
    
    var int loopStart; loopStart = MEM_StackPos.position;
    
    if (listNode) 
    {
        var int wpPtr; wpPtr = MEM_ReadInt(listNode + 4);
        
        if (wpPtr) 
        {
            var zCWaypoint wp; wp = _^(wpPtr);
            
            if (Hlp_StrCmp(wp.name, wpName)) 
            { 
                return wpPtr;
            };
        };
        
        listNode = MEM_ReadInt(listNode + 8);
        
        MEM_StackPos.position = loopStart; 
    };
    
    return 0;
};
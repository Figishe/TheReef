func void MIS_Debug_SetKnowsInfo(var int infoInstance, var int told)
{
    var oCInfo info;
    info = _^(MEM_InstGetOffset(infoInstance) - oCInfo_C_INFO_Offset);
    info.told = told;
};


func void Debug_SetKnowsInfo(var int infoInstance)
{
    MIS_Debug_SetKnowsInfo(infoInstance, TRUE);
};


func void MIS_Debug_PrepareActors()
{
    Npc_ClearAIQueue(hero);
    Npc_ClearAIQueue(Baron);
    Npc_ClearAIQueue(Rigger);

    AI_StandUpQuick(hero);
    AI_StandUpQuick(Baron);
    AI_StandUpQuick(Rigger);

    Baron.aivar[AIV_PARTYMEMBER] = FALSE;
    Rigger.aivar[AIV_PARTYMEMBER] = FALSE;
};

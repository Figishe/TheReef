func void AI_LogToDiary(var C_NPC speaker, var string topic, var string msg)
{
    AI_Function_SS(speaker, B_LogEntry, topic, msg);
};

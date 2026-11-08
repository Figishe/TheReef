var int ReefDiary_ChapterOneInitialized;
var int ReefDiary_HuntSkipped;

func void ReefDiary_SetStatus(var string topic, var int status)
{
    Log_CreateTopic(topic, LOG_MISSION);
    Log_SetTopicStatus(topic, status);
};

func void ReefDiary_Update(var string topic, var int status, var string entry)
{
    ReefDiary_SetStatus(topic, status);
    B_LogEntry(topic, entry);
};

var int LogOnscreenEnabled;

func void LogMessage(var string message)
{
    MEM_SendToSpy(zERR_TYPE_INFO, ConcatStrings("[TheReef] ", message));
};

func void LogError(var string message)
{
    MEM_SendToSpy(zERR_TYPE_FAULT, ConcatStrings("[TheReef] ", message));
};

func void LogWarning(var string message)
{
    MEM_SendToSpy(zERR_TYPE_WARN, ConcatStrings("[TheReef] ", message));
};

func void LogOnscreen(var string message)
{
    LogMessage(message);

    if (LogOnscreenEnabled)
    {
        PrintScreen (message, -1, -1, _STR_FONT_ONSCREEN, 3);
    };
};
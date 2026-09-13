var int LogOnscreenEnabled;

func void LogToFile(var string message)
{
    MEM_SendToSpy(zERR_TYPE_INFO, ConcatStrings("[TheReef] ", message));
};

func void LogOnscreen(var string message)
{
    LogToFile(message);

    if (LogOnscreenEnabled)
    {
        PrintScreen (message, -1, -1, _STR_FONT_ONSCREEN, 3);
    };
};
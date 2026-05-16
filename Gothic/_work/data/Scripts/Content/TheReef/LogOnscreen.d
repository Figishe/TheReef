var int LogOnscreenEnabled;

func void LogOnscreen(var string message)
{
    if (LogOnscreenEnabled)
    {
        PrintScreen (message, -1, -1, _STR_FONT_ONSCREEN, 3);
    };
};
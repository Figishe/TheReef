var int AssertionsEnabled;

func void assert(var int condition, var string message)
{
    if (condition)
    {
        return;
    };

    if (AssertionsEnabled)
    {
        MEM_AssertFail(message);
    }
    else
    {
        LogError(ConcatStrings("Assertion failed: ", message));
    };
};

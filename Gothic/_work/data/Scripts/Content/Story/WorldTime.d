var int frozenTime;

func void FreezeWorldTime() {
    frozenTime = MEM_WorldTimer.worldTime;
    if (!FF_Active(KeepWorldTimeFrozen)) 
    {
        FF_Apply(KeepWorldTimeFrozen);
    };
};

func void UnfreezeWorldTime() {
    if (FF_Active(KeepWorldTimeFrozen)) 
    {
        FF_Remove(KeepWorldTimeFrozen);
    };
};

func void KeepWorldTimeFrozen() {
    MEM_WorldTimer.worldTime = frozenTime;
};

func void SetWorldTimeFrozen(var int hour, var int minute) {
    UnfreezeWorldTime();
    Wld_SetTime(hour, minute);
    FreezeWorldTime();
};
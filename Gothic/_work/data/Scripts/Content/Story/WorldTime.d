var int frozenTime;

func void FreezeWorldTime() {
    frozenTime = MEM_WorldTimer.worldTime;
    FF_Apply(KeepWorldTimeFrozen);
};

func void KeepWorldTimeFrozen() {
    MEM_WorldTimer.worldTime = frozenTime;
};
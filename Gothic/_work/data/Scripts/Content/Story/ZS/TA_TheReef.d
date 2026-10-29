func void TA_FollowPC_SearchPlanks(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)	
{
    TA_Min(self, start_h,start_m, stop_h, stop_m,ZS_FollowPC_SearchPlanks, waypoint);
};

func void TA_GuidePC_Baron(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)	
{
    TA_Min(self, start_h,start_m, stop_h, stop_m, ZS_GuidePC_Baron, waypoint);
};

func void TA_FollowBaron(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)	
{
    TA_Min(self, start_h,start_m, stop_h, stop_m, ZS_FollowBaron, waypoint);
};

func void TA_ReachPC(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)
{
    TA_Min(self, start_h,start_m, stop_h, stop_m, ZS_ReachPC, waypoint);
};

func void TA_RiggerWaitBelow(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)	
{
    TA_Min(self, start_h,start_m, stop_h, stop_m, ZS_RiggerWaitBelow, waypoint);
};

func void TA_SitAndMutter(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)
{
    TA_Min(self, start_h,start_m, stop_h, stop_m, ZS_SitAndMutter, waypoint);
};

func void TA_RiggerInspectRock(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)
{
    TA_Min(self, start_h,start_m, stop_h, stop_m, ZS_RiggerInspectRock, waypoint);
};

func void TA_RunAway(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)
{
    TA_Min(self, start_h,start_m, stop_h, stop_m, ZS_RunAway, waypoint);
};

func void TA_StandSilent(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)
{
    TA_Min(self, start_h,start_m, stop_h, stop_m, ZS_StandSilent, waypoint);
};

func void TA_FinalSmalltalk(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)
{
    if RiggerMoral_IsNeutral()
    {
        TA_Smalltalk(start_h, start_m, stop_h, stop_m, waypoint);
    }
    else
    {
        TA_Min(self, start_h, start_m, stop_h, stop_m, ZS_FinalSmalltalk, waypoint);
    };
};

func void TA_FollowPC_BaronRage(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)
{
    TA_Min(self, start_h, start_m, stop_h, stop_m, ZS_FollowPC_BaronRage, waypoint);
};

func void TA_FollowPC_HelpDefeatBaron(var int start_h, var int start_m, var int stop_h, var int stop_m, var string waypoint)
{
    TA_Min(self, start_h, start_m, stop_h, stop_m, ZS_FollowPC_HelpDefeatBaron, waypoint);
};

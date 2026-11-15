// Story clock points from Obsidian/Tech/Time.md.
const int TIME_PREDAWN_H = 5;          // 05:00 - predawn.
const int TIME_PREDAWN_M = 0;
const int TIME_DAWN_H = 5;             // 05:10 - sunrise.
const int TIME_DAWN_M = 10;
const int TIME_HUNT_END_H = 16;           // 06:00 - planks delivered in chapter 1.
const int TIME_HUNT_END_M = 00;
const int TIME_PLANKS_H = 6;           // 06:00 - planks delivered in chapter 1.
const int TIME_PLANKS_M = 0;
const int TIME_LIGHT_RAIN_H = 16;     // 16:30 - mushroom rain, chapter 2 begins.
const int TIME_LIGHT_RAIN_M = 30;
const int TIME_OVERCAST_H = 16;        // 16:40 - light fog and dark sky.
const int TIME_OVERCAST_M = 40;
const int TIME_STORM_START_H = 16;     // 16:42 - maximum fog.
const int TIME_STORM_START_M = 42;
const int TIME_STORM_PEAK_END_H = 17;  // 17:18 - last minute of maximum fog.
const int TIME_STORM_PEAK_END_M = 18;
const int TIME_RAIN_END_H = 17;        // 17:30 - rain ends.
const int TIME_RAIN_END_M = 30;
const int TIME_CH2_END_H = 19; // 19:00 - chapter 2 ends.
const int TIME_CH2_END_M = 0;

var int DepartedForReef;
var int ArrivedToReefCoast;
var int LoadedToReefOutro;

var string DbgStorySkipStage;
var int DbgStoryCheckpointApplied;
var int DbgRiggerMoral;
var int DbgCrossbowReturned;

func void InitTheReefDebugConfig()
{
	var string buildCommit;
	buildCommit = MEM_GetModOpt("THEREEF_DEBUG", "BuildCommit");
	if (!Hlp_StrCmp(buildCommit, ""))
	{
		var string buildTimestamp;
		buildTimestamp = MEM_GetModOpt("THEREEF_DEBUG", "BuildTimestamp");
		var string message;
		message = ConcatStrings("Build commit=", buildCommit);
		message = ConcatStrings(message, " timestamp=");
		LogMessage(ConcatStrings(message, buildTimestamp));
	};

	DbgStorySkipStage = MEM_GetModOpt("THEREEF_DEBUG", "DbgStorySkipStage");
	DbgRiggerMoral = STR_ToInt(MEM_GetModOpt("THEREEF_DEBUG", "DbgRiggerMoral"));
	DbgCrossbowReturned = STR_ToInt(MEM_GetModOpt("THEREEF_DEBUG", "DbgCrossbowReturned")) != 0;
	LogOnscreenEnabled = STR_ToInt( MEM_GetModOpt("THEREEF_DEBUG", "LogOnscreenEnabled") );
	AssertionsEnabled = STR_ToInt(MEM_GetModOpt("THEREEF_DEBUG", "AssertionsEnabled"));
};

func void RememberTheReefDebugStage(var string stage)
{
	MEM_SetModOptTransient("THEREEF_DEBUG", "DbgStorySkipStage", stage);
	DbgStorySkipStage = stage;
};
const int MIS_INACTIVE = 0;
const int MIS_ACTIVE = 1;
const int MIS_COMPLETED = 2;
const int MIS_FAILED = 3;

var int MIS_Arrival_status;
var int MIS_DestroyedBridge_status;
var int MIS_Hunt_status;
var int MIS_Detour_status;
var int MIS_Headache_status;
var int MIS_WindCatcher_status;
var int MIS_Ascent_status;
var int MIS_Ascent_Level;
var int MIS_Rivals_Status;
var int MIS_Crossbow_status;
var int MIS_Cargo_status;
var int MIS_Final_status;

var int Cargo_WinchDeckReached;

var int NecklaceEquipped;
var int SignetRingEquipped;

var int Dist_ReactBridgeDestroyed;
var int Dist_ReactRoadRockslide;
var int Dist_ReactGoSeekPlanksOnCape;
var int Dist_ReactGoSeekPlanksInBarn;
var int Dist_ReactGoSeekPlanksInForest;
var int Dist_ReactGoSeekPlanksFarAway;
var int Dist_ReactGoSeekPlanksInArrivalBay;
var int Dist_RiggerFarEnoughFromBaronForPrivate;

var int Dist_WaypointClose;
var int Dist_WaypointMid;
var int Dist_WaypointFar;

var int Read_SecrecyOrder;
var int Read_NavigatorWeatherLog;
var int Read_SailorLetter;
var int Read_WinchFaultReport;
var int Read_CaptainChainLog;

var int RiggerFoliantTheory;

const int RIGGER_FOLIANT_THEORY_NONE = 0;
const int RIGGER_FOLIANT_THEORY_TREASURE = 1;
const int RIGGER_FOLIANT_THEORY_BEAST = 2;

var int Knows_GetBFWings;
var int WindCatcherHeardMutter;

var int HermitMutterTheme;

const int MUTTER_WINGS = 1;
const int MUTTER_SHIPWRECK = 2;
const int MUTTER_HERBS_STOLEN = 3;
const int MUTTER_FOLIANT = 4;

// Story thresholds use raw score differences.
const int RIGGER_MORAL_THRESHOLD = 15;
const int RIGGER_MORAL_EXTREME_THRESHOLD = 55;

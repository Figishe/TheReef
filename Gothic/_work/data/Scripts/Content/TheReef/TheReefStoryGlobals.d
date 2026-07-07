
var int ArrivedToReefCoast;
var int DebugSkipArrivalDialogues;

func void InitTheReefDebugConfig()
{
	var string skipArrivalDialogues; skipArrivalDialogues = MEM_GetModOpt("THEREEF_DEBUG", "SkipArrivalDialogues");
	DebugSkipArrivalDialogues = FALSE;

	if (!Hlp_StrCmp(skipArrivalDialogues, ""))
	{
		DebugSkipArrivalDialogues = STR_ToInt(skipArrivalDialogues);
	};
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
var int AscentLevel;
var int MIS_Crossbow_status;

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

var int Knows_GetBFWings;
var int WindCatcherHeardMutter;

var int HermitMutterTheme;

const int MUTTER_WINGS = 1;
const int MUTTER_SHIPWRECK = 2;
const int MUTTER_HERBS_STOLEN = 3;
const int MUTTER_FOLIANT = 4;
// *************************
// Globalvariablen für Story
// *************************

var int ArrivedToReefCoast;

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

const int DurstigeBauern = 10;

var int SLF_FIRE;

var int Kapitel;
var int Play_Lute;
var int Firstjoint;
var int Secondjoint;
var int Thirdjoint;

var int Knows_GetTeeth;
var int Knows_GetClaws;
var int Knows_GetFur;
var int Knows_GetHide;
var int Knows_GetTongue;
var int Knows_GetMCMandibles;
var int Knows_GetMCPlates;
var int Knows_GetBFSting;

var int InExtremoPlaying;
var int InExtremoOnStage;

const int HighPriest_MaxHit = 3;		//Anzahl der Schläge auf den fünften Ork-Priester, bis der "SC-hats-kapiert-Dialog" kommt

//#####################################################################
//##
//##
//##					Lernkosten
//##
//##
//#####################################################################

const int	LPCOST_ATTRIBUTE_STRENGTH	=	1;	
const int	LPCOST_ATTRIBUTE_DEXTERITY	=	1;	
const int	LPCOST_ATTRIBUTE_MANA		=	1;	

const int	LPCOST_TALENT_MAGE_1		=	10;	
const int	LPCOST_TALENT_MAGE_2		=	15;	
const int	LPCOST_TALENT_MAGE_3		=	20;	
const int	LPCOST_TALENT_MAGE_4		=	25;	
const int	LPCOST_TALENT_MAGE_5		=	30;	
const int	LPCOST_TALENT_MAGE_6		=	40;	

const int	LPCOST_TALENT_1H_1			=	10;	
const int	LPCOST_TALENT_1H_2			=	20;	
const int	LPCOST_TALENT_2H_1			=	30;	
const int	LPCOST_TALENT_2H_2			=	40;	

const int	LPCOST_TALENT_BOW_1			=	10;	
const int	LPCOST_TALENT_BOW_2			=	20;	
const int	LPCOST_TALENT_CROSSBOW_1	=	10;	
const int	LPCOST_TALENT_CROSSBOW_2	=	20;	

const int	LPCOST_TALENT_ACROBAT		=	10;	
const int	LPCOST_TALENT_SNEAK			=	10;	
const int	LPCOST_TALENT_PICKLOCK_1	=	10;	
const int	LPCOST_TALENT_PICKLOCK_2	=	20;	
const int	LPCOST_TALENT_PICKPOCKET_1	=	10;	
const int	LPCOST_TALENT_PICKPOCKET_2	=	20;	
/*-------------------------------------------------------------------------

						LOG EINTRAGS VARIABLEN
( da die Logeinträge nicht einfach so in permanenten Infos stehen dürfen!) 

--------------------------------------------------------------------------*/


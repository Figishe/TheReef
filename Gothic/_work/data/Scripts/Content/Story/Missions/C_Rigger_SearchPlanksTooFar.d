const int PLANKS_NOT_TOOFAR = 0;
const int PLANKS_TOOFAR_FOREST = 1;
const int PLANKS_TOOFAR_BAY = 2;
const int PLANKS_TOOFAR_OTHER = 3;

const int PLANKS_TOOFAR_STOP_TOLERANCE = -300;
const int PLANKS_TOOFAR_COMMENT_TOLERANCE = 300;

func int C_Rigger_SearchPlanksTooFar(var int tolerance)
{
    // TODO: only if quest active
    if (Npc_GetDistToWP(hero, "SEEK_PLANKS_FOREST") < Dist_ReactGoSeekPlanksInForest + tolerance)
	{
		return PLANKS_TOOFAR_FOREST;
	}
	else if (Npc_GetDistToWP(hero, "CAVE_ARRIVA_014") < (Dist_ReactGoSeekPlanksInForest + tolerance))
	{
		return PLANKS_TOOFAR_OTHER;
	}
	else if (Npc_GetDistToWP (hero, "SEEK_PLANKS_ARRIVAL_BAY") < (Dist_ReactGoSeekPlanksInArrivalBay + tolerance))
	{
		return PLANKS_TOOFAR_BAY;
	}
    else if (Npc_GetDistToWP (hero, "BRIDGE") > (Dist_ReactGoSeekPlanksFarAway - tolerance))
	{
		if (Npc_GetDistToWP (hero, "SEEK_PLANKS_CAPE_GROTTO") < (Dist_ReactGoSeekPlanksFarAway / 2 - tolerance))
		{
			return PLANKS_NOT_TOOFAR;
		};
		if (Npc_GetDistToWP (hero, "SEEK_PLANKS_BARN") < (Dist_ReactGoSeekPlanksFarAway / 4 - tolerance))
		{
			return PLANKS_NOT_TOOFAR;
		};
		return PLANKS_TOOFAR_OTHER;
	};
	
	return PLANKS_NOT_TOOFAR;
};
INSTANCE NPC_Rigger(NPC_DEFAULT)
{
	//-------- primary data --------
	name			= NPC_Rigger_NAME;
	Npctype			= NPCTYPE_FRIEND;
	guild			= GIL_SLD;
	level			= 999;
	voice			= 5;
	id			    = 102;
	flags			= NPC_FLAG_UNDYING;

	//--------- abilities --------
	attribute[ATR_STRENGTH] 	=	20;
	attribute[ATR_DEXTERITY] 	=	40;
	attribute[ATR_MANA_MAX] 	=	50;
	attribute[ATR_MANA] 		=	50;
	attribute[ATR_HITPOINTS_MAX]=	220;
	attribute[ATR_HITPOINTS] 	=	220;
	
	//-------- visuals --------
	Mdl_SetVisual		(self,"HUMANS.MDS");
	//				body mesh,				head mesh,				hairmesh,	face-tex,	hair-tex,	skin	
	Mdl_SetVisualBody (self,"hum_body_Naked0",0, 1,"Hum_Head_FatBald", 39, 2, RF_ARMOR_RIGGER);

    fight_tactic	=	FAI_HUMAN_STRONG;
	
	self.aivar[AIV_IMPORTANT] = TRUE;

	//-------- talente --------
		
	Npc_SetTalentSkill (self, NPC_TALENT_1H,1);			
	
	//-------- inventory --------
	EquipItem     (self, ItMwRf_1H_Axe_Rigger);
	CreateInvItem (self, ItFoSoup);
	CreateInvItem (self, RiggerToken);
	CreateInvItems(self, ItFo_Potion_Health_01, 1000);
	
	//-------- ai --------
	if LoadedToReefOutro {
		daily_routine = Rtn_outro_default_102;
	} else if ArrivedToReefCoast {
        daily_routine = Rtn_arrival_102;	
	} else {
        daily_routine = Rtn_start_102;
    };
	senses			=	SENSE_HEAR | SENSE_SEE |SENSE_SMELL;
	senses_range	=	HAI_DIST_ASSESS_MONSTER;
};

func void Rtn_start_102 ()
{	
	TA_Stand			(00,00,	23,00,"BAY_RIGGER");    
	TA_Stand			(23,00,	24,00,"BAY_RIGGER");     
};

func void Rtn_arrival_102 ()
{	
	TA_Stand			(00,00,	23,00,"ARRIVAL_RIGGER");    
	TA_Stand			(23,00,	24,00,"ARRIVAL_RIGGER");     
};

func void Rtn_to_bridge_102 ()
{	
	TA_FollowBaron			(00,00,	23,00,"BRIDGE_OBSERVE_RIGGER");    
	TA_FollowBaron			(23,00,	24,00,"BRIDGE_OBSERVE_RIGGER");     
};

func void Rtn_observe_bridge_102 ()
{	
	TA_Stand			(00,00,	23,00,"BRIDGE_OBSERVE_RIGGER");    
	TA_Stand			(23,00,	24,00,"BRIDGE_OBSERVE_RIGGER");     
};

func void Rtn_follow_seek_planks_BRIDGE_RIGGER_102 ()
{	
	TA_FollowPC_SearchPlanks	(00,00,	23,00,"BRIDGE_OBSERVE_RIGGER");    
	TA_FollowPC_SearchPlanks	(23,00,	24,00,"BRIDGE_OBSERVE_RIGGER");     
};

func void Rtn_follow_seek_planks_SEEK_PLANKS_CAPE_102 ()
{	
	TA_FollowPC_SearchPlanks	(00,00,	23,00,"SEEK_PLANKS_CAPE");    
	TA_FollowPC_SearchPlanks	(23,00,	24,00,"SEEK_PLANKS_CAPE");     
};

func void Rtn_follow_seek_planks_SEEK_PLANKS_OBSERVE_BARN_102 ()
{	
	TA_FollowPC_SearchPlanks	(00,00,	23,00,"SEEK_PLANKS_OBSERVE_BARN");    
	TA_FollowPC_SearchPlanks	(23,00,	24,00,"SEEK_PLANKS_OBSERVE_BARN");     
};

func void Rtn_wait_cape_grotto_entrance_102()
{
	TA_Stand			(00,00,	23,00,"SEEK_PLANKS_CAPE_GROTTO");    
	TA_Stand			(23,00,	24,00,"SEEK_PLANKS_CAPE_GROTTO"); 
};


func void Rtn_wait_near_barn_102()
{
	TA_WashSelf			(00,00,	23,00,"SEEK_PLANKS_BARN");    
	TA_WashSelf			(23,00,	24,00,"SEEK_PLANKS_BARN"); 
};

func void Rtn_repair_bridge_102()
{
	TA_PickRice			(00,00,	23,00,"BRIDGE_REPAIR_RIGGER");    
	TA_PickRice			(23,00,	24,00,"BRIDGE_REPAIR_RIGGER");    
};

func void Rtn_bridge_repaired_102 ()
{	
	TA_Smalltalk			(00,00,	23,00,"BRIDGE_REPAIRED_RIGGER");    
	TA_Smalltalk			(23,00,	24,00,"BRIDGE_REPAIRED_RIGGER");     
};

func void Rtn_road_rockslide_102 ()
{
	TA_FollowBaron			(00,00,	23,00,"ROAD_ROCKSLIDE_RIGGER");    
	TA_FollowBaron			(23,00,	24,00,"ROAD_ROCKSLIDE_RIGGER");     
};

func void Rtn_road_rockslide_guide_102 ()
{
	TA_GuidePC			(00,00,	23,00,"BRIDGE_REPAIR_RIGGER");    
	TA_GuidePC			(23,00,	24,00,"BRIDGE_REPAIR_RIGGER");     
};

func void Rtn_slope_approach_102 ()
{
	TA_GuidePC			(00,00,	23,00,"SLOPE_APPROACH_RIGGER");    
	TA_GuidePC			(23,00,	24,00,"SLOPE_APPROACH_RIGGER");     
};

func void Rtn_slope_below_102 ()
{
	TA_RiggerWaitBelow			(00,00,	23,00,"SLOPE_RIGGER_BELOW");    
	TA_RiggerWaitBelow			(23,00,	24,00,"SLOPE_RIGGER_BELOW");     
};

func void Rtn_detour_ship_observe_102 ()
{
	TA_GuidePC			(00,00,	23,00,"DETOUR_SHIP_OBSERVE_APPROACH");
	TA_GuidePC			(23,00,	24,00,"DETOUR_SHIP_OBSERVE_APPROACH");
};

func void Rtn_detour_return_for_baron_102 ()
{
	TA_Stand			(00,00,	23,00, "SLOPE_APPROACH_RIGGER");  // TODO: valid return WP
	TA_Stand			(23,00,	24,00, "SLOPE_APPROACH_RIGGER");
};

func void Rtn_camp_reached_arrival_102 ()
{
	TA_Stand			(00,00,	23,00,"CAMP_REACHED_RIGGER");
	TA_Stand			(23,00,	24,00,"CAMP_REACHED_RIGGER");
};


func void Rtn_reef_level0_102 ()
{
	TA_RiggerInspectRock	(00,00,	17,20,"REEF_LEVEL0_RIGGER");
	TA_RiggerInspectRock	(17,20,	24,00,"REEF_LEVEL0_RIGGER");
};

func void Rtn_camp_harpie_attack_102 ()
{
	TA_Stand			(00,00,	23,00,"CAMP_REACHED_RIGGER");
	TA_Stand			(23,00,	24,00,"CAMP_REACHED_RIGGER");
};

func void Rtn_reef_level1_show_foliant_102 ()
{
	TA_GuidePC			(00,00,	23,00,"REEF_LEVEL1_RIGGER_FOLIANT");
	TA_GuidePC			(23,00,	24,00,"REEF_LEVEL1_RIGGER_FOLIANT");
};

func void Rtn_reef_level1_102 ()
{
	TA_Stand			(00,00,	23,00,"REEF_LEVEL1_RIGGER");
	TA_Stand			(23,00,	24,00,"REEF_LEVEL1_RIGGER");
};

func void Rtn_reef_level2_102 ()
{
	TA_Stand			(00,00,	23,00,"REEF_LEVEL2_RIGGER");
	TA_Stand			(23,00,	24,00,"REEF_LEVEL2_RIGGER");
};

func void Rtn_cargo_blocked_door_follow_hero_102 ()
{
	TA_FollowPC			(00,00,	23,00,"SHIP_BLOCKED_DOOR_INSIDE_RIGGER");
	TA_FollowPC			(23,00,	24,00,"SHIP_BLOCKED_DOOR_INSIDE_RIGGER");
};

func void Rtn_cargo_blocked_door_follow_baron_102 ()
{
	TA_FollowBaron		(00,00,	23,00,"SHIP_BLOCKED_DOOR_INSIDE_RIGGER");
	TA_FollowBaron		(23,00,	24,00,"SHIP_BLOCKED_DOOR_INSIDE_RIGGER");
};

func void Rtn_cargo_blocked_door_unblock_102 ()
{
	TA_Stand		(00,00,	23,00,"SHIP_BLOCKED_DOOR_OUTSIDE_RIGGER");
	TA_Stand		(23,00,	24,00,"SHIP_BLOCKED_DOOR_OUTSIDE_RIGGER");
};

func void Rtn_cargo_blocked_door_stay_102 ()
{
	TA_Stand		(00,00,	23,00,"SHIP_BLOCKED_DOOR_INSIDE_RIGGER");
	TA_Stand		(23,00,	24,00,"SHIP_BLOCKED_DOOR_INSIDE_RIGGER");
};

func void Rtn_cargo_chain_follow_baron_102 ()
{
	TA_FollowBaron		(00,00,	23,00,"SHIP_WINCH_RIGGER");
	TA_FollowBaron		(23,00,	24,00,"SHIP_WINCH_RIGGER");
};

func void Rtn_reach_ship_winch_102 ()
{
	TA_FollowBaron			(00,00,	23,00,"SHIP_WINCH_RIGGER");
	TA_FollowBaron			(23,00,	24,00,"SHIP_WINCH_RIGGER");
};

func void Rtn_observe_ship_winch_102 ()
{
	TA_Stand			(00,00,	23,00,"SHIP_WINCH_RIGGER");
	TA_Stand			(23,00,	24,00,"SHIP_WINCH_RIGGER");
};

func void Rtn_ship_descent_cliff_102 ()
{
	TA_FollowBaron			(00,00,	23,00,"SHIP_DESCENT_CLIFF_RIGGER");
	TA_FollowBaron			(23,00,	24,00,"SHIP_DESCENT_CLIFF_RIGGER");
};

func void Rtn_ship_fetch_ropes_102 ()
{
	TA_Stand				(00,00,	23,00,"SHIP_WINCH_RIGGER");
	TA_Stand				(23,00,	24,00,"SHIP_WINCH_RIGGER");
};

func void Rtn_ship_grotto_102 ()
{
	TA_FinalSmalltalk			(00,00,	23,00,"SHIP_GROTTO_RIGGER");
	TA_FinalSmalltalk			(23,00,	24,00,"SHIP_GROTTO_RIGGER");
};

func void Rtn_ship_grotto_dead_102 ()
{
	TA_Stand			(00,00,	23,00,"SHIP_GROTTO_RIGGER_DEAD");
	TA_Stand			(23,00,	24,00,"SHIP_GROTTO_RIGGER_DEAD");
};

func void Rtn_outro_default_102 ()
{	
	TA_FollowPC			(00,00,	23,00,"SHIP_GROTTO_RIGGER");    
	TA_FollowPC			(23,00,	24,00,"SHIP_GROTTO_RIGGER");     
};

func string MIS_Final_GetRiggerDeckWaypoint()
{
    if GetWaypointPtrByName("SHIP_WINCH_RIGGER_OBSERVE_WEATHER")
    {
        return "SHIP_WINCH_RIGGER_OBSERVE_WEATHER";
    };
    return "SHIP_WINCH_HERO_004";
};

func void Rtn_outro_baron_dead_102 ()
{
    var string waypoint; waypoint = MIS_Final_GetRiggerDeckWaypoint();
    TA_Stand(00,00, 23,00, waypoint);
    TA_Stand(23,00, 24,00, waypoint);
};

func void Rtn_outro_baron_alive_102 ()
{	
	TA_Stand			(00,00,	23,00,"SHIP_GROTTO_RIGGER");    
	TA_Stand			(23,00,	24,00,"SHIP_GROTTO_RIGGER");     
};

func void Rtn_outro_climb_up_102 ()
{	
	TA_FollowPC_HelpDefeatBaron			(00,00,	23,00,"RIGGER_REACH_SHIP_FIGHT");
	TA_FollowPC_HelpDefeatBaron			(23,00,	24,00,"RIGGER_REACH_SHIP_FIGHT");
};

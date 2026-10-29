INSTANCE NPC_Baron(NPC_DEFAULT)
{
	//-------- primary data --------
	name			= NPC_Baron_NAME;
	Npctype			= NPCTYPE_FRIEND;
	guild			= GIL_EBR;
	level			= 100;
	voice			= 10;
	id			    = 101;
	flags			= NPC_FLAG_IMMORTAL;

	//--------- abilities --------
	attribute[ATR_STRENGTH] 	=	100;
	attribute[ATR_DEXTERITY] 	=	100;
	attribute[ATR_MANA_MAX] 	=	50;
	attribute[ATR_MANA] 		=	50;
	attribute[ATR_HITPOINTS_MAX]=	180;
	attribute[ATR_HITPOINTS] 	=	180;
	
	protection[PROT_FIRE]		=	1000;
	
	//-------- visuals --------
	// 						animations
	Mdl_SetVisual		(self,"HUMANS.MDS");
	Mdl_ApplyOverlayMds	(self,"Humans_Militia.mds");
	//			body mesh     ,bdytex,skin,head mesh     ,headtex,teethtex,ruestung	
	Mdl_SetVisualBody (self,"hum_body_Naked0", 0, 1,"Hum_Head_FatBald", 79,  1, REEF_ARMOR_BARON);

	self.aivar[AIV_IMPORTANT] = true;
	self.aivar[AIV_INSTANT_DEATH] = true;

	//-------- talente --------
		
	Npc_SetTalentSkill (self, NPC_TALENT_1H,1);
	Npc_SetTalentSkill	(self, NPC_TALENT_CROSSBOW,2);		
	Npc_SetTalentValue (self, NPC_TALENT_CROSSBOW, 100);	
	
	//-------- inventory --------

	if MIS_Crossbow_status != MIS_FAILED
	{
		if MIS_Crossbow_status == MIS_COMPLETED
		{
			LogMessage("MIS_Crossbow completed, equip Baron's crossbow and set FAI_HUMAN_RANGED");
		} else
		{
			LogMessage("Equip Baron's crossbow by default and set FAI_HUMAN_RANGED");
		};

		fight_tactic = FAI_HUMAN_RANGED;
		CreateInvItems(self, ItAmBolt, 3000);
		EquipItem(self, ItRw_Crossbow_Baron);
	} 
	else 
	{
		LogMessage("MIS_Crossbow failed, skip equipping Baron's crossbow and switch to FAI_HUMAN_STRONG");
		fight_tactic = FAI_HUMAN_STRONG;
	};

	EquipItem     (self, ItMwRf_1H_Sword_Baron);
	
	//-------- ai --------
	if LoadedToReefOutro {
		daily_routine = Rtn_outro_calm_101;
	} else if ArrivedToReefCoast {
        daily_routine = Rtn_arrival_101;
	} else {
        daily_routine = Rtn_start_101;
    };
	senses			=	SENSE_HEAR | SENSE_SEE |SENSE_SMELL;
	senses_range	=	HAI_DIST_RANGED;
};

func void Rtn_start_101 ()
{	
	TA_Stand			(00,00,	23,00,"WP_BALCONY_04");    
	TA_Stand			(23,00,	24,00,"WP_BALCONY_04");     
};	

func void Rtn_departure_101 ()
{	
	TA_GuidePC_Baron			(00,00,	23,00,"BAY_03");    
	TA_GuidePC_Baron			(23,00,	24,00,"BAY_03");     
};

func void Rtn_departure_stay_101 ()
{	
	TA_Stand			(00,00,	23,00,"BAY_03");    
	TA_Stand			(23,00,	24,00,"BAY_03");     
};

func void Rtn_arrival_101 ()
{	
	TA_Stand			(00,00,	23,00,"ARRIVAL_BARON");    
	TA_Stand			(23,00,	24,00,"ARRIVAL_BARON");     
};

func void Rtn_to_bridge_101 ()
{	
	TA_GuidePC_Baron			(00,00,	23,00,"BRIDGE_OBSERVE_BARON");    
	TA_GuidePC_Baron			(23,00,	24,00,"BRIDGE_OBSERVE_BARON");     
};

func void Rtn_wait_bridge_repair_101 ()
{	
	TA_ReachPC			(00,00,	23,00,"BRIDGE_WAIT_BARON");
	TA_ReachPC			(23,00,	24,00,"BRIDGE_WAIT_BARON");
};

func void Rtn_planks_delivered_101 ()
{	
	TA_Stand			(00,00,	23,00,"BRIDGE_BARON_PLANKS_DELIVERED");    
	TA_Stand			(23,00,	24,00,"BRIDGE_BARON_PLANKS_DELIVERED");     
};

func void Rtn_hunt_101 ()
{	
	TA_GuidePC_Baron			(00,00,	23,00,"HUNT_MOLERAT_HOLE");    
	TA_GuidePC_Baron			(23,00,	24,00,"HUNT_MOLERAT_HOLE");     
};

func void Rtn_molerat_hole_101 ()
{	
	TA_GuidePC_Baron			(00,00,	23,00,"HUNT_MOLERAT_HOLE_INSIDE");    
	TA_GuidePC_Baron			(23,00,	24,00,"HUNT_MOLERAT_HOLE_INSIDE");     
};

func void Rtn_bridge_repaired_101 ()
{	
	TA_Smalltalk			(00,00,	23,00,"BRIDGE_REPAIRED_BARON");    
	TA_Smalltalk			(23,00,	24,00,"BRIDGE_REPAIRED_BARON");     
};

func void Rtn_road_rockslide_101 ()
{	
	TA_GuidePC_Baron			(00,00,	23,00,"ROAD_ROCKSLIDE_BARON");    
	TA_GuidePC_Baron			(23,00,	24,00,"ROAD_ROCKSLIDE_BARON");     
};

func void Rtn_road_rockslide_headache_101 ()
{	
	TA_SitAround		(00,00,	23,00,"ROAD_ROCKSLIDE_BARON");    
	TA_SitAround		(23,00,	24,00,"ROAD_ROCKSLIDE_BARON");     
};

func void Rtn_camp_reached_arrival_101 ()
{
	TA_Stand			(00,00,	23,00,"CAMP_REACHED_BARON");
	TA_Stand			(23,00,	24,00,"CAMP_REACHED_BARON");
};


func void Rtn_headache_camp_101 ()
{
	TA_SitAround			(00,00,	23,00,"CAMP_REACHED_BARON");
	TA_SitAround			(23,00,	24,00,"CAMP_REACHED_BARON");
};

func void Rtn_camp_observe_101 ()
{
	TA_Stand			(00,00,	23,00,"CAMP_REACHED_BARON");
	TA_Stand			(23,00,	24,00,"CAMP_REACHED_BARON");
};

func void Rtn_reef_level2_101 ()
{
	TA_Stand			(00,00,	23,00,"REEF_LEVEL2_BARON");
	TA_Stand			(23,00,	24,00,"REEF_LEVEL2_BARON");
};

func void Rtn_cargo_blocked_door_follow_hero_101 ()
{
	TA_FollowPC			(00,00,	23,00,"SHIP_BLOCKED_DOOR_INSIDE_BARON");
	TA_FollowPC			(23,00,	24,00,"SHIP_BLOCKED_DOOR_INSIDE_BARON");
};

func void Rtn_cargo_blocked_door_lead_101 ()
{
	TA_GuidePC_Baron	(00,00,	23,00,"SHIP_BLOCKED_DOOR_INSIDE_BARON");
	TA_GuidePC_Baron	(23,00,	24,00,"SHIP_BLOCKED_DOOR_INSIDE_BARON");
};

func void Rtn_cargo_blocked_door_wait_101 ()
{
	TA_StandSilent	(00,00,	23,00,"SHIP_BLOCKED_DOOR_INSIDE_BARON");
	TA_StandSilent	(23,00,	24,00,"SHIP_BLOCKED_DOOR_INSIDE_BARON");
};

func void Rtn_reach_ship_winch_101 ()
{
	TA_GuidePC_Baron	(00,00,	23,00,"SHIP_WINCH_BARON");
	TA_GuidePC_Baron	(23,00,	24,00,"SHIP_WINCH_BARON");
};

func void Rtn_ship_descent_cliff_101 ()
{
	TA_GuidePC_Baron			(00,00,	23,00,"SHIP_DESCENT_CLIFF_BARON");
	TA_GuidePC_Baron			(23,00,	24,00,"SHIP_DESCENT_CLIFF_BARON");
};

func void Rtn_ship_grotto_101 ()
{
	TA_FinalSmalltalk			(00,00,	23,00,"SHIP_GROTTO_BARON");
	TA_FinalSmalltalk			(23,00,	24,00,"SHIP_GROTTO_BARON");
};

func void Rtn_outro_calm_101 ()
{
	TA_Stand			(00,00,	23,00,"SHIP_GROTTO_BARON");
	TA_Stand			(23,00,	24,00,"SHIP_GROTTO_BARON");
};

func void Rtn_outro_rage_101 ()
{
	TA_FollowPC_BaronRage			(00,00,	23,00,"BARON_FINAL_RAGE");
	TA_FollowPC_BaronRage			(23,00,	24,00,"BARON_FINAL_RAGE");
};

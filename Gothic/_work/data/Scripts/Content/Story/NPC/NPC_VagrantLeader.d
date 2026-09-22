INSTANCE NPC_VagrantLeader(NPC_DEFAULT)
{
	//-------- primary data --------
	name			= NPC_Vagrant_NAME;
	Npctype			= NPCTYPE_ROGUE;
	guild			= GIL_ORG;
	level			= 12;
	voice			= 7;
	id				= 105;

	//-------- abilities --------
	attribute[ATR_STRENGTH]		= 32;
	attribute[ATR_DEXTERITY]	= 50;
	attribute[ATR_MANA_MAX]		= 0;
	attribute[ATR_MANA]			= 0;
	attribute[ATR_HITPOINTS_MAX] = 184;
	attribute[ATR_HITPOINTS]	= 184;

	self.aivar[AIV_INSTANT_DEATH] = true;
	self.senses_range = HAI_DIST_ABORT_MELEE;

	daily_routine	=	Rtn_start_105;

	//-------- visuals: ORG_869_Raeuber --------
	Mdl_SetVisual(self, "HUMANS.MDS");
	Mdl_ApplyOverlayMds(self, "Humans_Relaxed.mds");
	Mdl_SetVisualBody(self, "hum_body_Naked0", 0, 1, "Hum_Head_FatBald", 36, 2, ORG_ARMOR_L);
	B_Scale(self);
	Mdl_SetModelFatness(self, 0);

	fight_tactic = FAI_HUMAN_STRONG;

	Npc_SetTalentSkill(self, NPC_TALENT_2H, 1);
	Npc_SetTalentSkill (self, NPC_TALENT_1H,1);
	Npc_SetTalentSkill	(self, NPC_TALENT_CROSSBOW,2);	

	EquipItem(self, ItMwRf_2H_Axe_Old_01);
};

func void Rtn_start_105 ()
{	
	TA_Smalltalk			(00,00,	23,00,"VAGRANT_01");    
	TA_Smalltalk			(23,00,	24,00,"VAGRANT_01");     
};

func void Rtn_shot_105 ()
{	
	TA_Smalltalk			(00,00,	23,00,"VAGRANT_SHOT_01");    
	TA_Smalltalk			(23,00,	24,00,"VAGRANT_SHOT_01");     
};

func void Rtn_rivals_spy_105()
{
	TA_Stand(00,00, 23,00, "VAGRANT_SPY_01");
	TA_Stand(23,00, 24,00, "VAGRANT_SPY_01");
};

func void Rtn_rivals_camp_105()
{
	TA_Stand(00,00, 23,00, "CAMP_VAGRANT_01");
	TA_Stand(23,00, 24,00, "CAMP_VAGRANT_01");
};

func void Rtn_rivals_retired_105()
{
	// TODO: correct runaway WP out of map
	TA_RunAway(00,00, 23,00, "VAGRANT_01");
	TA_RunAway(23,00, 24,00, "VAGRANT_01");
};
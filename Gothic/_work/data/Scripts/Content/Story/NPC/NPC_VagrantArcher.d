INSTANCE NPC_VagrantArcher(NPC_DEFAULT)
{
	//-------- primary data --------
	name			= NPC_Vagrant_NAME;
	Npctype			= NPCTYPE_ROGUE;
	guild			= GIL_ORG;
	level			= 12;
	voice			= 12;
	id				= 106;

	//-------- abilities --------
	attribute[ATR_STRENGTH]		= 32;
	attribute[ATR_DEXTERITY]	= 40;
	attribute[ATR_MANA_MAX]		= 0;
	attribute[ATR_MANA]			= 0;
	attribute[ATR_HITPOINTS_MAX] = 184;
	attribute[ATR_HITPOINTS]	= 184;

	self.aivar[AIV_INSTANT_DEATH] = true;
	self.senses_range = HAI_DIST_ABORT_MELEE;

	daily_routine	=	Rtn_start_106;

	//-------- visuals: ORG_870_Raeuber --------
	Mdl_SetVisual(self, "HUMANS.MDS");
	Mdl_SetVisualBody(self, "hum_body_Naked0", 0, 2, "Hum_Head_Fighter", 9, 3, ORG_ARMOR_L);
	B_Scale(self);
	Mdl_SetModelFatness(self, 0);

	fight_tactic = FAI_HUMAN_STRONG;

	Npc_SetTalentSkill(self, NPC_TALENT_BOW, 1);
	Npc_SetTalentSkill(self, NPC_TALENT_1H, 1);
	Npc_SetTalentSkill(self, NPC_TALENT_CROSSBOW,2);	

	EquipItem(self, ItMwRf_1H_Sword_Long_02);
	EquipItem(self, ItRwRf_Bow_Long_03);
	CreateInvItems(self, ItAmArrow, 20);
};

func void Rtn_start_106 ()
{	
	TA_Smalltalk			(00,00,	23,00,"VAGRANT_02");    
	TA_Smalltalk			(23,00,	24,00,"VAGRANT_02");     
};

func void Rtn_shot_106 ()
{	
	TA_Smalltalk			(00,00,	23,00,"VAGRANT_SHOT_02");    
	TA_Smalltalk			(23,00,	24,00,"VAGRANT_SHOT_02");     
};

func void Rtn_rivals_spy_106()
{
	TA_Stand(00,00, 23,00, "VAGRANT_SPY_02");
	TA_Stand(23,00, 24,00, "VAGRANT_SPY_02");
};

func void Rtn_rivals_camp_106()
{
	TA_Stand(00,00, 23,00, "CAMP_VAGRANT_02");
	TA_Stand(23,00, 24,00, "CAMP_VAGRANT_02");
};

func void Rtn_rivals_retired_106()
{
	// TODO: correct runaway WP out of map
	TA_RunAway(00,00, 23,00, "VAGRANT_02");
	TA_RunAway(23,00, 24,00, "VAGRANT_02");
};
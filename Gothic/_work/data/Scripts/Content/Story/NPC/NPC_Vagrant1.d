INSTANCE NPC_Vagrant1(NPC_DEFAULT)
{
	//-------- primary data --------
	name			= NPC_Vagrant_NAME;
	Npctype			= NPCTYPE_ROGUE;
	guild			= GIL_NONE;
	level			= 12;
	voice			= 0;
	id				= 105;

	//-------- abilities --------
	attribute[ATR_STRENGTH]		= 60;
	attribute[ATR_DEXTERITY]	= 30;
	attribute[ATR_MANA_MAX]		= 0;
	attribute[ATR_MANA]			= 0;
	attribute[ATR_HITPOINTS_MAX] = 184;
	attribute[ATR_HITPOINTS]	= 184;

	//-------- visuals: ORG_869_Raeuber --------
	Mdl_SetVisual(self, "HUMANS.MDS");
	Mdl_ApplyOverlayMds(self, "Humans_Relaxed.mds");
	Mdl_SetVisualBody(self, "hum_body_Naked0", 0, 1, "Hum_Head_FatBald", 36, 2, ORG_ARMOR_L);
	B_Scale(self);
	Mdl_SetModelFatness(self, 0);

	fight_tactic = FAI_HUMAN_STRONG;

	Npc_SetTalentSkill(self, NPC_TALENT_BOW, 1);
	Npc_SetTalentSkill(self, NPC_TALENT_1H, 1);

	EquipItem(self, ItMw_1H_Mace_03);
	EquipItem(self, ItRw_Bow_Long_01);
	CreateInvItems(self, ItAmArrow, 20);
};

func void Rtn_start_105 ()
{	
	TA_Smalltalk			(00,00,	23,00,"VAGRANT_01");    
	TA_Smalltalk			(23,00,	24,00,"VAGRANT_01");     
};
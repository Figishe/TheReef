INSTANCE NPC_Hermit(NPC_DEFAULT)
{
	//-------- primary data --------
	name			= NPC_Hermit_NAME;
	Npctype			= NPCTYPE_FRIEND;
	guild			= GIL_NONE;
	level			= 999;
	voice			= 5;
	id			    = 103;
	flags			= NPC_FLAG_IMMORTAL;

	//--------- abilities --------
	attribute[ATR_STRENGTH] 	=	45;
	attribute[ATR_DEXTERITY] 	=	35;
	attribute[ATR_MANA_MAX] 	=	50;
	attribute[ATR_MANA] 		=	50;
	attribute[ATR_HITPOINTS_MAX]=	220;
	attribute[ATR_HITPOINTS] 	=	220;
	
	protection[PROT_FIRE]		=	1000;
	
	//-------- visuals --------
	// 						animations
	Mdl_SetVisual		(self,"HUMANS.MDS");
	//							Body-Mesh			Body-Tex	Skin-Color	Head-MMS				Head-Tex	Teeth-Tex
	Mdl_SetVisualBody (self,	"hum_body_Naked0", 0,	1,			"Hum_Head_Bald", 	80, 		2,	RF_ARMOR_HERMIT);

	MDL_APPLYOVERLAYMDS (self, "Humans_Mage.mds");

    fight_tactic	=	FAI_HUMAN_STRONG;
	
	self.aivar[AIV_IMPORTANT] = TRUE;

	//-------- talente --------
		
	Npc_SetTalentSkill (self, NPC_TALENT_1H,2);			
	
	//-------- inventory --------
	EquipItem     (self, ItMwRf_1H_Sword_01);
	CreateInvItem (self, ItFoSoup);
	
	//-------- ai --------
	daily_routine	=	Rtn_start_103;
	senses			=	SENSE_HEAR | SENSE_SEE |SENSE_SMELL;
	senses_range	=	1500;
};

FUNC VOID Rtn_start_103 ()
{	
	TA_SitAndMutter	(00,00,	23,00,"HERMIT_BENCH");
	TA_SitAndMutter	(23,00,	24,00,"HERMIT_BENCH");
};	
INSTANCE PC_Psionic(NPC_DEFAULT)
// PlayerInstanz
{
	//-------- primary data --------
	name			= "Ëåñòåð";
	Npctype			= NPCTYPE_FRIEND;
	guild			= GIL_NOV;
	level			= 999;			// real 15, aber 999 damit er nicht vor dem Brückegolem flieht!
	voice			= 5;
	id			    = 4;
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
	Mdl_SetVisualBody (self,	"hum_body_Naked0", 1,	0,			"Hum_Head_Bald", 	17, 		2,	NOV_ARMOR_M);

	MDL_APPLYOVERLAYMDS (self, "Humans_Relaxed.mds");

    fight_tactic	=	FAI_HUMAN_STRONG;
	
	self.aivar[AIV_IMPORTANT] = TRUE;

	//-------- talente --------
		
	Npc_SetTalentSkill (self, NPC_TALENT_1H,2);			
	
	//-------- inventory --------
	EquipItem     (self, Streitschlichter);
	CreateInvItem (self, ItFoSoup);
	
	//-------- ai --------
	daily_routine	=	Rtn_TheReefTrailer_4;
	senses			=	SENSE_HEAR | SENSE_SEE |SENSE_SMELL;
	senses_range	=	1500;
};

FUNC VOID Rtn_TheReefTrailer_4 ()
{	
	TA_Position	(08,00,	23,00,"TRIA_LESTER");    
	TA_Position	(23,00,	08,00,"TRIA_LESTER");
};

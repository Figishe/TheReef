INSTANCE NPC_Guard(NPC_DEFAULT)
{
	//-------- primary data --------
	name			= NPC_Guard_NAME;
	Npctype			= NPCTYPE_FRIEND;
	guild			= GIL_NONE;
	level			= 999;
	voice			= 5;
	id			    = 100;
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
	// 			animations
	Mdl_SetVisual		(self,"HUMANS.MDS");
	Mdl_ApplyOverlayMds	(self,"Humans_Militia.mds");
	//			body mesh     ,bdytex,skin,head mesh     ,headtex,teethtex,ruestung	
	Mdl_SetVisualBody (self,"hum_body_Naked0", 0, 3,"Hum_Head_Fighter", 1,  1, GRD_ARMOR_M);

    fight_tactic	=	FAI_HUMAN_STRONG;
	
	self.aivar[AIV_IMPORTANT] = TRUE;

	//-------- talente --------
		
	Npc_SetTalentSkill (self, NPC_TALENT_1H,1);			
	
	//-------- inventory --------
	EquipItem     (self, ItMwRf_1H_Sword_01);
	CreateInvItem (self, ItFoSoup);
	CreateInvItem (self, ItKeGuard);
	
	//-------- ai --------
	daily_routine	=	Rtn_start_100;
	senses			=	SENSE_HEAR | SENSE_SEE |SENSE_SMELL;
	senses_range	=	1500;
};

FUNC VOID Rtn_start_100 ()
{	
	TA_Stand			(00,00,	23,00,"WP_BALCONY_03");    
	TA_Stand			(23,00,	24,00,"WP_BALCONY_03");     
};

FUNC VOID Rtn_leave_100 ()
{	
	TA_Stay			(00,00,	23,00,"WP_GUARD_ROOM_02");    
	TA_Stay			(23,00,	24,00,"WP_GUARD_ROOM_02");     
};	
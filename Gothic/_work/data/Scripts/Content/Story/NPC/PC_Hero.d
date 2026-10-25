
INSTANCE PC_Hero(NPC_DEFAULT)

{
	//-------- primary data --------		
	name 			= "ﬂ";
	Npctype			= NPCTYPE_MAIN;
	guild			= GIL_NONE;
	level			= 5;
	voice			= 15;
	id				= 0;
	
	//------------------------------
	exp				= 2000;
	exp_next		= 5000;
	lp				= 0;
	//------------------------------
	
	//--------- abilities --------
	attribute[ATR_STRENGTH] 	=	10;     
	attribute[ATR_DEXTERITY] 	=	10;     
	attribute[ATR_MANA_MAX] 	=	20;
	attribute[ATR_MANA] 		=	20;
	attribute[ATR_HITPOINTS_MAX]=	60;    
	attribute[ATR_HITPOINTS] 	=	60;    
	
	//-------- visuals --------
	// 						animations
	Mdl_SetVisual		(self,"HUMANS.MDS");
	//						Body-Mesh			Body-Tex	Skin-Color	Head-MMS    		Head-Tex	Teeth-Tex 	Armor-Tex
	Mdl_SetVisualBody (self,"hum_body_Naked0",	4,			1,			"Hum_Head_Pony",	9, 			0,			-1);
	
	Npc_SetTalentValue(self, NPC_TALENT_PICKLOCK, -1);
	Npc_SetTalentValue(self, NPC_TALENT_1H, 10);
	Npc_SetTalentValue(self, NPC_TALENT_2H, 10);
	CreateInvItem (self, ItKeLockpick);
	CreateInvItem (self, ItWrReefCoastMap);
};



// *********** NICHT L÷SCHEN - SONST STERBEN **************


INSTANCE XP_Map(C_Item)
{	
	name 					=	" ‡Ú‡";
	
	mainflag 				=	ITEM_KAT_DOCS;
	flags 					=	0;

	value 					=	1000;

	visual 					=	"ItWr_Map_01.3ds";
	material 				=	MAT_LEATHER;

	scemeName				=	"MAP";	
	on_state[0]				=	Use_XP_Map;
};

FUNC VOID Use_XP_Map()
{
	CreateInvItems(self,ItMiNugget,1000);
	hero.lp = hero.lp + 20;
		
	PrintScreen	("a·‡‚A¡¿¬", -1,40,"font_10_book.tga",10);
	PrintScreen	("a·‡‚A¡¿¬", -1,50,"font_15_book.tga",10);
	PrintScreen	("a·‡‚A¡¿¬", -1,60,"font_15_white.tga",10);
	PrintScreen	("a·‡‚A¡¿¬", -1,70,"font_default.tga",10);
	PrintScreen	("a·‡‚A¡¿¬", -1,80,"font_old_10_white.tga",10);
	PrintScreen	("a·‡‚A¡¿¬", -1,90,"font_old_20_white.tga",10);
};

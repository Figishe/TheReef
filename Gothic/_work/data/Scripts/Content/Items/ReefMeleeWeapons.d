/********************************************************************************
** TheReef melee weapons
**
** These instances are owned by TheReef. Their names live in ReefText.d, while
** their mechanical values can be balanced independently from vanilla scripts.
********************************************************************************/

const int CritChance_UP_S = 5;
const int CritChance_UP_M = 10;
const int CritChance_UP_L = 15;

func void Npc_AddTalentValue	(var C_NPC slf, var int talent,	var int bonus)
{
	var int curr; curr = Npc_GetTalentValue(slf, talent);
	var int new; new = curr + bonus;
	Npc_SetTalentValue(slf, talent, new);
};

func void Equip_LightOneHanded(var int bonus)
{
    Npc_SetTalentSkill(self, NPC_TALENT_1H, 1);
	Npc_AddTalentValue(self, NPC_TALENT_1H, bonus);
    Mdl_ApplyOverlayMds(self, "HUMANS_1HST1.MDS");
};

func void UnEquip_LightOneHanded(var int bonus)
{
    Npc_SetTalentSkill(self, NPC_TALENT_1H, 0);
	Npc_AddTalentValue(self, NPC_TALENT_1H, -bonus);
    Mdl_RemoveOverlayMDS(self, "HUMANS_1HST1.MDS");
};

func void Equip_LightOneHanded_BonusS() { Equip_LightOneHanded(CritChance_UP_S); };
func void Equip_LightOneHanded_BonusM() { Equip_LightOneHanded(CritChance_UP_M); };
func void Equip_LightOneHanded_BonusL() { Equip_LightOneHanded(CritChance_UP_L); };

func void UnEquip_LightOneHanded_BonusS() { UnEquip_LightOneHanded(CritChance_UP_S); };
func void UnEquip_LightOneHanded_BonusM() { UnEquip_LightOneHanded(CritChance_UP_M); };
func void UnEquip_LightOneHanded_BonusL() { UnEquip_LightOneHanded(CritChance_UP_L); };


INSTANCE ItMwRf_1H_Sword_Baron (C_Item)
{
	name 				=	ItMwRf_1H_Sword_Baron_NAME;

	mainflag 			=	ITEM_KAT_NF;
	flags 				=	ITEM_SWD;
	material 			=	MAT_METAL;

	value 				=	400;

	damageTotal			= 	60;
	damagetype 			= 	DAM_EDGE;
	range    			=  	100;

	cond_atr[2]   		= 	ATR_STRENGTH;
	cond_value[2]  		= 	20;


	visual 				=	"ItMw_1H_Sword_05.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;					COUNT[2]	= damageTotal;
	TEXT[3] 			= NAME_Str_needed;				COUNT[3]	= cond_value[2];
	TEXT[4] 			= NAME_OneHanded;
};

instance ItMwRf_1H_Axe_Rigger (C_Item) 
{	
	name 				=	ItMwRf_1H_Axe_Rigger_NAME;

	mainflag 			=	ITEM_KAT_NF;
	flags 				=	ITEM_AXE;	
	material 			=	MAT_WOOD;

	value 				=	6;
	
	damageTotal			=   20;
	damagetype			=	DAM_EDGE;
	range    			=  	100;		

	cond_atr[2]   		= 	ATR_STRENGTH;
	cond_value[2]  		= 	10;
	visual 				=	"ItMw_1H_Hatchet_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;					COUNT[2]	= damageTotal;
	TEXT[3] 			= NAME_Str_needed;				COUNT[3]	= cond_value[2];
	TEXT[4] 			= NAME_OneHanded;
	TEXT[5]				= NAME_Value;					COUNT[5]	= value;
};

instance ItMwRf_1H_Sword_Short_01 (C_Item)
{
	name				= ItMwRf_1H_Sword_Short_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 44;
	damageTotal			= 11;
	damagetype			= DAM_EDGE;
	range				= 100;

	cond_atr[1]			= ATR_DEXTERITY;
	cond_value[1]		= 12;
	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]		= 10;
	visual				= "ItMw_1H_Sword_Short_01.3DS";

	description			= name;
	TEXT[0]				= NAME_OneHandedLight;
	TEXT[1]				= NAME_Damage;		COUNT[1] = damageTotal;
	TEXT[2]				= NAME_Bonus_Crit;	COUNT[2] = CritChance_UP_S;
	TEXT[4]				= NAME_Dex_needed;	COUNT[4] = cond_value[1];
	TEXT[5]				= NAME_Str_needed;	COUNT[5] = cond_value[2];

	on_equip			= Equip_LightOneHanded_BonusS;
	on_unequip			= UnEquip_LightOneHanded_BonusS;
};

INSTANCE ItMwRf_1H_Sword_Short_04 (C_Item)
{
	name				= ItMwRf_1H_Sword_Short_04_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 120;
	damageTotal			= 14;
	damagetype			= DAM_EDGE;
	range				= 100;

	cond_atr[1]			= ATR_DEXTERITY;
	cond_value[1]		= 12;
	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]		= 12;
	visual				= "ItMw_1H_Sword_Short_04.3DS";

	description			= name;
	TEXT[0]				= NAME_OneHandedLight;
	TEXT[1]				= NAME_Damage;		COUNT[1] = damageTotal;
	TEXT[2]				= NAME_Bonus_Crit;	COUNT[2] = CritChance_UP_S;
	TEXT[4]				= NAME_Dex_needed;	COUNT[4] = cond_value[1];
	TEXT[5]				= NAME_Str_needed;	COUNT[5] = cond_value[2];

	on_equip			= Equip_LightOneHanded_BonusS;
	on_unequip			= UnEquip_LightOneHanded_BonusS;
};

instance ItMwRf_1H_Sword_Short_03 (C_Item)
{
	name				= ItMwRf_1H_Sword_Short_03_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 88;
	damageTotal			= 23;
	damagetype			= DAM_EDGE;
	range				= 100;

	cond_atr[1]			= ATR_DEXTERITY;
	cond_value[1]		= 21;
	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]		= 18;
	visual				= "ItMw_1H_Sword_Short_03.3DS";

	description			= name;
	TEXT[0]				= NAME_OneHandedLight;
	TEXT[1]				= NAME_Damage;		COUNT[1] = damageTotal;
	TEXT[2]				= NAME_Bonus_Crit;	COUNT[2] = CritChance_UP_M;
	TEXT[4]				= NAME_Dex_needed;	COUNT[4] = cond_value[1];
	TEXT[5]				= NAME_Str_needed;	COUNT[5] = cond_value[2];

	on_equip			= Equip_LightOneHanded_BonusM;
	on_unequip			= UnEquip_LightOneHanded_BonusM;
};

instance ItMwRf_1H_Sword_Short_05 (C_Item)
{
	name				= ItMwRf_1H_Sword_Short_05_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 160;
	damageTotal			= 30;
	damagetype			= DAM_EDGE;
	range				= 100;

	cond_atr[1]			= ATR_DEXTERITY;
	cond_value[1]		= 26;
	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]		= 23;
	visual				= "ItMw_1H_Sword_Short_05.3DS";

	description			= name;
	TEXT[0]				= NAME_OneHandedLight;
	TEXT[1]				= NAME_Damage;		COUNT[1] = damageTotal;
	TEXT[2]				= NAME_Bonus_Crit;	COUNT[2] = CritChance_UP_M;
	TEXT[4]				= NAME_Dex_needed;	COUNT[4] = cond_value[1];
	TEXT[5]				= NAME_Str_needed;	COUNT[5] = cond_value[2];

	on_equip			= Equip_LightOneHanded_BonusM;
	on_unequip			= UnEquip_LightOneHanded_BonusM;
};

INSTANCE ItMwRf_2H_Staff_03 (C_Item)
{
	name				= ItMwRf_2H_Staff_03_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_2HD_AXE;
	material			= MAT_WOOD;

	value				= 90;
	damageTotal			= 32;
	damagetype			= DAM_BLUNT;
	range				= 160;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 16;
	visual				= "ItMw_2H_Staff_03.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_TwoHanded;
};

INSTANCE ItMwRf_1H_Mace_01 (C_Item)
{
	name				= ItMwRf_1H_Mace_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_AXE;
	material			= MAT_WOOD;

	value				= 50;
	damageTotal			= 28;
	damagetype			= DAM_BLUNT;
	range				= 100;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 19;
	visual				= "ItMw_1H_Mace_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
};

INSTANCE ItMwRf_1H_Mace_02 (C_Item)
{
	name				= ItMwRf_1H_Mace_02_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_AXE;
	material			= MAT_WOOD;

	value				= 65;
	damageTotal			= 30;
	damagetype			= DAM_BLUNT;
	range				= 100;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 21;
	visual				= "ItMw_1H_Mace_02.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
};

instance ItMwRf_1H_Sword_Old_01 (C_Item)
{	
	name 				=	ItMwRf_1H_Sword_Old_01_NAME;

	mainflag 			=	ITEM_KAT_NF;
	flags 				=	ITEM_SWD;	
	material 			=	MAT_METAL;

	value 				=	10;

	damageTotal			= 	16;
	damagetype 			=	DAM_EDGE;
	range    			=  	100;		

	cond_atr[2]   		= 	ATR_STRENGTH;
	cond_value[2]  		= 	12;
	visual 				=	"ItMw_1H_Sword_Old_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;					COUNT[2]	= damageTotal;
	TEXT[3] 			= NAME_Str_needed;				COUNT[3]	= cond_value[2];
	TEXT[4] 			= NAME_OneHanded;
	TEXT[5]				= NAME_Value;					COUNT[5]	= value;
};

INSTANCE ItMwRf_1H_Sword_01 (C_Item)
{
	name				= ItMwRf_1H_Sword_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= Value_1H_Sword_01;
	damageTotal			= 25;
	damagetype			= DAM_EDGE;
	range				= 100;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 16;
	visual				= "ItMw_1H_Sword_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
};

INSTANCE ItMwRf_1H_Sword_Long_01 (C_Item)
{
	name				= ItMwRf_1H_Sword_Long_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 640;
	damageTotal			= 33;
	damagetype			= DAM_EDGE;
	range				= 120;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 20;
	visual				= "ItMw_1H_Sword_Long_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
};

INSTANCE ItMwRf_1H_Sword_Long_02 (C_Item)
{
	name				= ItMwRf_1H_Sword_Long_02_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 720;
	damageTotal			= 37;
	damagetype			= DAM_EDGE;
	range				= 120;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]		= 28;
	visual				= "ItMw_1H_Sword_Long_02.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
};

INSTANCE ItMwRf_2H_Sword_Old_01 (C_Item)
{
	name				= ItMwRf_2H_Sword_Old_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_2HD_SWD;
	material			= MAT_METAL;

	value				= 1480;
	damageTotal			= 45;
	damagetype			= DAM_EDGE;
	range				= 150;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 22;
	visual				= "ItMw_2H_Sword_Old_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_TwoHanded;
};

INSTANCE ItMwRf_1H_Warhammer_03 (C_Item)
{
	name				= ItMwRf_1H_Warhammer_03_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_AXE;
	material			= MAT_WOOD;

	value				= 1080;
	damageTotal			= 52;
	damagetype			= DAM_BLUNT;
	range				= 100;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 25;
	visual				= "ItMw_1H_Warhammer_03.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
};

INSTANCE ItMwRf_1H_Axe_03 (C_Item)
{
	name				= ItMwRf_1H_Axe_03_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_AXE;
	material			= MAT_WOOD;

	value				= 1160;
	damageTotal			= 55;
	damagetype			= DAM_EDGE;
	range				= 120;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]		= 34;
	visual				= "ItMw_1H_Axe_03.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
};

INSTANCE ItMwRf_1H_Sword_Bastard_02 (C_Item)
{
	name				= ItMwRf_1H_Sword_Bastard_02_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 1660;
	damageTotal			= 55;
	damagetype			= DAM_EDGE;
	range				= 130;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 31;
	visual				= "ItMw_1H_Sword_Bastard_02.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
};

INSTANCE ItMwRf_2H_Axe_Old_01 (C_Item)
{
	name				= ItMwRf_2H_Axe_Old_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_2HD_AXE;
	material			= MAT_WOOD;

	value				= 1800;
	damageTotal			= 55;
	damagetype			= DAM_EDGE;
	range				= 150;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]		= 32;
	visual				= "ItMw_2H_Axe_Old_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_TwoHanded;
};

INSTANCE ItMwRf_2H_Sword_Light_02 (C_Item)
{
	name				= ItMwRf_2H_Sword_Light_02_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_2HD_SWD;
	material			= MAT_METAL;

	value				= 1950;
	damageTotal			= 65;
	damagetype			= DAM_EDGE;
	range				= 150;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 29;
	visual				= "ItMw_2H_Sword_Light_02.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_TwoHanded;
};

INSTANCE ItMwRf_2H_Axe_Light_01 (C_Item)
{
	name				= ItMwRf_2H_Axe_Light_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_2HD_AXE;
	material			= MAT_WOOD;

	value				= 2400;
	damageTotal			= 55;
	damagetype			= DAM_EDGE;
	range				= 150;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 33;
	visual				= "ItMw_2H_Axe_light_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_TwoHanded;
};

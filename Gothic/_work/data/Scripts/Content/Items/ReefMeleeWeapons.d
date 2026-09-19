/********************************************************************************
** TheReef melee weapons
**
** These instances are owned by TheReef. Their names live in ReefText.d, while
** their mechanical values can be balanced independently from vanilla scripts.
********************************************************************************/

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
	TEXT[5]				= NAME_Value;					COUNT[5]	= value;
};

INSTANCE ItMwRf_1H_Sword_Short_01 (C_Item)
{
	name				= ItMwRf_1H_Sword_Short_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 44;
	damageTotal			= 15;
	damagetype			= DAM_EDGE;
	range				= 100;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 10;
	visual				= "ItMw_1H_Sword_Short_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

INSTANCE ItMwRf_1H_Sword_Short_04 (C_Item)
{
	name				= ItMwRf_1H_Sword_Short_04_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 120;
	damageTotal			= 18;
	damagetype			= DAM_EDGE;
	range				= 100;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 12;
	visual				= "ItMw_1H_Sword_Short_04.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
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
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

INSTANCE ItMwRf_1H_Mace_01 (C_Item)
{
	name				= ItMwRf_1H_Mace_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_AXE;
	material			= MAT_WOOD;

	value				= 55;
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
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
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
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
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
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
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
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

INSTANCE ItMwRf_1H_Sword_Long_02 (C_Item)
{
	name				= ItMwRf_1H_Sword_Long_02_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_SWD;
	material			= MAT_METAL;

	value				= 720;
	damageTotal			= 42;
	damagetype			= DAM_EDGE;
	range				= 120;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 22;
	visual				= "ItMw_1H_Sword_Long_02.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

INSTANCE ItMwRf_2H_Sword_Old_01 (C_Item)
{
	name				= ItMwRf_2H_Sword_Old_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_2HD_SWD;
	material			= MAT_METAL;

	value				= 1480;
	damageTotal			= 50;
	damagetype			= DAM_EDGE;
	range				= 150;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 22;
	visual				= "ItMw_2H_Sword_Old_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_TwoHanded;
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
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
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

INSTANCE ItMwRf_1H_Axe_03 (C_Item)
{
	name				= ItMwRf_1H_Axe_03_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_AXE;
	material			= MAT_WOOD;

	value				= 1160;
	damageTotal			= 50;
	damagetype			= DAM_EDGE;
	range				= 100;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 27;
	visual				= "ItMw_1H_Axe_03.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_OneHanded;
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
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
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

INSTANCE ItMwRf_2H_Axe_Old_01 (C_Item)
{
	name				= ItMwRf_2H_Axe_Old_01_NAME;

	mainflag			= ITEM_KAT_NF;
	flags				= ITEM_2HD_AXE;
	material			= MAT_WOOD;

	value				= 1800;
	damageTotal			= 49;
	damagetype			= DAM_EDGE;
	range				= 150;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 25;
	visual				= "ItMw_2H_Axe_Old_01.3DS";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Str_needed;	COUNT[3] = cond_value[2];
	TEXT[4]				= NAME_TwoHanded;
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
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
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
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
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

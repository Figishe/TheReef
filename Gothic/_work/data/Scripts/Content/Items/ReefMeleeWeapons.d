/********************************************************************************
** TheReef melee weapons
**
** These instances are owned by TheReef. Their names live in ReefText.d, while
** their mechanical values can be balanced independently from vanilla scripts.
********************************************************************************/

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
	damageTotal			= 22;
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
	damageTotal			= 35;
	damagetype			= DAM_BLUNT;
	range				= 100;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 21;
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
	damageTotal			= 28;
	damagetype			= DAM_BLUNT;
	range				= 100;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 15;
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
	damageTotal			= 32;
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
	damageTotal			= 40;
	damagetype			= DAM_EDGE;
	range				= 120;

	cond_atr[2]			= ATR_STRENGTH;
	cond_value[2]			= 19;
	visual				= "ItMw_1H_Sword_Long_01.3DS";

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
	damageTotal			= 61;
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

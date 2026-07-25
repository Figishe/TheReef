/********************************************************************************
** TheReef ranged weapons
**
** These instances are owned by TheReef. Their names live in ReefText.d, while
** their mechanical values can be balanced independently from vanilla scripts.
********************************************************************************/

INSTANCE ItRwRf_Bow_Small_02 (C_Item)
{
	name				= ItRwRf_Bow_Small_02_NAME;

	mainflag			= ITEM_KAT_FF;
	flags				= ITEM_BOW;
	material			= MAT_WOOD;

	value				= 80;
	damageTotal			= 24;
	damagetype			= DAM_POINT;
	munition			= ItAmArrow;
	cond_atr[2]			= ATR_DEXTERITY;
	cond_value[2]			= 15;
	visual				= "ItRw_Bow_Small_02.mms";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Dex_needed;	COUNT[3] = cond_value[2];
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

INSTANCE ItRwRf_Bow_Small_05 (C_Item)
{
	name				= ItRwRf_Bow_Small_05_NAME;

	mainflag			= ITEM_KAT_FF;
	flags				= ITEM_BOW;
	material			= MAT_WOOD;

	value				= 200;
	damageTotal			= 36;
	damagetype			= DAM_POINT;
	munition			= ItAmArrow;
	cond_atr[2]			= ATR_DEXTERITY;
	cond_value[2]			= 18;
	visual				= "ItRw_Bow_Small_05.mms";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Dex_needed;	COUNT[3] = cond_value[2];
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

INSTANCE ItRwRf_Bow_Long_02 (C_Item)
{
	name				= ItRwRf_Bow_Long_02_NAME;

	mainflag			= ITEM_KAT_FF;
	flags				= ITEM_BOW;
	material			= MAT_WOOD;

	value				= 280;
	damageTotal			= 44;
	damagetype			= DAM_POINT;
	munition			= ItAmArrow;
	cond_atr[2]			= ATR_DEXTERITY;
	cond_value[2]			= 22;
	visual				= "ItRw_Bow_Long_02.mms";

	description			= name;
	TEXT[2]				= NAME_Damage;		COUNT[2] = damageTotal;
	TEXT[3]				= NAME_Dex_needed;	COUNT[3] = cond_value[2];
	TEXT[5]				= NAME_Value;		COUNT[5] = value;
};

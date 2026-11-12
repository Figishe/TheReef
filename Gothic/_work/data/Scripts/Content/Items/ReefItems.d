const int   Strength_UP_S = 1;
const int   Strength_UP_M = 2;
const int   Strength_UP_L = 5;

const int   Dexterity_UP_S = 1;
const int   Dexterity_UP_M = 2;
const int   Dexterity_UP_L = 5;

const int   Mana_UP_S = 2;
const int   Mana_UP_M = 3;
const int   Mana_UP_L = 7;

const int   Protection_UP_S = 1;
const int   Protection_UP_M = 2;
const int   Protection_UP_L = 3;

/******************************************************************************************/
instance ItKeGuard(C_Item)
{
	name 				=	"";

	mainflag 			=	ITEM_KAT_NONE;
	flags 				=	0;

	value 				=	0;

	visual 				=	"ItKe_Key_04.3ds";
	material 			=	MAT_METAL;

	description			= name;
};

instance RF_ARMOR_BARN(C_Item)
{
	name 					=	RF_ARMOR_BARN_NAME;

	mainflag 				=	ITEM_KAT_ARMOR;
	flags 					=	0;

	protection [PROT_EDGE]	=	15;
	protection [PROT_BLUNT] = 	15;
	protection [PROT_POINT] = 	0;
	protection [PROT_FIRE] 	= 	5;
	protection [PROT_MAGIC] = 	0;

	value 					=	500;

	wear 					=	WEAR_TORSO;

	visual 					=	"sfbl.3ds";
	visual_change 			=	"Hum_SFBL_ARMOR.asc";
	visual_skin 			=	0;
	material 				=	MAT_LEATHER;

	description				=	name;
	TEXT[0]				=	RF_ARMOR_BARN_DESC;
	TEXT[1]					=	NAME_Prot_Edge;			COUNT[1]	= protection	[PROT_EDGE];
	TEXT[2]					=	NAME_Prot_Point;		COUNT[2]	= protection	[PROT_POINT];
	TEXT[3] 				=	NAME_Prot_Fire;			COUNT[3]	= protection	[PROT_FIRE];
	TEXT[4]					=	NAME_Prot_Magic;		COUNT[4]	= protection	[PROT_MAGIC];
	TEXT[5]					=	NAME_Value;				COUNT[5]	= value;
};

instance RF_ARMOR_GROTTO(C_Item)
{
	name 					=	RF_ARMOR_GROTTO_NAME;

	mainflag 				=	ITEM_KAT_ARMOR;
	flags 					=	0;

	protection [PROT_EDGE]	=	25;
	protection [PROT_BLUNT] = 	25;
	protection [PROT_POINT] = 	5;
	protection [PROT_FIRE] 	= 	15;
	protection [PROT_MAGIC] = 	0;

	value 					=	3000;

	wear 					=	WEAR_TORSO;

	visual 					=	"sttm.3ds";
	visual_change 			=	"Hum_STTM_ARMOR.asc";
	visual_skin 			=	0;
	material 				=	MAT_LEATHER;

	description				=	name;
	TEXT[0]				=	RF_ARMOR_GROTTO_DESC;
	TEXT[1]					=	NAME_Prot_Edge;			COUNT[1]	= protection	[PROT_EDGE];
	TEXT[2]					=	NAME_Prot_Point;		COUNT[2]	= protection	[PROT_POINT];
	TEXT[3] 				=	NAME_Prot_Fire;			COUNT[3]	= protection	[PROT_FIRE];
	TEXT[4]					=	NAME_Prot_Magic;		COUNT[4]	= protection	[PROT_MAGIC];
	TEXT[5]					=	NAME_Value;				COUNT[5]	= value;
};

instance RF_ARMOR_CAMP(C_Item)
{
	name 					=	RF_ARMOR_CAMP_NAME;

	mainflag 				=	ITEM_KAT_ARMOR;
	flags 					=	0;

	protection [PROT_EDGE]	=	25;
	protection [PROT_BLUNT] = 	25;
	protection [PROT_POINT] = 	5;
	protection [PROT_FIRE] 	= 	15;
	protection [PROT_MAGIC] = 	0;

	value 					=	3000;

	wear 					=	WEAR_TORSO;

	visual 					=	"sttm.3ds";
	visual_change 			=	"Hum_STTM_ARMOR.asc";
	visual_skin 			=	0;
	material 				=	MAT_LEATHER;

	description				=	name;
	TEXT[0]				=	RF_ARMOR_CAMP_DESC;
	TEXT[1]					=	NAME_Prot_Edge;			COUNT[1]	= protection	[PROT_EDGE];
	TEXT[2]					=	NAME_Prot_Point;		COUNT[2]	= protection	[PROT_POINT];
	TEXT[3] 				=	NAME_Prot_Fire;			COUNT[3]	= protection	[PROT_FIRE];
	TEXT[4]					=	NAME_Prot_Magic;		COUNT[4]	= protection	[PROT_MAGIC];
	TEXT[5]					=	NAME_Value;				COUNT[5]	= value;
};

instance REEF_ARMOR_BARON(C_Item)
{
	name 					=	REEF_ARMOR_BARON_NAME;

	mainflag 				=	ITEM_KAT_ARMOR;
	flags 					=	0;

	protection [PROT_EDGE]	=	65;
	protection [PROT_BLUNT] = 	65;
	protection [PROT_POINT] = 	8;
	protection [PROT_FIRE] 	= 	40;
	protection [PROT_MAGIC] = 	3;

	value 					=	1950;

	wear 					=	WEAR_TORSO;
    ownerGuild 				= 	GIL_EBR;

	visual 					=	"ebrh2.3ds";
	visual_change 			=	"Hum_EBRS_ARMOR2.asc";
	visual_skin 			=	0;
	material 				=	MAT_METAL;

	description				=	name;
	//TEXT[0]				=	"";
	TEXT[1]					=	NAME_Prot_Edge;			COUNT[1]	= protection	[PROT_EDGE];
	TEXT[2]					=	NAME_Prot_Point;		COUNT[2]	= protection	[PROT_POINT];
	TEXT[3] 				=	NAME_Prot_Fire;			COUNT[3]	= protection	[PROT_FIRE];
	TEXT[4]					=	NAME_Prot_Magic;		COUNT[4]	= protection	[PROT_MAGIC];
	TEXT[5]					=	NAME_Value;				COUNT[5]	= value;
};

instance RF_ARMOR_RIGGER_WITH_ROPES(C_Item)
{
	name 					= RF_ARMOR_RIGGER_NAME;

	mainflag 				= ITEM_KAT_ARMOR;
	flags 					= ITEM_MISSION;

	protection [PROT_EDGE]	= 32;
	protection [PROT_BLUNT]	= 18;
	protection [PROT_POINT]	= 5;
	protection [PROT_FIRE]	= 5;
	protection [PROT_MAGIC]	= 0;

	value 					= 0;
	wear 					= WEAR_TORSO;

	visual 					= "orgl.3ds";
	visual_change 			= "Hum_RIGGER_CLOTH_W_ROPES.asc";
	visual_skin 			= 0;
	material 				= MAT_LEATHER;

	description				= name;
};

instance RF_ARMOR_RIGGER_NO_ROPES(C_Item)
{
	name 					= RF_ARMOR_RIGGER_NAME;

	mainflag 				= ITEM_KAT_ARMOR;
	flags 					= ITEM_MISSION;

	protection [PROT_EDGE]	= 32;
	protection [PROT_BLUNT]	= 18;
	protection [PROT_POINT]	= 5;
	protection [PROT_FIRE]	= 5;
	protection [PROT_MAGIC]	= 0;

	value 					= 0;
	wear 					= WEAR_TORSO;

	visual 					= "orgl.3ds";
	visual_change 			= "Hum_RIGGER_CLOTH_NO_ROPES.asc";
	visual_skin 			= 0;
	material 				= MAT_LEATHER;

	description				= name;
};

instance RF_ARMOR_HERMIT(C_Item)
{
	name					= RF_ARMOR_HERMIT_NAME;

	mainflag 				=	ITEM_KAT_ARMOR;
	flags 					=	0;

	protection [PROT_EDGE]	=	30;
	protection [PROT_BLUNT] = 	30;
	protection [PROT_POINT] = 	0;
	protection [PROT_FIRE] 	= 	15;
	protection [PROT_MAGIC] = 	0;
	wear 					=	WEAR_TORSO;

	value 					=	750;


	visual 					=	"novm.3ds";
	visual_change 			=	"Hum_NOVM_ARMOR.asc";
	visual_skin				= 	1;
	material 				=	MAT_LEATHER;

	description				=	name;
	//TEXT[0]				=	"";
	TEXT[1]					=	NAME_Prot_Edge;			COUNT[1]	= protection	[PROT_EDGE];
	TEXT[2]					=	NAME_Prot_Point;		COUNT[2]	= protection	[PROT_POINT];
	TEXT[3] 				=	NAME_Prot_Fire;			COUNT[3]	= protection	[PROT_FIRE];
	TEXT[4]					=	NAME_Prot_Magic;		COUNT[4]	= protection	[PROT_MAGIC];
	TEXT[5]					=	NAME_Value;				COUNT[5]	= value;
};

instance ItFoMoleratMeatRaw (C_Item)
{	
	name 				=	ItFoMoleratMeatRaw_NAME; 

	mainflag 			=	ITEM_KAT_FOOD;
	flags 				=	ITEM_MULTI | ITEM_MISSION;

	value 				=	Value_FleischRoh;

	visual 				=	"ItFo_RawMutton_01.3ds";
	scemeName			=	"MEAT";
	on_state[0]			=	UseMoleratMeatRaw;

	description			= name;
	TEXT[1]				= ItFoMoleratMeatRaw_DESC;
	TEXT[3]				= NAME_Bonus_Str;				COUNT[3]	= Strength_UP_S;
	TEXT[4]				= NAME_Bonus_HP;				COUNT[4]	= HP_FleischRoh;
};

func void UseMoleratMeatRaw()
{
	B_RaiseAttribute(ATR_STRENGTH, Strength_UP_S);
	Npc_ChangeAttribute	(self,	ATR_HITPOINTS,	HP_FleischRoh);
};

instance ItFoShadowbeastMeatRaw (C_Item)
{	
	name 				=	ItFoShadowbeastMeatRaw_NAME;

	mainflag 			=	ITEM_KAT_FOOD;
	flags 				=	ITEM_MULTI | ITEM_MISSION;

	value 				=	Value_FleischRoh;

	visual 				=	"ItFo_RawMutton_01.3ds";
	scemeName			=	"MEAT";
	on_state[0]			=	UseShadowbeastMeatRaw;

	description			= name;
	TEXT[1]				= ItFoShadowbeastMeatRaw_DESC;
	TEXT[3]				= NAME_Bonus_Str;				COUNT[3]	= Strength_UP_S;
	TEXT[4]				= NAME_Bonus_HP;				COUNT[4]	= HP_FleischRoh;
};

func void UseShadowbeastMeatRaw()
{
	B_RaiseAttribute(ATR_STRENGTH, Strength_UP_S);
	Npc_ChangeAttribute	(self,	ATR_HITPOINTS,	HP_FleischRoh);
};

instance ItFoMoleratMeatRoasted (C_Item)
{	
	name 				=	ItFoMoleratMeatRoasted_NAME; 

	mainflag 			=	ITEM_KAT_FOOD;
	flags 				=	ITEM_MULTI;	

	value 				=	Value_FleischRoh;

	visual 				=	"ItFo_CookedMutton_01.3ds";
	scemeName			=	"MEAT";
	on_state[0]			=	UseMoleratMeatRoasted;

	description			= name;
	TEXT[1]				= ItFoMoleratMeatRoasted_DESC;
	TEXT[3]				= NAME_Bonus_Str;				COUNT[3]	= Strength_UP_M;
	TEXT[4]				= NAME_Bonus_HP;				COUNT[4]	= HP_FleischRoh;
};

func void UseMoleratMeatRoasted()
{
	B_RaiseAttribute(ATR_STRENGTH, Strength_UP_M);
	Npc_ChangeAttribute	(self,	ATR_HITPOINTS,	HP_FleischRoh);
};

instance ItFoShadowbeastMeatRoasted (C_Item)
{	
	name 				=	ItFoShadowbeastMeatRoasted_NAME;

	mainflag 			=	ITEM_KAT_FOOD;
	flags 				=	ITEM_MULTI;	

	value 				=	Value_FleischRoh;

	visual 				=	"ItFo_CookedMutton_01.3ds";
	scemeName			=	"MEAT";
	on_state[0]			=	UseShadowbeastMeatRoasted;

	description			= name;
	TEXT[1]				= ItFoShadowbeastMeatRoasted_DESC;
	TEXT[3]				= NAME_Bonus_Str;				COUNT[3]	= Strength_UP_M;
	TEXT[4]				= NAME_Bonus_HP;				COUNT[4]	= HP_FleischRoh;
};

func void UseShadowbeastMeatRoasted()
{
	B_RaiseAttribute(ATR_STRENGTH, Strength_UP_M);
	Npc_ChangeAttribute	(self,	ATR_HITPOINTS,	HP_FleischRoh);
};

instance ItWrPirateDiary (C_Item)
{	
	name 				=	ItWrPirateDiary_NAME;

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	0;

	value 				=	100;

	visual 				=	"ItWr_Book_02_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			= name;
	TEXT[0]				= ItWrPirateDiary_TEXT0;
	TEXT[1]				= ItWrPirateDiary_TEXT1;

	on_state[0]			=	UsePirateDiary;
	
};

func void UsePirateDiary()
{   
	var int nDocID;
	
	nDocID = 	Doc_Create		()			  ;				// DocManager 
				Doc_SetPages		( nDocID,  2 );                         //wieviel Pages

				Doc_SetPage 	( nDocID,  0, "Book_Brown_L.tga" ,	0 		); 
				Doc_SetPage 	( nDocID,  1, "Book_Brown_R.tga" ,	0		);
				
				// --- 1.Seite (Левая страница) ---
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 	// -1 -> all pages 
				Doc_SetMargins	( nDocID,  0,  275, 20, 30, 20, 1);  //  0 -> margins are in pixels
				Doc_PrintLine		( nDocID,  0,ItWrPirateDiary_HEADER1);
				Doc_SetFont 		( nDocID, -1, "font_10_book.tga");
				Doc_PrintLines	( nDocID,  0,ItWrPirateDiary_BODY1_1);
				Doc_PrintLines	( nDocID,  0,ItWrPirateDiary_BODY1_2);
				Doc_PrintLine		( nDocID,  0,"");
				
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 
				Doc_SetMargins	( nDocID,  0,  275, 20, 30, 20, 1);  
				Doc_PrintLine		( nDocID,  0,ItWrPirateDiary_HEADER2);
				Doc_SetFont 		( nDocID, -1, "font_10_book.tga");
				Doc_PrintLines	( nDocID,  0,ItWrPirateDiary_BODY2_1);
				Doc_PrintLines	( nDocID,  0,ItWrPirateDiary_BODY2_2);

				// --- 2.Seite (Правая страница) ---
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 	
				Doc_SetMargins	( nDocID, -1, 30, 20, 275, 20, 1); 
				Doc_PrintLine		( nDocID,  1,ItWrPirateDiary_HEADER3);
				Doc_SetFont 		( nDocID, -1, "font_10_book.tga");
				Doc_PrintLines	( nDocID,  1,ItWrPirateDiary_BODY3_1);
				Doc_PrintLine		( nDocID,  1,"");
				
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 	
				Doc_SetMargins	( nDocID, -1, 30, 20, 275, 20, 1);   
				Doc_PrintLine		( nDocID,  1,"");
				Doc_SetFont 		( nDocID, -1, "font_10_book.tga");
				Doc_PrintLines	( nDocID,  1,ItWrPirateDiary_BODY3_2);
				Doc_PrintLines	( nDocID,  1,ItWrPirateDiary_BODY3_3);
				
				Doc_Show		( nDocID );
};

// ************************************************************
//                      Headache herbs
// ************************************************************

instance ItPl_HeadacheHerb(C_Item)
{
	name 				= 	ItPl_HeadacheHerb_NAME;

	mainflag 			= 	ITEM_KAT_NONE;
	flags 				= 	ITEM_MULTI|ITEM_MISSION;

	value 				= 	Value_Heilkrauter3;

	visual 				= 	"ItFo_Plants_Herb_03.3ds";
	material 			= 	MAT_WOOD;

	description			= 	name;
	TEXT[5]				= 	NAME_Value;					COUNT[5]	= Value_Heilkrauter3;
};


instance ItWrMagicFoliant(C_Item)
{
	name 				= ItWrMagicFoliant_NAME;

	mainflag 			= ITEM_KAT_DOCS;
	flags 				= 0;

	value 				= 300;

	visual 				= "ItWr_Book_02_03.3ds";
	material 			= MAT_LEATHER;

	scemeName			= "MAP";
	description			= ItWrMagicFoliant_NAME;

	on_state[0]			= UseMagicFoliant;
};

func void UseMagicFoliant()
{
	var int nDocID;

	nDocID = Doc_Create();

	Doc_SetPages(nDocID, 2);

	Doc_SetPage(nDocID, 0, "Book_Mage_L.tga", 0);
	Doc_SetPage(nDocID, 1, "Book_Mage_R.tga", 0);

	Doc_SetFont(nDocID, -1, "font_10_book.TGA");

	Doc_SetMargins(nDocID, 0, 275, 20, 30, 20, 1);

	Doc_PrintLine(nDocID, 0, "");
	Doc_PrintLine(nDocID, 0, "");
	Doc_PrintLine(nDocID, 0, "      ~   *   ~");
	Doc_PrintLine(nDocID, 0, "");
	Doc_PrintLine(nDocID, 0, "  XVL  MRAH  THUL");
	Doc_PrintLine(nDocID, 0, "  ORN  SETH  KRA");
	Doc_PrintLine(nDocID, 0, "");
	Doc_PrintLine(nDocID, 0, "  II  VI  IX  II");
	Doc_PrintLine(nDocID, 0, "");
	Doc_PrintLine(nDocID, 0, "  AKH  MOR  ZHUL");
	Doc_PrintLine(nDocID, 0, "  NAR  ETH  VOSS");
	Doc_PrintLine(nDocID, 0, "");
	Doc_PrintLine(nDocID, 0, "      *   ~   *");

	Doc_SetMargins(nDocID, -1, 30, 20, 275, 20, 1);

	Doc_PrintLine(nDocID, 1, "");
	Doc_PrintLine(nDocID, 1, "");
	Doc_PrintLine(nDocID, 1, "        O");
	Doc_PrintLine(nDocID, 1, "       /|\\");
	Doc_PrintLine(nDocID, 1, "      / | \\");
	Doc_PrintLine(nDocID, 1, "     *--+--*");
	Doc_PrintLine(nDocID, 1, "      \\ | /");
	Doc_PrintLine(nDocID, 1, "       \\|/");
	Doc_PrintLine(nDocID, 1, "        O");
	Doc_PrintLine(nDocID, 1, "");
	Doc_PrintLine(nDocID, 1, "  UZ  RA  EL");
	Doc_PrintLine(nDocID, 1, "  BEL  MOR  AKH");
	Doc_PrintLine(nDocID, 1, "");
	Doc_PrintLine(nDocID, 1, "  III  I  VIII  V");

	Doc_Show(nDocID);
};


instance Signet_Ring(C_Item)
{	
	name 					=	Signet_Ring_NAME;

	mainflag 				=	ITEM_KAT_MAGIC;
	flags 					=	ITEM_RING || ITEM_MISSION ;	

	value 					=	50;
	
	visual 					=	"ItMi_Ring_01.3ds";
	
	visual_skin 			=	0;
	material 				=	MAT_METAL;
	on_equip				=	Equip_Signet_Ring;
	on_unequip				=	UnEquip_Signet_Ring;
	description		= "";
	TEXT[0]			= Signet_Ring_TEXT0;
	TEXT[1]			= Signet_Ring_TEXT1;

	TEXT[3]			= NAME_Bonus_Str;
	COUNT[3]		= 3;

};

func void Equip_Signet_Ring()
{
	SignetRingEquipped = true;
	Npc_ChangeAttribute(self,ATR_STRENGTH,3 );
};


func void UnEquip_Signet_Ring()
{
	SignetRingEquipped = false;
	Npc_ChangeAttribute(self,ATR_STRENGTH,-3 );
};

instance Necklace(C_ITEM)
{
	name 			=	Necklace_NAME;

	mainflag 		=	ITEM_KAT_MAGIC;
	flags 			=	ITEM_AMULET;

	value 			=	600;

	visual 			=	"ItMi_Amulet_01.3ds";

	visual_skin 	=	0;
	material 		=	MAT_METAL;
	on_equip		=	Equip_Necklace;
	on_unequip		=	UnEquip_Necklace;

	TEXT[0]			= Necklace_TEXT0;
	TEXT[1]			= Necklace_TEXT1;
	
	TEXT[3]			= NAME_Prot_Magic;
	COUNT[3]		= 8;

};

func void Equip_Necklace()
{
	self.protection [PROT_MAGIC] += 8;
	NecklaceEquipped = true;
};

func void UnEquip_Necklace()
{
	self.protection [PROT_MAGIC] -= 8;
	NecklaceEquipped = false;
};


// ************************************************************
//                      Reef written evidence
// ************************************************************

instance ItWrReefSecrecyOrder(C_Item)
{
	name 				=	ItWrReefSecrecyOrder_NAME;

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	ItWrReefSecrecyOrder_TEXT0;

	on_state[0]			=	UseReefSecrecyOrder;
};

func void UseReefSecrecyOrder()
{
	var int nDocID;

	Read_SecrecyOrder = TRUE;

	nDocID = Doc_Create();

	Doc_SetPages(nDocID, 1);
	Doc_SetPage(nDocID, 0, "LETTERS.TGA", 0);
	Doc_SetFont(nDocID, -1, "font_15_book.tga");
	Doc_SetMargins(nDocID, 0, 50, 250, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, ItWrReefSecrecyOrder_HEADER);
	Doc_PrintLine(nDocID, 0, "");
	Doc_PrintLines(nDocID, 0, ItWrReefSecrecyOrder_BODY);

	Doc_Show(nDocID);
};

instance ItWrReefNavigatorWeatherLog(C_Item)
{
	name 				=	ItWrReefNavigatorWeatherLog_NAME;

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	ItWrReefNavigatorWeatherLog_TEXT0;

	on_state[0]			=	UseReefNavigatorWeatherLog;
};

func void UseReefNavigatorWeatherLog()
{
	var int nDocID;

	Read_NavigatorWeatherLog = TRUE;

	nDocID = Doc_Create();

	Doc_SetPages(nDocID, 1);
	Doc_SetPage(nDocID, 0, "LETTERS.TGA", 0);
	Doc_SetFont(nDocID, -1, "font_15_book.tga");
	Doc_SetMargins(nDocID, 0, 50, 250, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, ItWrReefNavigatorWeatherLog_BODY);

	Doc_Show(nDocID);
};

instance ItWrReefSailorLetter(C_Item)
{
	name 				=	ItWrReefSailorLetter_NAME;

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	ItWrReefSailorLetter_TEXT0;

	on_state[0]			=	UseReefSailorLetter;
};

func void UseReefSailorLetter()
{
	var int nDocID;

	Read_SailorLetter = TRUE;

	nDocID = Doc_Create();

	Doc_SetPages(nDocID, 1);
	Doc_SetPage(nDocID, 0, "LETTERS.TGA", 0);
	Doc_SetFont(nDocID, -1, "font_15_book.tga");
	Doc_SetMargins(nDocID, 0, 50, 250, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, ItWrReefSailorLetter_BODY);

	Doc_Show(nDocID);
};

instance ItWrReefWinchFaultReport(C_Item)
{
	name 				=	ItWrReefWinchFaultReport_NAME;

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	ItWrReefWinchFaultReport_TEXT0;

	on_state[0]			=	UseReefWinchFaultReport;
};

func void UseReefWinchFaultReport()
{
	var int nDocID;

	Read_WinchFaultReport = TRUE;

	nDocID = Doc_Create();

	Doc_SetPages(nDocID, 1);
	Doc_SetPage(nDocID, 0, "LETTERS.TGA", 0);
	Doc_SetFont(nDocID, -1, "font_15_book.tga");
	Doc_SetMargins(nDocID, 0, 50, 250, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, ItWrReefWinchFaultReport_BODY);

	Doc_Show(nDocID);
};

instance ItWrReefCaptainChainLog(C_Item)
{
	name 				=	ItWrReefCaptainChainLog_NAME;

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	ItWrReefCaptainChainLog_TEXT0;

	on_state[0]			=	UseReefCaptainChainLog;
};

func void UseReefCaptainChainLog()
{
	var int nDocID;

	Read_CaptainChainLog = TRUE;

	nDocID = Doc_Create();

	Doc_SetPages(nDocID, 1);
	Doc_SetPage(nDocID, 0, "LETTERS.TGA", 0);
	Doc_SetFont(nDocID, -1, "font_15_book.tga");
	Doc_SetMargins(nDocID, 0, 50, 250, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, ItWrReefCaptainChainLog_BODY);

	Doc_Show(nDocID);
};



/******************************************************************************************/
instance ItFoDexBoost(C_Item)
{	
	name 				=	ItFoDexBoost_NAME;

	mainflag 			=	ITEM_KAT_FOOD;
	flags 				=	ITEM_MULTI;	

	value 				=	Value_Flammendorn;

	visual 				=	"ItFo_Plants_Flameberry_01.3ds";
	material 			=	MAT_WOOD;
	on_state [0]		=   UseDexBoost;
	scemeName			=	"FOOD";

	description			= name;
	TEXT[1]				= NAME_Bonus_Dex;				COUNT[1]	= Dexterity_UP_S;
	TEXT[2]				= ItFoBoostIngredient_DESC;
};

func void UseDexBoost()
{
	Snd_Play("GOB_AMBIENT");
	B_RaiseAttribute(ATR_DEXTERITY, Dexterity_UP_S);
};


/******************************************************************************************/
const int Meatbug_HP_UP = 1;

instance ItFoMeatbugHealthySnack(C_Item)
{
    name = ItFoMeatbugHealthySnack_NAME;
    mainflag = ITEM_KAT_FOOD;
    flags = ITEM_MULTI;
    value = Value_Bugmeat;
    visual = "ItAt_Meatbug_01.3DS";
    material = MAT_LEATHER;
    scemeName = "FOOD";
    on_state[0] = UseReefMeatbugMeat;

    description = name;
    TEXT[1] = NAME_Bonus_HpMax; COUNT[1] = Meatbug_HP_UP;
	TEXT[2]	= NAME_Bonus_HP;	COUNT[2] = HP_Bugmeat;
};

func void UseReefMeatbugMeat()
{
    Snd_Play("MEA_Ambient");
    B_RaiseAttribute(ATR_HITPOINTS_MAX, Meatbug_HP_UP);
	Npc_ChangeAttribute	(self,	ATR_HITPOINTS,	HP_Bugmeat);
};

instance ItFoStrBoost(C_Item)
{	
	name 				=	ItFoStrBoost_NAME;

	mainflag 			=	ITEM_KAT_FOOD;
	flags 				=	ITEM_MULTI;	

	value 				=	Value_Bergmoos;

	visual 				=	"ItFo_Plants_mountainmoos_01.3ds";
	material 			=	MAT_WOOD;
	on_state [0]		=   UseStrBoost;
	scemeName			=	"FOOD";

	description			= name;
	TEXT[1]				= NAME_Bonus_Str;				COUNT[1]	= Strength_UP_S;
	TEXT[2]				= ItFoBoostIngredient_DESC;
};

func void UseStrBoost()
{
	Snd_Play("GOL_STEPBOOM");
	B_RaiseAttribute(ATR_STRENGTH, Strength_UP_S);
};


instance ItFoProtBoost(C_Item)
{	
	name 				=	ItFoProtBoost_NAME;

	mainflag 			=	ITEM_KAT_FOOD;
	flags 				=	ITEM_MULTI;	

	value 				=	Value_Steimwurzel;

	visual 				=	"ItFo_Plants_Stoneroot_01.3ds";
	material 			=	MAT_WOOD;
	on_state[0]			=   UseProtBoost;
	scemeName			=	"FOOD";

	description			= name;
	TEXT[1]				= NAME_Prot_Edge;			    COUNT[1]	= Protection_UP_S;
};

func void UseProtBoost()
{
	var string msg; msg = ConcatStrings(ConcatStrings(NAME_Prot_Edge, " +"), IntToString(Protection_UP_S));
	
	Snd_Play("FORGE_ANVIL");
	PrintScreen	(msg, -1,-1,"FONT_OLD_20_WHITE.TGA",_TIME_MESSAGE_RAISEATTRIBUTE);

	self.protection	[PROT_EDGE]	+= Protection_UP_S;
	self.protection	[PROT_BLUNT] += Protection_UP_S;
}; 

instance ItFoAlchemySeed (C_ITEM)
{	
	name 					=	ItFoAlchemySeed_NAME;

	mainflag 				=	ITEM_KAT_NONE;
	flags 					=	ITEM_MULTI;	

	visual 					=	"ItFo_Plants_Bloodwood_01.3ds";
	material 				=	MAT_WOOD;

	description			= name;
	TEXT[1]				= ItFoAlchemySeed_DESC;                  	
	TEXT[2]				= ItFoBoostIngredient_DESC;
}; 

instance FakeBook(C_Item)
{	
	name 					=	"";

	mainflag 				=	ITEM_KAT_DOCS;
	flags 					=	ITEM_MISSION;	

	hp 						=	5;
	hp_max 					=	5;
	weight 					=	1;
	value 					=	0;

	visual 					=	"ItWr_Book_02_03.3ds";
	material 				=	MAT_LEATHER;
	
	scemeName				=	"MAPSEALED";	
};

instance FakeMap(C_Item)
{	
	name 					=	"";

	mainflag 				=	ITEM_KAT_DOCS;
	flags 					=	ITEM_MISSION;	

	hp 						=	5;
	hp_max 					=	5;
	weight 					=	1;
	value 					=	0;

	visual 					=	"ItWr_Map_01.3ds";
	material 				=	MAT_LEATHER;
	
	scemeName				=	"MAPSEALED";	
};

instance RiggerToken(C_Item)
{	
	name 					=	"Счастливая монета Каната";

	mainflag 				=	ITEM_KAT_DOCS;
	flags 					=	ITEM_MISSION;	

	visual 					=	"ItMi_Stuff_OldCoin_01.3DS";
	material 				=	MAT_METAL;
};

instance ItWrReefCoastMap(C_Item)
{	
	name 					=	"Карта";
	
	mainflag 				=	ITEM_KAT_DOCS;
	flags 					=	ITEM_MISSION;

	value 					=	40;

	visual 					=	"ItWr_Map_01.3DS";
	material 				=	MAT_LEATHER;

	scemeName				=	"MAP";	
	on_state[0]				=	UseReefCoastMap;

	description				= "Карта скалистого побережья";
	TEXT[5]					= NAME_Value;
	COUNT[5]				= value;
};

func void UseReefCoastMap()
{
	var int nDocID;

	nDocID = 	Doc_CreateMap	();
				Doc_SetLevel	( nDocID,	"THEREEF\REEFCOAST.ZEN" ); 
				Rf_MapSetCoordinates(
					nDocID,
					-3336, 2658, 574, 345,        // upper left: path to forest
					26766, -40061, 761, 636,        // lower right: ch3 island southern end
					973, 1024                      // source TGA size
				);
				Doc_SetPages	( nDocID, 1 );                         
				Doc_SetPage 	( nDocID, 0, "RfCoastMap.tga", 	1	);  //  1 -> DO NOT SCALE 
				Doc_Show		( nDocID 	);
};
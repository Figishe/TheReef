instance RF_ARMOR_BARN(C_Item)
{
	name 					=	"Рабочие штаны";

	mainflag 				=	ITEM_KAT_ARMOR;
	flags 					=	0;

	protection [PROT_EDGE]	=	10;
	protection [PROT_BLUNT] = 	10;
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
	TEXT[0]				=	"Прочные штаны хотя бы защитят от укуса";
	TEXT[1]					=	NAME_Prot_Edge;			COUNT[1]	= protection	[PROT_EDGE];
	TEXT[2]					=	NAME_Prot_Point;		COUNT[2]	= protection	[PROT_POINT];
	TEXT[3] 				=	NAME_Prot_Fire;			COUNT[3]	= protection	[PROT_FIRE];
	TEXT[4]					=	NAME_Prot_Magic;		COUNT[4]	= protection	[PROT_MAGIC];
	TEXT[5]					=	NAME_Value;				COUNT[5]	= value;
};

instance RF_ARMOR_GROTTO(C_Item)
{
	name 					=	"Доспех из грота";

	mainflag 				=	ITEM_KAT_ARMOR;
	flags 					=	0;

	protection [PROT_EDGE]	=	30;
	protection [PROT_BLUNT] = 	30;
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
	TEXT[0]				=	"Этот доспех я нашёл в тайнике сквозного грота";
	TEXT[1]					=	NAME_Prot_Edge;			COUNT[1]	= protection	[PROT_EDGE];
	TEXT[2]					=	NAME_Prot_Point;		COUNT[2]	= protection	[PROT_POINT];
	TEXT[3] 				=	NAME_Prot_Fire;			COUNT[3]	= protection	[PROT_FIRE];
	TEXT[4]					=	NAME_Prot_Magic;		COUNT[4]	= protection	[PROT_MAGIC];
	TEXT[5]					=	NAME_Value;				COUNT[5]	= value;
};


instance ItFoMoleratMeatRaw (C_Item)
{	
	name 				=	"Сырое мясо кротокрыса";

	mainflag 			=	ITEM_KAT_FOOD;
	flags 				=	ITEM_MULTI;	

	value 				=	Value_FleischRoh;

	visual 				=	"ItFo_RawMutton_01.3ds";
	scemeName			=	"MEAT";
	on_state[0]			=	UseMoleratMeatRaw;

	description			= name;
	TEXT[1]				= "Жирное сырое мясо";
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
	name 				=	"Сырое мясо кротокрыса";

	mainflag 			=	ITEM_KAT_FOOD;
	flags 				=	ITEM_MULTI;	

	value 				=	Value_FleischRoh;

	visual 				=	"ItFo_RawMutton_01.3ds";
	scemeName			=	"MEAT";
	on_state[0]			=	UseShadowbeastMeatRaw;

	description			= name;
	TEXT[1]				= "Cырое мясо благородного зверя";
	TEXT[3]				= NAME_Bonus_Str;				COUNT[3]	= Strength_UP_M;
	TEXT[4]				= NAME_Bonus_HP;				COUNT[4]	= HP_FleischRoh;
};

func void UseShadowbeastMeatRaw()
{
	B_RaiseAttribute(ATR_STRENGTH, Strength_UP_M);
	Npc_ChangeAttribute	(self,	ATR_HITPOINTS,	HP_FleischRoh);
};

instance ItWrPirateDiary (C_Item)
{	
	name 				=	"Дневник";

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	0;

	value 				=	100;

	visual 				=	"ItWr_Book_02_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			= "Дневник";
	TEXT[0]				= "Старые страницы";
	TEXT[1]				= "От влажности часть страниц слиплась";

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
				Doc_PrintLine		( nDocID,  0,"День 1");
				Doc_SetFont 		( nDocID, -1, "font_10_book.tga");
				Doc_PrintLines	( nDocID,  0,"Сквозной грот на мысе - идеальное укрытие. Ветер воет здесь так, что заглушает любые звуки, а с утеса отлично видно море и берег.");
				Doc_PrintLines	( nDocID,  0,"Если королевские ищейки сунутся сюда, я замечу их первым.");
				Doc_PrintLine		( nDocID,  0,"");
				
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 
				Doc_SetMargins	( nDocID,  0,  275, 20, 30, 20, 1);  
				Doc_PrintLine		( nDocID,  0,"День 12");
				Doc_SetFont 		( nDocID, -1, "font_10_book.tga");
				Doc_PrintLines	( nDocID,  0,"Сегодня на мыс забрел разведчик. Вынюхивал что-то у скал. Пришлось перерезать ему глотку, пока он не поднял тревогу.");
				Doc_PrintLines	( nDocID,  0,"Его доспех я снял и бросил в сундук. Отличная легкая броня, но мне она ни к чему - в ней меня примут за одного из этих армейских псов. Пусть полежит.");

				// --- 2.Seite (Правая страница) ---
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 	
				Doc_SetMargins	( nDocID, -1, 30, 20, 275, 20, 1); 
				Doc_PrintLine		( nDocID,  1,"День 15");
				Doc_SetFont 		( nDocID, -1, "font_10_book.tga");
				Doc_PrintLines	( nDocID,  1,"Из-за этого проклятого сквозняка мне постоянно кажется, что в пещере кто-то шепчется. Прошлой ночью я слышал собачий лай. Разведчика точно ищут.");
				Doc_PrintLine		( nDocID,  1,"");
				
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 	
				Doc_SetMargins	( nDocID, -1, 30, 20, 275, 20, 1);   
				Doc_PrintLine		( nDocID,  1,"");
				Doc_SetFont 		( nDocID, -1, "font_10_book.tga");
				Doc_PrintLines	( nDocID,  1,"Нужно уходить, пока они не прочесали весь мыс. Заберу золото, а сундук с броней оставлю в тайнике. Слишком тяжело тащить его по скалам в темноте.");
				Doc_PrintLines	( nDocID,  1,"Если выживу - вернусь за ним. А если нет... что ж, пусть мой тайник достанется тому, кто окажется удачливее меня.");
				
				Doc_Show		( nDocID );
};

// ************************************************************
//                      Headache herbs
// ************************************************************

instance ItPl_HeadacheHerb(C_Item)
{
	name 				= 	"Целебные травы";

	mainflag 			= 	ITEM_KAT_FOOD;
	flags 				= 	ITEM_MULTI;

	value 				= 	Value_Seraphis;

	visual 				= 	"ItFo_Plants_Seraphis_01.3ds";
	material 			= 	MAT_WOOD;
	on_state[0]			= 	UseHeadacheHerb;
	scemeName			= 	"FOOD";

	description			= 	name;
	TEXT[1]				= 	NAME_Bonus_HP;				COUNT[1]	= HP_Seraphis;
	TEXT[5]				= 	NAME_Value;					COUNT[5]	= Value_Seraphis;
};

func void UseHeadacheHerb()
{
	Npc_ChangeAttribute(self, ATR_HITPOINTS, HP_Seraphis);
	PrintDebugNpc(PD_ITEM_MOBSI, "Ich esse Seraphis");
};


instance ItRw_Crossbow_Baron(C_Item)
{
	name 				=	"Aрбалет Барона";

	mainflag 			=	ITEM_KAT_FF;
	flags 				=	ITEM_CROSSBOW;
	material 			=	MAT_WOOD;

	value 				=	2500;

	damageTotal			= 	100;
	damagetype			=	DAM_POINT;
	munition			=	ItAmBolt;
	cond_atr[2]   		= 	ATR_DEXTERITY;
	cond_value[2]  		= 	55;
	visual 				=	"ItRwCrossbow4.mms";

	description			= name;
	TEXT[2]				= NAME_Damage;					COUNT[2]	= damageTotal;
	TEXT[3] 			= NAME_Dex_needed;				COUNT[3]	= cond_value[2];
	TEXT[5]				= NAME_Value;					COUNT[5]	= value;
};


instance ItWrMagicFoliant(C_Item)
{
	name 				= "Магический фолиант";

	mainflag 			= ITEM_KAT_DOCS;
	flags 				= 0;

	value 				= 300;

	visual 				= "ItWr_Book_02_03.3ds";
	material 			= MAT_LEATHER;

	scemeName			= "MAP";
	description			= "Магический фолиант";

	TEXT[5]				= NAME_Value;
	COUNT[5]			= value;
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
	name 					=	"Перстень с печатью";

	mainflag 				=	ITEM_KAT_MAGIC;
	flags 					=	ITEM_RING || ITEM_MISSION ;	

	value 					=	50;
	
	visual 					=	"ItMi_Ring_01.3ds";
	
	visual_skin 			=	0;
	material 				=	MAT_METAL;
	on_equip				=	Equip_Signet_Ring;
	on_unequip				=	UnEquip_Signet_Ring;
	description		= "Дорогой перстень с печатью. Такой носят знатные купцы.";
	//TEXT[0]			= "";
	//TEXT[1]			= "";
	////COUNT[1]		= ;
	TEXT[2]			= NAME_Bonus_Str;
	COUNT[2]		= 3;
	//TEXT[3] 		= "";
	////COUNT[3]		= ;
	//TEXT[4]			= ""; 
	////COUNT[4]		= ;
	TEXT[5]			= NAME_Value;
	COUNT[5]		= value;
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
	name 			=	NAME_Amulett;

	mainflag 		=	ITEM_KAT_MAGIC;
	flags 			=	ITEM_AMULET;

	value 			=	600;

	visual 			=	"ItMi_Amulet_01.3ds";

	visual_skin 	=	0;
	material 		=	MAT_METAL;
	on_equip		=	Equip_Necklace;
	on_unequip		=	UnEquip_Necklace;

	description		= "Драгоценное ожерелье.";
	//TEXT[0]			= "";
	TEXT[2]			= NAME_Prot_Magic;
	COUNT[2]		= 8;
	//TEXT[3] 		= "";
	////COUNT[3]		= ;
	TEXT[5]			= NAME_Value;
	COUNT[5]		= value;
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

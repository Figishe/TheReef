/******************************************************************************************/
INSTANCE ItKeGuard(C_Item)
{
	name 				=	"";

	mainflag 			=	ITEM_KAT_NONE;
	flags 				=	0;

	value 				=	0;

	visual 				=	"ItKe_Key_04.3ds";
	material 			=	MAT_METAL;

	description			= name;
	TEXT[4]				= NAME_Value;					COUNT[4]	= 0;
};

instance RF_ARMOR_BARN(C_Item)
{
	name 					=	RF_ARMOR_BARN_NAME;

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
	TEXT[0]				=	RF_ARMOR_GROTTO_DESC;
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
	flags 				=	ITEM_MULTI;	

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
	flags 				=	ITEM_MULTI;	

	value 				=	Value_FleischRoh;

	visual 				=	"ItFo_RawMutton_01.3ds";
	scemeName			=	"MEAT";
	on_state[0]			=	UseShadowbeastMeatRaw;

	description			= name;
	TEXT[1]				= ItFoShadowbeastMeatRaw_DESC;
	TEXT[3]				= NAME_Bonus_Str;				COUNT[3]	= Strength_UP_M;
	TEXT[4]				= NAME_Bonus_HP;				COUNT[4]	= HP_FleischRoh;
};

func void UseShadowbeastMeatRaw()
{
	B_RaiseAttribute(ATR_STRENGTH, Strength_UP_M);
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
	TEXT[3]				= NAME_Bonus_Str;				COUNT[3]	= Strength_UP_L;
	TEXT[4]				= NAME_Bonus_HP;				COUNT[4]	= HP_FleischRoh;
};

func void UseShadowbeastMeatRoasted()
{
	B_RaiseAttribute(ATR_STRENGTH, Strength_UP_L);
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
	name 				= 	ItPl_HeadacheHerb_NAME;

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
};


instance ItRw_Crossbow_Baron(C_Item)
{
	name 				=	ItRw_Crossbow_Baron_NAME;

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
	name 				= ItWrMagicFoliant_NAME;

	mainflag 			= ITEM_KAT_DOCS;
	flags 				= 0;

	value 				= 300;

	visual 				= "ItWr_Book_02_03.3ds";
	material 			= MAT_LEATHER;

	scemeName			= "MAP";
	description			= ItWrMagicFoliant_NAME;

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


// ************************************************************
//                      Reef written evidence
// ************************************************************

instance ItWrReefSecrecyOrder(C_Item)
{
	name 				=	"Приказ о неразглашении";

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	"Лист с приказом";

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
	Doc_SetMargins(nDocID, 0, 50, 50, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, "Капитану судна.");
	Doc_PrintLine(nDocID, 0, "");
	Doc_PrintLines(nDocID, 0, "Особый груз в общую ведомость не вносить. Команде его назначение и конечное место доставки не сообщать. Все распоряжения по грузу передавать только через капитана. За разглашение сведений о грузе виновные отвечают по законам военного времени.");

	Doc_Show(nDocID);
};

instance ItWrReefNavigatorWeatherLog(C_Item)
{
	name 				=	"Запись штурмана о погоде";

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	"Вырванный лист";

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
	Doc_SetMargins(nDocID, 0, 50, 50, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, "Ветер крепчает с полудня. У рифов вода отступила дальше обычного, птицы ушли к берегу. Просил капитана взять западнее и переждать. Он ответил, что приказ не позволяет потерять еще один день. Если к ночи не отвернем, обратного пути может уже не быть.");

	Doc_Show(nDocID);
};

instance ItWrReefSailorLetter(C_Item)
{
	name 				=	"Неотправленное письмо";

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	"Черновик письма";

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
	Doc_SetMargins(nDocID, 0, 50, 50, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, "Скоро вернусь. Рейс обещали короткий, а за молчание капитан положил каждому лишнюю долю. Что везем - не говорят, да мне и без разницы. Если не проиграю все по дороге, наконец починю крышу. Скажи малому, что привезу ему настоящий морской нож.");

	Doc_Show(nDocID);
};

instance ItWrReefWinchFaultReport(C_Item)
{
	name 				=	"Ведомость неисправности лебедки";

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	"Корабельная ведомость";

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
	Doc_SetMargins(nDocID, 0, 50, 50, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, "При полной нагрузке лебедку клинит, цепь срывается с зубьев. До ремонта лебедки груз не поднять. Капитану доложено.");

	Doc_Show(nDocID);
};

instance ItWrReefCaptainChainLog(C_Item)
{
	name 				=	"Запись капитана о цепи";

	mainflag 			=	ITEM_KAT_DOCS;
	flags 				=	ITEM_MISSION;

	value 				=	0;

	visual 				=	"ItWr_Scroll_01.3ds";
	material 			=	MAT_LEATHER;

	scemeName			=	"MAP";
	description			=	name;
	TEXT[0]				=	"Страница из журнала";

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
	Doc_SetMargins(nDocID, 0, 50, 50, 50, 50, 1);

	Doc_PrintLines(nDocID, 0, "Маг снова требует оставить груз за бортом, под водой. Цепь тянет корму и бьет по корпусу. Если ветер усилится, прикажу поднять груз на палубу, что бы он там ни говорил. За судно отвечаю я.");

	Doc_Show(nDocID);
};

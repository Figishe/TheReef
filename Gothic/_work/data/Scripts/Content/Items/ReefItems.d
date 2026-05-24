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
				
				//1.Seite	
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 	// -1 -> all pages 
				Doc_SetMargins	( nDocID,  0,  275, 20, 30, 20, 1);  //  0 -> margins are in pixels
				Doc_PrintLine		( nDocID,  0,"День 23");
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga");
				Doc_PrintLines	( nDocID,  0,"Я потерял счет времени.");
				Doc_PrintLines	( nDocID,  0,"По моим расчетам, прошло около двадцати трех дней, с тех пор как орки поймали нас и заставили работать.");
				Doc_PrintLines	( nDocID,  0,"Работаем до седьмого пота, а эти ублюдки не знают жалости. Проявишь слабость - умрешь.");
				Doc_PrintLines	( nDocID,  0,"Я должен выбраться отсюда!!!");
				Doc_PrintLine		( nDocID,  0,"");
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 	// -1 -> all pages 
				Doc_SetMargins	( nDocID,  0,  275, 20, 30, 20, 1);  //  0 -> margins are in pixels
				Doc_PrintLine		( nDocID,  0,"День 28");
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga");
				Doc_PrintLines	( nDocID,  0,"Нас заставляют рыть туннель дальше, все глубже в горы.");
				Doc_PrintLines	( nDocID,  0,"Туннель и так уже огромен. Знать бы, для чего все это.");

				//1.Seite	
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 	// -1 -> all pages 
				Doc_SetMargins	( nDocID, -1, 30, 20, 275, 20, 1); //  0 -> margins are in pixels
				Doc_PrintLine		( nDocID,  1,"День 67");
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga");
				Doc_PrintLines	( nDocID,  1,"Я слышал, что у орочьих шаманов нет сердец. Но если это так, как же они могут жить?");
				Doc_PrintLines	( nDocID,  1,"Видел я и меч, которого так страшатся шаманы. Попадись он мне в руки, я бы покрошил их на куски.");
				Doc_PrintLine		( nDocID,  1,"");
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga"); 	// -1 -> all pages 
				Doc_SetMargins	( nDocID, -1, 30, 20, 275, 20, 1);   //  0 -> margins are in pixels
				Doc_PrintLine		( nDocID,  1,"День 78");
				Doc_SetFont 		( nDocID, -1, "font_15_book.tga");
				Doc_PrintLines	( nDocID,  1,"Меч лежит в комнате в передней части храма, но его охраняет шаман.");
				Doc_PrintLines	( nDocID,  1,"Я собираюсь сбежать, но дневник свой оставлю здесь. Кто знает, может, однажды он пригодится кому-нибудь.");
				Doc_Show		( nDocID );
};
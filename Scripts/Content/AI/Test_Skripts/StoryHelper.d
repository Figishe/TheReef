INSTANCE SH(NPC_DEFAULT)
// PlayerInstanz
{
	//-------- primary data --------
	name 			= "StoryHelper";
	Npctype			= Npctype_Main;
	guild			= GIL_NONE;
	level			= 10;
	voice			= 15;
	id				= 0;
	

	//-------- visuals --------
	// 						animations
	Mdl_SetVisual		(self,"HUMANS.MDS");
	//						Body-Mesh			Body-Tex	Skin-Color	Head-MMS    		Head-Tex	Teeth-Tex 	Armor-Tex
	Mdl_SetVisualBody (self,"hum_body_Naked0",	4,			1,			"Hum_Head_Pony",	9, 			0,			-1);
	
	//-------- ai ----------
	start_aistate = ZS_SH_Hangaround;
};

func void ZS_SH_Hangaround ()
{
	PrintDebugNpc	(PD_ZS_FRAME,	"ZS_SH_Hangaround");

	Npc_PercEnable  	(self,	PERC_ASSESSTALK,	B_AssessTalk		);
};

func void ZS_SH_Hangaround_Loop ()
{
	PrintDebugNpc	(PD_ZS_LOOP,	"ZS_SH_Hangaround_Loop");
};

func void ZS_SH_Hangaround_End ()
{
	PrintDebugNpc	(PD_ZS_FRAME,	"ZS_SH_Hangaround_End");
};

//***************************************************************************
//	Rahmen-Infos
//***************************************************************************
instance  StoryHelper_Exit (C_INFO)
{
	npc			=  SH;
	nr			=  999;
	condition	=  StoryHelper_Exit_Condition;
	information	=  StoryHelper_Exit_Info;
	important	=  0;	
	permanent	=  1;
	description = "ENDE";
};                       

FUNC int  StoryHelper_Exit_Condition()
{
	return 1;
};

FUNC VOID  StoryHelper_Exit_Info()
{
	AI_StopProcessInfos	( self );
};



//#####################################################################
//##
//##
//##							KAPITEL 2
//##
//##
//#####################################################################
INSTANCE StoryHelper_INFO2 (C_INFO)
{
	npc				= SH;
	condition		= StoryHelper_INFO2_Condition;
	information		= StoryHelper_INFO2_Info;
	important		= 0;
	permanent		= 1;
	description		= "Kapitel 2"; 
};

FUNC INT StoryHelper_INFO2_Condition()
{		
	return TRUE;
};

func VOID StoryHelper_INFO2_Info()
{

	Info_ClearChoices	( StoryHelper_INFO2 );
	
	Info_AddChoice		( StoryHelper_INFO2, "ZURÜCK"			                			, StoryHelper_BACK2);
	Info_AddChoice		( StoryHelper_INFO2, "II:  Kapitelanfang"							, StoryHelper_Chapter2Start );
};

//---------------------------------------------------------------------
//	Kapitelanfang
//---------------------------------------------------------------------
func void StoryHelper_Chapter2Start()
{
	
	//-------- was davor geschah --------	

	//-------- was neu geschieht --------	
	B_Kapitelwechsel		(2);
	
	//-------- Menü --------	
	Info_ClearChoices		(StoryHelper_INFO2);
	AI_StopProcessInfos		(self);
};


//-------- ZURÜCK ---------
func void StoryHelper_BACK2()
{
	Info_ClearChoices	( StoryHelper_INFO2 );
};



//#####################################################################
//##
//##
//##							KAPITEL 3
//##
//##
//#####################################################################
INSTANCE StoryHelper_INFO3 (C_INFO)
{
	npc				= SH;
	condition		= StoryHelper_INFO3_Condition;
	information		= StoryHelper_INFO3_Info;
	important		= 0;
	permanent		= 1;
	description		= "Kapitel 3"; 
};

FUNC INT StoryHelper_INFO3_Condition()
{		
	return TRUE;
};

func void StoryHelper_INFO3_Info()
{
	Info_ClearChoices	( StoryHelper_INFO3 );
	
	Info_AddChoice		( StoryHelper_INFO3, DIALOG_BACK						, StoryHelper_BACK3 );
};



//-------- ZURÜCK ---------
func void StoryHelper_BACK3()
{
	Info_ClearChoices			(StoryHelper_INFO3);
};



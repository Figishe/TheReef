func void ZS_ProxyWait()
{
    Npc_PercEnable(self, PERC_ASSESSTALK, B_AssessTalk); 
};

func int ZS_ProxyWait_Loop()
{
    return LOOP_CONTINUE; 
};

func void ZS_ProxyWait_End()
{
};

instance Hunt_ButcherProxy (Npc_Default)
{	
	name =							"Освежевать";
	npctype =						npctype_Main;
	guild =							GIL_NONE;      
	level =							1000;
	voice =							7;
	id =							104;
	
	Mdl_SetVisual		(self,"HUMANS.MDS");
	Mdl_ApplyOverlayMds	(self,"Humans_Tired.mds");
	Mdl_SetVisualBody (self,"hum_body_Naked0",3,1,"Hum_Head_Pony", 109,  1, VLK_ARMOR_L);

	Mdl_SetModelScale		(self, 2, 2, 2);
	Mdl_SetModelFatness (self, 0);
	
	self.aivar[AIV_IMPORTANT] = TRUE;
	self.aivar[AIV_INVINCIBLE] = TRUE;
	
	fight_tactic	=	FAI_HUMAN_COWARD;                           
	senses = SENSE_SEE|SENSE_HEAR|SENSE_SMELL;
	daily_routine = Rtn_start_104;
};

func void Rtn_start_104 ()
{
	TA_Min	(self,23,00,06,00,ZS_ProxyWait,"HUNT_MOLERAT_BUTCHER");
	TA_Min	(self,23,00,06,00,ZS_ProxyWait,"HUNT_MOLERAT_BUTCHER");
};
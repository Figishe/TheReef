func void ZS_DialogueProxy()
{
    Npc_PercEnable(self, PERC_ASSESSTALK, B_AssessTalk);
	Npc_PercEnable(self, 	PERC_ASSESSPLAYER,	B_DialogueProxy_AssessSC);
};

func int ZS_DialogueProxy_Loop()
{
    return LOOP_CONTINUE; 
};

func void ZS_DialogueProxy_End()
{
};

func void B_DialogueProxy_AssessSC()
{
	if (Npc_CheckInfo(self,1))
	{
		hero.aivar		[AIV_IMPORTANT] = TRUE;
		B_FullStop		(other);
		B_FullStop		(self);
		AI_StartState	(self,	ZS_Talk, 0, "");
	};
};

instance Hunt_ButcherProxy (Npc_Default)
{	
	name =							"";
	npctype =						npctype_Main;
	guild =							GIL_NONE;      
	level =							1000;
	voice =							7;
	id =							104;
	
	Mdl_SetVisual		(self,"HUMANS.MDS");
	Mdl_ApplyOverlayMds	(self,"Humans_Tired.mds");
	Mdl_SetVisualBody (self,"hum_body_Naked0",3,1,"Hum_Head_Pony", 109,  1, VLK_ARMOR_L);

	Mdl_SetModelScale		(self, 0.01, 0.01, 0.01);
	
	self.aivar[AIV_IMPORTANT] = TRUE;
	self.aivar[AIV_INVINCIBLE] = TRUE;
	
	fight_tactic	=	FAI_HUMAN_COWARD;                           
	senses = SENSE_SEE|SENSE_HEAR|SENSE_SMELL;
	daily_routine = Rtn_start_104;
};

func void Rtn_start_104 ()
{
	TA_Min	(self,23,00,06,00,ZS_DialogueProxy,"HUNT_MOLERAT_BUTCHER");
	TA_Min	(self,23,00,06,00,ZS_DialogueProxy,"HUNT_MOLERAT_BUTCHER");
};
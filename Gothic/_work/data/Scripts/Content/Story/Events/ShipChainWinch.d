var int CHAIN_CHOICE_ACTIVE;


func int CARGO_SHIP_WINCH_USE_CONDITION()
{
	if !Npc_IsPlayer(self)
	{
		return true;
	};

	if (Final_GrottoTrialogueFinished)
	{
		return true;
	};

	if (MIS_Cargo_status != MIS_ACTIVE)
	{
		return false;
	};

	if !Cargo_ChainWinchTried
	{
		AI_Output(hero, NULL, "DIA_RIGGER_CHAIN_STUCK_REPORT_00_15"); //Заклинило.
		AI_Wait(hero, 0.5);
		AI_Function(hero, MIS_Cargo_SetChainWinchTried);
	};

	return false;
};

func int EVT_WINCH_S1()
{
    LogOnscreen	("EVT_WINCH_S1");

    CHAIN_CHOICE_ACTIVE = 1;

    var C_NPC her; 	her = Hlp_GetNpc(PC_Hero); 
	
	if ( Hlp_GetInstanceID(self)==Hlp_GetInstanceID(her) ) 
	{	
		Ai_ProcessInfos (her);
	};

    return 1;
};

func int DIA_CHAIN_Choice_Condition()
{
    if (CHAIN_CHOICE_ACTIVE == 1)
    {
        return TRUE;
    };
};

func void DIA_CHAIN_Lower_Info()
{
    AI_StopProcessInfos(self);
    Wld_SendTrigger ("CAM_CHAIN");
    Wld_SendTrigger ("LOWER");

    CHAIN_CHOICE_ACTIVE = 0;
};

func void DIA_CHAIN_Drop_Info()
{
    AI_StopProcessInfos(self);
    Wld_SendTrigger ("CAM_CHAIN");
    Wld_SendTrigger ("DROP");

    CHAIN_CHOICE_ACTIVE = 0;
};

INSTANCE DIA_CHAIN_Lower (C_INFO)
{
    npc         = PC_Hero;
    nr          = 1;
    condition   = DIA_CHAIN_Choice_Condition;
    information = DIA_CHAIN_Lower_Info;
    permanent   = FALSE;
    description = "Аккуратно опустить цепь";
};

INSTANCE DIA_CHAIN_Drop (C_INFO)
{
    npc         = PC_Hero;
    nr          = 2;
    condition   = DIA_CHAIN_Choice_Condition;
    information = DIA_CHAIN_Drop_Info;
    permanent   = FALSE;
    description = "Сбросить все вниз";
};

var int ShipChainWinch_ChoiceActive;

func void CARGO_SHIP_WINCH_USE_REPAIR_SOUND()
{
    Snd_Play3D(hero, "CS_IAO_ME_WO");
};

func void CARGO_SHIP_WINCH_USE_REPAIR_SOUND_DELAYED(var int delayMs)
{
    FF_ApplyOnceExtGT(CARGO_SHIP_WINCH_USE_REPAIR_SOUND, delayMs, 1);
};

func int CARGO_SHIP_WINCH_USE_CONDITION()
{
	if !Npc_IsPlayer(self)
	{
		return true;
	};

    if (MIS_Ascent_status != MIS_COMPLETED)
	{
		return false;
	};

    // The important victory dialogue owns the ending after the fight.
    if Final_BaronFightResolved || Npc_IsDead(Baron) { return false; };

    if Final_EggDecision != EGG_STILL_HANGING
    {
        return false;
    };

	if (Final_GrottoTrialogueFinished)
	{
        if !Final_ShipChainWinch_Repaired
        {
            AI_GotoFP(hero, "FP_SHIP_WINCH_USE");
            AI_AlignToFP(hero);
            AI_Output(hero, null, "DIA_HERO_WINCH_NEEDS_REPAIR_00_15"); //Заклинило. Понадобится смазка.
            
            if Npc_HasItems(hero, ItMi_Alchemy_Moleratlubric_01) {
                AI_Function_I(hero, CARGO_SHIP_WINCH_USE_REPAIR_SOUND_DELAYED, 950);
                AI_PlayAni	( self, "T_BORINGKICK");
                AI_Wait(hero, 0.5);
                AI_Function(hero, MIS_Final_SetChainWinchRepaired);
            };
            
            return false;
        } else {
            Npc_RemoveInvItems(hero, ItMi_Alchemy_Moleratlubric_01, 1);
            
            return true;
        };

	};

	if !Cargo_ChainWinchTried
	{
		AI_Output(hero, NULL, "DIA_RIGGER_CHAIN_STUCK_REPORT_00_15"); //Заклинило.
		AI_Wait(hero, 0.5);
		AI_Function(hero, MIS_Cargo_SetChainWinchTried);
        return false;
	};

	return false;
};

func int EVT_WINCH_S1()
{
    LogOnscreen	("EVT_WINCH_S1");

    ShipChainWinch_ChoiceActive = 1;

    var C_NPC her; 	her = Hlp_GetNpc(PC_Hero); 
	
	if ( Hlp_GetInstanceID(self)==Hlp_GetInstanceID(her) ) 
	{	
		Ai_ProcessInfos (her);
	};

    return 1;
};

func int DIA_CHAIN_Choice_Condition()
{
    if (ShipChainWinch_ChoiceActive == 1)
    {
        return TRUE;
    };
};

func void StartCutsceneVoiceovers()
{
    AI_Wait(hero, 3);
    AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_03_10"); //Спускай!
    AI_Wait(hero, 1);
	AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_01_10"); //Еще!
    AI_Wait(hero, 1);
	AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_02_10"); //Давай еще ниже!
    AI_Wait(hero, 3);
    AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_04_10"); //Стоп!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_00_10"); //Отлично! Спускайся!
    MIS_Final_TransitionToOutro();
};

func void DIA_CHAIN_Lower_Info()
{
    ShipChainWinch_ChoiceActive = false;
    LogOnscreen("Decision: EGG_LOWERED");
    Final_EggDecision = EGG_LOWERED;
    AI_StopProcessInfos(self);
    Wld_SendTrigger ("CAM_CHAIN_LOWER");
    Wld_SendTrigger ("CHAIN_LOWER");
    Snd_Play("GATE_START");

    hero.name = "Барон"; // dirty hack for subtitles
    AI_Teleport(hero, "CHAIN_CAM_VOICE_POS");
    FF_ApplyOnceExtGT(StartCutsceneVoiceovers, 100, 1);    
};

func void DIA_CHAIN_Drop_Info()
{
    ShipChainWinch_ChoiceActive = false;
    LogOnscreen("Decision: EGG_DROPPED");
    Final_EggDecision = EGG_DROPPED;
    AI_StopProcessInfos(self);
    Wld_SendTrigger ("CAM_CHAIN_DROP");
    Wld_SendTrigger ("CHAIN_DROP");
    Snd_Play("GATE_START");
    AI_Wait(hero, 1.65);
    AI_Function_S(hero, Snd_Play, "FALLINTOWATER");
    AI_Wait(hero, 2);
    MIS_Final_TransitionToOutro();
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

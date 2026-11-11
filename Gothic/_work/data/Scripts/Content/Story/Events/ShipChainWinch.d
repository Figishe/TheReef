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

    if Final_EggDecision != EGG_STILL_HANGING
    {
        return false;
    };

    // A living Rigger starts the winch scene from the victory dialogue.
    if Npc_IsDead(Baron) && !Npc_IsDead(Rigger) { return false; };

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
                AI_LogToDiary(TOPIC_GLOBAL, "Корабельная лебедка снова в рабочем состоянии. Барон хочет, чтобы я спустил артефакт ровно до погружения в воду, чтобы его потом можно было отцепить и прикрепить к лодке.");
                AI_Function(hero, MIS_Final_SetChainWinchRepaired);
            }
            else
            {
                AI_LogToDiary(TOPIC_GLOBAL, "Чтобы спустить артефакт, нужно использовать корабельную лебедку. Но ее заклинило, понадобится смазка для ремонта. На корабле такая точно должна быть - надо осмотреться, поискать.");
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
        AI_LogToDiary(TOPIC_CARGO, "Лебедку заклинило, понадобится смазка для ремонта. Пока что лучше ее не трогать просто так. Скажу Барону.");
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

func void MIS_Final_PrepareSpeakerForWinchScene()
{
    // The player is the voice source at the camera position.
    if !Npc_IsDead(Baron)
    {
        hero.name = NPC_Baron_NAME;
    }
    else if !Npc_IsDead(Rigger)
    {
        hero.name = NPC_Rigger_NAME;
    };
    AI_Teleport(hero, "CHAIN_CAM_VOICE_POS");
};

func void MIS_Final_QueueBaronWinchDirections()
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
};

func void MIS_Final_QueueRiggerWinchDirections()
{
    AI_Wait(hero, 3);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_00_05"); //Еще!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_01_05"); //Давай еще ниже!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_02_05"); //Спускай!
    AI_Wait(hero, 3);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_03_05"); //Стоп!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_04_05"); //Отлично! Спускайся!
};

func void MIS_Final_StartChainLoweredTimeline()
{
    Wld_SendTrigger("CHAIN_LOWER");
    Snd_Play("GATE_START");

    if !Npc_IsDead(Baron)
    {
        MIS_Final_QueueBaronWinchDirections();
    }
    else if !Npc_IsDead(Rigger)
    {
        MIS_Final_QueueRiggerWinchDirections();
    }
    else
    {
        AI_Wait(hero, 9);
    };
    AI_Function(hero, MIS_Final_TransitionToOutro);
};

func void MIS_Final_StartChainDroppedTimeline()
{
    Wld_SendTrigger("CHAIN_DROP");
    Snd_Play("GATE_START");
    AI_Wait(hero, 1.65);
    AI_Function_S(hero, Snd_Play, "FALLINTOWATER");
    AI_Wait(hero, 0.5);
    if !Npc_IsDead(Baron)
    {
        AI_Output(hero, null, "DIA_BARON_WINCH_DROPPED_REACTION_00_10"); //Ты что наделал? Идиот!
    };
    AI_Wait(hero, 2);
    AI_Function(hero, MIS_Final_TransitionToOutro);
};

func void MIS_Final_StartWinchScene()
{
    // A grotto dialogue must release the hero before the cinematic teleports him.
    if !MIS_Final_IsDialogueFinished() { return; };
    FF_Remove(MIS_Final_StartWinchScene);

    MIS_Final_PrepareSpeakerForWinchScene();
    if Final_EggDecision == EGG_LOWERED
    {
        Wld_SendTrigger("CAM_CHAIN_LOWER");
        FF_ApplyOnceExtGT(MIS_Final_StartChainLoweredTimeline, 100, 1);
    }
    else
    {
        Wld_SendTrigger("CAM_CHAIN_DROP");
        FF_ApplyOnceExtGT(MIS_Final_StartChainDroppedTimeline, 100, 1);
    };
};

func void DIA_CHAIN_Lower_Info()
{
    AI_StopProcessInfos(hero);
    MIS_Final_QueueWinchScene(EGG_LOWERED);
};

func void DIA_CHAIN_Drop_Info()
{
    AI_StopProcessInfos(hero);
    MIS_Final_QueueWinchScene(EGG_DROPPED);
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

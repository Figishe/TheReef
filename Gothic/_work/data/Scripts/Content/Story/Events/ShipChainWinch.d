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
            AI_Output(hero, null, "DIA_HERO_WINCH_NEEDS_REPAIR_00_15"); //Zaciê³a siê. Przyda siê smar.
            
            if Npc_HasItems(hero, ItMi_Alchemy_Moleratlubric_01) {
                AI_Function_I(hero, CARGO_SHIP_WINCH_USE_REPAIR_SOUND_DELAYED, 950);
                AI_PlayAni	( self, "T_BORINGKICK");
                AI_Wait(hero, 0.5);
                AI_LogToDiary(TOPIC_GLOBAL, "Wci¹garka okrêtowa znów dzia³a. Baron chce, ¿ebym opuœci³ artefakt tak, by ca³y znalaz³ siê tu¿ pod wod¹. Potem bêdzie mo¿na odczepiæ go od ³añcucha i przymocowaæ do ³odzi.");
                AI_Function(hero, MIS_Final_SetChainWinchRepaired);
            }
            else
            {
                AI_LogToDiary(TOPIC_GLOBAL, "¯eby opuœciæ artefakt, muszê u¿yæ wci¹garki okrêtowej. Zaciê³a siê i bez smaru jej nie naprawiê. Na statku na pewno jakiœ jest. Muszê siê rozejrzeæ.");
            };
            
            return false;
        } else {
            Npc_RemoveInvItems(hero, ItMi_Alchemy_Moleratlubric_01, 1);
            
            return true;
        };

	};

	if !Cargo_ChainWinchTried
	{
		AI_Output(hero, NULL, "DIA_RIGGER_CHAIN_STUCK_REPORT_00_15"); //Zaciê³a siê.
        AI_LogToDiary(TOPIC_CARGO, "Wci¹garka siê zaciê³a. Potrzebujê smaru, ¿eby j¹ naprawiæ. Na razie lepiej zostawiæ j¹ w spokoju. Powiem o tym Baronowi.");
		AI_Wait(hero, 0.5);
		AI_Function(hero, MIS_Cargo_SetChainWinchTried);
        return false;
	};

	return false;
};

func int EVT_WINCH_S1()
{
    LogOnscreen	("EVT_WINCH_S1");

    ShipChainWinch_ChoiceActive = true;

    var C_NPC her; 	her = Hlp_GetNpc(PC_Hero); 
	
	if ( Hlp_GetInstanceID(self)==Hlp_GetInstanceID(her) ) 
	{	
		Ai_ProcessInfos (her);
	};

    return 1;
};

func int DIA_CHAIN_Choice_Condition()
{
    return ShipChainWinch_ChoiceActive;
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
    AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_03_10"); //Opuszczaj!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_01_10"); //Jeszcze!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_02_10"); //Jeszcze ni¿ej!
    AI_Wait(hero, 3);
    AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_04_10"); //Stop!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_BARON_WINCH_LOWERED_REACTION_00_10"); //Œwietnie! SchodŸ!
};

func void MIS_Final_QueueRiggerWinchDirections()
{
    AI_Wait(hero, 3);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_00_05"); //Jeszcze!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_01_05"); //Jeszcze ni¿ej!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_02_05"); //Opuszczaj!
    AI_Wait(hero, 3);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_03_05"); //Stop!
    AI_Wait(hero, 1);
    AI_Output(hero, null, "DIA_RIGGER_WINCH_LOWERED_REACTION_R_04_05"); //Œwietnie!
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
        AI_Output(hero, null, "DIA_BARON_WINCH_DROPPED_REACTION_00_10"); //Coœ ty narobi³? Idioto!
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
    description = "Ostro¿nie opuœæ ³añcuch";
};

INSTANCE DIA_CHAIN_Drop (C_INFO)
{
    npc         = PC_Hero;
    nr          = 2;
    condition   = DIA_CHAIN_Choice_Condition;
    information = DIA_CHAIN_Drop_Info;
    permanent   = FALSE;
    description = "Zrzuæ wszystko na dó³";
};

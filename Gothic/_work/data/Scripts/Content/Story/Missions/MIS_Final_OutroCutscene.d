// -----------------------------------------------------------------------------
// Final cutscene
// -----------------------------------------------------------------------------

func void MIS_Final_StartCutsceneInfos()
{
	LogMessage("MIS_Final_StartCutsceneInfos");
	Ai_ProcessInfos(hero);
};

func void MIS_Final_TeleportToCutscene()
{
	LogMessage("MIS_Final_TeleportToCutscene");
	AI_Teleport(hero, "FINAL_OUTRO_01");
	// Hero AI queue cleared after teleporting so add ai task delayed
	FF_ApplyOnceExtGT(MIS_Final_StartCutsceneInfos, 100, 1);
};

func void MIS_Final_StartCutsceneCamera()
{
	LogMessage("MIS_Final_StartCutsceneCamera");
    DiaCAM_Disable();
	Wld_SendTrigger("CAM_FINAL_OUTRO");
	FF_ApplyOnceExtGT(MIS_Final_TeleportToCutscene, 100, 1);
};

func void MIS_Final_StartCutscene()
{
	LogMessage("MIS_Final_StartCutscene");
    if Final_LastCutsceneStarted { return; };
    Final_LastCutsceneStarted = true;
    MIS_Final_status = MIS_COMPLETED;
    FF_Remove(MIS_Final_MonitorBaronFight);
	DiaCAM_Disable();
	FF_ApplyOnceExtGT(MIS_Final_StartCutsceneCamera, 100, 1);
};

func void MIS_Final_StartCutsceneAfterRiggerDialogue()
{
    if !MIS_Final_IsDialogueFinished() { return; };
    FF_Remove(MIS_Final_StartCutsceneAfterRiggerDialogue);
    MIS_Final_StartCutscene();
};

func void MIS_Final_FinishCutscene()
{
	AI_StopProcessInfos(hero);
	DiaCAM_Enable();
	PlayVideo("Credits.bik");
    if (!DbgStoryCheckpointApplied)
    {
        ExitGame();
    };
};

instance DIA_FinalCutscene (C_INFO)
{
    npc         = PC_Hero;
    nr          = 1;
    condition   = DIA_FinalCutscene_Condition;
    information = DIA_FinalCutscene_Info;
    permanent   = false;
	important   = true;
	description = "OUTRO";
};

func int DIA_FinalCutscene_Condition()
{
    return Final_LastCutsceneStarted;
};

func void DIA_FinalCutscene_Info()
{
    if Final_BaronKilledBeforeOutro || Final_BaronFightResolved
    {
        AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_BARON_KILLED_00_15"); //Барон мертв.
        AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_BARON_KILLED_01_15"); //Он обещал мне свободу, но все обернулось иначе.
        AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_BARON_KILLED_02_15"); //Да и стоило ли верить его обещаниям?
        if Final_RiggerDestiny != RIGGER_DESTINY_SURVIVED
        {
            if Final_RiggerDestiny == RIGGER_DESTINY_KILLED_IN_FIGHT
            {
                AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_00_15"); //Канат убит. Не пережил бой.
                if RiggerMoral_IsGreedy()
                {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_GREED_00_15"); //Его алчность привела нас к открытому конфликту.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_GREED_01_15"); //Но теперь никакое золото с корабля ему не поможет.
                } else if RiggerMoral_IsScared() {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_FEAR_00_15"); //Его страх перед артефактом оказался сильнее страха открытого конфликта.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_FEAR_01_15"); //Можно ли сказать, что артефакт и погубил его?
                };
            } else if Final_RiggerDestiny == RIGGER_DESTINY_FEEDING_FISH {
                AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_00_15"); //Канат мертв.
                if Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadFear) || Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadGreed) {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_01_15"); //Как сказал Барон, сорвался со скалы.
                };
                if RiggerMoral_IsGreedy()
                {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_GREED_00_15"); //Он напал на Барона в одиночку? Зачем? Это же глупо.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_GREED_01_15"); //Или все было наоборот?
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_GREED_02_15"); //Так или иначе, теперь золото уже не имеет для него значения.
                } else if RiggerMoral_IsScared() {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_00_15"); //Он правда полез прямо к артефакту на глазах у Барона?
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_01_15"); //Или все было совсем не так?
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_02_15"); //Так или иначе, артефакт действительно оказался для него роковым.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_03_15"); //Самосбывающееся пророчество.
                };
            };
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_00_15"); //Что делать дальше - не вполне ясно.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_01_15"); //Я - последний, кого видели с Бароном. Ко мне будут вопросы.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_02_15"); //Может, попросить ночлега у отшельника?
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_03_15"); //А завтра, лодка есть - как-нибудь выберусь.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_04_15"); //Но это уже совсем другая история...
        } else {
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_00_15"); //Что делать дальше - вопрос открытый.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_01_05"); //Что делать дальше - завтра решим! Темнеет.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_02_05"); //Смотри, уже закат. Либо возвращаемся в лагерь сейчас, либо будем спать на корабле!
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_03_15"); //И ведь правда. То, что будет дальше - это уже совсем другая история...
        };
    } else {
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_MISSION_COMPLETED_00_10"); //Моя миссия была успешна.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_MISSION_COMPLETED_01_10"); //Артефакт снова под контролем, хоть за это и пришлось заплатить немалую цену.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_MISSION_COMPLETED_02_10"); //Корабль. Экипаж.
        if Final_RiggerDestiny != RIGGER_DESTINY_SURVIVED
        {
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_RIGGERS_DEATH_00_10"); //Не все оказались сильны духом. И не все пережили этот день.
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_RIGGERS_DEATH_01_10"); //Артефакт опасен, и события этого вечера еще раз об этом напомнили.
        } else {
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_TEAM_ALIVE_00_10"); //Хоть команда и собиралась в спешке, в нее попали лишь достойные люди.
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_TEAM_ALIVE_01_10"); //Артефакт опасен, но им удалось остаться в здравом рассудке.
        };
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_00_10"); //Стоило осторожнее отнестись к силе артефакта.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_01_10"); //Доставить его в столицу будет непросто с потерей корабля.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_02_10"); //Но это необходимо.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_03_10"); //Король сделал ставку на магию. В чистой силе орки нас превосходят.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_04_10"); //Вся магическая руда, добываемая в королевстве - должна быть доставлена в столицу.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_05_10"); //Любые артефакты, в которых маги видят силу - тоже.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_06_10"); //Мы одержим победу. Не завтра, не через неделю, но одержим!
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_07_10"); //Но это уже совсем другая история...
    };
    AI_Function(hero, MIS_Final_FinishCutscene);
};
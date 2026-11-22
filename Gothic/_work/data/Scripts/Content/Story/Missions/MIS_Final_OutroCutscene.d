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
        AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_BARON_KILLED_00_15"); //Baron nie ¿yje.
        AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_BARON_KILLED_01_15"); //Obieca³ mi wolnoœæ, ale wszystko potoczy³o siê inaczej.
        AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_BARON_KILLED_02_15"); //Zreszt¹ czy jego obietnice by³y cokolwiek warte?
        if Final_RiggerDestiny != RIGGER_DESTINY_SURVIVED
        {
            if Final_RiggerDestiny == RIGGER_DESTINY_KILLED_IN_FIGHT
            {
                AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_00_15"); //Wêze³ zgin¹³. Nie prze¿y³ walki.
                if RiggerMoral_IsGreedy()
                {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_GREED_00_15"); //Jego chciwoœæ doprowadzi³a nas do otwartego starcia.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_GREED_01_15"); //Teraz ¿adne z³oto ze statku mu nie pomo¿e.
                } else if RiggerMoral_IsScared() {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_FEAR_00_15"); //Bardziej ba³ siê artefaktu ni¿ otwartej walki.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_KILLED_FEAR_01_15"); //Czy mo¿na powiedzieæ, ¿e to artefakt go zgubi³?
                };
            } else if Final_RiggerDestiny == RIGGER_DESTINY_FEEDING_FISH {
                AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_00_15"); //Wêze³ nie ¿yje.
                if Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadFear) || Npc_KnowsInfo(hero, DIA_Baron_OutroRiggerDeadGreed) {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_01_15"); //Baron twierdzi³, ¿e spad³ ze ska³y.
                };
                if RiggerMoral_IsGreedy()
                {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_GREED_00_15"); //Sam zaatakowa³ Barona? Po co? To przecie¿ g³upota.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_GREED_01_15"); //A mo¿e by³o odwrotnie?
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_GREED_02_15"); //Tak czy inaczej, z³oto ju¿ mu siê nie przyda.
                } else if RiggerMoral_IsScared() {
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_00_15"); //Naprawdê wspina³ siê do artefaktu na oczach Barona?
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_01_15"); //A mo¿e sta³o siê coœ zupe³nie innego?
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_02_15"); //Tak czy inaczej, artefakt rzeczywiœcie okaza³ siê dla niego zgub¹.
                    AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_RIGGER_DEAD_FEAR_03_15"); //Samospe³niaj¹ca siê przepowiednia.
                };
            };
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_00_15"); //Nie bardzo wiem, co dalej.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_01_15"); //Jestem ostatnim, którego widziano z Baronem. Bêd¹ zadawaæ pytania.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_02_15"); //Mo¿e poproszê pustelnika o nocleg?
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_03_15"); //A jutro jakoœ siê st¹d wydostanê. £ódŸ mam.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_ALONE_04_15"); //Ale to ju¿ zupe³nie inna historia...
        } else {
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_00_15"); //Pozostaje pytanie, co dalej.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_01_05"); //Co dalej? Jutro zdecydujemy! Ciemno siê robi.
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_02_05"); //Patrz, s³oñce ju¿ zachodzi. Albo wracamy teraz do obozu, albo œpimy na statku!
            AI_Output(hero, hero, "DIA_RIGGER_OUTRO_CS_PC_ENDING_WITH_RIGGER_03_15"); //No tak. A to, co bêdzie dalej, to ju¿ zupe³nie inna historia...
        };
    } else {
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_MISSION_COMPLETED_00_10"); //Moja misja zakoñczy³a siê powodzeniem.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_MISSION_COMPLETED_01_10"); //Odzyska³em kontrolê nad artefaktem, choæ przysz³o za to drogo zap³aciæ.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_MISSION_COMPLETED_02_10"); //Statek. Za³oga.
        if Final_RiggerDestiny != RIGGER_DESTINY_SURVIVED
        {
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_RIGGERS_DEATH_00_10"); //Nie wszystkim wystarczy³o hartu ducha. I nie wszyscy prze¿yli ten dzieñ.
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_RIGGERS_DEATH_01_10"); //Artefakt jest niebezpieczny. Wydarzenia tego wieczoru znów o tym przypomnia³y.
        } else {
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_TEAM_ALIVE_00_10"); //Za³ogê zebrano w poœpiechu, a jednak trafili do niej sami godni ludzie.
            AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_TEAM_ALIVE_01_10"); //Artefakt jest niebezpieczny, ale zdo³ali zachowaæ zdrowy rozs¹dek.
        };
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_00_10"); //Z moc¹ artefaktu nale¿a³o obchodziæ siê ostro¿niej.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_01_10"); //Bez statku trudno bêdzie dostarczyæ go do stolicy.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_02_10"); //Ale muszê to zrobiæ.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_03_10"); //Król postawi³ na magiê. Pod wzglêdem si³y orkowie nas przewy¿szaj¹.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_04_10"); //Ca³a magiczna ruda wydobywana w królestwie ma trafiæ do stolicy.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_05_10"); //Tak samo wszystkie artefakty, w których magowie wyczuwaj¹ moc.
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_06_10"); //Zwyciê¿ymy. Mo¿e nie jutro ani za tydzieñ, ale zwyciê¿ymy!
        AI_Output(hero, hero, "DIA_BARON_OUTRO_CS_B_ENDING_07_10"); //Ale to ju¿ zupe³nie inna historia...
    };
    AI_Function(hero, MIS_Final_FinishCutscene);
};
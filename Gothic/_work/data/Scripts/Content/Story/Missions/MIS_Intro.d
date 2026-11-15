

instance DIA_Baron_Criminal (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_Criminal_Condition;
	information	= DIA_Baron_Criminal_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Baron_Criminal_Condition()
{
	return !ArrivedToReefCoast;
};

func void DIA_Baron_Criminal_Info()
{

    VAR C_NPC Guard;
    VAR C_NPC SayToGuard;
    VAR C_NPC SayToBaron;
    VAR C_NPC Criminal;

    Guard = Hlp_GetNpc(NPC_Guard);
    SayToGuard = Hlp_GetNpc(PC_Hero);
    SayToBaron = Hlp_GetNpc(PC_Hero);
    Baron = Hlp_GetNpc(NPC_Baron);
    Criminal = Hlp_GetNpc(PC_Hero);

    Wld_SendTrigger ("DOOR_GUARD");

    AI_TurnToNpc(Baron, Guard);
    AI_TurnToNpc(Guard, Baron);

    AI_GotoWP(Criminal, "BALCONY_HERO");
    AI_TurnToNpc(Criminal, Baron);
    AI_WaitTillEnd(Guard, Criminal);
    AI_WaitTillEnd(Baron, Criminal);

    AI_Output(Guard, SayToBaron, "DIA_BARON_CRIMINAL_00_06"); //Panie, przyprowadzi³em przestêpcê zgodnie z rozkazem!
    AI_WaitTillEnd(Baron, Guard);
    AI_WaitTillEnd(Criminal, Guard);

    AI_Output(hero, Baron, "DIA_BARON_CRIMINAL_01_15"); //Nie jestem przestêpc¹!
    AI_TurnToNpc(Baron, Criminal);
    AI_Output(Baron, Criminal, "DIA_BARON_CRIMINAL_02_10"); //Cisza! Z tob¹ jeszcze porozmawiam.

    AI_TurnToNpc(Baron, Guard);
    AI_Output(Baron, SayToGuard, "DIA_BARON_CRIMINAL_03_10"); //Przeka¿ kapitanowi, ¿e grzywna za tego obdartusa zosta³a zap³acona. Odpokutuje prac¹.
    AI_TurnToNpc(Baron, Criminal);
    AI_Output(Baron, Criminal, "DIA_BARON_CRIMINAL_04_10"); //W³aœnie wybieram siê na polowanie. Ktoœ musi dŸwigaæ ca³y ten ciê¿ar.
    AI_WaitTillEnd(Guard, Baron);
    AI_Output(Guard, SayToBaron, "DIA_BARON_CRIMINAL_05_06"); //Ale¿ panie, kapitan mia³ go wys³aæ do kopalni z porannym konwojem!
    AI_WaitTillEnd(Baron, Guard);
    AI_TurnToNpc(Baron, Guard);
    AI_Output(Baron, SayToGuard, "DIA_BARON_CRIMINAL_06_10"); //Powiedzia³em, ¿e idzie ze mn¹! Chyba ¿e kapitan chce podwa¿yæ moje s³owo? Odmaszerowaæ!
    AI_WaitTillEnd(Guard, Baron);
    AI_Output(Guard, SayToBaron, "DIA_BARON_CRIMINAL_07_06"); //Rozkaz!

    // guard leaves
    AI_SetWalkmode(Guard,	NPC_RUN);
    AI_GotoWP(Guard, "WP_GUARD_ROOM_01");
    Npc_ExchangeRoutine		(Guard, "leave");
    AI_ContinueRoutine  (Guard);

    AI_TurnToNpc(Baron, Criminal);

    Info_ClearChoices	(DIA_Baron_Criminal);
    Info_AddChoice		(DIA_Baron_Criminal,"Proszê, niech mi pan pozwoli wyjaœniæ! Nie jestem przestêpc¹!",DIA_Baron_Intro);
};


func void DIA_Baron_Intro()
{
    Log_CreateTopic(TOPIC_GLOBAL, LOG_MISSION);
    Log_SetTopicStatus(TOPIC_GLOBAL, LOG_RUNNING);

    AI_Output(other, self, "DIA_BARON_CRIMINAL_08_15"); //Proszê, niech mi pan pozwoli wyjaœniæ! Nie jestem przestêpc¹!
    AI_Output(self, other, "DIA_BARON_CRIMINAL_09_10"); //Mam gdzieœ, co tam nabroi³eœ. To bez znaczenia.

    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_00_10"); //Twój „przyjaciel” mówi³ mi, ¿e jesteœ doœwiadczonym bosmanem. Podobno potrafisz przeprowadziæ ³ódŸ nawet w sztormie.
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_01_15"); //Chyba tak. Tylko ¿e w kajdanach ciê¿ko siê steruje.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_02_10"); //Na twoim miejscu darowa³bym sobie ¿arty. Mogê jednak ul¿yæ twojej doli.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_03_10"); //Tak siê sk³ada, ¿e potrzebujê pomocy doœwiadczonych marynarzy. A tu nie ma ich zbyt wielu.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_04_10"); //Mam dla ciebie propozycjê. Pomo¿esz mi przeprowadziæ ³ódŸ przez rafy, a ja zdejmê z ciebie zarzuty.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_05_10"); //Mam nadziejê, ¿e odpowiadaj¹ ci te warunki?
    AI_LogToDiary(TOPIC_GLOBAL, "Mam szansê wydostaæ siê spod stra¿y! Baron obiecuje zdj¹æ ze mnie zarzuty, jeœli przeprowadzê ³ódŸ przez rafy. Mówi, ¿e potrzebuje doœwiadczonych marynarzy. Ciekawe, gdzie siê podziali wszyscy inni „doœwiadczeni marynarze” i czemu pad³o na mnie.");

	Info_ClearChoices	(DIA_Baron_Criminal);

	Info_AddChoice		(DIA_Baron_Criminal,"(ZGODA) Nie spieszno mi do kopalni.",DIA_Baron_Intro_Accepted);
    Info_AddChoice		(DIA_Baron_Criminal,"(ODMOWA) Wolê trafiæ do kopalni.",DIA_Baron_Intro_Declined);
    Info_AddChoice		(DIA_Baron_Criminal,"Ale po co wyp³ywaæ ³odzi¹ w sztorm?",DIA_Baron_Intro_Storm);
    Info_AddChoice		(DIA_Baron_Criminal,"£ódŸ? Rafy? Polujemy na rekiny?",DIA_Baron_Intro_Hunt);
    Info_AddChoice		(DIA_Baron_Criminal,"Mój przyjaciel? O kim mówisz?",DIA_Baron_Intro_Rigger);
};

func void DIA_Baron_Intro_Rigger()
{
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_RIGGER_00_15"); //Mój przyjaciel? O kim mówisz?
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_RIGGER_01_10"); //Marynarz od olinowania, przezywaj¹ go Wêze³. Ju¿ czeka przy ³odzi. To on ciê poleci³.
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_RIGGER_02_10"); //Podziêkuj mu. Gdyby mi nie podsun¹³ pomys³u, ¿eby ciê odebraæ stra¿y, wys³aliby ciê do kopalni. Takie czasy, nikomu nie jest lekko.
};

func void DIA_Baron_Intro_Hunt()
{
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_HUNT_00_15"); //£ódŸ? Rafy? Polujemy na rekiny?
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_HUNT_01_10"); //Polowanie to przykrywka. Mam inny cel. Muszê siê przedostaæ przez rafy. Z tego, co s³ysza³em, potrafisz przeprowadziæ ³ódŸ nawet w sztormie.
};

func void DIA_Baron_Intro_Storm()
{
    AI_Output(other, self, "DIA_BARON_MISSION_INTRO_STORM_00_15"); //Ale po co wyp³ywaæ ³odzi¹ w sztorm? Niejedno ju¿ widzia³em, ale jeœli mo¿na przeczekaæ na l¹dzie...
    AI_Output(self, other, "DIA_BARON_MISSION_INTRO_STORM_01_10"); //Nie ma na to czasu. Ruszamy natychmiast. Na miejscu wyjaœniê ci szczegó³y.
};

func void DIA_Baron_Intro_Declined()
{
    AI_Output(other, self, "DIA_BARON_MISSION_DECLINED_00_15"); //Niby nie mam wielkiego wyboru... Ale wolê trafiæ do kopalni.
    AI_Output(self, other, "DIA_BARON_MISSION_DECLINED_01_10"); //Szkoda, ¿e tak krótko siê znaliœmy.
    AI_Output(self, other, "DIA_BARON_MISSION_DECLINED_02_10"); //Znajdê kogoœ na twoje miejsce. Ale to ju¿ zupe³nie inna historia.
    AI_StopProcessInfos(self);
    AI_StartState(self, ZS_PlayCreditsAndExit, 1, "");
};

func void ZS_PlayCreditsAndExit()
{
    PlayVideo("Credits.bik");
    ExitGame();
};

func void DIA_Baron_Intro_Accepted()
{
    VAR C_NPC Guard;	Guard = Hlp_GetNpc(NPC_Guard);

    Info_ClearChoices	(DIA_Baron_Criminal);

    AI_Output(other, self, "DIA_BARON_MISSION_ACCEPTED_00_15"); //Niby nie mam wielkiego wyboru... Nie spieszno mi do kopalni.
    AI_Output(self, other, "DIA_BARON_MISSION_ACCEPTED_01_10"); //Mam to uznaæ za zgodê?
    AI_Output(other, self, "DIA_BARON_MISSION_ACCEPTED_02_15"); //Tak, zgadzam siê.
    AI_Output(self, other, "DIA_BARON_MISSION_ACCEPTED_03_10"); //Masz. Zaznaczy³em nasz cel na mapie. Wyznacz trasê.
    AI_LogToDiary(TOPIC_GLOBAL, "G³upio by³oby odmówiæ. Baron da³ mi mapê z zaznaczonym celem. Godzina, mo¿e dwie drogi st¹d morzem. Ka¿e odbijaæ natychmiast. Obyœmy tylko nie poszli na dno. Gdzie mu tak spieszno w taki sztorm?");

    AI_ReadFakeMap(hero, 1);

    AI_Output(other, self, "DIA_BARON_MISSION_ACCEPTED_04_15"); //Nie bêdzie ³atwo. Ale w ¿yciu zdarza³o mi siê ryzykowaæ wiêcej.
    AI_Output(self, other, "DIA_BARON_MISSION_ACCEPTED_05_10"); //W takim razie szykuj siê, zaraz odbijamy. Za mn¹!

    AI_StopProcessInfos(self);

    Npc_ExchangeRoutine(self, "departure");
    Wld_SendTrigger("DOOR_GUARD_MOVER"); // force lock the door behind
    AI_Teleport(Guard, "WP_GUARD_ROOM_02");

};

// Finish the dialogue and its ZS_Talk cleanup before unloading its NPCs.
func void MIS_Intro_TransitionToCoast()
{
    if (!InfoManager_HasFinished()) { return; };
    if (Npc_IsInState(Rigger, ZS_Talk)) { return; };
    if (hero.aivar[AIV_INVINCIBLE]) { return; };
    if (hero.aivar[AIV_IMPORTANT]) { return; };

    FF_Remove(MIS_Intro_TransitionToCoast);
    DepartedForReef = true;
    AI_Teleport(hero, "TO_REEFCOAST");
};

instance DIA_Rigger_Hello (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_Hello_Condition;
	information	= DIA_Rigger_Hello_Info;
	permanent	= 0;
	important 	= 1;
    description = "WêŸle! Wiedzia³em, ¿e to ty.";
};

func int DIA_Rigger_Hello_Condition()
{
	return !ArrivedToReefCoast;
};

func void DIA_Rigger_Hello_Info()
{
    var int distToBaron;
    var string debugMsg;
    distToBaron = Npc_GetDistToNpc(self, Baron);

    debugMsg = ConcatStrings("Distance to Baron: ", IntToString(distToBaron));
    PrintDebug(debugMsg);
    // PrintScreen (debugMsg, -1, -1, "font_old_10_white.tga", 10);

    if (Npc_IsDead(Baron) || distToBaron > 3000)
    {
        AI_Output(other, self, "DIA_RIGGER_RIGGER_HELLO_NO_BARON_00_15"); //WêŸle! Wiedzia³em, ¿e to ty.
        AI_Output(self, other, "DIA_RIGGER_RIGGER_HELLO_NO_BARON_01_05"); //No jasne. A gdzie Baron?
        AI_Output(other, self, "DIA_RIGGER_RIGGER_HELLO_NO_BARON_02_15"); //Baron? A po co nam Baron? ChodŸ, pop³ywamy ³odzi¹!
        AI_Output(self, other, "DIA_RIGGER_RIGGER_HELLO_NO_BARON_03_05"); //No to w drogê!
        AI_StopProcessInfos(self);
        AI_StartState(self, ZS_PlayCreditsAndExit, 1, "");
    }
    else
    {
        if (distToBaron > 1000)
        {
            Npc_ExchangeRoutine(Baron, "departure_stay");
            AI_WaitTillEnd(hero, Baron);
            PrintDebug("Baron is too far away, force teleport!");
            // PrintScreen ("Baron is too far away, force teleport!", -1, -1, "font_old_10_white.tga", 10);
            Npc_ClearAIQueue(Baron);
            AI_ContinueRoutine  (Baron);
            AI_StandUpQuick(Baron);
            AI_Teleport(Baron, "BAY_03");
            //AI_GotoWP(Baron, "BAY_03");
        };

        AI_Output(hero, self, "DIA_RIGGER_RIGGER_HELLO_00_15"); //WêŸle! Wiedzia³em, ¿e to ty.
        AI_Output(self, hero, "DIA_RIGGER_RIGGER_HELLO_01_05"); //No jasne. Wisisz mi przecie¿ za picie. Jak mi oddasz, jak bêdziesz gni³ w lochu? Albo, co gorsza, odp³yniesz do Khorinis.
        AI_Output(self, hero, "DIA_RIGGER_RIGGER_HELLO_02_05"); //£ódŸ wytrzyma, sprawdzi³em. A ty, gotowy?
        AI_Output(hero, self, "DIA_RIGGER_RIGGER_HELLO_03_15"); //Wszystko dzieje siê trochê chaotycznie. Ale chyba nie mam wyboru.
        AI_LogToDiary(TOPIC_GLOBAL, "Mój znajomy Wêze³ te¿ bierze w tym udzia³. Zabra³ liny, wiêc pewnie trzeba bêdzie siê gdzieœ wspinaæ. Jak zwykle. W koñcu to jego specjalnoœæ.");
        AI_WaitTillEnd(Baron, hero);
        AI_TurnToNpc(Baron, hero);
        AI_Output(Baron, hero, "DIA_RIGGER_RIGGER_HELLO_04_10"); //Doœæ gadania! Spuœæcie ³ódŸ na wodê! Do roboty!
        AI_Wait(hero, 5);

        AI_StopProcessInfos(self);
        FF_ApplyOnceExt(MIS_Intro_TransitionToCoast, 100, -1);
    };
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Intro()
{
    MIS_Debug_SetKnowsInfo(DIA_Baron_Criminal, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_Hello, FALSE);

    DepartedForReef = false;
    ArrivedToReefCoast = FALSE;
};

func void MIS_Debug_Finish_Intro()
{
    DepartedForReef = true;
    ArrivedToReefCoast = TRUE;
    MIS_Debug_SetKnowsInfo(DIA_Baron_Criminal, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_Hello, TRUE);
};

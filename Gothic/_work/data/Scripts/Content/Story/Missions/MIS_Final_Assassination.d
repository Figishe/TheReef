// ------------------ Assassination ending -------------------

instance DIA_Rigger_AssassinationSayPassword (C_INFO)
{
    npc = NPC_Rigger;
    nr = 1;
    condition = DIA_Rigger_AssassinationSayPassword_Condition;
    information = DIA_Rigger_AssassinationSayPassword_Info;
    permanent = false;
    important = false;
    description = "Mewy siê dr¹.";
};

func int DIA_Rigger_AssassinationSayPassword_Condition()
{
	return MIS_Final_CanSayAssassinationPassword();
};

func void DIA_Rigger_AssassinationSayPassword_Info()
{
	MIS_Final_SayAssassinationPassword();
	MIS_Final_EndGrottoDialogue();
	AI_DrawWeapon(hero);
	AI_Function(hero, MIS_Final_OutroStartBaronFightWithRigger);
};

instance DIA_Rigger_AssassinationBaronDead (C_INFO)
{
    npc = NPC_Rigger;
    nr = 0;
    condition = DIA_Rigger_AssassinationBaronDead_Condition;
    information = DIA_Rigger_AssassinationBaronDead_Info;
    permanent = false;
    important = true;
};

func int DIA_Rigger_AssassinationBaronDead_Condition()
{
    return Final_BaronFightResolved
        && Npc_IsDead(Baron)
        && !Npc_IsDead(self)
        && !Final_LastCutsceneStarted;
};

func void MIS_Final_EndBaronDeadDialogue(var int decision)
{
    Info_ClearChoices(DIA_Rigger_AssassinationBaronDead);
    AI_StopProcessInfos(self);
    MIS_Final_QueueWinchScene(decision);
};

func void DIA_Rigger_AssassinationSuccessNeutralDrop_Info()
{
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_DROP_00_15"); //Zrzuæmy to na dno i po sprawie.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_DROP_01_15"); //Zobaczymy, czy to coœ naprawdê uspokoi morze. Nie mam ochoty czekaæ tu kolejnych trzech dni na pogodê.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_DROP_02_05"); //Jak chcesz.
    MIS_Final_EndBaronDeadDialogue(EGG_DROPPED);
};

func void DIA_Rigger_AssassinationSuccessNeutralLower_Info()
{
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_LOWER_00_15"); //Opuœcimy je do wody, tak jak chcia³ Baron.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_LOWER_01_15"); //Zobaczymy, czy to coœ naprawdê uspokoi morze. I czy da siê je przyczepiæ do ³odzi.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_LOWER_02_05"); //Jak chcesz.
    MIS_Final_EndBaronDeadDialogue(EGG_LOWERED);
};

func void DIA_Rigger_AssassinationBaronDead_Info()
{
    AI_RemoveWeapon(hero);
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_00_05"); //I po wszystkim.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_01_15"); //I co teraz?
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_02_05"); //Zrzucimy cia³o do wody. Niech ryby maj¹ ucztê.

    if RiggerMoral_IsNeutral()
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_REWARD_GONE_00_05"); //Czyli nie uwierzy³eœ, ¿e Baron oczyœci ciê z zarzutów?
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_REWARD_GONE_01_15"); //Po prostu nas wykorzysta³. Tylko mi nie mów, ¿e uwierzy³eœ w te góry z³ota.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_REWARD_GONE_02_05"); //No tak, od pocz¹tku coœ tu œmierdzia³o. Z ka¿d¹ chwil¹ grzêŸliœmy w tym bagnie coraz g³êbiej.
    };

    if LoadedToReefOutro
    {
        AI_StopProcessInfos(self);
        Npc_ExchangeRoutine(self, "outro_baron_dead");
        return;
    };

    if RiggerMoral_IsGreedy()
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_00_05"); //A to cholerstwo przyczepimy do ³odzi, tak jak chcia³ Baron.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_01_05"); //Tylko ostro¿nie!
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_02_15"); //I dok¹d je zabierzemy?
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_03_05"); //Szczerze? Jeszcze nie wiem.
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_04_15"); //Zabiæ cz³owieka by³eœ gotów, a co z tym zrobiæ, to ju¿ nie wiesz.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_05_05"); //Kupiec siê znajdzie, o to siê nie martw!
        MIS_Final_EndBaronDeadDialogue(EGG_LOWERED);
    }
    else if RiggerMoral_IsScared()
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_00_05"); //A to cholerstwo zrzucimy na dno!
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_01_05"); //Nic dobrego nam nie przyniesie.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_02_05"); //Wyci¹gnêli je z morza i tam jego miejsce. Czymkolwiek jest.
        MIS_Final_EndBaronDeadDialogue(EGG_DROPPED);
    }
    else
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_00_05"); //To co teraz zrobimy z tym jajem?
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_01_05"); //Wiesz co, ty zdecyduj. Sam ju¿ nie wiem.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_02_05"); //To coœ musi byæ sporo warte, ale nawet ca³y statek sobie z tym nie poradzi³.
        Info_ClearChoices(DIA_Rigger_AssassinationBaronDead);
        Info_AddChoice(DIA_Rigger_AssassinationBaronDead, "Zrzuæmy to na dno i po sprawie.", DIA_Rigger_AssassinationSuccessNeutralDrop_Info);
        Info_AddChoice(DIA_Rigger_AssassinationBaronDead, "Opuœcimy je do wody, tak jak chcia³ Baron.", DIA_Rigger_AssassinationSuccessNeutralLower_Info);
    };
};

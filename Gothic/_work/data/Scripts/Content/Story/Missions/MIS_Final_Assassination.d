// ------------------ Assassination ending -------------------

instance DIA_Rigger_AssassinationSayPassword (C_INFO)
{
    npc = NPC_Rigger;
    nr = 1;
    condition = DIA_Rigger_AssassinationSayPassword_Condition;
    information = DIA_Rigger_AssassinationSayPassword_Info;
    permanent = false;
    important = false;
    description = "Чайки орут.";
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
    AI_StopProcessInfos(self);
    MIS_Final_QueueWinchScene(decision);
};

func void DIA_Rigger_AssassinationBaronDead_Info()
{
    AI_RemoveWeapon(hero);
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_00_05"); //Вот и все.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_01_15"); //И что теперь?
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_02_05"); //Сбросим тело в воду. Пусть кормит рыб.

    if RiggerMoral_IsNeutral()
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_REWARD_GONE_00_05"); //А ты, выходит, не поверил обещаниям Барона снять с тебя обвинения?
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_REWARD_GONE_01_15"); //Да он просто использовал нас. Только не говори, что ты сам поверил в эти золотые горы.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_REWARD_GONE_02_05"); //Да, все это крайне сомнительно. С каждой минутой будто все больше вязли в этом болоте.
    };

    if LoadedToReefOutro
    {
        AI_StopProcessInfos(self);
        FF_ApplyOnceExt(MIS_Final_StageOutroDeckAfterFight, 0, -1);
        return;
    };

    if RiggerMoral_IsGreedy()
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_00_05"); //А эту хрень зацепим за лодку, как Барон хотел.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_01_05"); //Только осторожно!
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_02_15"); //И куда ее?
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_03_05"); //Честно? Я пока сам не придумал.
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_04_15"); //Человека готов убить, а что с ней делать - не знаешь.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_05_05"); //Да покупатель найдется, ты не беспокойся!
        MIS_Final_EndBaronDeadDialogue(EGG_LOWERED);
    }
    else if RiggerMoral_IsScared()
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_00_05"); //А эту хрень сбросим на дно!
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_01_05"); //Ничего хорошего она не принесет.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_02_05"); //Ее из моря вытащили - там ей и место. Что бы это ни было.
        MIS_Final_EndBaronDeadDialogue(EGG_DROPPED);
    }
    else
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_00_05"); //Так и что теперь будем делать с этим яйцом?
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_01_05"); //Решай ты. Я что-то запутался уже, то ли бояться его стоит, то ли красть.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_02_05"); //Штука явно ценная, но с ней вон и целый корабль не совладал.
    };
};

func int MIS_Final_NeutralWinchChoice_Condition()
{
    return Final_BaronFightResolved
        && !LoadedToReefOutro
        && Final_EggDecision == EGG_STILL_HANGING
        && Npc_KnowsInfo(hero, DIA_Rigger_AssassinationBaronDead)
        && RiggerMoral_IsNeutral();
};

instance DIA_Rigger_AssassinationSuccessNeutralDrop (C_INFO)
{
    npc = NPC_Rigger;
    nr = 1;
    condition = MIS_Final_NeutralWinchChoice_Condition;
    information = DIA_Rigger_AssassinationSuccessNeutralDrop_Info;
    permanent = false;
    important = false;
    description = "Сбросим эту штуку в воду, да и всё.";
};

func void DIA_Rigger_AssassinationSuccessNeutralDrop_Info()
{
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_DROP_00_15"); //Сбросим эту штуку в воду, да и все.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_DROP_01_15"); //Может, шторм и правда прекратится. Хоть спокойно уйдем отсюда морем.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_DROP_02_05"); //Воля твоя.
    MIS_Final_EndBaronDeadDialogue(EGG_DROPPED);
};

instance DIA_Rigger_AssassinationSuccessNeutralLower (C_INFO)
{
    npc = NPC_Rigger;
    nr = 2;
    condition = MIS_Final_NeutralWinchChoice_Condition;
    information = DIA_Rigger_AssassinationSuccessNeutralLower_Info;
    permanent = false;
    important = false;
    description = "Спустим в воду, ровно как Барон хотел.";
};

func void DIA_Rigger_AssassinationSuccessNeutralLower_Info()
{
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_LOWER_00_15"); //Спустим в воду, ровно как Барон хотел.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_LOWER_01_15"); //Может, шторм и правда прекратится. Тогда его и к лодке сможем подцепить.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_LOWER_02_05"); //Воля твоя.
    MIS_Final_EndBaronDeadDialogue(EGG_LOWERED);
};
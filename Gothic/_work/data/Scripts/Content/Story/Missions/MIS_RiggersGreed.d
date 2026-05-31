var int RiggerFoolBaronAnswered;

instance DIA_Rigger_TripleSalary (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_TripleSalary_Condition;
	information	= DIA_Rigger_TripleSalary_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_TripleSalary_Condition()
{
	if !(Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
	{
		return FALSE;
	};

    if (Npc_GetDistToNpc(self, Baron) < Dist_RiggerFarEnoughFromBaronForPrivate)
    {
        return FALSE;
    };

    if (Npc_GetDistToNpc(self, hero) > 250)
    {
        return FALSE;
    };

    return TRUE;
};

func void DIA_Rigger_TripleSalary_Info()
{

	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_00_05"); //Ты многое пропустил, пока был под стражей.
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_01_05"); //Я расскажу тебе, что было в порту на неделе. Корабль Барона куда-то снаряжали.
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_02_05"); //Матросы, которых на него взяли, как-то неохотно рассказывали о рейсе. Да что уж там! Как будто им языки повырывали всем.
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_03_05"); //А одного в кабаке напоили - так он сказал, что им за трехдневный рейс заплатили как за две недели!
	AI_Output(hero, self, "DIA_RIGGER_TRIPLE_SALARY_04_15"); //Интересно. Что же они такое перевозили?
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_05_05"); //А знаешь, что еще интересно? Три дня с отплытия уже прошло. Корабль не вернулся. И я вот думаю - а не тот ли мы корабль ищем?
};


instance DIA_Rigger_HiringConcerns (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 4;
	condition	= DIA_Rigger_HiringConcerns_Condition;
	information	= DIA_Rigger_HiringConcerns_Info;
	permanent	= 1;
	important 	= 0;
    description = "Тебя не смущает, что Барон взял именно нас?";
};

func int DIA_Rigger_HiringConcerns_Condition()
{
	if !(Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
	{
		return FALSE;
	};

    if (Npc_GetDistToNpc(self, Baron) < Dist_RiggerFarEnoughFromBaronForPrivate)
    {
        return FALSE;
    };

    return TRUE;
};

func void DIA_Rigger_HiringConcerns_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_RIGGER_NO_CONCERNS_00_15"); //Тебя не смущает, что Барон взял именно нас?
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_NO_CONCERNS_01_05"); //Ты о том, готов ли я был пойти на дело, несмотря на то, что он неохотно раскрывает детали?
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_NO_CONCERNS_02_05"); //Знаешь, я тебе так скажу. За деньги - да.
};


instance DIA_Rigger_RiggerPayment (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 4;
	condition	= DIA_Rigger_RiggerPayment_Condition;
	information	= DIA_Rigger_RiggerPayment_Info;
	permanent	= 1;
	important 	= 0;
    description = "Как ты ввязался в эту авантюру?";
};

func int DIA_Rigger_RiggerPayment_Condition()
{
	if !(Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
	{
		return FALSE;
	};

    if (Npc_GetDistToNpc(self, Baron) < Dist_RiggerFarEnoughFromBaronForPrivate)
    {
        return FALSE;
    };

    return TRUE;
};

func void DIA_Rigger_RiggerPayment_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_RIGGER_PAYMENT_00_15"); //Как ты ввязался в эту авантюру?
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_PAYMENT_01_05"); //Все просто. Барон обещал мне кучу золота.
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_PAYMENT_02_05"); //А всего-то надо веревки прокинуть да путь проложить.
};

instance DIA_Rigger_FoolBaron (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_FoolBaron_Condition;
	information	= DIA_Rigger_FoolBaron_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Rigger_FoolBaron_Condition()
{
	if (!Npc_KnowsInfo(hero, DIA_Baron_RoadRockslideObserve))
	{
		return FALSE;
	};

	if (Npc_GetDistToNpc(Rigger, Baron) < Dist_RiggerFarEnoughFromBaronForPrivate)
	{
		return FALSE;
	};

	return TRUE;
};

func void DIA_Rigger_FoolBaron_Info()
{
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_00_05"); //Слушай, приятель, мне все меньше нравится, как Барон ведет это дело.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_01_05"); //Он знает больше, чем говорит. А мы лезем первыми, пока он там сзади со своим арбалетом наготове.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_02_05"); //Мы и вдвоем доберемся до корабля и заберем все! Зачем он нам?
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_03_15"); //Если ты не понял, он обещал мне свободу. Я не хотел бы остаток жизни провести в шахте, если план сорвется.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_04_05"); //Свободу? Так ты уже не под стражей! Бери свою долю да и все!
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_05_05"); //Зачем тебе пустые обещания? Думаешь, ему есть до тебя дело? Думаешь, тебя не отправят на рудники, когда ты перестанешь быть нужен?

	Info_ClearChoices(DIA_Rigger_FoolBaron);
	Info_AddChoice(DIA_Rigger_FoolBaron, "(СОГЛАСИЕ) Может, ты и прав.", DIA_Rigger_FoolBaronAgree);
	Info_AddChoice(DIA_Rigger_FoolBaron, "(НЕЙТРАЛИТЕТ) Я предпочту синицу в руках.", DIA_Rigger_FoolBaronDecline);
};

func void DIA_Rigger_FoolBaronAgree()
{
	Info_ClearChoices(DIA_Rigger_FoolBaron);
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_AGREE_01_05"); //Я рад, что мы понимаем друг друга.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_AGREE_02_05"); //Не будем делать резких движений. Кто знает? Может, никакого корабля и вовсе нет?
	AI_StopProcessInfos(Rigger);
};

func void DIA_Rigger_FoolBaronDecline()
{
	Info_ClearChoices(DIA_Rigger_FoolBaron);
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_DECLINE_00_15"); //Я предпочту синицу в руках.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_DECLINE_01_05"); //Ладно, я понял твою позицию. Но ты поразмысли над моими словами.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_DECLINE_02_05"); //Ведь твоя синица - это лишь слово барона.
	RiggerFoolBaronAnswered = TRUE;
	AI_StopProcessInfos(Rigger);
};

// Story debug hooks
func void MIS_Debug_Clear_RiggersGreed()
{
    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_HiringConcerns, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_RiggerPayment, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_FoolBaron, FALSE);

    RiggerFoolBaronAnswered = FALSE;
};

func void MIS_Debug_Finish_RiggersGreed()
{
    MIS_Debug_Finish_Arrival();
    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_FoolBaron, TRUE);
    RiggerFoolBaronAnswered = TRUE;
};

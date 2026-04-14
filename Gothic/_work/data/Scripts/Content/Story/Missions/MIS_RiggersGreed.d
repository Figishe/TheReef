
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
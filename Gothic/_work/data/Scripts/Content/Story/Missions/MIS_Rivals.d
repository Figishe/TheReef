instance DIA_Vagrant1_RivalsFirstMeet (C_INFO)
{
	npc         = NPC_Vagrant1;
	nr          = 1;
	condition   = DIA_Vagrant1_RivalsFirstMeet_Condition;
	information = DIA_Vagrant1_RivalsFirstMeet_Info;
	permanent   = FALSE;
	important   = TRUE;
};

func int DIA_Vagrant1_RivalsFirstMeet_Condition()
{
	return TRUE;
};

func void DIA_Vagrant1_RivalsFirstMeet_Info()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_Vagrant1);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_Vagrant2);

	TRIA_Invite(Vagrant2);
	TRIA_Start();

	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_00_07"); //Постой-ка! Вот это да, а я думал тут никого и нет.
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_FIRST_MEET_01_15"); //Честно говоря, я тоже так думал.
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_02_07"); //А мы...

	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_03_12"); //А мы охотимся тут! Места тут дикие, зверья много непуганного.

	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_04_07"); //Мы-то когда сюда двинули - видим, корабль на скале!
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_FIRST_MEET_05_07"); //А ты, что ли, выживший с корабля?

	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "Я не с корабля. Но как раз вот хочу добраться до него.", DIA_Vagrant1_RivalsHeroLegendTruth);
	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "Я не с корабля. Так, случайно здесь оказался.", DIA_Vagrant1_RivalsHeroLegendNaive);
	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "Да, мне удалось уцелеть при крушении.", DIA_Vagrant1_RivalsHeroLegendSurvived);
};

func void DIA_Vagrant1_RivalsStartAttack()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_Vagrant1);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_Vagrant2);

	Npc_SetPermAttitude(Vagrant1, ATT_HOSTILE);
	Npc_SetPermAttitude(Vagrant2, ATT_HOSTILE);
	Npc_SetTarget(Vagrant1, hero);
	Npc_SetTarget(Vagrant2, hero);

	AI_StopProcessInfos(Vagrant1);
	AI_StopProcessInfos(Vagrant2);
	AI_StartState(Vagrant1, ZS_Attack, 0, "");
	AI_StartState(Vagrant2, ZS_Attack, 0, "");
};

func void DIA_Vagrant1_RivalsAttackHeroInCamp()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_Vagrant1);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_Vagrant2);

	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);

	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_00_07"); //Вот так, значит?
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_01_07"); //Ну что?

	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_ATTACK_HERO_IN_CAMP_02_12"); //Пора кончать с этим.

	TRIA_Finish();
	AI_Function(hero, DIA_Vagrant1_RivalsStartAttack);
};

func void DIA_Vagrant1_RivalsHeroLegendTruth()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_TRUTH_00_15"); //Я не с корабля. Но как раз вот хочу добраться до него.
	DIA_Vagrant1_RivalsAttackHeroInCamp();
};

func void DIA_Vagrant1_RivalsHeroLegendNaive()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_NAIVE_00_15"); //Я не с корабля. Так, случайно здесь оказался.
	DIA_Vagrant1_RivalsAttackHeroInCamp();
};

func void DIA_Vagrant1_RivalsHeroLegendSurvived()
{
	var C_NPC Vagrant1; Vagrant1 = Hlp_GetNpc(NPC_Vagrant1);
	var C_NPC Vagrant2; Vagrant2 = Hlp_GetNpc(NPC_Vagrant2);

	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_00_15"); //Да, мне удалось уцелеть при крушении.

	TRIA_Next(Vagrant1);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_01_07"); //И ни царапины! Вот это удача!

	TRIA_Next(Vagrant2);
	AI_Output(self, other, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_02_12"); //А что случилось-то с кораблем? И сколько вас еще выжило?
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_SURVIVED_03_15"); //Так вон шторм какой был! Нас и забросило на рифы.

	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "А выжило нас много. Повезло нам.", DIA_Vagrant1_RivalsHeroLegendWreckMoreSurvivors);
	Info_AddChoice(DIA_Vagrant1_RivalsFirstMeet, "А выжил я один. Повезло мне.", DIA_Vagrant1_RivalsHeroLegendWreckOnlySurvivor);
};

func void DIA_Vagrant1_RivalsHeroLegendWreckMoreSurvivors()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_MORE_SURVIVORS_00_15"); //А выжило нас много. Повезло нам.
	DIA_Vagrant1_RivalsAttackHeroInCamp();
};

func void DIA_Vagrant1_RivalsHeroLegendWreckOnlySurvivor()
{
	Info_ClearChoices(DIA_Vagrant1_RivalsFirstMeet);
	AI_Output(other, self, "DIA_VAGRANT1_RIVALS_HERO_LEGEND_WRECK_ONLY_SURVIVOR_00_15"); //А выжил я один. Повезло мне.
	DIA_Vagrant1_RivalsAttackHeroInCamp();
};

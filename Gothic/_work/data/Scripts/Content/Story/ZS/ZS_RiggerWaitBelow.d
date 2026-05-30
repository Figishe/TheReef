func void B_RiggerWaitBelow_SayHurryUp()
{
	var int hurryPhraseVariant;
	hurryPhraseVariant += 1;

	if (hurryPhraseVariant >= 5)
	{
		hurryPhraseVariant = 0;
	};

	if (hurryPhraseVariant == 0)
	{
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_WAIT_BELOW_00_05"); //Давай! Смелее!
	}
	else if (hurryPhraseVariant == 1)
	{
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_WAIT_BELOW_01_05"); //Спускайся!
	}
	else if (hurryPhraseVariant == 2)
	{
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_WAIT_BELOW_02_05"); //Давай сюда!
	}
	else if (hurryPhraseVariant == 3)
	{
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_WAIT_BELOW_03_05"); //Смелее!
	}
	else if (hurryPhraseVariant == 4)
	{
		AI_Output(Rigger, NULL, "DIA_RIGGER_SLOPE_RIGGER_WAIT_BELOW_04_05"); //Тут безопасно!
	};
};

func void ZS_RiggerWaitBelow()
{
	GuardPerception();
	Npc_PercEnable(self, PERC_ASSESSPLAYER, B_AssessSC);

	AI_StandUp(self);
	AI_SetWalkmode(self, NPC_WALK);
	AI_GotoWP(self, self.wp);
	AI_AlignToWP(self);
	AI_PlayAni(self, "T_STAND_2_LGUARD");

	self.aivar[AIV_ITEMFREQ] = Hlp_Random(4) + 4;
	Npc_SetStateTime(self, 0);
};

func int ZS_RiggerWaitBelow_Loop()
{
	if (Npc_GetDistToWP(self, self.wp) > PERC_DIST_DIALOG)
	{
		AI_GotoWP(self, self.wp);
	}
	else
	{
		B_SmartTurnToNpc(self, hero);

		if (!PathAboveAbyssHeroDown)
		&& (Npc_GetDistToNpc(self, hero) > PERC_DIST_DIALOG)
		&& (Npc_GetStateTime(self) >= self.aivar[AIV_ITEMFREQ])
		{
			B_RiggerWaitBelow_SayHurryUp();
			Npc_SetStateTime(self, 0);
			self.aivar[AIV_ITEMFREQ] = Hlp_Random(4) + 4;
		};
	};

	AI_Wait(self, 1);
	return LOOP_CONTINUE;
};

func void ZS_RiggerWaitBelow_End()
{
	AI_PlayAni(self, "T_LGUARD_2_STAND");
};

var int HarpiesAttackedCamp;
var int HeroDefeatedHarpiesInFortEarlier;

instance Harpie_Fort_1 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Fort_2 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Fort_3 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Camp_1 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Camp_2 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

func void MIS_Crossbow_StartHarpieAttackMonitor()
{
    FF_ApplyOnceExt(TRIGGER_HARPIE_ATTACK, 5000, -1);
};

func void MIS_Crossbow_StopHarpieAttackMonitor()
{
    FF_RemoveAll(TRIGGER_HARPIE_ATTACK);
};

func void TRIGGER_HARPIE_ATTACK()
{
    if (MIS_Headache_status != MIS_ACTIVE || HarpiesAttackedCamp) { return; };
    if (Npc_HasItems(hero, ItPl_HeadacheHerb) <= 0) { return; };

    var C_NPC fortHarpie1; fortHarpie1 = Hlp_GetNpc(Harpie_Fort_1);
    var C_NPC fortHarpie2; fortHarpie2 = Hlp_GetNpc(Harpie_Fort_2);

    LogOnscreen("TRIGGER_HARPIE_ATTACK");
    HarpiesAttackedCamp = true;
    MIS_Crossbow_StopHarpieAttackMonitor();
    HeroDefeatedHarpiesInFortEarlier = Npc_IsDead(fortHarpie1) || Npc_IsDead(fortHarpie2);

    Wld_InsertNpc(Harpie_Camp_1, "CAMP_HARPIE_01");
    Wld_InsertNpc(Harpie_Camp_2, "CAMP_HARPIE_02");

    if !Npc_IsDead(fortHarpie1)
    {
        AI_Teleport(fortHarpie1, "CAMP_HARPIE_02");
    };

    if !Npc_IsDead(fortHarpie2)
    {
        AI_Teleport(fortHarpie2, "CAMP_HARPIE_03");
    };

    if !(HeroDefeatedHarpiesInFortEarlier)
    {
        Wld_InsertItem(ItRw_Crossbow_Baron, "NEST_CROSSBOW");
        Npc_RemoveInvItem(Baron, ItRw_Crossbow_Baron);
		Baron.fight_tactic	=	FAI_HUMAN_STRONG;
        MIS_Crossbow_status = MIS_ACTIVE;
    };

    Npc_ExchangeRoutine(Rigger, "camp_harpie_attack");

    RunWorldTimeUntilFrozen(TIME_RAIN_END_H, TIME_RAIN_END_M);
};

instance DIA_Baron_PrepareHarpieAttackHook (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 100;
	condition	= DIA_Baron_PrepareHarpieAttackHook_Condition;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_PrepareHarpieAttackHook_Condition()
{
    if (MIS_Headache_status != MIS_ACTIVE || HarpiesAttackedCamp) { return false; };
	LogOnscreen("StartHarpieAttackMonitor");
	MIS_Crossbow_StartHarpieAttackMonitor(); // HOOK: side effect!
	return false;
};

// part of Ascent mission, placed here for linking fix
func void DIA_Rigger_AscentToMiddle_Info()
{
    MIS_Ascent_Level = 1;
    TRIA_Next(Rigger);
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_00_05"); //А я только закончил с лестницей, слышу - шум у лагеря.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_01_05"); //Ну я и рванул сюда!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_02_05"); //Ладно, я пойду прокладывать путь выше.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_03_05"); //Там уже придется цеплять веревки за сам риф.

    TRIA_Next(Baron);
    AI_TurnToNpc(self, Rigger);
    AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_04_10"); //Вперед. Нам нужно закончить до заката.

    TRIA_Next(Rigger);
    AI_TurnToNpc(self, hero);
    AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_05_05"); //Боцман, пойдем вместе, там помощь нужна.
    AI_LogToDiary(TOPIC_ASCENT, "Канат закрепил первую лестницу. Выше придется цеплять веревки за сам риф. Просит моей помощи.");
    Wld_SendTrigger("LADDER_L0_L1_MOVER");
    Npc_ExchangeRoutine(Rigger, "reef_level1_show_foliant");

    TRIA_Finish();
    AI_StopProcessInfos(self);
};

func void DIA_Baron_CrossbowHeadache_Info()
{
	AI_Output(self, other, "DIA_BARON_CROSSBOW_HEADACHE_00_10"); //И без того голова раскалывается, а тут еще эти твари!
	AI_Output(self, other, "DIA_BARON_CROSSBOW_HEADACHE_01_10"); //Ты нашел мне что-нибудь от головы?
	AI_Output(hero, self, "DIA_BARON_HERBS_DELIVERED_00_15"); //Я принес тебе целебных трав.
	AI_Output(self, other, "DIA_BARON_HERBS_DELIVERED_01_10"); //Ну наконец! Давай сюда.
	DIA_Baron_ReceiveHeadacheHerbs();
};


instance DIA_Baron_CrossbowStolen (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CrossbowStolen_Condition;
	information	= DIA_Baron_CrossbowStolen_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CrossbowStolen_Condition()
{
    if !(HarpiesAttackedCamp && !HeroDefeatedHarpiesInFortEarlier) { return false; };

	return Npc_GetDistToWP(Baron, "CAMP_REACHED_BARON") < Dist_WaypointMid && Npc_GetDistToWP(Rigger, "CAMP_REACHED_RIGGER") < Dist_WaypointMid;
};

func void DIA_Baron_CrossbowStolen_Info()
{
    TRIA_Invite(Rigger);
    TRIA_Start();
    TRIA_Next(Baron);
    AI_GotoWP(Rigger, "CAMP_REACHED_RIGGER");
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_00_10"); //Вот же твари!
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_01_10"); //Мой арбалет! Я не успел среагировать, а эта паскуда схватила его и полетела!

    TRIA_Next(Rigger);
    AI_TurnToNpc(self, other);
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_02_05"); //Я видел! Когда услышал шум, побежал сюда и видел, как гарпия унесла его куда-то наверх!
    
    TRIA_Next(Baron);
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_03_10"); //Сверху на скалах - развалины старого форта. Думаю, они гнездятся там.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_04_10"); //Наверняка и утащили туда!
	Log_CreateTopic(TOPIC_CROSSBOW, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_CROSSBOW, LOG_RUNNING);
	AI_LogToDiary(TOPIC_CROSSBOW, "Гарпия утащила арбалет Барона. Он думает, что они гнездятся в развалинах старого форта над лагерем.");

    DIA_Baron_CrossbowHeadache_Info();
    DIA_Rigger_AscentToMiddle_Info();
};

func void DIA_Baron_CrossbowStatus_Info()
{
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STATUS_00_10"); //А если тебе нечем заняться - попробуй вернуть мой арбалет.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STATUS_01_10"); //Я сам пока не в состоянии. Хотя чувствую себя уже лучше.
};


instance DIA_Baron_CrossbowLucky (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CrossbowLucky_Condition;
	information	= DIA_Baron_CrossbowLucky_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CrossbowLucky_Condition()
{
    if !(HarpiesAttackedCamp && HeroDefeatedHarpiesInFortEarlier) { return false; };

	return Npc_GetDistToWP(Baron, "CAMP_REACHED_BARON") < Dist_WaypointMid && Npc_GetDistToWP(Rigger, "CAMP_REACHED_RIGGER") < Dist_WaypointMid;
};

func void DIA_Baron_CrossbowLucky_Info()
{
    TRIA_Invite(Rigger);
    TRIA_Start();
    
	AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_00_10"); //Вот же твари! Чуть не унесли мой арбалет!

    TRIA_Next(Rigger);
    AI_TurnToNpc(self, Baron);
	AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_01_05"); //Наверняка слетелись после крушения. Гарпии такое любят.

    TRIA_Next(Baron);
    AI_TurnToNpc(self, hero);
	AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_02_10"); //Сохраняйте бдительность! Мы не знаем, сколько их еще тут.

    if (HeroDefeatedHarpiesInFortEarlier)
    {
        AI_Output(hero, self, "DIA_BARON_CROSSBOW_LUCKY_03_15"); //Я тоже уже видел нескольких. Удалось прикончить.
        TRIA_Next(Baron);
        AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_04_10"); //Так вошел во вкус на охоте?
        TRIA_Next(Rigger);
        AI_TurnToNpc(self, hero);
        AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_05_05"); //Вы охотьтесь на кого хотите, но гарпий я есть точно не буду!
    };

    TRIA_Next(Baron);
    DIA_Baron_CrossbowHeadache_Info();
    DIA_Rigger_AscentToMiddle_Info();
};


instance DIA_Baron_CrossbowReturn (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_CrossbowReturn_Condition;
	information	= DIA_Baron_CrossbowReturn_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CrossbowReturn_Condition()
{
	return HarpiesAttackedCamp && Npc_HasItems(hero, ItRw_Crossbow_Baron) > 0 && Npc_KnowsInfo(hero, DIA_Baron_CrossbowStolen);
};

func void DIA_Baron_CrossbowReturn_Info()
{
	AI_Output(self, other, "DIA_BARON_CROSSBOW_RETURN_00_10"); //Мой арбалет! Ты нашел его!
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_RETURN_01_15"); //Да, гарпии унесли его в старый форт. У них там гнездо.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_RETURN_02_10"); //А ты смелый парень. Гарпии - серьезные противники.
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_RETURN_03_15"); //Ну, я всякое в жизни повидал. Есть вещи и пострашнее гарпий.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_RETURN_04_10"); //Спасибо тебе. Без арбалета в таких местах опасно.
    B_GiveInvItems(other, self, ItRw_Crossbow_Baron, 1);
	Baron.fight_tactic	=	FAI_HUMAN_RANGED;
    MIS_Crossbow_status = MIS_COMPLETED;
    Log_SetTopicStatus(TOPIC_CROSSBOW, LOG_SUCCESS);
    AI_LogToDiary(TOPIC_CROSSBOW, "Я нашел арбалет в гнезде гарпий. Барон теперь снова вооружен. Второй раз гарпии не застанут нас врасплох!");
    AI_EquipBestRangedWeapon(self);
    AI_StopProcessInfos(self);
};

instance DIA_Baron_DutyProposal (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_DutyProposal_Condition;
	information	= DIA_Baron_DutyProposal_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_DutyProposal_Condition()
{
	if (MIS_Ascent_status != MIS_ACTIVE) { return false; };
	return Npc_KnowsInfo(other, DIA_Baron_CrossbowReturn);
};

func void DIA_Baron_DutyProposal_Info()
{
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_00_10"); //Слушай, а ты не хочешь пойти на службу в мой замок?
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_01_10"); //Я бы помог тебе устроиться. И жалованьем бы не обделил.
	AI_Output(hero, self, "DIA_BARON_DUTY_PROPOSAL_02_15"); //Я подумаю над этим предложением.
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_03_10"); //Подумай, у тебя есть время.
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_04_10"); //Но я тебе так скажу - заканчивай промышлять в порту непонятно чем.
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_05_10"); //Ты толковый парень, а губишь свою жизнь. Ты же понимаешь, что тебя могли отправить в рудниковую долину?
	AI_Output(hero, self, "DIA_BARON_DUTY_PROPOSAL_06_15"); //Я все понимаю.
	AI_Output(self, other, "DIA_BARON_DUTY_PROPOSAL_07_10"); //Хорошо, иди. Узнай, как там прогресс у Каната.
	AI_StopProcessInfos(self);
};

instance DIA_Rigger_BaronUnarmedFact (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_BaronUnarmedFact_Condition;
	information	= DIA_Rigger_BaronUnarmedFact_Info;
	permanent	= false;
	important	= false;
	description = "Барон остался без своего арбалета.";
};

func int DIA_Rigger_BaronUnarmedFact_Condition()
{
	if Kapitel < 2 { return false; };
	if (MIS_Crossbow_status != MIS_ACTIVE) { return false; };
	if !Npc_KnowsInfo(other, DIA_Baron_CrossbowStolen) { return false; };
	if !Npc_KnowsInfo(other, DIA_Rigger_AscentFoliantFound) { return false; };
	return C_RiggerFarEnoughFromBaronForPrivate();
};

func void DIA_Rigger_BaronUnarmedFact_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_BARON_UNARMED_FACT_00_15"); //Барон остался без своего арбалета.
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_FACT_01_05"); //Я заметил. И что ты думаешь на этот счет?

	Info_ClearChoices(DIA_Rigger_BaronUnarmedFact);

	Info_AddChoice(DIA_Rigger_BaronUnarmedFact, "Теперь, если гарпии нападут снова - нам всем придется тяжело.", DIA_Rigger_BaronUnarmedDangerous_Info);

	if RiggerFoolBaronPlayerAgreed
	{
		Info_AddChoice(DIA_Rigger_BaronUnarmedFact, "Теперь, когда он ослаб, мы можем навязать свои правила!", DIA_Rigger_BaronUnarmedFool_Info);
	};
};

func void DIA_Rigger_BaronUnarmedSearchCrossbow_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_BARON_UNARMED_SEARCH_CROSSBOW_00_15"); //Думаешь, стоит поискать его арбалет?

	if RiggerMoral_IsScared()
	{
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_FEAR_00_05"); //Барон с арбалетом за спиной мне не нравится. Но стая гарпий нравится еще меньше.
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_FEAR_01_05"); //На корабле черт его знает, что нас ждет. Лучше туда лезть вооруженными.
		AI_LogToDiary(TOPIC_CROSSBOW, "Канат считает, что лучше не лезть на корабль безоружными. Тогда стоит поискать арбалет перед восхождением.");
	}
	else if (RiggerMoral_IsGreedy() && RiggerFoolBaronPlayerAgreed)
	{
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_GREED_00_05"); //Барон с арбалетом за спиной мне не нравится. Барон без арбалета - не нравится чуть меньше.
		AI_RiggerMoral_AddGreed(self, 5); // chapter 2: increase greed on fool baron line
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_GREED_01_05"); //С гарпиями как-нибудь справимся. А дальше - сам подумай - слабость Барона только нам на пользу!
		AI_LogToDiary(TOPIC_CROSSBOW, "Канат считает, что разоружение Барона - только нам на пользу. Это и правда увеличивает наши шансы, если мы решим встать против него.");
	}
	else
	{
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_NEUTRAL_00_05"); //Не знаю, сложно сказать, что хуже - опасные гарпии или Барон с арбалетом у тебя за спиной.
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_OPINION_NEUTRAL_01_05"); //Еще этот чертов фолиант...
		AI_LogToDiary(TOPIC_CROSSBOW, "Я спросил Каната, стоит ли мне искать арбалет - но он сейчас похоже озабочен только найденным магическим фолиантом.");
	};

	AI_StopProcessInfos(self);
};


func void DIA_Rigger_BaronUnarmedFool_Info()
{
	Info_ClearChoices(DIA_Rigger_BaronUnarmedFact);
	AI_Output(hero, self, "DIA_RIGGER_BARON_UNARMED_FOOL_00_15"); //Теперь, когда он ослаб, мы можем навязать свои правила!
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_FOOL_01_05"); //Верно. Но я бы повременил с этим.
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_FOOL_02_05"); //Понимаешь, эта книга очень меня беспокоит...
	DIA_Rigger_BaronUnarmedSearchCrossbow_Info();
};

func void DIA_Rigger_BaronUnarmedDangerous_Info()
{
	Info_ClearChoices(DIA_Rigger_BaronUnarmedFact);
	AI_Output(hero, self, "DIA_RIGGER_BARON_UNARMED_DANGEROUS_00_15"); //Теперь, если гарпии нападут снова - нам всем придется тяжело.
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_DANGEROUS_01_05"); //Верно. Черт его знает, что там на корабле.
	AI_RiggerMoral_AddFear(self, 5); // Chapter 2, Crossbow: optional fear bite
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_DANGEROUS_02_05"); //Я уверен, что гарпии уже облюбовали его. И разорвут любого, кто приблизится.
	AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_DANGEROUS_03_05"); //В ближний бой ох как не хочется лезть!
	DIA_Rigger_BaronUnarmedSearchCrossbow_Info();
};

// ------------------ Debug -------------------

func void MIS_Debug_Apply_CrossbowStolen()
{
	LogMessage("MIS_Debug_Apply_CrossbowStolen");
	MIS_Crossbow_StopHarpieAttackMonitor();
	HarpiesAttackedCamp = TRUE;
	HeroDefeatedHarpiesInFortEarlier = FALSE;
	MIS_Crossbow_status = MIS_ACTIVE;
	Baron.fight_tactic	=	FAI_HUMAN_STRONG;
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowStolen, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowLucky, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowReturn, FALSE);
	if Npc_HasItems(hero, ItRw_Crossbow_Baron)
	{
		Npc_RemoveInvItem(hero, ItRw_Crossbow_Baron);
	};
	if Npc_HasItems(Baron, ItRw_Crossbow_Baron)
	{
		Npc_RemoveInvItem(Baron, ItRw_Crossbow_Baron);
	};
	Wld_InsertItem(ItRw_Crossbow_Baron, "NEST_CROSSBOW");
};

func void MIS_Debug_Enter_Crossbow()
{
	MIS_Debug_Apply_CrossbowStolen();
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowStolen, false);
	MIS_Debug_PrepareActors();
	Npc_ExchangeRoutine(Baron, "camp_observe");
	Npc_ExchangeRoutine(Rigger, "camp_harpie_attack");
	SetWorldTimeFrozen(TIME_RAIN_END_H, TIME_RAIN_END_M);
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "CAMP_REACHED_RIGGER");
};

func void MIS_Debug_Finish_Crossbow()
{
	LogMessage("MIS_Debug_Finish_Crossbow");
	MIS_Crossbow_StopHarpieAttackMonitor();
	HarpiesAttackedCamp = TRUE;
	HeroDefeatedHarpiesInFortEarlier = FALSE;
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowStolen, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowLucky, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowReturn, TRUE);
	if Npc_HasItems(hero, ItRw_Crossbow_Baron)
	{
		Npc_RemoveInvItem(hero, ItRw_Crossbow_Baron);
	};
	if !Npc_HasItems(Baron, ItRw_Crossbow_Baron)
	{
		CreateInvItems(Baron, ItRw_Crossbow_Baron, 1);
	};
	EquipItem(Baron, ItRw_Crossbow_Baron);
	Baron.fight_tactic	=	FAI_HUMAN_RANGED;
	MIS_Crossbow_status = MIS_COMPLETED;
};

func void MIS_Debug_Fail_Crossbow()
{
	LogMessage("MIS_Debug_Fail_Crossbow");
	MIS_Debug_Apply_CrossbowStolen();
	MIS_Crossbow_status = MIS_FAILED;
};
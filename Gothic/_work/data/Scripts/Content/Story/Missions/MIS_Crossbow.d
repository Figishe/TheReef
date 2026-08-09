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

func void TRIGGER_HARPIE_ATTACK()
{
    if (HarpiesAttackedCamp) { return; };
    if (Npc_HasItems(hero, ItPl_HeadacheHerb) <= 0) { return; };

    var C_NPC fortHarpie1; fortHarpie1 = Hlp_GetNpc(Harpie_Fort_1);
    var C_NPC fortHarpie2; fortHarpie2 = Hlp_GetNpc(Harpie_Fort_2);

    LogOnscreen("TRIGGER_HARPIE_ATTACK");
    HarpiesAttackedCamp = true;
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
        MIS_Crossbow_status = MIS_ACTIVE;
    };

    Npc_ExchangeRoutine(Rigger, "camp_harpie_attack");

    RunWorldTimeUntilFrozen(17, 30);
};

// part of Ascent mission, placed here for linking fix
func void DIA_Rigger_AscentToMiddle_Info()
{
    AscentLevel = 1;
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
	nr			= 1;
	condition	= DIA_Baron_CrossbowReturn_Condition;
	information	= DIA_Baron_CrossbowReturn_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CrossbowReturn_Condition()
{
	return HarpiesAttackedCamp && Npc_HasItems(hero, ItRw_Crossbow_Baron) > 0;
};

func void DIA_Baron_CrossbowReturn_Info()
{
	AI_Output(self, other, "DIA_BARON_CROSSBOW_RETURN_00_10"); //Мой арбалет! Ты нашел его!
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_RETURN_01_15"); //Да, гарпии унесли его в старый форт. У них там гнездо.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_RETURN_02_10"); //А ты смелый парень. Гарпии - серьезные противники.
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_RETURN_03_15"); //Ну, я всякое в жизни повидал. Есть вещи и пострашнее гарпий.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_RETURN_04_10"); //Спасибо тебе. Без арбалета в таких местах опасно.
    B_GiveInvItems(other, self, ItRw_Crossbow_Baron, 1);
    MIS_Crossbow_status = MIS_COMPLETED;
    AI_EquipBestRangedWeapon(self);
    AI_StopProcessInfos(self);
};

// ------------------ Debug -------------------

func void MIS_Debug_Apply_CrossbowStolen()
{
	HarpiesAttackedCamp = TRUE;
	HeroDefeatedHarpiesInFortEarlier = FALSE;
	MIS_Crossbow_status = MIS_ACTIVE;
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowStolen, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowLucky, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowReturn, FALSE);
	if (Npc_HasItems(hero, ItRw_Crossbow_Baron) > 0)
	{
		Npc_RemoveInvItems(hero, ItRw_Crossbow_Baron, Npc_HasItems(hero, ItRw_Crossbow_Baron));
	};
	if (Npc_HasItems(Baron, ItRw_Crossbow_Baron) > 0)
	{
		Npc_RemoveInvItems(Baron, ItRw_Crossbow_Baron, Npc_HasItems(Baron, ItRw_Crossbow_Baron));
	};
	Wld_InsertItem(ItRw_Crossbow_Baron, "NEST_CROSSBOW");
};

func void MIS_Debug_Enter_Crossbow()
{
	MIS_Debug_Apply_CrossbowStolen();
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowStolen, false);
	MIS_Debug_PrepareActors();
	Npc_ExchangeRoutine(Baron, "headache_camp");
	Npc_ExchangeRoutine(Rigger, "camp_harpie_attack");
	SetWorldTimeFrozen(17, 30);
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "CAMP_REACHED_RIGGER");
};

func void MIS_Debug_Finish_Crossbow()
{
	HarpiesAttackedCamp = TRUE;
	HeroDefeatedHarpiesInFortEarlier = FALSE;
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowStolen, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowLucky, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_CrossbowReturn, TRUE);
	if (Npc_HasItems(hero, ItRw_Crossbow_Baron) > 0)
	{
		Npc_RemoveInvItems(hero, ItRw_Crossbow_Baron, Npc_HasItems(hero, ItRw_Crossbow_Baron));
	};
	if (Npc_HasItems(Baron, ItRw_Crossbow_Baron) > 0)
	{
		Npc_RemoveInvItems(Baron, ItRw_Crossbow_Baron, Npc_HasItems(Baron, ItRw_Crossbow_Baron));
	};
	CreateInvItems(Baron, ItRw_Crossbow_Baron, 1);
	EquipItem(Baron, ItRw_Crossbow_Baron);
	MIS_Crossbow_status = MIS_COMPLETED;
};

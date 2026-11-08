/*
HUNT MEAT BALANCE

+-------------------------+------------------------+------------------------+------------------------+
| Hunt route              | Eat all meat raw       | Eat some meat raw      | Deliver all meat       |
+-------------------------+------------------------+------------------------+------------------------+
| Molerats, extra meat    | +2 STR, quest failed   | up to +3 STR           | +4 STR later           |
| Molerats, meat + fat    | +1 STR, quest failed   | n/a                    | +2 STR later + fat     |
| Molerats + shadowbeast  | +6 STR, quest failed   | up to +7 STR           | +8 STR later           |
+-------------------------+------------------------+------------------------+------------------------+

The partial option shows the best case: eat all but one raw piece, then receive
one cooked portion from Baron. Choosing molerat fat leaves only one raw portion,
so the later cooked reward is smaller. Raw cuts and cooked portions are gameplay
units, not a 1:1 mass conversion.
*/

var int Hunt_Butcher_Active;
var int Hunt_Butcher_Done;
var int Hunt_DiaryAwaitingMeal;

instance Molerat_Hunt_1 (Mst_Default_Molerat)
{
    self.aivar[AIV_NO_CORPSE_DESPAWN] = true;
	Set_Molerat_Visuals();
	Npc_SetToFistMode(self);
};

instance Molerat_Hunt_2 (Mst_Default_Molerat)
{
    self.aivar[AIV_NO_CORPSE_DESPAWN] = true;
	Set_Molerat_Visuals();
	Npc_SetToFistMode(self);
};

instance Shadowbeast_Hunt	(Mst_Default_Shadowbeast)
{
    self.aivar[AIV_NO_CORPSE_DESPAWN] = true;
	Set_Shadowbeast_Visuals();
	Npc_SetToFistMode(self);
	CreateInvItems (self,ItFoShadowbeastMeatRaw,4);
};

instance DIA_Baron_GoHunt (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_GoHunt_Condition;
	information	= DIA_Baron_GoHunt_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Baron_GoHunt_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Rigger_PlanksDelivered);
};

func void DIA_Baron_GoHunt_Info()
{
	AI_Output(self, hero, "DIA_BARON_GO_HUNT_00_10"); //Похоже, мы тут встряли.
	AI_Output(self, hero, "DIA_BARON_GO_HUNT_01_10"); //Не будем терять времени. Пока он туда лезет - пойдем, поохотимся.
	AI_Output(self, hero, "DIA_BARON_GO_HUNT_02_10"); //Нам еще чем-то обедать, а грызть вяленое мясо я не желаю.
	AI_Output(self, hero, "DIA_BARON_GO_HUNT_03_10"); //Поможешь мне освежевать тушу.
	AI_Output(hero, self, "DIA_BARON_GO_HUNT_04_15"); //Что ж, все лучше чем сидеть без дела.
	AI_Output(self, hero, "DIA_BARON_GO_HUNT_05_10"); //Следуй за мной!

	MIS_Hunt_status = MIS_ACTIVE;
	Log_CreateTopic(TOPIC_HUNT, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_HUNT, LOG_RUNNING);
	AI_LogToDiary(self, TOPIC_HUNT, "Пока Канат возится с мостом, Барон зовет на охоту. Пойду за ним и помогу освежевать добычу.");
	AI_StopProcessInfos(self);

	Npc_ExchangeRoutine(self, "hunt");
    self.aivar[AIV_PARTYMEMBER] = TRUE;

	Wld_InsertNpc(Molerat_Hunt_1, "HUNT_MOLERAT_UNREACHABLE_001");
	Wld_InsertNpc(Molerat_Hunt_2, "HUNT_MOLERAT_UNREACHABLE_002");
	Wld_InsertNpc(Shadowbeast_Hunt, "FOREST_13");
};

instance DIA_Baron_HuntStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 99;
	condition	= DIA_Baron_HuntStatus_Condition;
	information	= DIA_Baron_HuntStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Каков план?";
};

func int DIA_Baron_HuntStatus_Condition()
{
	if (MIS_Hunt_status != MIS_ACTIVE) { return FALSE; };
	if (Hunt_Butcher_Done) { return FALSE; };
	return TRUE;
};

func void DIA_Baron_HuntStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	if (Hunt_Butcher_Active)
	{
		AI_Output(self, hero, "DIA_BARON_HUNT_STATUS_BUTCH_00_10"); //Разделай тушу и тащи к мосту.
	}
	else
	{
		AI_Output(self, hero, "DIA_BARON_HUNT_STATUS_FOLLOW_00_10"); //Надо добыть зверя. Идем.
	};
};

instance DIA_Rigger_HuntStatus (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 99;
	condition	= DIA_Rigger_HuntStatus_Condition;
	information	= DIA_Rigger_HuntStatus_Info;
	permanent	= TRUE;
	important	= FALSE;
	description = "Ну что?";
};

func int DIA_Rigger_HuntStatus_Condition()
{
	if (MIS_Hunt_status != MIS_ACTIVE) { return FALSE; };
	return TRUE;
};

func void DIA_Rigger_HuntStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //Ну что?
	AI_Output(self, hero, "DIA_BARON_HUNT_STATUS_FOLLOW_01_05"); //Идите на охоту. А я пока перелезу на ту сторону и закреплю веревки.
};

func void Hunt_SpawnButcherProxy(var C_NPC beast)
{
    if (Hunt_Butcher_Done) { return; };

    var zCVob vobBeast; vobBeast = _^(MEM_InstToPtr(beast));

	// HACK: move WP to desired pos, spawn NPC there
    var int wpPtr; wpPtr = GetWaypointPtrByName("HUNT_MOLERAT_BUTCHER");
	if (wpPtr)
	{
		var zCWaypoint wp; wp = _^(wpPtr);

		var int origX; origX = wp.pos[0];
		var int origY; origY = wp.pos[1];
		var int origZ; origZ = wp.pos[2];

		wp.pos[0] = vobBeast.trafoObjToWorld[3];
		wp.pos[1] = vobBeast.trafoObjToWorld[7];
		wp.pos[2] = vobBeast.trafoObjToWorld[11];
	};

    Wld_InsertNpc(Hunt_ButcherProxy, wp.name);

    Hunt_Butcher_Active = TRUE;
};

func void DIA_Baron_ProceedButcher(var C_NPC beast)
{
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_CLEARED_01_10"); //Освежевать туши сможешь?
	AI_Output(hero, self, "DIA_BARON_MOLERAT_HOLE_CLEARED_02_15"); //Конечно.
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_CLEARED_03_10"); //Тогда за дело. И тащи к мосту. А я пойду, посмотрю, как там твой приятель справляется.
    AI_StopProcessInfos(self);
	self.aivar[AIV_PARTYMEMBER] = FALSE;
	Npc_ExchangeRoutine(Baron, "planks_delivered");
	Hunt_SpawnButcherProxy(beast);
};

instance DIA_Baron_HuntShadowbeastDead (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_HuntShadowbeastDead_Condition;
	information	= DIA_Baron_HuntShadowbeastDead_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Baron_HuntShadowbeastDead_Condition()
{
	if !shadowbeastKilledNearBaron { return false; };

	var C_NPC shadowbeast; shadowbeast = Hlp_GetNpc(Shadowbeast_Hunt);
	return Hlp_IsValidNpc(Shadowbeast_Hunt); // corpse could be despawned
};

func void DIA_Baron_HuntShadowbeastDead_Info()
{
	AI_Output(self, other, "DIA_BARON_HUNT_SHADOWBEAST_DEAD_00_10"); //Ты с ума сошел? Эта тварь легко могла нас убить!
	AI_Output(hero, self, "DIA_BARON_HUNT_SHADOWBEAST_DEAD_01_15"); //Но ведь не убила, да?
	AI_Output(self, other, "DIA_BARON_HUNT_SHADOWBEAST_DEAD_02_10"); //Это невероятная удача. Без арбалета у нас не было бы ни единого шанса.
	var C_NPC shadowbeast; shadowbeast = Hlp_GetNpc(Shadowbeast_Hunt);
	if (MIS_Hunt_status == MIS_ACTIVE)
	{
		AI_LogToDiary(self, TOPIC_HUNT, "Прикончили мракориса. Без арбалета Барона нам бы туго пришлось. Осталось разделать тушу.");
	};
	DIA_Baron_ProceedButcher(shadowbeast);
};

instance DIA_Baron_MoleratHoleOutside (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_MoleratHoleOutside_Condition;
	information	= DIA_Baron_MoleratHoleOutside_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Baron_MoleratHoleOutside_Condition()
{
	if !Npc_KnowsInfo(hero, DIA_Baron_GoHunt) { return FALSE; };
	if Npc_KnowsInfo(hero, DIA_Baron_HuntShadowbeastDead) { return FALSE; };
	return (Npc_GetDistToWP(hero, "HUNT_MOLERAT_HOLE") < Dist_WaypointMid);
};

func void DIA_Baron_MoleratHoleOutside_Info()
{
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_00_10"); //Похоже, это нора кротокрысов. Имел с ними дело?
	AI_Output(hero, self, "DIA_BARON_MOLERAT_HOLE_01_15"); //Доводилось.
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_02_10"); //С них можно добыть жир. Под пузом толстая прослойка. Пригодится, чтобы факела сделать.
	AI_LogToDiary(self, TOPIC_HUNT, "Нашли нору кротокрысов. С них можно взять мясо и жир. Барон говорит, жир сгодится для факелов.");
    AI_StopProcessInfos(self);
	Npc_ExchangeRoutine(self, "molerat_hole");

	var C_NPC molerat1; molerat1 = Hlp_GetNpc(Molerat_Hunt_1);
	var C_NPC molerat2; molerat2 = Hlp_GetNpc(Molerat_Hunt_2);

	Npc_ClearAIQueue(molerat1);
	Npc_ClearAIQueue(molerat2);
	AI_GotoWP(molerat1, "HUNT_MOLERAT_REACHABLE_001");
	AI_GotoWP(molerat2, "HUNT_MOLERAT_REACHABLE_002");
};

instance DIA_Baron_MoleratsDead (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_MoleratsDead_Condition;
	information	= DIA_Baron_MoleratsDead_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Baron_MoleratsDead_Condition()
{
	if Npc_KnowsInfo(hero, DIA_Baron_HuntShadowbeastDead) { return FALSE; };
	return (Npc_KnowsInfo(hero, DIA_Baron_MoleratHoleOutside) && Npc_IsDead(Molerat_Hunt_1) && Npc_IsDead(Molerat_Hunt_2));
};

func void DIA_Baron_MoleratsDead_Info()
{
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_CLEARED_00_10"); //Этой добычи нам хватит сполна.
	var C_NPC molerat; molerat = Hlp_GetNpc(Molerat_Hunt_1);
	DIA_Baron_ProceedButcher(molerat);
};

func void MIS_Hunt_TakeRemainingMeat(var C_NPC beast, var int meatInstance)
{
	if !Npc_IsDead(beast) { return; };

	var int remainingMeat; remainingMeat = Npc_HasItems(beast, meatInstance);
	if (remainingMeat > 0)
	{
		B_GiveInvItems(beast, hero, meatInstance, remainingMeat);
	};
};

func void ZS_ButcherDone()
{
	if (!Hunt_Butcher_Done && MIS_Hunt_status == MIS_ACTIVE)
	{
		AI_LogToDiary(hero, TOPIC_HUNT, "С добычей разобрались. Надо отнести мясо Барону у моста.");
	};

	StartWorldTimeTransition(TIME_HUNT_END_H, TIME_HUNT_END_M, TIME_LIGHT_RAIN_H, TIME_LIGHT_RAIN_M);
    Hunt_Butcher_Done   = TRUE;
    Hunt_Butcher_Active = FALSE;
	B_TriggerBridgeRepairedByRigger();
	Npc_ExchangeRoutine(Baron, "bridge_repaired");
	Npc_ExchangeRoutine(Rigger, "bridge_repaired");
	C_ZSInit();
	AI_StopProcessInfos(self);
};

func void ZS_ShadowbeastButcherDone()
{
	var C_NPC beast; beast = Hlp_GetNpc(Shadowbeast_Hunt);
	MIS_Hunt_TakeRemainingMeat(beast, ItFoShadowbeastMeatRaw);
	ZS_ButcherDone();
};

func void ZS_MoleratButcherDone()
{
	ZS_ButcherDone();
};

instance DIA_Hunt_Butcher_Molerat (C_INFO)
{
    npc         = Hunt_ButcherProxy;
    nr          = 1;
    important   = TRUE;
    condition   = DIA_Hunt_Butcher_Molerat_Condition;
    information = DIA_Hunt_Butcher_Molerat_Info;
    permanent   = FALSE;
};

func int DIA_Hunt_Butcher_Molerat_Condition()
{
	if !Npc_KnowsInfo(hero, DIA_Baron_MoleratsDead) { return FALSE; };

    var C_NPC proxy;

    if (!Hunt_Butcher_Active) { return FALSE; };
    if (Hunt_Butcher_Done)   { return FALSE; };

    proxy = Hlp_GetNpc(Hunt_ButcherProxy);

    if (!Hlp_IsValidNpc(proxy)) { return FALSE; };

    return (Npc_GetDistToNpc(hero, proxy) < 500);
};

func void DIA_Hunt_Butcher_Molerat_KickSound()
{
    Snd_Play3D(hero, "CS_IAM_UD_FL_A3");
};

func void DIA_Hunt_Butcher_Molerat_KickSoundDelayed(var int delayMs)
{
	
	FF_ApplyOnceExtGT(DIA_Hunt_Butcher_Molerat_KickSound, delayMs, 1);
};

func void DIA_Hunt_Butcher_Molerat_TakeMoreMeat()
{
	Info_ClearChoices(DIA_Hunt_Butcher_Molerat);
	AI_PlayAni(other, "T_PLUNDER");
	CreateInvItems(other, ItFoMoleratMeatRaw, HUNT_MOLERAT_MEAT_TOTAL);
	AI_StartState(self, ZS_MoleratButcherDone, 1, "");
};

func void DIA_Hunt_Butcher_Molerat_TakeMeatAndFat()
{
	Info_ClearChoices(DIA_Hunt_Butcher_Molerat);
	AI_PlayAni(other, "T_PLUNDER");
	CreateInvItems(other, ItFoMoleratMeatRaw, HUNT_MOLERAT_MEAT_TOTAL - 1);
	CreateInvItems(other, ItMi_Alchemy_Moleratlubric_01, 1);
	AI_StartState(self, ZS_MoleratButcherDone, 1, "");
};

func void DIA_Hunt_Butcher_Molerat_Info()
{
	// Wld_SendTrigger("CAM_BUTCHER");
	AI_GotoNpc(hero, self);
	AI_TurnToNpc(hero, self);
    AI_PlayAni(hero, "T_PLUNDER");

	AI_LookAt(other, "HUNT_MOLERAT_BUTCHER");
    AI_Output(other, self, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_00_15"); //Бедная животина, отродясь тут людей не видала.
    AI_Output(other, self, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_01_15"); //Но мяско, да пожарить!
	AI_PlayAni(other, "T_PLUNDER");
	AI_Output(self, other, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_02_15"); //А ты, стало быть, людей повидал достаточно?
	AI_Output(other, self, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_03_15"); //Чего?..
	AI_Output(self, other, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_04_15"); //Ну так что? Стоило оно того?
	AI_Output(other, self, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_05_15"); //Ты вообще сдох.
	AI_Function_I(other, DIA_Hunt_Butcher_Molerat_KickSoundDelayed, 950);
	AI_PlayAni(other, "T_BORINGKICK");
	AI_Output(self, other, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_06_15"); //Зато жил свободно. Грязно, голодно - но свободно.
	AI_Output(self, other, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_07_15"); //А тобой командуют, как ручной шавкой.
	AI_Output(self, other, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_08_15"); //Один приказал - и ты уже роешься у меня в брюхе, пока он бережет свои чистые ручки.
	AI_Output(other, self, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_09_15"); //Да что ты вообще можешь обо мне знать? Ты просто груда мяса и костей. Тварь без мозгов и сознания.
	AI_Output(self, other, "DIA_MOLERAT_HUNT_BUTCHER_MOLERAT_10_15"); //Ты - это я. Или я - это ты. Просто чуть позже... Приятного аппетита.

	Info_ClearChoices(DIA_Hunt_Butcher_Molerat);
	Info_AddChoice(DIA_Hunt_Butcher_Molerat, "Забрать побольше мяса", DIA_Hunt_Butcher_Molerat_TakeMoreMeat);
	Info_AddChoice(DIA_Hunt_Butcher_Molerat, "Забрать мясо и жир", DIA_Hunt_Butcher_Molerat_TakeMeatAndFat);
};

instance DIA_Shadowbeast_HuntButcherShadowbeast (C_INFO)
{
	npc			= Hunt_ButcherProxy;
	nr			= 1;
	condition	= DIA_Shadowbeast_HuntButcherShadowbeast_Condition;
	information	= DIA_Shadowbeast_HuntButcherShadowbeast_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Shadowbeast_HuntButcherShadowbeast_Condition()
{
	if !Npc_KnowsInfo(hero, DIA_Baron_HuntShadowbeastDead) { return FALSE; };

    var C_NPC proxy;

    if (!Hunt_Butcher_Active) { return FALSE; };
    if (Hunt_Butcher_Done)   { return FALSE; };

    proxy = Hlp_GetNpc(Hunt_ButcherProxy);

    if (!Hlp_IsValidNpc(proxy)) { return FALSE; };

    return (Npc_GetDistToNpc(hero, proxy) < 500);
};

func void DIA_Shadowbeast_HuntButcherShadowbeast_Info()
{
	AI_GotoNpc(hero, self);
	AI_TurnToNpc(hero, self);
	AI_LookAt(other, "HUNT_MOLERAT_BUTCHER");
	AI_Output(hero, self, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_00_15"); //Вот же громадина... Скольких ты тут порвал?
	AI_PlayAni(hero, "T_SEARCH");
	AI_Output(self, hero, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_01_00"); //Меньше, чем ты думаешь.
	AI_Output(hero, self, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_02_15"); //Чего?..
	AI_Output(self, hero, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_03_00"); //Не смотри так. Смерть иногда делает существ разговорчивее.
	AI_PlayAni(hero, "T_PLUNDER");
	AI_Output(hero, self, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_04_15"); //Для забитого зверя ты слишком дружелюбен.
	AI_Output(self, hero, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_05_00"); //Ты победил. Да и смерть - не худшее, что случается с хищником.
	AI_Output(hero, self, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_06_15"); //И что же может быть хуже смерти?
	AI_PlayAni(hero, "T_PLUNDER");
	AI_Output(self, hero, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_07_00"); //Жить без собственной воли. Убивать по чужому приказу.
	AI_Output(self, hero, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_08_00"); //И однажды понять, что от тебя самого ничего не осталось.
	AI_PlayAni (hero, "R_SCRATCHHEAD");
	AI_Output(self, hero, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_10_00"); //Ладно... Забирай мясо, шкуру, трофеи.
	AI_PlayAni(hero, "T_PLUNDER");
	AI_Output(self, other, "DIA_SHADOWBEAST_HUNT_BUTCHER_SHADOWBEAST_11_00"); //Удачи тебе, человек. В ваших землях она нужна куда больше, чем в наших.

	AI_StartState(self, ZS_ShadowbeastButcherDone, 1, "");
};


instance DIA_Baron_CrossbowAbout (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 3;
	condition	= DIA_Baron_CrossbowAbout_Condition;
	information	= DIA_Baron_CrossbowAbout_Info;
	permanent	= 0;
	important 	= 0;
	description = "Какой у тебя большой арбалет!";
};                       

func int DIA_Baron_CrossbowAbout_Condition()
{
	return (MIS_Hunt_status == MIS_ACTIVE);
};

func void DIA_Baron_CrossbowAbout_Info()
{	
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_ABOUT_00_15"); //Какой у тебя большой арбалет!
	AI_Output(self, hero, "DIA_BARON_CROSSBOW_ABOUT_01_10"); //Люблю поохотиться. Это успокаивает. А потом можно с холодной головой делами заниматься.
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_ABOUT_02_15"); //Можешь научить меня стрелять из арбалета?
	AI_Output(self, hero, "DIA_BARON_CROSSBOW_ABOUT_03_10"); //Тебя? Не пойми неправильно, но ты еще вчера был под стражей. А с такой игрушкой можно наворотить дел.
};

instance DIA_Baron_Jerky (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 5;
	condition	= DIA_Baron_Jerky_Condition;
	information	= DIA_Baron_Jerky_Info;
	permanent	= 0;
	important 	= 0;
	description = "А что не так с вяленым мясом?";
};

func int DIA_Baron_Jerky_Condition()
{
	return (MIS_Hunt_status == MIS_ACTIVE);
};

func void DIA_Baron_Jerky_Info()
{
	AI_Output(hero, self, "DIA_BARON_JERKY_00_15"); //А что не так с вяленым мясом?
	AI_Output(self, hero, "DIA_BARON_JERKY_01_10"); //С ним все в порядке. Но если есть возможность зажарить свежатины - то кто откажется?
	AI_Output(self, hero, "DIA_BARON_JERKY_02_10"); //А вяленое мясо оставим на крайний случай. Кто знает, управимся ли до заката.
};

instance DIA_Baron_HuntFinallyMeat (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_HuntFinallyMeat_Condition;
	information	= DIA_Baron_HuntFinallyMeat_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Baron_HuntFinallyMeat_Condition()
{
	return Hunt_Butcher_Done;
};

const int HUNT_MOLERAT_MEAT_TOTAL = 2;
const int HUNT_SHADOWBEAST_MEAT_TOTAL = 6;
const int HUNT_MOLERAT_MEAT_REWARD = 2;
const int HUNT_SHADOWBEAST_MEAT_REWARD = 4;

func int MIS_Hunt_GetExpectedMeat()
{
	if Npc_KnowsInfo(hero, DIA_Baron_HuntShadowbeastDead)
	{
		return HUNT_SHADOWBEAST_MEAT_TOTAL;
	};

	return HUNT_MOLERAT_MEAT_TOTAL;
};

func void DIA_Baron_HuntFinallyMeat_Info()
{
	var int moleratMeat; moleratMeat = Npc_HasItems(other, ItFoMoleratMeatRaw);
	var int shadowbeastMeat; shadowbeastMeat = Npc_HasItems(other, ItFoShadowbeastMeatRaw);
	var int carriedMeat; carriedMeat = moleratMeat + shadowbeastMeat;
	var int expectedMeat; expectedMeat = MIS_Hunt_GetExpectedMeat();

	if carriedMeat >= expectedMeat
	{
		AI_Output(self, other, "DIA_BARON_HUNT_FINALLY_MEAT_00_10"); //Где ты пропадал? Нам надо двигаться дальше.
		AI_Output(hero, self, "DIA_BARON_HUNT_FINALLY_MEAT_01_15"); //Да вот, несу мясо.
		AI_Output(self, other, "DIA_BARON_HUNT_FINALLY_MEAT_02_10"); //Отлично. Давай сюда. Позже разведем костер.
		MIS_Hunt_status = MIS_COMPLETED;
	}
	else if carriedMeat > 0
	{
		AI_Output(self, other, "DIA_BARON_HUNT_FINALLY_LOW_MEAT_00_10"); //Где ты пропадал? И где добыча?
		AI_Output(hero, self, "DIA_BARON_HUNT_FINALLY_LOW_MEAT_01_15"); //Это все мясо, что я донес.
		AI_Output(self, other, "DIA_BARON_HUNT_FINALLY_LOW_MEAT_02_10"); //Да уж, негусто. Волкам все оставил?
		AI_Output(self, other, "DIA_BARON_HUNT_FINALLY_LOW_MEAT_03_10"); //Ладно, неважно. Мы не пировать сюда пришли.
		MIS_Hunt_status = MIS_COMPLETED;
	}
	else
	{
		AI_Output(self, other, "DIA_BARON_HUNT_FINALLY_NO_MEAT_00_10"); //Где ты пропадал? И где добыча?
		AI_Output(hero, self, "DIA_BARON_HUNT_FINALLY_NO_MEAT_01_15"); //Я съел все мясо...
		AI_Output(self, other, "DIA_BARON_HUNT_FINALLY_NO_MEAT_02_10"); //Ты дурак? Сырое?
		AI_Output(hero, self, "DIA_BARON_HUNT_FINALLY_NO_MEAT_03_15"); //А что? Сковородки у нас все равно нет.
		AI_Output(self, other, "DIA_BARON_HUNT_FINALLY_NO_MEAT_04_10"); //Ты меня удивляешь. Следующего зверя будешь сам добывать.
		MIS_Hunt_status = MIS_FAILED;
	};

	B_GiveInvItems(other, self, ItFoMoleratMeatRaw, moleratMeat);
	B_GiveInvItems(other, self, ItFoShadowbeastMeatRaw, shadowbeastMeat);

	if (MIS_Hunt_status == MIS_FAILED)
	{
		Log_SetTopicStatus(TOPIC_HUNT, LOG_FAILED);
		AI_LogToDiary(self, TOPIC_HUNT, "Я вернулся к Барону без мяса. Похоже, следующего зверя он и правда велит добывать самому.");
	}
	else
	{
		Hunt_DiaryAwaitingMeal = true;
		AI_LogToDiary(self, TOPIC_HUNT, "Я отдал мясо Барону. Он разведет костер, когда остановимся.");
	};

	AI_StopProcessInfos(self);
};


func void MIS_Hunt_BaronCooksMeat()
{
	var int moleratMeat; moleratMeat = Npc_HasItems(Baron, ItFoMoleratMeatRaw);
	var int shadowbeastMeat; shadowbeastMeat = Npc_HasItems(Baron, ItFoShadowbeastMeatRaw);

	if (moleratMeat > 0)
	{
		Npc_RemoveInvItems	(Baron,	ItFoMoleratMeatRaw,	moleratMeat);
		CreateInvItems		(Baron,	ItFoMoleratMeatRoasted,	moleratMeat);
	};

	if (shadowbeastMeat > 0)
	{
		Npc_RemoveInvItems	(Baron,	ItFoShadowbeastMeatRaw,	ShadowbeastMeat);
		CreateInvItems		(Baron,	ItFoShadowbeastMeatRoasted,	ShadowbeastMeat);
	};
};


func void MIS_Hunt_BaronGivesMeat(var int meatInstance)
{
	var int moleratMeat; moleratMeat = Npc_HasItems(Baron, ItFoMoleratMeatRoasted);
	var int shadowbeastMeat; shadowbeastMeat = Npc_HasItems(Baron, ItFoShadowbeastMeatRoasted);
	var int cookedMeat; cookedMeat = moleratMeat + shadowbeastMeat;
	var int availableMeat; availableMeat = Npc_HasItems(Baron, meatInstance);
	var int meatToGive; meatToGive = 1;

	if cookedMeat >= MIS_Hunt_GetExpectedMeat()
	{
		if meatInstance == ItFoShadowbeastMeatRoasted
		{
			meatToGive = HUNT_SHADOWBEAST_MEAT_REWARD;
		}
		else
		{
			meatToGive = HUNT_MOLERAT_MEAT_REWARD;
		};
	};

	if meatToGive > availableMeat
	{
		meatToGive = availableMeat;
	};

	if meatToGive > 0
	{
		B_GiveInvItems(self, other, meatInstance, meatToGive);
		if (Hunt_DiaryAwaitingMeal)
		{
			Hunt_DiaryAwaitingMeal = false;
			Log_SetTopicStatus(TOPIC_HUNT, LOG_SUCCESS);
			AI_LogToDiary(self, TOPIC_HUNT, "Барон наконец поджарил добычу и поделился со мной. Стоило повозиться.");
		};
	};

	moleratMeat = Npc_HasItems(Baron, ItFoMoleratMeatRoasted);
	shadowbeastMeat = Npc_HasItems(Baron, ItFoShadowbeastMeatRoasted);

	if moleratMeat > 0
	{
		Npc_RemoveInvItems(Baron, ItFoMoleratMeatRoasted, moleratMeat);
	};

	if shadowbeastMeat > 0
	{
		Npc_RemoveInvItems(Baron, ItFoShadowbeastMeatRoasted, shadowbeastMeat);
	};
};

instance DIA_Baron_CookedMolerat (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CookedMolerat_Condition;
	information	= DIA_Baron_CookedMolerat_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CookedMolerat_Condition()
{
	return (MIS_Headache_status != MIS_ACTIVE)
		&& Npc_HasItems(self, ItFoMoleratMeatRoasted)
		&& !Npc_HasItems(self, ItFoShadowbeastMeatRoasted);
};

func void DIA_Baron_CookedMolerat_Info()
{
	AI_Output(self, other, "DIA_BARON_COOKED_MOLERAT_00_10"); //Вот ты где! Держи - сочная нога кротокрыса.
	AI_Output(self, other, "DIA_BARON_COOKED_MOLERAT_01_10"); //Только-только с огня.
	MIS_Hunt_BaronGivesMeat(ItFoMoleratMeatRoasted);
	AI_Output(hero, self, "DIA_BARON_COOKED_MOLERAT_02_15"); //Благодарю.
	AI_StopProcessInfos(self);
};


instance DIA_Baron_CookedShadowbeast (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CookedShadowbeast_Condition;
	information	= DIA_Baron_CookedShadowbeast_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CookedShadowbeast_Condition()
{
	return (MIS_Headache_status != MIS_ACTIVE)
		&& Npc_HasItems(self, ItFoShadowbeastMeatRoasted);
};

func void DIA_Baron_CookedShadowbeast_Info()
{
	AI_Output(self, other, "DIA_BARON_COOKED_SHADOWBEAST_00_10"); //Вот ты где! Держи - мясо мракориса.
	AI_Output(self, other, "DIA_BARON_COOKED_SHADOWBEAST_01_10"); //Где ты еще такое попробуешь?
	AI_Output(self, other, "DIA_BARON_COOKED_SHADOWBEAST_02_10"); //Получилось жестковатым, но зато какой вкус!
	MIS_Hunt_BaronGivesMeat(ItFoShadowbeastMeatRoasted);
	AI_Output(hero, self, "DIA_BARON_COOKED_SHADOWBEAST_03_15"); //Благодарю.
	AI_StopProcessInfos(self);
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Hunt()
{
    MIS_Hunt_status = MIS_INACTIVE;
    Hunt_DiaryAwaitingMeal = false;
    MIS_Debug_SetKnowsInfo(DIA_Baron_GoHunt, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntShadowbeastDead, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratHoleOutside, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratsDead, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Hunt_Butcher_Molerat, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Shadowbeast_HuntButcherShadowbeast, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_Jerky, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntFinallyMeat, FALSE);

    Hunt_Butcher_Active = FALSE;
    Hunt_Butcher_Done = FALSE;
    shadowbeastKilledNearBaron = FALSE;
};

func void MIS_Debug_Finish_Hunt_Molerat()
{
    B_TriggerBridgeRepairedByRigger();
    RopeBridgeObserved = TRUE;
    Hunt_Butcher_Active = FALSE;
    Hunt_Butcher_Done = TRUE;
    shadowbeastKilledNearBaron = FALSE;
	CreateInvItems(Baron, ItFoMoleratMeatRaw, HUNT_MOLERAT_MEAT_TOTAL);

    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntShadowbeastDead, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Shadowbeast_HuntButcherShadowbeast, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratHoleOutside, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratsDead, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Hunt_Butcher_Molerat, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_GoHunt, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntFinallyMeat, TRUE);

    MIS_Hunt_status = MIS_COMPLETED;
};

func void MIS_Debug_Finish_Hunt_Shadowbeast()
{
    B_TriggerBridgeRepairedByRigger();
    RopeBridgeObserved = TRUE;
    Hunt_Butcher_Active = FALSE;
    Hunt_Butcher_Done = TRUE;
    shadowbeastKilledNearBaron = TRUE;
	CreateInvItems(Baron, ItFoMoleratMeatRaw, HUNT_MOLERAT_MEAT_TOTAL);
	CreateInvItems(Baron, ItFoShadowbeastMeatRaw, 4);

    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratHoleOutside, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_MoleratsDead, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Hunt_Butcher_Molerat, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntShadowbeastDead, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Shadowbeast_HuntButcherShadowbeast, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_GoHunt, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_HuntFinallyMeat, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Baron_BridgeOvercome, TRUE);
    MIS_Hunt_status = MIS_COMPLETED;
};

func void MIS_Debug_Finish_Hunt()
{
    MIS_Debug_Finish_Hunt_Molerat();
};

func void MIS_Debug_Enter_Hunt()
{
    MIS_Debug_PrepareActors();

    Baron.aivar[AIV_PARTYMEMBER] = TRUE;
    Npc_ExchangeRoutine(Baron, "planks_delivered");
    Npc_ExchangeRoutine(Rigger, "repair_bridge");
    AI_Teleport(hero, "BRIDGE_BARON_PLANKS_DELIVERED");
    AI_Teleport(Baron, "BRIDGE_BARON_PLANKS_DELIVERED");
    AI_Teleport(Rigger, "BRIDGE_REPAIR_RIGGER");
};

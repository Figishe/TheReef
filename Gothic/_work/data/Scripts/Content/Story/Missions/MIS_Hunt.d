var int Hunt_Butcher_Active;
var int Hunt_Butcher_Done;

instance Molerat_Hunt_1 (Mst_Default_Molerat) 
{
	Set_Molerat_Visuals();
	Npc_SetToFistMode(self);
	CreateInvItems (self, ItFoMuttonRaw, 2);
};

instance Molerat_Hunt_2 (Mst_Default_Molerat) 
{
	Set_Molerat_Visuals();
	Npc_SetToFistMode(self);
	CreateInvItems (self, ItFoMuttonRaw, 2);
};

instance Shadowbeast_Hunt	(Mst_Default_Shadowbeast)
{
	Set_Shadowbeast_Visuals();
	Npc_SetToFistMode(self);
	CreateInvItems (self,ItFoMuttonRaw,4);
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
	AI_StopProcessInfos(self);

	Npc_ExchangeRoutine(self, "hunt");
    self.aivar[AIV_PARTYMEMBER] = TRUE;

	Wld_InsertNpc(Molerat_Hunt_1, "FP_ROAM_HUNT_MOLERAT1");
	Wld_InsertNpc(Molerat_Hunt_2, "FP_ROAM_HUNT_MOLERAT2");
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
	return shadowbeastKilledNearBaron;
};

func void DIA_Baron_HuntShadowbeastDead_Info()
{
	AI_Output(self, other, "DIA_BARON_HUNT_SHADOWBEAST_DEAD_00_10"); //Ты с ума сошел? Эта тварь легко могла нас убить!
	AI_Output(hero, self, "DIA_BARON_HUNT_SHADOWBEAST_DEAD_01_15"); //Но ведь не убила, да?
	AI_Output(self, other, "DIA_BARON_HUNT_SHADOWBEAST_DEAD_02_10"); //Это невероятная удача. Без арбалета у нас не было бы ни единого шанса.
	AI_StopProcessInfos(self);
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
	return (Npc_GetDistToWP(hero, "HUNT_MOLERAT_HOLE") < Dist_WaypointMid);
};

func void DIA_Baron_MoleratHoleOutside_Info()
{	
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_00_10"); //Похоже, это нора кротокрысов. Имел с ними дело?
	AI_Output(hero, self, "DIA_BARON_MOLERAT_HOLE_01_15"); //Доводилось.
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_02_10"); //С них можно добыть жир. Под пузом толстая прослойка. Пригодится, чтобы факела сделать.
    AI_StopProcessInfos(self);
	Npc_ExchangeRoutine(self, "molerat_hole");
};


func void Hunt_SpawnButcherProxy()
{
    var C_NPC proxy;
    var C_NPC molerat;

    if (Hunt_Butcher_Done) { return; };
    
    molerat = Hlp_GetNpc(Molerat_Hunt_1);
    
    var zCVob vobMolerat; vobMolerat = _^(MEM_InstToPtr(molerat));

	// HACK: move WP to desired pos, spawn NPC there
    var int wpPtr; wpPtr = GetWaypointPtrByName("HUNT_MOLERAT_BUTCHER"); 
	if (wpPtr)
	{
		var zCWaypoint wp; wp = _^(wpPtr);
    
		var int origX; origX = wp.pos[0];
		var int origY; origY = wp.pos[1];
		var int origZ; origZ = wp.pos[2];
		
		wp.pos[0] = vobMolerat.trafoObjToWorld[3];
		wp.pos[1] = vobMolerat.trafoObjToWorld[7];
		wp.pos[2] = vobMolerat.trafoObjToWorld[11];
	};
    
    Wld_InsertNpc(Hunt_ButcherProxy, wp.name); 
    proxy = Hlp_GetNpc(Hunt_ButcherProxy);

    Hunt_Butcher_Active = TRUE;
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
	return (Npc_KnowsInfo(hero, DIA_Baron_MoleratHoleOutside) && Npc_IsDead(Molerat_Hunt_1) && Npc_IsDead(Molerat_Hunt_2));
};

func void DIA_Baron_MoleratsDead_Info()
{	
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_CLEARED_00_10"); //Этой добычи нам хватит сполна.
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_CLEARED_01_10"); //Освежевать туши сможешь?
	AI_Output(hero, self, "DIA_BARON_MOLERAT_HOLE_CLEARED_02_15"); //Конечно.
	AI_Output(self, hero, "DIA_BARON_MOLERAT_HOLE_CLEARED_03_10"); //Тогда за дело. И тащи к мосту. А я пойду, посмотрю, как там твой приятель справляется.
    AI_StopProcessInfos(self);
	self.aivar[AIV_PARTYMEMBER] = FALSE;
	TRIGGER_BRIDGE_REPAIED_BY_RIGGER();
	Hunt_SpawnButcherProxy();
};

instance DIA_Hunt_Butcher (C_INFO)
{
    npc         = Hunt_ButcherProxy;
    nr          = 1;
    important   = TRUE;
    condition   = DIA_Hunt_Butcher_Condition;
    information = DIA_Hunt_Butcher_Info;
    permanent   = FALSE;
};

func int DIA_Hunt_Butcher_Condition()
{
    var C_NPC proxy;

    if (!Hunt_Butcher_Active) { return FALSE; };
    if (Hunt_Butcher_Done)   { return FALSE; };

    proxy = Hlp_GetNpc(Hunt_ButcherProxy);

    if (!Hlp_IsValidNpc(proxy)) { return FALSE; };

    return (Npc_GetDistToNpc(hero, proxy) < 2000);
};

func void DIA_Hunt_Butcher_Info()
{
    var C_NPC proxy;

    proxy = Hlp_GetNpc(Hunt_ButcherProxy);

    /// AI_PlayCutscene(hero, "CAM_BUTCHER");
	Wld_SendTrigger("CAM_BUTCHER");
	AI_GotoNpc(hero, proxy);
    AI_PlayAni(hero, "T_STAND_2_S0");

    AI_Output(hero, hero, "DIA_HERO_HUNT_BUTCHER_00_15"); //Бедная животина, отродясь тут людей не видала.
    AI_Output(hero, hero, "DIA_HERO_HUNT_BUTCHER_01_15"); //Но мяско, да пожарить! 

    CreateInvItems(hero, ItFoMuttonRaw, 2);

    Hunt_Butcher_Done   = TRUE;
    Hunt_Butcher_Active = FALSE;

    AI_StopProcessInfos(hero);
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
	return Npc_KnowsInfo(hero, DIA_Baron_GoHunt);
};

func void DIA_Baron_Jerky_Info()
{	
	AI_Output(hero, self, "DIA_BARON_JERKY_00_15"); //А что не так с вяленым мясом?
	AI_Output(self, hero, "DIA_BARON_JERKY_01_10"); //С ним все в порядке. Но если есть возможность зажарить свежатины - то кто откажется?
	AI_Output(self, hero, "DIA_BARON_JERKY_02_10"); //А вяленое мясо оставим на крайний случай. Кто знает, управимся ли до заката.
};


instance DIA_Baron_Crossbow (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 3;
	condition	= DIA_Baron_Crossbow_Condition;
	information	= DIA_Baron_Crossbow_Info;
	permanent	= 0;
	important 	= 0;
	description = "Какой у тебя большой арбалет!";
};                       

func int DIA_Baron_Crossbow_Condition()
{
	return Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat);
};

func void DIA_Baron_Crossbow_Info()
{	
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_00_15"); //Какой у тебя большой арбалет!
	AI_Output(self, hero, "DIA_BARON_CROSSBOW_01_10"); //Люблю поохотиться. Это успокаивает. А потом можно с холодной головой делами заниматься.
	AI_Output(hero, self, "DIA_BARON_CROSSBOW_02_15"); //Можешь научить меня стрелять из арбалета?
	AI_Output(self, hero, "DIA_BARON_CROSSBOW_03_10"); //Тебя? Не пойми неправильно, но ты еще вчера был под стражей. А с такой игрушкой можно наворотить дел.
};


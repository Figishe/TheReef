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

instance DIA_Baron_GoHunt (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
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

	Npc_ExchangeRoutine(self, "hunt");
    self.aivar[AIV_PARTYMEMBER] = TRUE;

	Wld_InsertNpc(Molerat_Hunt_1, "FP_ROAM_HUNT_MOLERAT1");
	Wld_InsertNpc(Molerat_Hunt_2, "FP_ROAM_HUNT_MOLERAT2");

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


instance DIA_Baron_MoleratsDead (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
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
	Npc_ExchangeRoutine(self, "wait_bridge_repair");
	self.aivar[AIV_PARTYMEMBER] = FALSE;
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

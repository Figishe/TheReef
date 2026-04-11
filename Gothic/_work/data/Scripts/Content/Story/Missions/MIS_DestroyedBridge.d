instance DIA_Baron_ReachDestroyedBridge (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ReachDestroyedBridge_Condition;
	information	= DIA_Baron_ReachDestroyedBridge_Info;
	permanent	= 0;
	important 	= 1;
};                       

func int DIA_Baron_ReachDestroyedBridge_Condition()
{
	return (Npc_GetDistToWP(hero, "BRIDGE_BARON") < Dist_ReactBridgeDestroyed);
};

func void DIA_Baron_ReachDestroyedBridge_Info()
{	
	AI_Output(self, other, "DIA_BARON_BRIDGE_DESTROYED_00_10"); //Черт! Ни метра не пройти по этому берегу.
    AI_Output(other, self, "DIA_BARON_BRIDGE_DESTROYED_01_15"); //Уверен, мы с Канатом что-нибудь придумаем.
    AI_StopProcessInfos(self);
};



instance DIA_Rigger_ReachDestroyedBridge(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_ReachDestroyedBridge_Condition;
	information	= DIA_Rigger_ReachDestroyedBridge_Info;
	permanent	= 0;
	important 	= 1;
};                       

func int DIA_Rigger_ReachDestroyedBridge_Condition()
{
	return (Npc_GetDistToWP(hero, "BRIDGE_BARON") < Dist_ReactBridgeDestroyed && Npc_KnowsInfo(hero, DIA_Baron_ReachDestroyedBridge));
};

func void DIA_Rigger_ReachDestroyedBridge_Info()
{	
    var C_NPC Baron;		Baron = Hlp_GetNpc(NPC_Baron);
    var C_NPC Rigger;		Rigger = Hlp_GetNpc(NPC_Rigger);
	AI_Output(Rigger, hero, "DIA_RIGGER_BRIDGE_IDEA_00_05"); //Думаю, я могу соорудить тут что-то вроде веревочного моста.
	AI_Output(Rigger, hero, "DIA_RIGGER_BRIDGE_IDEA_01_05"); //Веревки у нас достаточно. Правда вот доски придется поискать.
    AI_TurnToNpc(Baron, Rigger);
    AI_WaitTillEnd(Baron, Rigger);
    AI_Output(Baron, hero, "DIA_RIGGER_BRIDGE_IDEA_02_10"); //Так найдите их! Сходите назад по дороге, может там что есть. Но не задерживайтесь!
    AI_StopProcessInfos(self);
    AI_StopProcessInfos(Baron);
    Npc_ExchangeRoutine(Rigger, "follow_seek_planks");
    Npc_ExchangeRoutine(Baron, "wait_bridge_repair");
};


instance DIA_Rigger_GoSeekPlanksOnCape(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksOnCape_Condition;
	information	= DIA_Rigger_GoSeekPlanksOnCape_Info;
	permanent	= 0;
	important 	= 1;
};                       

func int DIA_Rigger_GoSeekPlanksOnCape_Condition()
{
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_CAPE") < Dist_ReactGoSeekPlanksOnCape) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksOnCape_Info()
{	
    AI_Output(self, other, "DIA_RIGGER_PLANKS_CAPE_00_05"); //Идем на мыс? Хорошая идея.
	AI_Output(self, other, "DIA_RIGGER_PLANKS_CAPE_01_05"); //Там есть сквозной грот. Я слышал байки о том, как там укрывался один пират.
	AI_Output(self, other, "DIA_RIGGER_PLANKS_CAPE_02_05"); //Может, он оставил и нам подарок?
    AI_StopProcessInfos(self);
};

instance DIA_Rigger_GoSeekPlanksInBarn(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksInBarn_Condition;
	information	= DIA_Rigger_GoSeekPlanksInBarn_Info;
	permanent	= 0;
	important 	= 1;
};                       

func int DIA_Rigger_GoSeekPlanksInBarn_Condition()
{
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_BARN") < Dist_ReactGoSeekPlanksInBarn) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksInBarn_Info()
{	
    AI_Output(self, other, "DIA_RIGGER_WATER_SPRING_00_05"); //Тут источник! Без пресной воды не останемся. И наконец-то я смою эту чертову соль с лица!
	AI_Output(self, other, "DIA_RIGGER_WATER_SPRING_01_05"); //Загляни в сарай, есть там что?
    AI_StopProcessInfos(self);
};

instance DIA_Rigger_GoSeekPlanksInForest(C_INFO)
{
    npc          = NPC_Rigger;
    nr           = 1;
    condition    = DIA_Rigger_GoSeekPlanksInForest_Condition;
    information  = DIA_Rigger_GoSeekPlanksInForest_Info;
    permanent    = FALSE;
    important    = TRUE;
};                       

func int DIA_Rigger_GoSeekPlanksInForest_Condition()
{
    return ((Npc_GetDistToWP(self, "SEEK_PLANKS_FOREST") < Dist_ReactGoSeekPlanksInForest) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksInForest_Info()
{   
    AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_00_05"); //Идем в лес? Ты уверен?
	AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_01_05"); //Мой топор, конечно, хорош, но эти столетние деревья мы не повалим, если ты об этом подумал.
	AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_02_05"); //А эти опавшие ветки... Они никуда не годятся. Это же труха! 
	AI_Output(self, other, "DIA_RIGGER_PLANKS_FOREST_03_05"); //И черт его знает, кто водится в этом лесу. Давай оставим этот вариант напоследок. А сейчас пройдемся по побережью или вроде того.
    AI_StopProcessInfos(self);
};

instance DIA_Rigger_GoSeekPlanksInArrivalBay(C_INFO)
{
    npc          = NPC_Rigger;
    nr           = 1;
    condition    = DIA_Rigger_GoSeekPlanksInArrivalBay_Condition;
    information  = DIA_Rigger_GoSeekPlanksInArrivalBay_Info;
    permanent    = FALSE;
    important    = TRUE;
};                       

func int DIA_Rigger_GoSeekPlanksInArrivalBay_Condition()
{
    if ((Npc_GetDistToWP(self, "SEEK_PLANKS_ARRIVAL_BAY") < Dist_ReactGoSeekPlanksInArrivalBay) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge))
    {
        return TRUE;
    };
};

func void DIA_Rigger_GoSeekPlanksInArrivalBay_Info()
{   
    AI_Output(self, other, "DIA_RIGGER_PLANKS_BOAT_00_05"); //Назад? Ты же не думаешь пустить лодку на доски?
	AI_Output(self, other, "DIA_RIGGER_PLANKS_BOAT_01_05"); //Дружище, я еще планирую вернуться отсюда!
	AI_Output(other, self, "DIA_RIGGER_PLANKS_BOAT_02_15"); //Ты что, я и подумать не мог! Просто осматриваюсь.
    AI_StopProcessInfos(self);
};
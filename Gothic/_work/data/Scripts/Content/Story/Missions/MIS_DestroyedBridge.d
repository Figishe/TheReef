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
	AI_Output(self, other, "DIA_BARON_BRIDGE_DESTROYED_00_10"); //Черт! Ни метра не пройти по этой дороге.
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
	Baron.aivar[AIV_PARTYMEMBER] = FALSE;
	Rigger.aivar[AIV_PARTYMEMBER] = TRUE;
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

instance DIA_Rigger_GoSeekPlanksInCapeGrotto(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GoSeekPlanksInCapeGrotto_Condition;
	information	= DIA_Rigger_GoSeekPlanksInCapeGrotto_Info;
	permanent	= 0;
	important 	= 1;
};                       

func int DIA_Rigger_GoSeekPlanksInCapeGrotto_Condition()
{
	return ((Npc_GetDistToWP(self, "SEEK_PLANKS_CAPE_GROTTO") < Dist_ReactGoSeekPlanksOnCape) && Npc_KnowsInfo(hero, DIA_Rigger_ReachDestroyedBridge));
};

func void DIA_Rigger_GoSeekPlanksInCapeGrotto_Info()
{	
	AI_Output(self, hero, "DIA_RIGGER_CAPE_GROTTO_ENTER_00_05"); //Береги голову! А то, знаешь, камень сверху отвалится и убьет.
	AI_Output(self, hero, "DIA_RIGGER_CAPE_GROTTO_ENTER_01_05"); //Не люблю я эти пещеры. Не дышится мне в них. То ли дело в шторм, да на мачте привязанным!
	AI_Output(self, hero, "DIA_RIGGER_CAPE_GROTTO_ENTER_02_05"); //Я тут, пожалуй, подожду. Ты глянь, есть там чего или нет.
	AI_Output(hero, self, "DIA_RIGGER_CAPE_GROTTO_ENTER_03_15"); //Ладно, я зайду. А ты - берегись летучих мышей!
    AI_StopProcessInfos(self);
	Npc_ExchangeRoutine(self, "wait_cape_grotto_entrance");
};
       

var int PlanksFoundInGrotto;

func void TRIGGER_GROTTO_PLANKS_FOUND()
{
	PlanksFoundInGrotto = TRUE;
	AI_Output(hero, NULL, "DIA_HERO_CAPE_GROTTO_PLANKS_FOUND_00_15"); //Обломки судна. На доски сгодится.
};

instance DIA_Rigger_PlanksFoundInGrotto(C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_PlanksFoundInGrotto_Condition;
	information	= DIA_Rigger_PlanksFoundInGrotto_Info;
	permanent	= 0;
	important 	= 1;
};                       

func int DIA_Rigger_PlanksFoundInGrotto_Condition()
{
	return PlanksFoundInGrotto && Npc_KnowsInfo(hero, DIA_Rigger_GoSeekPlanksInCapeGrotto);
};

func void DIA_Rigger_PlanksFoundInGrotto_Info()
{	
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_GROTTO_00_05"); //Ну как?
	AI_Output(hero, self, "DIA_RIGGER_PLANKS_IN_GROTTO_01_15"); //Там есть обломки судна с другой стороны. 
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_IN_GROTTO_02_05"); //Пойдет на доски. Готов тащить?
	AI_Output(hero, self, "DIA_RIGGER_PLANKS_IN_GROTTO_03_15"); //Готов! Потащили.
    AI_StopProcessInfos(self);
	AI_StartState(self, ZS_DeliverPlanks, 1, "");
};

func void ZS_DeliverPlanks()
{
    PlayVideo("deliver_planks.bik");
	AI_Teleport(self, "BRIDGE_RIGGER");
	AI_Teleport(hero, "BRIDGE_RIGGER");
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

	self.aivar[AIV_PARTYMEMBER] = FALSE;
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

instance DIA_Rigger_PlanksDelivered(C_INFO)
{
    npc          = NPC_Rigger;
    nr           = 1;
    condition    = DIA_Rigger_DIA_Rigger_PlanksDelivered_Condition;
    information  = DIA_Rigger_DIA_Rigger_PlanksDelivered_Info;
    permanent    = FALSE;
    important    = TRUE;
};                       

func int DIA_Rigger_DIA_Rigger_PlanksDelivered_Condition()
{
    return Npc_KnowsInfo(hero, DIA_Rigger_PlanksFoundInGrotto);
};

func void DIA_Rigger_DIA_Rigger_PlanksDelivered_Info()
{   
	AI_Output(hero, self, "DIA_RIGGER_PLANKS_DELIVERED_00_15"); //Что дальше? Нужна помощь?
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVERED_01_05"); //Мне надо перелезть на другую сторону по скале и закрепить там веревки. Это займет время. 
	AI_Output(self, hero, "DIA_RIGGER_PLANKS_DELIVERED_02_05"); //Тут вы наврятли чем-то поможете. Расслабьтесь. Полюбуйтесь пейзажем.
    self.aivar[AIV_PARTYMEMBER] = FALSE;
	AI_StopProcessInfos(self);
};
INSTANCE DIA_Baron_ArrivalBoat (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ArrivalBoat_Condition;
	information	= DIA_Baron_ArrivalBoat_Info;
	permanent	= 0;
	important 	= 1;
};                       

FUNC INT DIA_Baron_ArrivalBoat_Condition()
{
	return 0; // TODO: arrival flag
};

FUNC VOID DIA_Baron_ArrivalBoat_Info()
{	
	AI_Output(other, self, "DIA_BARON_ARRIVAL_BOAT_00_15"); //Вот и приплыли. Дальше морем не пройти - самоубийство.
    AI_Output(self, other, "DIA_BARON_ARRIVAL_BOAT_01_10"); //Отсюда доберемся по суше. Здесь когда-то проходил торговый путь. Потом землетрясение внесло... коррективы. Дорога стала непроходима.
    AI_Output(self, other, "DIA_BARON_ARRIVAL_BOAT_02_10"); //По крайней мере частично она должна была сохраниться. Нам надо выйти на нее - и двигаться на запад.
    AI_Output(other, self, "DIA_BARON_ARRIVAL_GOAL_00_15"); //В чем наша цель?
    AI_Output(self, other, "DIA_BARON_ARRIVAL_GOAL_01_10"); //Я ищу корабль, который потерпел крушение этой ночью. На нем перевозили ценный груз. Мне нужно вернуть его.
};

INSTANCE DIA_Baron_ArrivalWreck (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_ArrivalWreck_Condition;
	information	= DIA_Baron_ArrivalWreck_Info;
	permanent	= 0;
	important 	= 0;
    description = "Откуда ты знаешь о крушении? Кто-то выжил?";
};                       

FUNC INT DIA_Baron_ArrivalWreck_Condition()
{
	if ( Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
	{
		return 1;
	};
};

FUNC VOID DIA_Baron_ArrivalWreck_Info()
{	
	AI_Output(other, self, "DIA_BARON_ARRIVAL_WRECK_00_15"); //Откуда ты знаешь о крушении? Кто-то выжил?
    AI_Output(self, other, "DIA_BARON_ARRIVAL_WRECK_01_10"); //У меня есть свои источники. А вам эти детали ни к чему. Ваша задача - помочь мне добраться до корабля раньше, чем до него доберутся мародеры.
};

INSTANCE DIA_Baron_ArrivalCargo (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_ArrivalCargo_Condition;
	information	= DIA_Baron_ArrivalCargo_Info;
	permanent	= 0;
	important 	= 0;
    description = "Что за груз ты ищешь?";
};                       

FUNC INT DIA_Baron_ArrivalCargo_Condition()
{
	if ( Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
	{
		return 1;
	};
};

FUNC VOID DIA_Baron_ArrivalCargo_Info()
{	
	AI_Output(other, self, "DIA_BARON_ARRIVAL_CARGO_00_15"); //Что за груз ты ищешь?
    AI_Output(self, other, "DIA_BARON_ARRIVAL_CARGO_01_10"); //Вы сами увидите, когда мы доберемся до корабля. Не хочу забивать вам голову такими нюансами.
    AI_Output(self, other, "DIA_BARON_ARRIVAL_CARGO_02_10"); //Сейчас главная задача - найти сам корабль. Остальное обсудим позже.
};

INSTANCE DIA_Rigger_ArrivalRigger (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 0;
	condition	= DIA_Rigger_ArrivalRigger_Condition;
	information	= DIA_Rigger_ArrivalRigger_Info;
	permanent	= 0;
	important 	= 1;
};                       

FUNC INT DIA_Rigger_ArrivalRigger_Condition()
{
	if ( Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
	{
		return 1;
	};
};

FUNC VOID DIA_Rigger_ArrivalRigger_Info()
{	
    AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_00_05"); //Как тебе морская прогулка, а? Размялся?
    AI_Output(other, self, "DIA_RIGGER_ARRIVAL_RIGGER_01_15"); //И не говори. Скажи спасибо, что мы еще не кормим рыб.
    AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_02_05"); //Я в тебе и не сомневался. Стал бы я иначе рекомендовать именно ТЕБЯ Барону!
    AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_03_05"); //Думал, так и будешь гнить в темнице? Теперь за тобой должок.
    AI_Output(self, other, "DIA_RIGGER_ARRIVAL_RIGGER_04_05"); //Ладно, поговорим позже. Хочу отойти подальше от этого "морского аромата".
};

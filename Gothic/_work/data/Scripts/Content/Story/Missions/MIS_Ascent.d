instance DIA_Rigger_AscentBaseCargo (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentBaseCargo_Condition;
	information	= DIA_Rigger_AscentBaseCargo_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_AscentBaseCargo_Condition()
{
    if (MIS_Ascent_status != MIS_ACTIVE) { return FALSE; };
    if (AscentLevel > 0) { return FALSE; };
	return Npc_GetDistToWP(Rigger, "REEF_LEVEL0_RIGGER") <= Dist_WaypointMid;
};

func void DIA_Rigger_AscentBaseCargo_Info()
{
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_00_05"); //Смотри, как грузы раскидало.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_01_05"); //Видишь, сколько ящиков? Может, все ценное в них, и далеко лезть не придется?
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_BASE_CARGO_02_15"); //Думаешь, все золото тебе под ноги насыпало?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_03_05"); //Думаю, надо осмотреть то, до чего можем дотянуться сразу.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_04_05"); //Ладно, все равно лезть придется. А тут так, может, пару монет прикарманим.
    AI_StopProcessInfos(self);
};


instance DIA_Rigger_AscentStatusBaseRigger (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentStatusBaseRigger_Condition;
	information	= DIA_Rigger_AscentStatusBaseRigger_Info;
	permanent	= true;
	important	= false;
	description = "Ну что?";
};

func int DIA_Rigger_AscentStatusBaseRigger_Condition()
{
	return (MIS_Ascent_status == MIS_ACTIVE) && (AscentLevel == 0);
};

func void DIA_Rigger_AscentStatusBaseRigger_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //Ну что?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_00_05"); //Да вот, думаю, как бы тут пролезть.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_01_05"); //Под дождем на мачте привычно, а вот по скалам я так еще не лазал.
};


instance DIA_Baron_AscentStatusMiddleBaron (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_AscentStatusMiddleBaron_Condition;
	information	= DIA_Baron_AscentStatusMiddleBaron_Info;
	permanent	= true;
	important	= false;
	description = "Каков план?";
};

func int DIA_Baron_AscentStatusMiddleBaron_Condition()
{
	return (MIS_Ascent_status == MIS_ACTIVE) && (AscentLevel == 1) && (MIS_Headache_status != MIS_ACTIVE);
};

func void DIA_Baron_AscentStatusMiddleBaron_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	AI_Output(self, other, "DIA_BARON_ASCENT_STATUS_MIDDLE_BARON_00_10"); //Спроси у своего приятеля - он же там с веревками возится.
    if (MIS_Crossbow_status == MIS_ACTIVE)
    {
        DIA_Baron_CrossbowStatus_Info();
    };

	if (Npc_KnowsInfo(self, DIA_Baron_HerbsDelivered))
	{
		AI_Output(self, other, "DIA_BARON_ASCENT_STATUS_MIDDLE_BARON_01_10"); //И спасибо, что принес травы.
	};
};
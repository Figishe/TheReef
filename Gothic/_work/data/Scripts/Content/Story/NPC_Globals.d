var C_NPC Baron;
var C_NPC Rigger;
var C_NPC Hermit;
var C_NPC VagrantLeader;
var C_NPC VagrantArcher;

var C_NPC Diego;
var C_NPC Lester;

func void  B_InitNpcGlobals()
{
    Baron = Hlp_GetNpc(NPC_Baron);
	Rigger = Hlp_GetNpc(NPC_Rigger);
    Hermit = Hlp_GetNpc(NPC_Hermit);
    VagrantLeader = Hlp_GetNpc(NPC_VagrantLeader);
    VagrantArcher = Hlp_GetNpc(NPC_VagrantArcher);

    Diego = Hlp_GetNpc(PC_Thief);
    Lester = Hlp_GetNpc(PC_Psionic);
};

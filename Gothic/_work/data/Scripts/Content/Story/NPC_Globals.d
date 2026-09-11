var C_NPC Baron;
var C_NPC Rigger;
var C_NPC Hermit;
var C_NPC VagrantLeader;
var C_NPC VagrantArcher;

func void  B_InitNpcGlobals()
{
    Baron = Hlp_GetNpc(NPC_Baron);
	Rigger = Hlp_GetNpc(NPC_Rigger);
    Hermit = Hlp_GetNpc(NPC_Hermit);
    VagrantLeader = Hlp_GetNpc(NPC_VagrantLeader);
    VagrantArcher = Hlp_GetNpc(NPC_VagrantArcher);
};

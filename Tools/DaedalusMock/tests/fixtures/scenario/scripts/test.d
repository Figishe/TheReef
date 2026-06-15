class C_NPC {
    var int id;
    var func daily_routine;
};
class C_ITEM {
    var int id;
};
class C_INFO {
    var C_NPC npc;
    var int nr;
    var int important;
    var func condition;
    var func information;
    var string description;
    var int permanent;
};

instance hero(C_NPC);
var C_NPC self;
var C_NPC other;
var C_NPC Baron;
var int boot_order;
var int scenario_flag;
var int dialogue_runs;
var int choice_runs;
var int pc_trigger_runs;
var int npc_trigger_runs;

instance PC_Hero(C_NPC) { id = 1; };
instance NPC_Baron(C_NPC) {
    id = 2;
    daily_routine = Rtn_start_2;
};
instance ItFo_Test(C_ITEM) { id = 10; };

instance DIA_Baron_Test(C_INFO) {
    npc = NPC_Baron;
    nr = 10;
    condition = DIA_Baron_Test_Condition;
    information = DIA_Baron_Test_Info;
    description = "Test info";
};

func int DIA_Baron_Test_Condition() {
    return 1;
};

func void DIA_Baron_Test_Info() {
    dialogue_runs += 1;
    Info_ClearChoices(DIA_Baron_Test);
    Info_AddChoice(DIA_Baron_Test, "Continue", DIA_Baron_Test_Choice);
};

func void DIA_Baron_Test_Choice() {
    choice_runs += 1;
    Info_ClearChoices(DIA_Baron_Test);
};

func void STARTUP_TESTWORLD() {
    boot_order = boot_order * 10 + 1;
    Wld_InsertNpc(NPC_Baron, "BARON");
};

func void INIT_TESTWORLD() {
    boot_order = boot_order * 10 + 2;
};

func void B_InitNpcGlobals() {
    Baron = Hlp_GetNpc(NPC_Baron);
};

func int NextLocal() {
    var int counter;
    counter += 1;
    return counter;
};

func void Rtn_start_2() {
    TA_Stand(00, 00, 12, 00, "BARON");
    TA_Stand(12, 00, 24, 00, "FAR");
};

func void Rtn_night_2() {
    TA_Stand(22, 00, 06, 00, "FAR");
    TA_Stand(06, 00, 22, 00, "BARON");
};

func void TRIGGER_PC_TEST() {
    pc_trigger_runs += 1;
};

func void TRIGGER_NPC_TEST() {
    npc_trigger_runs += 1;
};

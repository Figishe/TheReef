instance Harpie_Ship_1 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_2 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_3 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_4 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_5 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_6 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_7 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_8 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_9 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};

instance Harpie_Ship_10 (Mst_Default_Harpie)
{
	Set_Harpie_Visuals();
	Npc_SetToFistMode(self);
};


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
	if Kapitel < 2 { return false; };
    if (MIS_Ascent_status != MIS_ACTIVE) { return FALSE; };
    if (MIS_Ascent_Level > 0) { return FALSE; };
	return Npc_GetDistToWP(Rigger, "REEF_LEVEL0_RIGGER") <= Dist_WaypointMid;
};

func void DIA_Rigger_AscentBaseCargo_Info()
{
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_00_05"); //Patrz, jak rozrzuci³o ³adunek.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_01_05"); //Widzisz, ile tu skrzyñ? Mo¿e wszystkie kosztownoœci s¹ w œrodku i nie trzeba bêdzie daleko w³aziæ?
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_BASE_CARGO_02_15"); //Myœlisz, ¿e ca³e z³oto wysypa³o ci siê pod nogi?
	AI_RiggerMoral_AddGreed(self, 10); // chapter 2: ascent start
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_03_05"); //Myœlê, ¿e trzeba przejrzeæ to, co mamy pod rêk¹.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_BASE_CARGO_04_05"); //Dobra, i tak trzeba bêdzie w³aziæ. Ale mo¿e tu przynajmniej zgarniemy parê monet.
	AI_LogToDiary(TOPIC_ASCENT, "U podnó¿a ska³y pe³no skrzyñ ze statku. Wêze³ radzi rozejrzeæ siê, póki jest okazja. Po to, czego szuka Baron, pewnie i tak trzeba bêdzie siê wspi¹æ.");
    AI_StopProcessInfos(self);
};


instance DIA_Rigger_AscentStatusRigger (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentStatusRigger_Condition;
	information	= DIA_Rigger_AscentStatusRigger_Info;
	permanent	= true;
	important	= false;
	description = "No i co?";
};

func int DIA_Rigger_AscentStatusRigger_Condition()
{
	return (MIS_Ascent_status == MIS_ACTIVE);
};

func void DIA_Rigger_AscentStatusRigger_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_RIGGER_STATUS_00_15"); //No i co?

	if MIS_Ascent_Level == 0
	{ 
		AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_00_05"); //Zastanawiam siê, którêdy têdy przeleŸæ.
		AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_01_05"); //Na maszt w deszczu nieraz siê w³azi³o, ale po takich ska³ach jeszcze nie.
	}
	else if Npc_KnowsInfo(other, DIA_Rigger_AscentLevel2RopesReady)
	{
		AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_06_05"); //Zbierajcie siê. I niech Baron ruszy tu ty³ek!
	}
	else if Npc_KnowsInfo(hero, DIA_Rigger_AscentFoliantFound)
	{
		AI_Output(self, other, "DIA_RIGGER_BARON_UNARMED_FOOL_02_05"); //Wiesz, ten tom bardzo mnie niepokoi...
		AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_06_05"); //Mo¿esz pójœæ do Barona i zapytaæ, co to znaczy?
	}
	else 
	{
		AI_Output(self, other, "DIA_RIGGER_ASCENT_STATUS_BASE_RIGGER_00_05"); //Zastanawiam siê, którêdy têdy przeleŸæ.
	};
};


instance DIA_Baron_AscentStatusMiddleBaron (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_AscentStatusMiddleBaron_Condition;
	information	= DIA_Baron_AscentStatusMiddleBaron_Info;
	permanent	= true;
	important	= false;
	description = "Jaki jest plan?";
};

func int DIA_Baron_AscentStatusMiddleBaron_Condition()
{
	return (MIS_Ascent_status == MIS_ACTIVE) && (MIS_Ascent_Level == 1) && (MIS_Headache_status != MIS_ACTIVE);
};

func void DIA_Baron_AscentStatusMiddleBaron_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Jaki jest plan?
	AI_Output(self, other, "DIA_BARON_ASCENT_STATUS_MIDDLE_BARON_00_10"); //Spytaj swojego kompana. To on siê tam uwija z linami.
    if (MIS_Crossbow_status == MIS_ACTIVE)
    {
        DIA_Baron_CrossbowStatus_Info();
    };

	if (MIS_Headache_status == MIS_COMPLETED) 
	{
		AI_Output(self, other, "DIA_BARON_ASCENT_STATUS_MIDDLE_BARON_01_10"); //I dziêki za zio³a.
	};
};


instance DIA_Rigger_AscentFoliantFound (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentFoliantFound_Condition;
	information	= DIA_Rigger_AscentFoliantFound_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_AscentFoliantFound_Condition()
{
	return Npc_GetDistToWP(self, "REEF_LEVEL1_RIGGER_FOLIANT") <= Dist_WaypointMid;
};

func void DIA_Rigger_AscentFoliantFound_Info()
{
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_FOUND_00_05"); //S³uchaj, z linami sam sobie poradzê. Chcia³em tylko pogadaæ z tob¹ na osobnoœci.
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_FOUND_01_15"); //O co chodzi?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_FOUND_02_05"); //Widzisz? Tu te¿ s¹ rzeczy ze statku. Jak siê tu wdrapa³em, przejrza³em ³adunek.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_FOUND_03_05"); //I znalaz³em tê ksiêgê!

	Info_ClearChoices(DIA_Rigger_AscentFoliantFound);
	Info_AddChoice(DIA_Rigger_AscentFoliantFound, "Co to za ksiêga? Poka¿.", DIA_Rigger_AscentFoliantGive_Info);
};

var int AscentWhyFoliantScaryAsked;
var int AscentIsRiggerScaredAsked;
var int AscentDontWorryAsked;

func void DIA_Rigger_AscentFoliantFound_AddChoices()
{
	Info_ClearChoices(DIA_Rigger_AscentFoliantFound);

	Info_AddChoice(DIA_Rigger_AscentFoliantFound, "(KONIEC) Dowiem siê, co to za ksiêga.", DIA_Rigger_AscentFoliantResearchAgree_Info);

	if !(AscentDontWorryAsked)
	{
		Info_AddChoice(DIA_Rigger_AscentFoliantFound, "WêŸle, to tylko jakaœ uczona ksiêga.", DIA_Rigger_AscentDontWorry_Info);
	};

	if !(AscentIsRiggerScaredAsked)
	{
		Info_AddChoice(DIA_Rigger_AscentFoliantFound, "A ty siê boisz?", DIA_Rigger_AscentIsRiggerScared_Info);
	};

	if !(AscentWhyFoliantScaryAsked)
	{
		Info_AddChoice(DIA_Rigger_AscentFoliantFound, "Co takiego jest w tej ksiêdze?", DIA_Rigger_AscentWhyFoliantScary_Info);
	};
	
};

func void DIA_Rigger_AscentFoliantGive_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_00_15"); //Co to za ksiêga? Poka¿.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_01_05"); //Trzymaj.
	B_GiveInvItems(self, other, ItWrMagicFoliant, 1);
	MIS_Rivals_MoveToSpy();
	AI_RiggerMoral_AddFear(self, 35); // chapter 2: foliant found
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_02_05"); //Nie chcê siaæ paniki, ale od tych run mam ciarki.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_03_05"); //Na magii siê nie znam. Zawsze trzyma³em siê od niej z daleka.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_04_05"); //A tu, w samym œrodku ³adunku, taka ksiêga!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_05_05"); //Co mam o tym myœleæ? A ty co o tym myœlisz?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_06_05"); //Mo¿esz pójœæ do Barona i zapytaæ, co to znaczy?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_GIVE_07_05"); //Wolê go sam nie pytaæ, póki siê nie uspokojê. Jeszcze pomyœli, ¿e pêkam.
	Log_CreateTopic(TOPIC_FOLIANT, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_FOLIANT, LOG_RUNNING);
	AI_LogToDiary(TOPIC_FOLIANT, "Wêze³ znalaz³ wœród ³adunku ksiêgê zapisan¹ runami. Porz¹dnie go to zaniepokoi³o. Muszê siê dowiedzieæ, co to za ksiêga, ¿eby go uspokoiæ.");

	DIA_Rigger_AscentFoliantFound_AddChoices();
};

func void DIA_Rigger_AscentWhyFoliantScary_Info()
{
	AscentWhyFoliantScaryAsked = true;
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_00_15"); //Co takiego jest w tej ksiêdze?
	AI_RiggerMoral_AddFear(self, 5); // chapter 2: optional fear bite
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_01_05"); //No w³aœnie, co w niej jest? Ja nie wiem, ty nie wiesz. Magiczne pismo!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_02_05"); //Baron te¿ nie jest g³upi. Zachowuje siê, jakby mia³ wszystko pod kontrol¹.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_03_05"); //A jeœli na statku jest magiczna pu³apka? Jeœli tylko zaklêcie z tej ksiêgi pozwoli nam przejœæ?
	AI_Output(self, other, "DIA_RIGGER_ASCENT_WHY_FOLIANT_SCARY_04_05"); //Nie wiemy, co jest na górze. A Baron najwyraŸniej wie. Strach siê tam pchaæ bez niego!
	DIA_Rigger_AscentFoliantFound_AddChoices();
};

func void DIA_Rigger_AscentDontWorry_Info()
{
	AscentDontWorryAsked = true;
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_00_15"); //WêŸle, to tylko jakaœ uczona ksiêga.
	AI_WaitTillEnd(self, hero);
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_01_15"); //Kto wie, co jeszcze wieŸli w tych skrzyniach. Przecie¿ statek nie rozbi³ siê przez ksiêgê.
	AI_RiggerMoral_AddFear(self, -15); // chapter 2: foliant calm down
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_02_05"); //Myœlisz, ¿e to zwyk³a ksiêga?
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_03_15"); //Mo¿e nie ca³kiem zwyk³a. Magowie coœ tam napisali. Ale nie ma siê czym martwiæ.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_DONT_WORRY_04_05"); //Chcia³bym w to wierzyæ.
};

func void DIA_Rigger_AscentIsRiggerScared_Info()
{
	AscentIsRiggerScaredAsked = true;
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_00_15"); //A ty siê boisz?
	AI_RiggerMoral_AddFear(self, 5); // chapter 2: foliant - fear bite
	AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_01_05"); //Wcale siê nie bojê! Po prostu widzia³em, do czego magowie s¹ zdolni.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_02_05"); //Mo¿e to jakiœ mag rozbi³ ten statek. Specjalnie, ¿eby nikt nie dobra³ siê do ³adunku!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_03_05"); //A my pchamy siê jak g³upcy i sami nie wiemy dok¹d ani po co!
	
	if Npc_KnowsInfo(other, DIA_Rigger_MetHermit)
	{
		AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_04_05"); //Zaraz, mówi³eœ przecie¿, ¿e ten pustelnik by³ kiedyœ magiem.
		AI_Output(self, other, "DIA_RIGGER_ASCENT_IS_RIGGER_SCARED_05_05"); //A jeœli to jego ksiêga? Jeœli to on rozbi³ statek?
		AI_LogToDiary(TOPIC_FOLIANT, "Wêze³ podejrzewa, ¿e pustelnik mieszkaj¹cy nieopodal mo¿e mieæ coœ wspólnego z t¹ ksiêg¹. Sam przecie¿ mówi³, ¿e kiedyœ by³ magiem.");
	};

	DIA_Rigger_AscentFoliantFound_AddChoices();
};

func void DIA_Rigger_AscentFoliantResearchAgree_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_FOLIANT_RESEARCH_AGREE_00_15"); //Dowiem siê, co to za ksiêga.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_RESEARCH_AGREE_01_05"); //Dziêki. Nie chcê sam ³amaæ sobie nad tym g³owy.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_FOLIANT_RESEARCH_AGREE_02_05"); //Jak siê czegoœ dowiesz, wróæ do mnie.
	AI_StopProcessInfos(self);
	Npc_ExchangeRoutine(self, "reef_level1");
	MIS_Hunt_BaronCooksMeat();
};

//   ---------------------- Rigger prepares ropes ---------------------------

var int Ascent_Level2RopesShown;

func void MIS_Ascent_ShowLevel2Ropes()
{
	if Ascent_Level2RopesShown { return; };
	Wld_SendTrigger("MOVER_ROPES_LEVEL2_SHOW");
	Ascent_Level2RopesShown = true;
};

func void MIS_Ascent_HideLevel2Ropes()
{
	if !Ascent_Level2RopesShown { return; };
	Wld_SendTrigger("MOVER_LEVEL2_ROPES");
	Ascent_Level2RopesShown = false;
};

//   ---------------------- Baron comments Foliant ---------------------------

instance DIA_Baron_FoliantBaronComment (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_FoliantBaronComment_Condition;
	information	= DIA_Baron_FoliantBaronComment_Info;
	permanent	= false;
	important	= false;
	description = "ZnaleŸliœmy tê ksiêgê na skale.";
};

func int DIA_Baron_FoliantBaronComment_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_HasItems(other, ItWrMagicFoliant);
};

var int FoliantBaronComment_MageAlive;
var int FoliantBaronComment_MagicTrap;
var int FoliantBaronComment_MagicCargo;

func void DIA_Baron_FoliantBaronComment_AddChoices()
{
	if (FoliantBaronComment_MageAlive && FoliantBaronComment_MagicCargo && FoliantBaronComment_MagicTrap)
	{
		return;	
	};

	if (MIS_Ascent_status == MIS_COMPLETED) { return; }; // only one MageAlive option was autoselected 

	Info_ClearChoices(DIA_Baron_FoliantBaronComment);

	if !(FoliantBaronComment_MagicTrap)
	{
		Info_AddChoice(DIA_Baron_FoliantBaronComment, "Czy na statku jest magiczna pu³apka?", DIA_Baron_FoliantMagicTrap_Info);
	};
	if !(FoliantBaronComment_MagicCargo)
	{
		Info_AddChoice(DIA_Baron_FoliantBaronComment, "Szukamy magicznego ³adunku?", DIA_Baron_FoliantMagicCargo_Info);
	};
	if !(FoliantBaronComment_MageAlive)
	{
		Info_AddChoice(DIA_Baron_FoliantBaronComment, "Mag prze¿y³?", DIA_Baron_FoliantMageAlive_Info);
	};
};

func void DIA_Baron_FoliantMageAlive_Info()
{
	FoliantBaronComment_MageAlive = true;
	AI_Output(hero, self, "DIA_BARON_FOLIANT_MAGE_ALIVE_00_15"); //Mag prze¿y³?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGE_ALIVE_01_10"); //Prze¿y³, ale jest w ciê¿kim stanie.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGE_ALIVE_02_10"); //Myœlisz, ¿e do teleportacji wystarczy pstrykn¹æ palcami?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGE_ALIVE_03_10"); //Jest zupe³nie wyczerpany.
	AI_LogToDiary(TOPIC_FOLIANT, "Baron mówi, ¿e mag prze¿y³, ale zu¿y³ ca³¹ si³ê na teleportacjê ze statku. Dlatego go z nami nie ma. Tak przynajmniej twierdzi Baron.");
	DIA_Baron_FoliantBaronComment_AddChoices();
};

func void DIA_Baron_FoliantMagicTrap_Info()
{
	FoliantBaronComment_MagicTrap = true;
	AI_Output(hero, self, "DIA_BARON_FOLIANT_MAGIC_TRAP_00_15"); //Czy na statku jest magiczna pu³apka?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_TRAP_01_10"); //Nie pleæ bzdur.
	AI_Output(hero, self, "DIA_BARON_FOLIANT_MAGIC_TRAP_02_15"); //Mo¿e na³o¿y³ pieczêæ, ¿eby ³adunek nie wpad³ w niepowo³ane rêce.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_TRAP_03_10"); //Nie wiesz, o czym mówisz.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_TRAP_04_10"); //Mag poda³ mi wspó³rzêdne. Gdyby na³o¿y³ pieczêæ, wiedzia³bym o tym.
	DIA_Baron_FoliantBaronComment_AddChoices();
};

func void DIA_Baron_FoliantMagicCargo_Info()
{
	FoliantBaronComment_MagicCargo = true;
	AI_Output(hero, self, "DIA_BARON_FOLIANT_MAGIC_CARGO_00_15"); //Szukamy magicznego ³adunku?
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_CARGO_01_10"); //Szukamy ³adunku, który utkn¹³ na statku.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_CARGO_02_10"); //Wiêcej nie mogê wam powiedzieæ. To tajemnica wojskowa.
	AI_Output(self, other, "DIA_BARON_FOLIANT_MAGIC_CARGO_03_10"); //Czy jest magiczny, czy nie, dla naszej misji to bez znaczenia.
	DIA_Baron_FoliantBaronComment_AddChoices();
};

func void DIA_Baron_FoliantBaronComment_Info()
{
	MIS_Ascent_ShowLevel2Ropes();

	AI_Output(hero, self, "DIA_BARON_FOLIANT_BARON_COMMENT_00_15"); //ZnaleŸliœmy tê ksiêgê na skale.
	if DIA_Baron_TryAbortIfHeadache() { return; };

	B_GiveInvItems(other, self, ItWrMagicFoliant, 1);
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_01_10"); //Daj mi j¹.
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_02_10"); //Ta ksiêga nale¿y do maga. Trzeba j¹ zwróciæ do zamku.
	AI_Output(hero, self, "DIA_BARON_FOLIANT_BARON_COMMENT_03_15"); //Do maga? Na statku by³ mag?
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_04_10"); //Tak, na statku by³ mag. Skoro chcesz wiedzieæ, tylko on prze¿y³ katastrofê.
	AI_Output(self, other, "DIA_BARON_FOLIANT_BARON_COMMENT_05_10"); //To on wskaza³ nam miejsce, gdzie rozbi³ siê statek.
	AI_LogToDiary(TOPIC_FOLIANT, "Baron od razu zabra³ mi folia³. Twierdzi, ¿e ksiêga nale¿y do maga, jedynego ocala³ego z katastrofy. To on wskaza³ Baronowi miejsce, gdzie rozbi³ siê statek. To by wyjaœnia³o, sk¹d Baron wiedzia³, gdzie go szukaæ. Muszê uspokoiæ Wêz³a.");
	
	if MIS_Ascent_status != MIS_COMPLETED {
		DIA_Baron_FoliantBaronComment_AddChoices(); // ship not yet reached: more questions
	} else {
		DIA_Baron_FoliantMageAlive_Info(); // only mage question valid since ship is already reached
	};
	
};


//   ---------------------- Hermit comments Foliant ---------------------------


instance DIA_Hermit_FoliantHermitComment (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_FoliantHermitComment_Condition;
	information	= DIA_Hermit_FoliantHermitComment_Info;
	permanent	= false;
	important	= false;
	description = "Mo¿esz przeczytaæ, co tu napisano?";
};

func int DIA_Hermit_FoliantHermitComment_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_HasItems(other, ItWrMagicFoliant)
		&& Npc_KnowsInfo(other, DIA_Hermit_AsceticStory);
};

var int FoliantHermitComment_Chicken;
var int FoliantHermitComment_Chains;

func void DIA_Hermit_FoliantHermitComment_AddOptions()
{
	Info_ClearChoices(DIA_Hermit_FoliantHermitComment);

	Info_AddChoice(DIA_Hermit_FoliantHermitComment, "Jasne. Nic z tego nie da siê zrozumieæ.", DIA_Hermit_FoliantAbsurd_Info);

	if !(FoliantHermitComment_Chains)
	{
		Info_AddChoice(DIA_Hermit_FoliantHermitComment, "Zakuæ w ³añcuchy?", DIA_Hermit_FoliantChains_Info);
	};
	if !(FoliantHermitComment_Chicken)
	{
		Info_AddChoice(DIA_Hermit_FoliantHermitComment, "Wy³owiæ z morza?", DIA_Hermit_FoliantChicken_Info);
	};

};

func void DIA_Hermit_FoliantHermitComment_Info()
{
	MIS_Ascent_ShowLevel2Ropes();

	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_00_15"); //Mo¿esz przeczytaæ, co tu napisano?
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_01_15"); //ZnaleŸliœmy tê ksiêgê na miejscu katastrofy.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_02_04"); //Ksiêgi, ksiêgi, ksiêgi.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_03_04"); //Tyle opowieœci, a wszystkie kr¹¿¹ wokó³ sedna.
	HermitMutterTheme = MUTTER_FOLIANT;

	AI_ReadFakeBook(self, 1);

	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_04_15"); //No i co tam jest?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_05_04"); //Magowie to pisali, magowie.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_06_04"); //Tu wy³owiæ z morza, tam oddaæ... W ³añcuchy zakuæ!
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_HERMIT_COMMENT_07_04"); //Mo¿e prawda, a mo¿e sama morska sól.
	AI_LogToDiary(TOPIC_FOLIANT, "Pustelnik wyczyta³ w ksiêdze coœ o morzu i ³añcuchach. Podobno coœ wy³owiono z morza, zakuto w ³añcuchy, a potem chciano oddaæ. Mo¿e tak jest w ksiêdze, a mo¿e pustelnik bredzi.");

	DIA_Hermit_FoliantHermitComment_AddOptions();
};

func void DIA_Hermit_FoliantChicken_Info()
{
	FoliantHermitComment_Chicken = true;
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_CHICKEN_00_15"); //Wy³owiæ z morza?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHICKEN_01_04"); //Wyci¹gn¹æ! Opuœciæ! Ukraœæ!
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHICKEN_02_04"); //Nie wiem. Niejasne. Mo¿e sami nie wiedzieli?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHICKEN_03_04"); //Jakby kurka znios³a. Ko, ko, ko.
	AI_LogToDiary(TOPIC_FOLIANT, "Pustelnik u¿y³ s³owa 'ukraœæ'. Jakby coœ ukradziono morzu. Nic dziwnego, ¿e siê zemœci³o. A jeœli wykradziono w³aœnie ten ³adunek, którego szukamy, to...");
	DIA_Hermit_FoliantHermitComment_AddOptions();
};

func void DIA_Hermit_FoliantChains_Info()
{
	FoliantHermitComment_Chains = true;
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_CHAINS_00_15"); //Zakuæ w ³añcuchy?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHAINS_01_04"); //W ³añcuchy, w ³añcuchy! Jak wiêŸnia!
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_CHAINS_02_15"); //W ksiêdze jest mowa o ¿ywym stworzeniu?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHAINS_03_04"); //¯ywe czy martwe, zale¿y, jak spojrzeæ.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_CHAINS_04_04"); //Z zewn¹trz czy od œrodka?
	AI_LogToDiary(TOPIC_FOLIANT, "Pustelnik mówi, ¿e kogoœ zakuto w ³añcuchy jak wiêŸnia. Albo coœ. Czy to wiêc ¿yje? Podobno zale¿y, jak spojrzeæ: z zewn¹trz czy od œrodka.");
	DIA_Hermit_FoliantHermitComment_AddOptions();
};

func void DIA_Hermit_FoliantAbsurd_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_FOLIANT_ABSURD_00_15"); //Jasne. Nic z tego nie da siê zrozumieæ.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_01_04"); //A kto tu komu próbuje coœ wyt³umaczyæ?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_02_04"); //Przynios³eœ mi ksiêgê. I co ona mi mówi?
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_03_04"); //Cudze myœli, cudze próby zrozumienia.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_04_04"); //A co ja mam do tego? Mam swoje sprawy.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_05_04"); //Mogê sobie popatrzeæ z daleka. Zmêczy³em siê.
	AI_Output(self, other, "DIA_HERMIT_FOLIANT_ABSURD_06_04"); //Zabierz ksiêgê. Niech przemówi innym jêzykiem.
	AI_LogToDiary(TOPIC_FOLIANT, "Z pustelnika trudno wydobyæ coœ sensownego o tej ksiêdze. Same zagadki. Mo¿e Baron lepiej to wyjaœni? Albo Wêze³ lepiej zrozumie s³owa pustelnika?");
	AI_StopProcessInfos(self);
};


// ---------------------- Foliant Quotes -------------------------------


instance DIA_Rigger_FoliantQuoteBaron (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 2;
	condition	= DIA_Rigger_FoliantQuoteBaron_Condition;
	information	= DIA_Rigger_FoliantQuoteBaron_Info;
	permanent	= false;
	important	= false;
	description = "Pyta³em Barona o folia³.";
};

func int DIA_Rigger_FoliantQuoteBaron_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Npc_KnowsInfo(hero, DIA_Baron_FoliantBaronComment)
		|| (Npc_HasItems(Baron, ItWrMagicFoliant) > 0);
};

func void DIA_Rigger_FoliantQuoteBaron_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_00_15"); //Pyta³em Barona o folia³.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_01_05"); //I co powiedzia³? Nic?
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_02_15"); //Zabra³ mi go. Mówi, ¿e nale¿y do maga.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_03_05"); //Jakoœ wcale mnie to nie dziwi. A co to za mag?
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_04_15"); //By³ na statku i w ostatniej chwili zdo³a³ siê uratowaæ.
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_05_15"); //Baron twierdzi, ¿e to mag wskaza³ mu miejsce katastrofy.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_06_05"); //Mo¿e i tak. Inaczej sk¹d Baron w ogóle wiedzia³by o katastrofie?
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_07_15"); //Przynajmniej Baron rozwia³ moje obawy co do magicznych pu³apek.
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_08_15"); //Mag mu podlega. Wskaza³ miejsce katastrofy, wiêc chyba ostrzeg³by go przed pu³apkami, które sam zastawi³.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_09_05"); //To czemu ten mag nie przyszed³ tu z nami?
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_BARON_10_15"); //Prze¿y³, ale jest wyczerpany. Teleportacja kosztowa³a go sporo si³.
	AI_RiggerMoral_AddFear(self, -20); // chapter 2: Baron's Foliant explanation
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_11_05"); //Dobra, skoro mag podlega Baronowi, to jeszcze pó³ biedy.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_BARON_12_05"); //Wolê to ni¿ jakiegoœ nieznanego maga w historii o dziwnej katastrofie morskiej.
};


instance DIA_Rigger_FoliantQuoteHermit (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_FoliantQuoteHermit_Condition;
	information	= DIA_Rigger_FoliantQuoteHermit_Info;
	permanent	= false;
	important	= false;
	description = "Pyta³em pustelnika o folia³.";
};

func int DIA_Rigger_FoliantQuoteHermit_Condition()
{
	if Final_GrottoTrialogueFinished { return false; };
	return Kapitel >= 2
		&& Npc_KnowsInfo(other, DIA_Hermit_FoliantHermitComment)
		&& Npc_KnowsInfo(other, DIA_Rigger_MetHermit)
		&& C_RiggerFarEnoughFromBaronForPrivate();
};

func void DIA_Rigger_FoliantInterpretTreasureChest_Info()
{
	RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_TREASURE;
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_00_05"); //Wiesz, w tych wodach przed laty zaton¹³ statek handlowy.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_01_05"); //Wszyscy wtedy gadali, ¿e by³ pe³en skarbów.
	AI_RiggerMoral_AddGreed(self, 45); // Chapter 2, Foliant: Greed theory
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_02_05"); //Pamiêtasz, jak siê na to w karczmie œlinili? Ka¿dy chcia³ zanurkowaæ i wyci¹gn¹æ to ca³e z³oto.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_03_05"); //Tyle ¿e nikt tak g³êboko nie zanurkuje!
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_04_05"); //Mo¿e uda³o im siê wydobyæ skarby za pomoc¹ magii?
	
	if (Npc_KnowsInfo(other, DIA_Rigger_GreedNecklaceFound) || Npc_KnowsInfo(other, DIA_Rigger_GreedNecklaceEquipped))
	{
		AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_05_05"); //A ten naszyjnik to tylko drobna czêœæ?
	};
	
	if (Npc_KnowsInfo(other, DIA_Rigger_GreedRingFound) || Npc_KnowsInfo(other, DIA_Rigger_GreedRingEquipped))
	{
		AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_06_05"); //I ten sygnet. Przecie¿ nale¿a³ do kupca!
		AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_07_05"); //Na pewno kupcy dogadali siê z magami i razem wyci¹gnêli skrzynie z dna!
	};

	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_08_05"); //Tylko mieli pecha i siê rozbili! Ale teraz statek jest w zasiêgu rêki!
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_TREASURE_CHEST_09_05"); //Pomyœl tylko, ile tam musi byæ z³ota!
	AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ doszed³ do wniosku, ¿e magowie wydobyli skarby z zatopionego statku handlowego. W takim razie na górze mo¿e le¿eæ ca³a fortuna!");
};

func void DIA_Rigger_FoliantInterpretChainedBeast_Info()
{
	RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_BEAST;
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_00_05"); //Pomyœl sam: magowie, ³añcuchy, katastrofa. To Ÿle pachnie.
	AI_RiggerMoral_AddFear(self, 30); // Chapter 2, Foliant: Fear theory
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_01_05"); //Próbowali zakuæ w ³añcuchy morsk¹ bestiê?
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_02_05"); //Tylko jak zamierzali ukryæ TAKI ³adunek?
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_03_05"); //Chyba ¿e z³apali m³ode tej bestii.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_04_05"); //To by t³umaczy³o, jak statek wyl¹dowa³ tak wysoko. Doros³a bestia jest zdolna do gorszych rzeczy.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_05_05"); //Ciekawe, na co liczy Baron. ¯e m³ode wci¹¿ siedzi na statku? I ¿e sami je zaci¹gniemy do zamku?
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_06_05"); //Do diab³a z tym zgadywaniem. I tak niczego nie powie wprost.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_INTERPRET_CHAINED_BEAST_07_05"); //U niego wszystko jest tajemnic¹. Sami siê nie wdrapiemy, to siê nie dowiemy!
	AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ doszed³ do wniosku, ¿e magowie zakuli w ³añcuchy m³ode morskiej bestii, a statek rozbi³ doros³y osobnik. To by t³umaczy³o, jak statek znalaz³ siê tak wysoko!");
};

func void DIA_Rigger_FoliantQuoteHermit_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_00_15"); //Pyta³em pustelnika o folia³.
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_01_15"); //Zajrza³ do ksiêgi.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_02_05"); //I co powiedzia³?
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_03_15"); //Szczerze mówi¹c, trudno go zrozumieæ.
	AI_Output(hero, self, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_04_15"); //Powiedzia³, ¿e opisano tam, jak coœ wy³owiono z morza i zakuto w ³añcuchy.
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_05_05"); //Wy³owili z morza?
	AI_Output(self, other, "DIA_RIGGER_FOLIANT_QUOTE_HERMIT_06_05"); //S³uchaj, chyba zaczynam rozumieæ!
	AI_LogToDiary(TOPIC_FOLIANT, "Wygl¹da na to, ¿e Wêz³owi wystarczy³o to, co pustelnik wyczyta³ z folia³u. Chyba woli jakiekolwiek wyjaœnienie od niepewnoœci.");

	if (!RiggerMoral_IsScared())
	{
		DIA_Rigger_FoliantInterpretTreasureChest_Info();
	}
	else
	{
		DIA_Rigger_FoliantInterpretChainedBeast_Info();
	};
	
};

// ------------------------- Level II: Ropes ready -----------------------------

instance DIA_Rigger_AscentLevel2RopesReady (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_AscentLevel2RopesReady_Condition;
	information	= DIA_Rigger_AscentLevel2RopesReady_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_AscentLevel2RopesReady_Condition()
{
	// Chapter III transition: Rigger's concerns about Magic Foliant are addressed
	// Hero should be able to quote all characters before ascending,
	// Still only Baron's words are enough for Rigger to proceed

	return Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteBaron) || Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit);
};

func void DIA_Rigger_AscentLevel2RopesReady_Info()
{
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_00_05"); //Wszystko gotowe, mo¿emy siê wspinaæ na rafê.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_01_05"); //Tylko drabiny tam nie zamocujê, wiêc pójdziemy po linach. Bêdê musia³ was wci¹gn¹æ.
	AI_Output(hero, self, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_02_15"); //Wci¹gn¹æ nas? Niezbyt wygodnie.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_03_05"); //Nie ma czasu na kolejn¹ drabinê, robi siê ciemno. Tak, bêdê was wci¹ga³.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_04_05"); //Wiêc zabierzcie wszystko, co wam bêdzie potrzebne na górze!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_05_05"); //Nie bêdê was dziesiêæ razy ci¹ga³ tam i z powrotem!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_LEVEL2_ROPES_READY_06_05"); //Zbierajcie siê. I niech Baron ruszy tu ty³ek!
	Log_SetTopicStatus(TOPIC_FOLIANT, LOG_SUCCESS);
	Log_AddEntry(TOPIC_FOLIANT, "Cokolwiek by³o w tej ksiêdze, teraz trzeba bêdzie przekonaæ siê na w³asne oczy.");
	AI_LogToDiary(TOPIC_ASCENT, "Wêze³ wytyczy³ drogê do statku. Nie da siê tam zamocowaæ drabiny, wiêc wci¹gnie nas po linach. Powiem Baronowi, ¿e wszystko gotowe do wspinaczki.");
	MIS_Rivals_PrepareNegotiation();
};


instance DIA_Baron_AscentLevel2LetsGo (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_AscentLevel2LetsGo_Condition;
	information	= DIA_Baron_AscentLevel2LetsGo_Info;
	permanent	= false;
	important	= false;
	description = "(SCENA) Wêze³ wytyczy³ drogê na górê.";
};

func int DIA_Baron_AscentLevel2LetsGo_Condition()
{
	return Npc_KnowsInfo(other, DIA_Rigger_AscentLevel2RopesReady);
};

func void DIA_Baron_AscentLevel2LetsGo_Info()
{
	AI_Output(hero, self, "DIA_BARON_ASCENT_LEVEL2_LETS_GO_00_15"); //Wêze³ wytyczy³ drogê na górê.
	AI_Output(hero, self, "DIA_BARON_ASCENT_LEVEL2_LETS_GO_01_15"); //Mo¿e nas ju¿ wci¹gn¹æ po linach.
	AI_WaitTillEnd(self, hero);
	AI_StandUp(self);
	AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_LETS_GO_02_10"); //Na co wiêc czekamy? Naprzód!
	if (MIS_Crossbow_status == MIS_ACTIVE)
	{
		AI_Output(self, other, "DIA_BARON_ASCENT_LEVEL2_LETS_GO_03_10"); //Szkoda tej kuszy. Ale trudno, po sprawie.
		MIS_Crossbow_status = MIS_FAILED;
		Log_SetTopicStatus(TOPIC_CROSSBOW, LOG_FAILED);
		AI_LogToDiary(TOPIC_CROSSBOW, "Ruszamy na statek. Baron zostaje bez kuszy.");
	};
	
	AI_Wait(self, 0.3);
	AI_StopProcessInfos(Baron);
	AI_Function(self, Ascent2Pre);
};

func void Ascent2Pre()
{
	MIS_Ascent_status = MIS_COMPLETED;
	MIS_Ascent_Level = 2;

	Npc_ClearAIQueue(Rigger);
	Npc_ClearAIQueue(Baron);
	AI_Teleport(Rigger, "REEF_LEVEL2_RIGGER");
	AI_Teleport(Baron, "REEF_LEVEL2_BARON");
	
	Npc_ExchangeRoutine(Rigger, "reef_level2");
	Npc_ExchangeRoutine(Baron, "reef_level2");

	SetWorldTimeFrozen(TIME_CH2_END_H, TIME_CH2_END_M);

	Rigger.aivar[AIV_INVINCIBLE] = false;
	Baron.aivar[AIV_INVINCIBLE] = false;
	hero.aivar[AIV_INVINCIBLE] = false;

	Rigger.senses_range = 400; // @HACK: Rigger prioritizes Harpie perception otherwise

	AI_Function(hero, Ascent2Post);
};

func void Ascent2Post()
{
	PlayVideo("ascent.bik");
	AI_Teleport(hero, "REEF_LEVEL2_HERO");
	Log_SetTopicStatus(TOPIC_ASCENT, LOG_SUCCESS);
	Log_AddEntry(TOPIC_ASCENT, "Wêze³ wci¹gn¹³ nas po linach na rafê. To by³a ostatnia przeszkoda.");
	AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ wci¹gn¹³ nas na rafê. Statek jest tu¿ przed nami. Misja dobiega koñca.");
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_Ascent()
{
	MIS_Ascent_status = MIS_INACTIVE;
	MIS_Ascent_Level = 0;
	AscentWhyFoliantScaryAsked = FALSE;
	AscentIsRiggerScaredAsked = FALSE;
	AscentDontWorryAsked = false;
	FoliantBaronComment_MageAlive = FALSE;
	FoliantBaronComment_MagicTrap = FALSE;
	FoliantBaronComment_MagicCargo = FALSE;
	FoliantHermitComment_Chicken = FALSE;
	FoliantHermitComment_Chains = FALSE;
	RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_NONE;
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentBaseCargo, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentFoliantFound, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_FoliantBaronComment, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_FoliantHermitComment, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteBaron, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteHermit, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentLevel2RopesReady, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_AscentLevel2LetsGo, FALSE);
	MIS_Ascent_HideLevel2Ropes();
};

func void MIS_Debug_Enter_Foliant()
{
	MIS_Debug_Clear_Ascent();
	if (Npc_HasItems(hero, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(hero, ItWrMagicFoliant, Npc_HasItems(hero, ItWrMagicFoliant));
	};
	if (Npc_HasItems(Baron, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(Baron, ItWrMagicFoliant, Npc_HasItems(Baron, ItWrMagicFoliant));
	};
	if (Npc_HasItems(NPC_Hermit, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(NPC_Hermit, ItWrMagicFoliant, Npc_HasItems(NPC_Hermit, ItWrMagicFoliant));
	};
	if (Npc_HasItems(Rigger, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(Rigger, ItWrMagicFoliant, Npc_HasItems(Rigger, ItWrMagicFoliant));
	};
	CreateInvItems(Rigger, ItWrMagicFoliant, 1);
	MIS_Ascent_status = MIS_ACTIVE;
	MIS_Ascent_Level = 1;
	MIS_Debug_PrepareActors();
	Npc_ExchangeRoutine(Baron, "camp_observe");
	Npc_ExchangeRoutine(Rigger, "reef_level1_show_foliant");
	SetWorldTimeFrozen(TIME_RAIN_END_H, TIME_RAIN_END_M);
	AI_Teleport(hero, "REEF_LEVEL1_RIGGER_FOLIANT");
	AI_Teleport(Rigger, "REEF_LEVEL1_RIGGER_FOLIANT");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
};

func void MIS_Debug_Ascent_ApplyFoliantTheory()
{
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteHermit, TRUE);

	if Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit)
	{
		if (!RiggerMoral_IsScared())
		{
			RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_TREASURE;
		}
		else
		{
			RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_BEAST;
		};
	}
	else
	{
		RiggerFoliantTheory = RIGGER_FOLIANT_THEORY_NONE;
	};
};

func void MIS_Debug_Enter_Ascent2()
{
	MIS_Debug_Clear_Ascent();

	if (Npc_HasItems(hero, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(hero, ItWrMagicFoliant, Npc_HasItems(hero, ItWrMagicFoliant));
	};
	if (Npc_HasItems(Baron, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(Baron, ItWrMagicFoliant, Npc_HasItems(Baron, ItWrMagicFoliant));
	};
	if (Npc_HasItems(NPC_Hermit, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(NPC_Hermit, ItWrMagicFoliant, Npc_HasItems(NPC_Hermit, ItWrMagicFoliant));
	};
	if (Npc_HasItems(Rigger, ItWrMagicFoliant) > 0)
	{
		Npc_RemoveInvItems(Rigger, ItWrMagicFoliant, Npc_HasItems(Rigger, ItWrMagicFoliant));
	};
	CreateInvItems(Baron, ItWrMagicFoliant, 1);
	MIS_Debug_Ascent_ApplyFoliantTheory();

	MIS_Ascent_status = MIS_ACTIVE;
	MIS_Ascent_Level = 1;
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentBaseCargo, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentFoliantFound, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_FoliantBaronComment, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteBaron, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_DutyProposal, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentLevel2RopesReady, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_AscentLevel2LetsGo, FALSE);
	MIS_Ascent_ShowLevel2Ropes();

	MIS_Debug_PrepareActors();
	PrepareDetourCamp();
	Mdl_ApplyOverlayMds(Baron, "Humans_Militia.mds");
	Npc_ExchangeRoutine(Baron, "camp_observe");
	Npc_ExchangeRoutine(Rigger, "reef_level1");
	SetWorldTimeFrozen(TIME_RAIN_END_H, TIME_RAIN_END_M);
	AI_Teleport(hero, "CAMP_REACHED_BARON");
	AI_Teleport(Baron, "CAMP_REACHED_BARON");
	AI_Teleport(Rigger, "REEF_LEVEL1_RIGGER");
};

func void MIS_Debug_Finish_Ascent()
{
	MIS_Ascent_status = MIS_COMPLETED;
	MIS_Ascent_Level = 2;

	MIS_Debug_Ascent_ApplyFoliantTheory();

	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentFoliantFound, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_FoliantBaronComment, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_FoliantQuoteBaron, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Rigger_AscentLevel2RopesReady, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Baron_AscentLevel2LetsGo, TRUE);
};

var int RiggerFoolBaronPlayerAgreed;
var int RiggerGreedLootFoundByHero;
var int RiggerGreedRingTakenFromCorpse;

func int C_RiggerFarEnoughFromBaronForPrivate()
{
	return (Npc_GetDistToNpc(Rigger, Baron) > Dist_RiggerFarEnoughFromBaronForPrivate);
};

func int C_RiggerNearBaron()
{
	return !C_RiggerFarEnoughFromBaronForPrivate();
};

instance DIA_Rigger_TripleSalary (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_TripleSalary_Condition;
	information	= DIA_Rigger_TripleSalary_Info;
	permanent	= 0;
	important 	= 1;
};

func int DIA_Rigger_TripleSalary_Condition()
{
	if !(Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
	{
		return FALSE;
	};

    if C_RiggerNearBaron()
    {
        return FALSE;
    };

    if (Npc_GetDistToNpc(self, hero) > 250)
    {
        return FALSE;
    };

    return TRUE;
};

func void DIA_Rigger_TripleSalary_Info()
{
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_00_05"); //Du¿o ciê ominê³o, gdy siedzia³eœ pod stra¿¹.
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_01_05"); //Opowiem ci, co siê w tym tygodniu dzia³o w porcie. Szykowali statek Barona do jakiegoœ rejsu.
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_02_05"); //Marynarze, których wziêli na pok³ad, niechêtnie o tym gadali. Co ja mówiê! Jakby im wszystkim jêzyki powyrywali.
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_03_05"); //Jednego upili w karczmie. Wygada³ siê, ¿e za trzy dni rejsu zap³acili im jak za dwa tygodnie!
	AI_Output(hero, self, "DIA_RIGGER_TRIPLE_SALARY_04_15"); //Ciekawe. Co oni takiego wieŸli?
	AI_RiggerMoral_AddGreed(self, 20); // additional talks in chapter 1
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_05_05"); //A wiesz, co jeszcze ciekawsze? Od wyp³yniêcia minê³y ju¿ trzy dni. Statek nie wróci³. I tak sobie myœlê: czy to przypadkiem nie jego szukamy?
	AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ mówi, ¿e marynarzom Barona zap³acono za trzy dni rejsu tyle, co za dwa tygodnie. Statek wci¹¿ nie wróci³. Mo¿e to jego szukamy? I co takiego wieŸli?");
};


instance DIA_Rigger_HiringConcerns (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 4;
	condition	= DIA_Rigger_HiringConcerns_Condition;
	information	= DIA_Rigger_HiringConcerns_Info;
	permanent	= 0;
	important 	= 0;
    description = "Nie dziwi ciê, ¿e Baron wybra³ akurat nas?";
};

func int DIA_Rigger_HiringConcerns_Condition()
{
	if !(Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
	{
		return FALSE;
	};

    if C_RiggerNearBaron()
    {
        return FALSE;
    };

    return TRUE;
};

func void DIA_Rigger_HiringConcerns_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_RIGGER_NO_CONCERNS_00_15"); //Nie dziwi ciê, ¿e Baron wybra³ akurat nas?
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_NO_CONCERNS_01_05"); //Pytasz, czy by³em gotów siê w to wpakowaæ, choæ nie kwapi³ siê zdradzaæ szczegó³ów?
	AI_RiggerMoral_AddGreed(self, 10); // additional talks in chapter 1
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_NO_CONCERNS_02_05"); //Powiem ci tak. Za pieni¹dze? Owszem.
};


instance DIA_Rigger_RiggerPayment (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 4;
	condition	= DIA_Rigger_RiggerPayment_Condition;
	information	= DIA_Rigger_RiggerPayment_Info;
	permanent	= 0;
	important 	= 0;
    description = "Jak siê wpakowa³eœ w tê awanturê?";
};

func int DIA_Rigger_RiggerPayment_Condition()
{
	if !(Npc_KnowsInfo(hero, DIA_Baron_ArrivalBoat))
	{
		return FALSE;
	};

    if C_RiggerNearBaron()
    {
        return FALSE;
    };

    return TRUE;
};

func void DIA_Rigger_RiggerPayment_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_RIGGER_PAYMENT_00_15"); //Jak siê wpakowa³eœ w tê awanturê?
	AI_RiggerMoral_AddGreed(self, 10); // additional talks in chapter 1
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_PAYMENT_01_05"); //Prosta sprawa. Baron obieca³ mi kupê z³ota.
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_PAYMENT_02_05"); //A mam tylko rozci¹gn¹æ liny i wytyczyæ drogê.
	AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ wpakowa³ siê w sprawê Barona dla pieniêdzy. Wygl¹da na to, ¿e Baron obieca³ mu góry z³ota.");
};

instance DIA_Rigger_FoolBaron (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_FoolBaron_Condition;
	information	= DIA_Rigger_FoolBaron_Info;
	permanent	= 0;
	important	= 1;
};

func int DIA_Rigger_FoolBaron_Condition()
{
	if (!Npc_KnowsInfo(hero, DIA_Baron_RoadRockslideObserve))
	{
		return FALSE;
	};

	if C_RiggerNearBaron()
	{
		return FALSE;
	};

	return TRUE;
};

func void DIA_Rigger_FoolBaron_Info()
{
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_00_05"); //S³uchaj, kumplu, coraz mniej mi siê podoba, jak Baron prowadzi tê sprawê.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_01_05"); //Wie wiêcej, ni¿ mówi. A my pchamy siê pierwsi, kiedy on stoi z ty³u z kusz¹ w pogotowiu.
	
	AI_RiggerMoral_AddGreed(Rigger, 10); // chapter 1 end - fool proposal

	AI_Output(self, other, "DIA_RIGGER_SCARED_OF_BARON_00_05"); //Wiesz, co mnie niepokoi?
	AI_Output(self, other, "DIA_RIGGER_SCARED_OF_BARON_01_05"); //Skoro to taka wa¿na misja, to czemu my? Czemu Baron nie wzi¹³ swoich ludzi?
	AI_Output(self, other, "DIA_RIGGER_SCARED_OF_BARON_02_05"); //Nie ufa im?
	AI_Output(self, other, "DIA_RIGGER_SCARED_OF_BARON_03_05"); //To wszystko nie jest przypadkiem.

	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_02_05"); //We dwóch te¿ dotrzemy na statek i zgarniemy wszystko! Po co nam on?
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_03_15"); //Jakbyœ nie zauwa¿y³, obieca³ mi wolnoœæ. Jeœli plan siê sypnie, nie chcê spêdziæ reszty ¿ycia w kopalni.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_04_05"); //Wolnoœæ? Przecie¿ ju¿ ciê nie pilnuj¹! Bierz swoj¹ dolê i tyle!
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_05_05"); //Po co ci puste obietnice? Myœlisz, ¿e go obchodzisz? Myœlisz, ¿e nie poœl¹ ciê do kopalni, jak przestaniesz byæ potrzebny?

	Info_ClearChoices(DIA_Rigger_FoolBaron);
	Info_AddChoice(DIA_Rigger_FoolBaron, "(ZGODA) Chyba masz racjê.", DIA_Rigger_FoolBaronAgree);
	Info_AddChoice(DIA_Rigger_FoolBaron, "(NEUTRALNIE) Wolê wróbla w garœci.", DIA_Rigger_FoolBaronDecline);
};

func void DIA_Rigger_FoolBaronAgree()
{
	Info_ClearChoices(DIA_Rigger_FoolBaron);
	RiggerFoolBaronPlayerAgreed = TRUE;
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_AGREE_00_15"); //Chyba masz racjê.
	AI_RiggerMoral_AddGreed(Rigger, 25); // chapter 1 end - fool agreement with hero
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_AGREE_01_05"); //Cieszê siê, ¿e siê rozumiemy.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_AGREE_02_05"); //Nie róbmy nic pochopnie. Kto wie? Mo¿e w ogóle nie ma ¿adnego statku?
	AI_LogToDiary(TOPIC_GLOBAL, "Wêz³owi nie podoba siê, ¿e Baron dowodzi wypraw¹, a zataja przed nami szczegó³y. Uwa¿a, ¿e we dwóch mo¿emy zgarn¹æ ³adunek bez Barona. Da³em mu do zrozumienia, ¿e to przemyœlê. Najpierw trzeba jeszcze znaleŸæ statek.");
	AI_StopProcessInfos(Rigger);
};

func void DIA_Rigger_FoolBaronDecline()
{
	Info_ClearChoices(DIA_Rigger_FoolBaron);
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_DECLINE_00_15"); //Wolê wróbla w garœci.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_DECLINE_01_05"); //Dobra, rozumiem. Ale przemyœl to, co ci powiedzia³em.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_DECLINE_02_05"); //W koñcu ca³y twój wróbel w garœci to tylko s³owo Barona.
	RiggerFoolBaronPlayerAgreed = FALSE;
	AI_LogToDiary(TOPIC_GLOBAL, "Wêz³owi nie podoba siê, ¿e Baron dowodzi wypraw¹, a zataja przed nami szczegó³y. Uwa¿a, ¿e we dwóch mo¿emy zgarn¹æ ³adunek bez Barona. Nie zamierzam siê pochopnie wdawaæ w takie intrygi. Baron osobiœcie obieca³ mi wolnoœæ. Bez jego s³owa wci¹¿ mog¹ mnie pos³aæ do kopalni.");
	AI_StopProcessInfos(Rigger);
};


// ------- Rigger - Loot --------


instance DIA_Rigger_GreedRingFound (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_GreedRingFound_Condition;
	information	= DIA_Rigger_GreedRingFound_Info;
	permanent	= false;
	important	= false;
	description = "Patrz, jaki sygnet znalaz³em!";
};

func int DIA_Rigger_GreedRingFound_Condition()
{
	if !Npc_HasItems(other, Signet_Ring) { return false; };
	if Npc_KnowsInfo(self, DIA_Rigger_GreedRingEquipped) { return false; };
	if C_RiggerNearBaron() { return false; };
	return !SignetRingEquipped;
};

instance DIA_Rigger_GreedRingEquipped (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_GreedRingEquipped_Condition;
	information	= DIA_Rigger_GreedRingEquipped_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_GreedRingEquipped_Condition()
{
	if Kapitel < 2 { return false; };
	if !Npc_HasItems(other, Signet_Ring) { return false; };
	if Npc_KnowsInfo(self, DIA_Rigger_GreedRingFound) { return false; };
	if Npc_GetDistToNpc(self, other) > 300 { return false; };
	if C_RiggerNearBaron() { return false; };
	return SignetRingEquipped;
};

func void DIA_Rigger_GreedRingAnswer_Info()
{
	if SignetRingEquipped
	{
		Info_ClearChoices(DIA_Rigger_GreedRingEquipped);
		Info_AddChoice(DIA_Rigger_GreedRingEquipped, "Zdj¹³em go z trupa.", DIA_Rigger_GreedRingCorpse_Info);
		Info_AddChoice(DIA_Rigger_GreedRingEquipped, "Tu niedaleko, wœród szcz¹tków.", DIA_Rigger_GreedRingDebris_Info);
	}
	else
	{
		Info_ClearChoices(DIA_Rigger_GreedRingFound);
		Info_AddChoice(DIA_Rigger_GreedRingFound, "Zdj¹³em go z trupa.", DIA_Rigger_GreedRingCorpse_Info);
		Info_AddChoice(DIA_Rigger_GreedRingFound, "Tu niedaleko, wœród szcz¹tków.", DIA_Rigger_GreedRingDebris_Info);
	};
};

func void DIA_Rigger_GreedRingAnswer_Finish()
{
	RiggerGreedLootFoundByHero += 1;
	AI_StopProcessInfos(self);
};

func void DIA_Rigger_GreedRingDebris_Info()
{
	Info_ClearChoices(DIA_Rigger_GreedRingFound);
	Info_ClearChoices(DIA_Rigger_GreedRingEquipped);
	AI_Output(hero, self, "DIA_RIGGER_GREED_RING_FOUND_02_15"); //Tu niedaleko, wœród szcz¹tków.
	AI_RiggerMoral_AddGreed(self, 10); // MIS_Ascent loot
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_FOUND_03_05"); //Szczêœciarz. A ja siê tu szarpiê z linami.
	DIA_Rigger_GreedRingAnswer_Finish();
};

func void DIA_Rigger_GreedRingCorpse_Info()
{
	Info_ClearChoices(DIA_Rigger_GreedRingFound);
	Info_ClearChoices(DIA_Rigger_GreedRingEquipped);
	RiggerGreedRingTakenFromCorpse = true;
	AI_Output(hero, self, "DIA_RIGGER_GREED_RING_CORPSE_00_15"); //Zdj¹³em go z trupa.
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_CORPSE_01_05"); //Fuj.
	AI_Output(hero, self, "DIA_RIGGER_GREED_RING_CORPSE_02_15"); //No co? Jemu ju¿ siê nie przyda.
	AI_RiggerMoral_AddFear(self, 10); // chapter 2: loot - fear bite
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_CORPSE_03_05"); //Nie chcê myœleæ, ¿e siê tu bogacimy na trupach.
	DIA_Rigger_GreedRingAnswer_Finish();
};

func void DIA_Rigger_GreedRingFound_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_GREED_RING_FOUND_00_15"); //Patrz, jaki sygnet znalaz³em!
	AI_RiggerMoral_AddGreed(self, 10); // MIS_Ascent loot
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_FOUND_01_05"); //Droga rzecz. Gdzie go znalaz³eœ?
	DIA_Rigger_GreedRingAnswer_Info();
};

func void DIA_Rigger_GreedRingEquipped_Info()
{
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_EQUIPPED_00_05"); //Zaraz! Sk¹d masz taki sygnet?
	AI_RiggerMoral_AddGreed(self, 10); // MIS_Ascent loot
	DIA_Rigger_GreedRingAnswer_Info();
};


instance DIA_Rigger_GreedNecklaceFound (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 3;
	condition	= DIA_Rigger_GreedNecklaceFound_Condition;
	information	= DIA_Rigger_GreedNecklaceFound_Info;
	permanent	= false;
	important	= false;
	description = "Patrz, jaki naszyjnik znalaz³em!";
};

func int DIA_Rigger_GreedNecklaceFound_Condition()
{
	if !Npc_HasItems(other, Necklace) { return false; };
	if Npc_KnowsInfo(self, DIA_Rigger_GreedNecklaceEquipped) { return false; };
	if C_RiggerNearBaron() { return false; };
	return !NecklaceEquipped;
};

instance DIA_Rigger_GreedNecklaceEquipped (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GreedNecklaceEquipped_Condition;
	information	= DIA_Rigger_GreedNecklaceEquipped_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_GreedNecklaceEquipped_Condition()
{
	if !Npc_HasItems(other, Necklace) { return false; };
	if Npc_KnowsInfo(self, DIA_Rigger_GreedNecklaceFound) { return false; };
	if Npc_GetDistToNpc(self, other) > 300 { return false; };
	if C_RiggerNearBaron() { return false; };
	return NecklaceEquipped;
};

func void DIA_Rigger_GreedNecklace_Ending_Info()
{
	AI_RiggerMoral_AddGreed(self, 10); // MIS_Ascent loot
	AI_Output(self, other, "DIA_RIGGER_GREED_NECKLACE_FOUND_01_05"); //Prawdziwe per³y. To musi byæ sporo warte.
	RiggerGreedLootFoundByHero += 1;
	AI_StopProcessInfos(self);
};

func void DIA_Rigger_GreedNecklaceFound_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_GREED_NECKLACE_FOUND_00_15"); //Patrz, jaki naszyjnik znalaz³em!
	DIA_Rigger_GreedNecklace_Ending_Info();
};

func void DIA_Rigger_GreedNecklaceEquipped_Info()
{
	AI_Output(self, other, "DIA_RIGGER_GREED_NECKLACE_EQUIPPED_00_05"); //Gdzie znalaz³eœ ten naszyjnik?
	AI_Output(hero, self, "DIA_RIGGER_GREED_NECKLACE_EQUIPPED_01_15"); //Wœród resztek ³adunku.
	DIA_Rigger_GreedNecklace_Ending_Info();
};


instance DIA_Rigger_GreedAskToShare (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 1;
	condition	= DIA_Rigger_GreedAskToShare_Condition;
	information	= DIA_Rigger_GreedAskToShare_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_GreedAskToShare_Condition()
{
	return RiggerGreedLootFoundByHero >= 2;
};

func void DIA_Rigger_GreedAskToShare_Info()
{
	AI_Output(self, other, "DIA_RIGGER_GREED_ASK_TO_SHARE_00_05"); //S³uchaj, wpad³ ci ju¿ do kieszeni jeden drobiazg.
	AI_Output(self, other, "DIA_RIGGER_GREED_ASK_TO_SHARE_01_05"); //Ja nie mam kiedy rozejrzeæ siê za czymœ cennym. Zajmujê siê drog¹ na górê.
	AI_Output(self, other, "DIA_RIGGER_GREED_ASK_TO_SHARE_02_05"); //Mo¿e podzielimy siê po po³owie?
	AI_RiggerMoral_AddGreed(self, 5); // MIS_Ascent loot

	Info_ClearChoices   (DIA_Rigger_GreedAskToShare);
	if Npc_HasItems(other, Signet_Ring) {
		Info_AddChoice(DIA_Rigger_GreedAskToShare, "Czemu nie? Trzymaj. (oddaj sygnet)", DIA_Rigger_GreedShareLootRing);
	};
	if Npc_HasItems(other, Necklace) {
		Info_AddChoice(DIA_Rigger_GreedAskToShare, "Czemu nie? Trzymaj. (oddaj naszyjnik)", DIA_Rigger_GreedShareLootNecklace);
	};
	
	Info_AddChoice(DIA_Rigger_GreedAskToShare,	"Kto znalaz³, tego zdobycz.", 	DIA_Rigger_GreedKeepLoot);
};

func void DIA_Rigger_GreedShareLoot()
{
	AI_Output(other, self, "DIA_RIGGER_GREED_SHARE_LOOT_00_15"); //Czemu nie? Trzymaj.
	AI_RiggerMoral_AddGreed(self, 20); // MIS_Ascent loot: share
	AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_01_05"); //Dziêki, kumplu!
	AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_02_05"); //Wiesz, gdyby Baron nie sta³ nam za plecami, zgarnêlibyœmy o wiele wiêcej!
	AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_03_05"); //Ale spokojnie, nie bêdzie wiecznie tak czujny.
	AI_LogToDiary(TOPIC_GLOBAL, "Wœród szcz¹tków pod statkiem znalaz³o siê ju¿ parê kosztownoœci. Podzieli³em siê ³upem z Wêz³em. To uczciwe, skoro on wci¹¿ zajmuje siê linami. Na statku na pewno znajdziemy jeszcze wiêcej.");
	AI_StopProcessInfos(self);
};

func void DIA_Rigger_GreedKeepLoot()
{
	AI_Output(other, self, "DIA_RIGGER_GREED_KEEP_LOOT_00_15"); //Kto znalaz³, tego zdobycz.
	AI_Output(self, other, "DIA_RIGGER_GREED_KEEP_LOOT_01_05"); //Gdyby Baron nie patrzy³ mi na rêce, zgarn¹³bym o wiele wiêcej!
	AI_Output(self, other, "DIA_RIGGER_GREED_KEEP_LOOT_02_05"); //Na razie okolicznoœci mi nie sprzyjaj¹.
	AI_RiggerMoral_AddGreed(self, 10); // MIS_Ascent loot: do not share
	AI_Output(self, other, "DIA_RIGGER_GREED_KEEP_LOOT_03_05"); //Ale spokojnie, jeszcze dostanê swoj¹ dolê!
	AI_LogToDiary(TOPIC_GLOBAL, "Wœród szcz¹tków pod statkiem znalaz³o siê ju¿ parê kosztownoœci. Wygl¹da na to, ¿e œcigamy siê z Wêz³em o to, kto wiêcej zgarnie. Na razie zajmuje siê linami, ale na statku nic go nie powstrzyma.");
	AI_StopProcessInfos(self);
};

func void ShareLootRing()
{
	B_GiveInvItems(hero, Rigger, Signet_Ring, 1);
};

func void ShareLootNecklace()
{
	B_GiveInvItems(hero, Rigger, Necklace, 1);
};

func void DIA_Rigger_GreedShareLootRing()
{
	if (RiggerGreedRingTakenFromCorpse)
	{
		AI_Output(other, self, "DIA_RIGGER_GREED_SHARE_LOOT_00_15"); //Czemu nie? Trzymaj.
		AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_DECLINE_SIGNET_00_05"); //Sygnet z trupa lepiej sobie zatrzymaj.
		AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_DECLINE_SIGNET_01_05"); //Podzielisz siê naszyjnikiem?
		return;
	};

	DIA_Rigger_GreedShareLoot();
	AI_Function(hero, ShareLootRing);
};

func void DIA_Rigger_GreedShareLootNecklace()
{
	DIA_Rigger_GreedShareLoot();
	AI_Function(hero, ShareLootNecklace);
};



// ------- Baron - Loot --------


instance DIA_Baron_GreedNecklaceStolen (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_GreedNecklaceStolen_Condition;
	information	= DIA_Baron_GreedNecklaceStolen_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_GreedNecklaceStolen_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	if !Npc_HasItems(other, Necklace) { return false; };
	if Npc_KnowsInfo(self, DIA_Baron_GreedNecklaceReturn) { return false; };
	if Npc_GetDistToNpc(self, other) > 300 { return false; };
	return NecklaceEquipped;
};

func void DIA_Baron_GreedNecklaceStolen_Info()
{
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_00_10"); //Ten naszyjnik znalaz³eœ wœród ³adunku?
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_01_10"); //Widzê, ¿e bez wstydu paradujesz w zrabowanych b³yskotkach.
	AI_Output(hero, self, "DIA_BARON_GREED_NECKLACE_STOLEN_02_15"); //To chyba lepsze, ni¿ gdyby mia³ tam dalej le¿eæ.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_03_10"); //Chodzi o to, jak siê zachowujesz po tym, co siê sta³o.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_04_10"); //Wszystko mi jedno, czy go sobie przyw³aszczysz.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_05_10"); //Miej przynajmniej tyle przyzwoitoœci, ¿eby siê z tym nie obnosiæ.
	AI_StopProcessInfos(self);
};


var int DIA_Baron_GreedNecklaceReturn_Answered;

instance DIA_Baron_GreedNecklaceReturn (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_GreedNecklaceReturn_Condition;
	information	= DIA_Baron_GreedNecklaceReturn_Info;
	permanent	= true;
	important	= false;
	description = "Znalaz³em ten naszyjnik wœród ³adunku.";
};

func int DIA_Baron_GreedNecklaceReturn_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	if Npc_KnowsInfo(other, DIA_Baron_GreedNecklaceStolen) { return false; };
	if DIA_Baron_GreedNecklaceReturn_Answered { return false; }; 
	return Npc_HasItems(other, Necklace);
};

func void DIA_Baron_GreedNecklaceReturn_Info()
{
	AI_Output(hero, self, "DIA_BARON_GREED_NECKLACE_RETURN_00_15"); //Znalaz³em ten naszyjnik wœród ³adunku.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_RETURN_01_10"); //I pomyœla³eœ, ¿e w³aœnie tego szukam? Sprawa jest bardziej z³o¿ona.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_RETURN_02_10"); //Nie ryzykowa³bym ¿ycia dla jakiejœ b³yskotki.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_RETURN_03_10"); //Mo¿esz go zatrzymaæ. Sprzedaæ. Wszystko mi jedno.
	DIA_Baron_GreedNecklaceReturn_Answered = true;
};


instance DIA_Baron_GreedRingStolen (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_GreedRingStolen_Condition;
	information	= DIA_Baron_GreedRingStolen_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_GreedRingStolen_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	if !Npc_HasItems(other, Signet_Ring) { return false; };
	if Npc_GetDistToNpc(self, other) > 300 { return false; };
	return SignetRingEquipped;
};

func void DIA_Baron_GreedRingStory_Info()
{
	AI_Output(self, other, "DIA_BARON_GREED_RING_STORY_00_10"); //Zna³em go. Zgin¹³ w tej katastrofie. Dobry by³ z niego cz³owiek.
	AI_Output(self, other, "DIA_BARON_GREED_RING_STORY_01_10"); //Daj mi sygnet. Przeka¿ê go wdowie.
	AI_Output(self, other, "DIA_BARON_GREED_RING_STORY_02_10"); //To pami¹tka rodowa. Takich rzeczy siê nie sprzedaje.
	B_GiveInvItems(other, self, Signet_Ring, 1);
};

func void DIA_Baron_GreedRingStolen_Info()
{
	AI_Output(self, other, "DIA_BARON_GREED_RING_STOLEN_00_10"); //Chwileczkê, ten sygnet... Znalaz³eœ go wœród szcz¹tków?
	AI_Output(hero, self, "DIA_BARON_GREED_RING_STOLEN_01_15"); //Tak, tam le¿a³.
	AI_Output(self, other, "DIA_BARON_GREED_RING_STOLEN_02_10"); //Zdajesz sobie sprawê, ¿e to sygnet znamienitego kupca?
	DIA_Baron_GreedRingStory_Info();
	AI_StopProcessInfos(self);
};

var int DIA_Baron_GreedRingReturn_Answered;

instance DIA_Baron_GreedRingReturn (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_GreedRingReturn_Condition;
	information	= DIA_Baron_GreedRingReturn_Info;
	permanent	= true;
	important	= false;
	description = "Znalaz³em ten sygnet wœród szcz¹tków.";
};

func int DIA_Baron_GreedRingReturn_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	if DIA_Baron_GreedRingReturn_Answered  { return false; };
	return Npc_HasItems(other, Signet_Ring);
};

func void DIA_Baron_GreedRingReturn_Info()
{
	AI_Output(hero, self, "DIA_BARON_GREED_RING_RETURN_00_15"); //Znalaz³em ten sygnet wœród szcz¹tków.
	AI_Output(self, other, "DIA_BARON_GREED_RING_RETURN_01_10"); //Poka¿ no.
	AI_Output(self, other, "DIA_BARON_GREED_RING_RETURN_02_10"); //Znam tê pieczêæ. To sygnet pewnego znamienitego kupca.
	DIA_Baron_GreedRingReturn_Answered = true;
	DIA_Baron_GreedRingStory_Info();
};


// ------------------ Private conspiracy -------------------

// Choice callback state: unlike standalone C_INFO, choices have no told flag.
var int RiggerAssassinationPlayerAgreed;

func int MIS_RiggersGreed_CanProposeAssassination()
{
    return (Kapitel >= 2)
        && !Final_GrottoTrialogueFinished
        && !RiggerAssassinationPlayerAgreed
        && !Npc_IsDead(Baron)
        && C_RiggerFarEnoughFromBaronForPrivate()
        && (Npc_GetDistToNpc(self, hero) <= PERC_DIST_DIALOG)
        && !Npc_KnowsInfo(hero, DIA_Rigger_AssassinationProposalFear)
        && !Npc_KnowsInfo(hero, DIA_Rigger_AssassinationProposalGreed);
};

func void DIA_Rigger_AssassinationClearChoices()
{
    Info_ClearChoices(DIA_Rigger_AssassinationProposalFear);
    Info_ClearChoices(DIA_Rigger_AssassinationProposalGreed);
    Info_ClearChoices(DIA_Rigger_AssassinationThoughtAbout);
};

func void DIA_Rigger_AssassinationAgree()
{
    DIA_Rigger_AssassinationClearChoices();
    RiggerAssassinationPlayerAgreed = true;
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_00_15"); //Poprê ciê.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_01_05"); //Tego siê po tobie spodziewa³em.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_02_05"); //Zróbmy tak. Potrzebujemy has³a. Na jego dŸwiêk obaj chwytamy za broñ.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_03_05"); //Proponujê: „Mewy wrzeszcz¹!”
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_04_05"); //Nie zrozumie, o co chodzi, a my zyskamy przewagê.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_05_15"); //Mewy wrzeszcz¹. Zapamiêtam.
    AI_LogToDiary(TOPIC_GLOBAL, "Zgodzi³em siê poprzeæ Wêz³a, jeœli dojdzie do starcia z Baronem. Jeœli zdecydujê siê siêgn¹æ po broñ, wypowiem has³o: 'Mewy wrzeszcz¹'.");
    AI_StopProcessInfos(self);
};

func void DIA_Rigger_AssassinationDecline()
{
    DIA_Rigger_AssassinationClearChoices();
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_00_15"); //Przesadzasz.
    if RiggerMoral_IsScared()
    {
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_FEAR_00_15"); //Nie ma ¿adnej pu³apki. Jest statek, do którego bez nas by nie dotar³.
		AI_RiggerMoral_AddFear(hero, -15); // calm down before chapter 3
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_FEAR_01_15"); //Jesteœmy mu potrzebni.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_FEAR_02_05"); //Tak? A bêdziemy mu potrzebni, kiedy ju¿ dotrzemy do ³adunku?
    }
    else
    {
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_00_15"); //Nie s¹dzê, ¿eby warto by³o otwarcie z nim zadzieraæ dla ³upu.
		AI_RiggerMoral_AddGreed(hero, -15); // calm down before chapter 3
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_01_15"); //Obiecano mi wolnoœæ. Mnie to wystarczy.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_02_05"); //Za tymi wszystkimi obietnicami stoi tylko s³owo Barona.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_03_05"); //Myœlisz, ¿e to najszlachetniejszy cz³owiek w okolicy?
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_04_05"); //Mo¿emy liczyæ tylko na to, co sami weŸmiemy. Tu i teraz.
    };
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_THINK_00_05"); //Przemyœl to. Tylko daj znaæ. Chcê wiedzieæ, czy mogê na ciebie liczyæ.
    AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ chce wyst¹piæ przeciwko Baronowi. Próbowa³em go odwieœæ od tego pomys³u, ale wygl¹da na to, ¿e ju¿ siê zdecydowa³. Teraz czeka, a¿ jednak stanê po jego stronie.");
    AI_StopProcessInfos(self);
};

func void DIA_Rigger_AssassinationBack()
{
    DIA_Rigger_AssassinationClearChoices();
};

instance DIA_Rigger_AssassinationProposalFear (C_INFO)
{
    npc = NPC_Rigger;
    nr = 1;
    condition = DIA_Rigger_AssassinationProposalFear_Condition;
    information = DIA_Rigger_AssassinationProposalFear_Info;
    permanent = false;
    important = true;
};

func int DIA_Rigger_AssassinationProposalFear_Condition()
{
    return MIS_RiggersGreed_CanProposeAssassination() && RiggerMoral_IsExtremelyScared();
};

func void DIA_Rigger_AssassinationProposalFear_Info()
{
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_FEAR_00_05"); //S³uchaj, powa¿nie siê niepokojê.
	AI_RiggerMoral_AddFear(self, 5); // mark moral close to chapter 3
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_FEAR_01_05"); //Im d³u¿ej o tym myœlê, tym bardziej mi siê zdaje, ¿e Baron prowadzi nas w pu³apkê.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_FEAR_02_05"); //Wola³bym nie posuwaæ siê do ostatecznoœci. Ale wygl¹da na to, ¿e albo go powstrzymamy, albo wszyscy zginiemy.
	AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ obawia siê, ¿e Baron prowadzi nas w pu³apkê. Uwa¿a, ¿e powinniœmy go powstrzymaæ. To, co zobaczy³, musia³o go porz¹dnie wystraszyæ.");
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_ASK_00_05"); //Zapytam wiêc wprost. Poprzesz mnie w decyduj¹cej chwili?
    Info_ClearChoices(DIA_Rigger_AssassinationProposalFear);
    Info_AddChoice(DIA_Rigger_AssassinationProposalFear, "Poprê ciê.", DIA_Rigger_AssassinationAgree);
    Info_AddChoice(DIA_Rigger_AssassinationProposalFear, "Przesadzasz.", DIA_Rigger_AssassinationDecline);
};

instance DIA_Rigger_AssassinationProposalGreed (C_INFO)
{
    npc = NPC_Rigger;
    nr = 1;
    condition = DIA_Rigger_AssassinationProposalGreed_Condition;
    information = DIA_Rigger_AssassinationProposalGreed_Info;
    permanent = false;
    important = true;
};

func int DIA_Rigger_AssassinationProposalGreed_Condition()
{
    return MIS_RiggersGreed_CanProposeAssassination() && RiggerMoral_IsExtremelyGreedy();
};

func void DIA_Rigger_AssassinationProposalGreed_Info()
{
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_00_05"); //S³uchaj, rozwa¿y³em wszystkie za i przeciw.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_01_05"); //Te marne grosze, które obieca³ mi Baron... Daj spokój!
	AI_RiggerMoral_AddGreed(self, 5); // mark moral close to chapter 3
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_02_05"); //Obieca³ ci wolnoœæ, ale to nic przy tym, ile naprawdê jest do wziêcia.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_03_05"); //Wola³bym nie posuwaæ siê do ostatecznoœci, ale albo siê dogadamy...
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_04_05"); //Albo weŸmiemy, co nasze, si³¹.
	AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ uwa¿a, ¿e zgodzi³ siê na zbyt ma³¹ zap³atê. Chce uzgodniæ z Baronem nowe warunki albo wzi¹æ si³¹ to, co mu siê nale¿y.");
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_ASK_00_05"); //Zapytam wiêc wprost. Poprzesz mnie w decyduj¹cej chwili?
    Info_ClearChoices(DIA_Rigger_AssassinationProposalGreed);
    Info_AddChoice(DIA_Rigger_AssassinationProposalGreed, "Poprê ciê.", DIA_Rigger_AssassinationAgree);
    Info_AddChoice(DIA_Rigger_AssassinationProposalGreed, "Przesadzasz.", DIA_Rigger_AssassinationDecline);
};

instance DIA_Rigger_AssassinationThoughtAbout (C_INFO)
{
    npc = NPC_Rigger;
    nr = 1;
    condition = DIA_Rigger_AssassinationThoughtAbout_Condition;
    information = DIA_Rigger_AssassinationThoughtAbout_Info;
    permanent = true;
    important = false;
    description = "Przemyœla³em to, co mówi³eœ...";
};

func int DIA_Rigger_AssassinationThoughtAbout_Condition()
{
    return !RiggerAssassinationPlayerAgreed
        && !Npc_IsDead(Baron)
        && C_RiggerFarEnoughFromBaronForPrivate()
        && (Npc_KnowsInfo(hero, DIA_Rigger_AssassinationProposalFear)
            || Npc_KnowsInfo(hero, DIA_Rigger_AssassinationProposalGreed));
};

func void DIA_Rigger_AssassinationThoughtAbout_Info()
{
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_THOUGHT_ABOUT_00_15"); //Przemyœla³em to, co mówi³eœ...
    Info_ClearChoices(DIA_Rigger_AssassinationThoughtAbout);
    Info_AddChoice(DIA_Rigger_AssassinationThoughtAbout, "Poprê ciê.", DIA_Rigger_AssassinationAgree);
    Info_AddChoice(DIA_Rigger_AssassinationThoughtAbout, "(Wróæ)", DIA_Rigger_AssassinationBack);
};

// -------------------------------- Story debug hooks ----------------------------------


func void MIS_Debug_Clear_RiggersGreed()
{
    RiggerAssassinationPlayerAgreed = false;
    MIS_Debug_SetKnowsInfo(DIA_Rigger_AssassinationProposalFear, false);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_AssassinationProposalGreed, false);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_AssassinationThoughtAbout, false);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_HiringConcerns, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_RiggerPayment, FALSE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_FoolBaron, FALSE);

    RiggerFoolBaronPlayerAgreed = FALSE;
	RiggerGreedLootFoundByHero = 0;
	RiggerGreedRingTakenFromCorpse = false;
};

func void MIS_Debug_Finish_RiggersGreed()
{
    MIS_Debug_SetKnowsInfo(DIA_Rigger_TripleSalary, TRUE);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_FoolBaron, TRUE);
    RiggerFoolBaronPlayerAgreed = true;
};

func void MIS_Debug_RiggersGreed_HeroWillHelp()
{
	RiggerAssassinationPlayerAgreed = true;
    MIS_Debug_SetKnowsInfo(DIA_Rigger_AssassinationProposalFear, true);
    MIS_Debug_SetKnowsInfo(DIA_Rigger_AssassinationProposalGreed, true);
};
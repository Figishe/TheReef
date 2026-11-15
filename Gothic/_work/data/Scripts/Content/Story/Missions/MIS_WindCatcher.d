// ************************************************************
// 						Windcatcher
// ************************************************************

instance DIA_Hermit_WindcatcherWhatWings (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_WindcatcherWhatWings_Condition;
	information	= DIA_Hermit_WindcatcherWhatWings_Info;
	permanent	= false;
	important 	= false;
	description	= "O jakich skrzyd³ach mówisz?";
};

func int DIA_Hermit_WindcatcherWhatWings_Condition()
{
	return WindCatcherHeardMutter;
};

func void LearnHowToGetBFWings()
{
	Wld_InsertNpc(Bloodfly, "WINDCATCHER_BLOODFLY_01");
	Wld_InsertNpc(Bloodfly, "WINDCATCHER_BLOODFLY_02");
	Wld_InsertNpc(Bloodfly, "WINDCATCHER_BLOODFLY_03");
	PrintScreen	("Umiesz ju¿ pozyskiwaæ skrzyd³a krwiopijców", -1,-1,"FONT_OLD_20_WHITE.TGA",2);
};

func void DIA_Hermit_WindcatcherWhatWings_Info()
{
	MIS_WindCatcher_LogHerbsAndWingsRelation();

	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_00_15"); //O jakich skrzyd³ach mówisz?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_01_04"); //£apacz wiatru! Ze skrzyde³ siê go robi.
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_02_15"); //£apacz wiatru?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_03_04"); //Tak, tak, pokazuje, sk¹d wieje! Ale trzeba skrzyde³.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_04_04"); //Stary siê postrzêpi³. Do niczego siê nie nadaje.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_05_04"); //A krwiopijce s¹ groŸne! Maj¹ silny jad!
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_06_15"); //Robisz to ze skrzyde³ krwiopijców?
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_07_04"); //Tak, z nich! Bierzesz i wyrywasz skrzyd³a! Cienkie s¹, ale mocne.
	AI_LogToDiary(TOPIC_WINGS, "Pustelnik robi ³apacze wiatru ze skrzyde³ krwiopijców. Potrzebuje skrzyde³, bo chce zrobiæ nowy.");
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_08_15"); //Nie pomyœla³bym, ¿e komuœ siê przydadz¹ ich skrzyd³a.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_09_04"); //Wszystko siê zda, co siê do gêby da.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_10_04"); //Nad jeziorem a¿ roi siê od krwiopijców! Ca³y rój!
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WHAT_WINGS_11_04"); //Tylko ¿e paskudny jaszczur siê tam zadomowi³. Nie daje przejœæ. Spali ciê na wêgiel.
	AI_LogToDiary(TOPIC_WINGS, "Krwiopijce ¿yj¹ nad jeziorem. Pustelnik nie mo¿e siê tam dostaæ przez ognistego jaszczura.");

	HermitMutterTheme = MUTTER_WINGS;
	Knows_GetBFWings = TRUE;
	AI_Function(other, LearnHowToGetBFWings);
};

func void DIA_Hermit_RewardTelekinesis()
{
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_00_04"); //A ja tu spisa³em zwój. Telekineza. Masz, niech bêdzie twój.
	B_GiveInvItems(self, other, ItArScrollTelekinesis, 1);
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_01_04"); //Czego si³¹ nie weŸmiesz, to sprytem zdobêdziesz!
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_02_04"); //Myœla³em, ¿e tak przyci¹gnê krwiopijcê, a on siê szarpie i wyrywa.
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_03_15"); //Dziêki. Mo¿e mi siê przyda.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_04_04"); //Tylko nie lataj z nim jak jakiœ ob³¹kany!
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_WINGS_REWARD_SCROLL_05_15"); //Nawet mi to do g³owy nie przysz³o...
};

func void DIA_Hermit_RewardPermHealthPotion()
{
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_05_04"); //Masz, podreperuj sobie zdrowie.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_06_04"); //Pij, pij, nic z³ego ci nie dajê!
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_07_04"); //Wywar z tutejszych zió³.
	B_GiveInvItems(self, other, ItFo_Potion_Health_Perma_02, 1);
};

instance DIA_Hermit_WindcatcherFirewaranDead (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_WindcatcherFirewaranDead_Condition;
	information	= DIA_Hermit_WindcatcherFirewaranDead_Info;
	permanent	= false;
	important	= false;
	description	= "Jaszczur ju¿ ci nie bêdzie przeszkadza³.";
};

func int DIA_Hermit_WindcatcherFirewaranDead_Condition()
{
	return Npc_KnowsInfo(other, DIA_Hermit_WindcatcherWhatWings)
		&& Npc_IsDead(Firewaran_WindCatcher);
};

func void DIA_Hermit_WindcatcherFirewaranDead_Info()
{
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_00_15"); //Jaszczur ju¿ ci nie bêdzie przeszkadza³.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_01_04"); //A co, zabi³eœ go? Zabi³eœ?
	AI_Output(hero, self, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_02_15"); //Zabi³em.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_03_04"); //Ja bym siê nie odwa¿y³. GroŸne to bestie.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_FIREWARAN_DEAD_04_04"); //Pomog³eœ mi. Muszê mieæ jak dojœæ nad jezioro. Jestem ci wdziêczny.
	if !Npc_KnowsInfo(hero, DIA_Hermit_WindcatcherDeliverWings)
	{
		AI_LogToDiary(TOPIC_WINGS, "Ognisty jaszczur nie ¿yje. Zosta³o mi przynieœæ pustelnikowi skrzyd³a krwiopijcy.");
	}
	else
	{
		Log_SetTopicStatus(TOPIC_WINGS, LOG_SUCCESS);
		MIS_WindCatcher_status = MIS_COMPLETED;
		AI_LogToDiary(TOPIC_WINGS, "Ognisty jaszczur nie ¿yje. Pustelnik mo¿e teraz spokojnie chodziæ nad jezioro.");
	};

	DIA_Hermit_RewardTelekinesis();
};


instance DIA_Hermit_WindcatcherDeliverWings (C_INFO)
{
	npc			= NPC_Hermit;
	nr			= 1;
	condition	= DIA_Hermit_WindcatcherDeliverWings_Condition;
	information	= DIA_Hermit_WindcatcherDeliverWings_Info;
	permanent	= false;
	important	= false;
	description = "Przynios³em ci skrzyd³a krwiopijców.";
};

func int DIA_Hermit_WindcatcherDeliverWings_Condition()
{
	return (MIS_WindCatcher_status == MIS_ACTIVE) && (Npc_HasItems(other, ItAt_Bloodfly_01) >= 2);
};

func void DIA_Hermit_WindcatcherDeliverWings_Info()
{
	B_GiveInvItems(other, self, ItAt_Bloodfly_01, 2);
	AI_Output(other, self, "DIA_HERMIT_WINDCATCHER_DELIVER_WINGS_00_15"); //Przynios³em ci skrzyd³a krwiopijców.
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_DELIVER_WINGS_01_04"); //Skrzyd³a? Tak, tak, skrzyd³a! Dawaj tu!
	AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_DELIVER_WINGS_02_04"); //Bêdzie nowy ³apacz. Bo stary siê postrzêpi³.

	if !Npc_KnowsInfo(hero, DIA_Hermit_WindcatcherFirewaranDead)
	{
		AI_LogToDiary(TOPIC_WINGS, "Pustelnik ma ju¿ skrzyd³a. Teraz trzeba siê rozprawiæ z jaszczurem nad jeziorem.");
	}
	else
	{
		Log_SetTopicStatus(TOPIC_WINGS, LOG_SUCCESS);
		MIS_WindCatcher_status = MIS_COMPLETED;
		AI_LogToDiary(TOPIC_WINGS, "Da³em pustelnikowi dwa skrzyd³a krwiopijcy. Mówi, ¿e zrobi z nich nowy ³apacz wiatru.");
	};

	if Npc_KnowsInfo(other, DIA_Hermit_HerbsStolen)
	{
		AI_Output(self, other, "DIA_HERMIT_WINDCATCHER_HERBS_TOLERATED_00_04"); //Tam wzi¹³eœ, tu przynios³eœ. Równowaga, b³ogoœæ.
	};

	DIA_Hermit_RewardPermHealthPotion();

	HermitMutterTheme = MUTTER_SHIPWRECK;
};

// ------------------ Debug -------------------

func void MIS_Debug_Clear_WindCatcher()
{
	MIS_WindCatcher_status = MIS_INACTIVE;
	WindCatcherHeardMutter = FALSE;
	Knows_GetBFWings = FALSE;
	HermitMutterTheme = MUTTER_SHIPWRECK;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherWhatWings, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherDeliverWings, FALSE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherFirewaranDead, FALSE);
};

func void MIS_Debug_Finish_WindCatcher()
{
	MIS_WindCatcher_status = MIS_COMPLETED;
	WindCatcherHeardMutter = TRUE;
	Knows_GetBFWings = TRUE;
	HermitMutterTheme = MUTTER_SHIPWRECK;
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherWhatWings, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherDeliverWings, TRUE);
	MIS_Debug_SetKnowsInfo(DIA_Hermit_WindcatcherFirewaranDead, TRUE);
};

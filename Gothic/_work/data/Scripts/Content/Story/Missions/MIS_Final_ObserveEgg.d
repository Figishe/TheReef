// ------------------ First view of the Sea Egg -------------------

instance DIA_Rigger_Egg (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 10;
	condition	= DIA_Rigger_Egg_Condition;
	information	= DIA_Rigger_Egg_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Rigger_Egg_Condition()
{
	return (MIS_Final_status == MIS_ACTIVE)
		&& !Npc_KnowsInfo(other, DIA_Rigger_Egg)
		&& (Npc_GetDistToNpc(Rigger, Baron) <= Dist_WaypointFar);
};

func void DIA_Rigger_Egg_Info_UnlockCam()
{
	DiaCAM_Enable();
	Wld_SendUntrigger("CAM_DIA_EGG_PANO");
};

func void DIA_Rigger_Egg_Info()
{
	Final_GrottoTrialogueStarted = true;
	Log_SetTopicStatus(TOPIC_CARGO, LOG_SUCCESS);
	Log_AddEntry(TOPIC_CARGO, "Zeszliœmy na dó³. £adunek rzeczywiœcie by³ pod statkiem.");
	Log_CreateTopic(TOPIC_GLOBAL, LOG_MISSION);
	Log_SetTopicStatus(TOPIC_GLOBAL, LOG_RUNNING);
    MIS_Final_InitBaronFight();

	AI_AlignToWP(self);
	AI_LookAt(self, "EGG");

	TRIA_Invite(Baron);
	TRIA_Start();
	DiaCAM_Disable();
	Wld_SendTrigger("CAM_DIA_EGG_PANO");
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_StandUpQuick(self);
	AI_AlignToWP(self);
	AI_LookAt(self, "EGG");
	TRIA_Next(Rigger);
	TRIA_Wait();
	
	AI_GotoWP(hero, "SHIP_GROTTO_HERO_TRIA");
	AI_LookAt(hero, "EGG");
	AI_WaitTillEnd(self, hero);
	AI_LogToDiary(TOPIC_GLOBAL, "Na ³añcuchu pod statkiem wisi coœ w rodzaju kamiennego jaja. Co to jest?");

	if (RiggerMoral_IsGreedy()
		&& Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit)
		&& (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_TREASURE))
	{
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_00_05"); //Pamiêtasz, jak ci mówi³em o zatopionym statku handlowym?
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_01_05"); //Wygl¹da na to, ¿e magowie wyci¹gnêli z dna to coœ zamiast skrzyñ.
		AI_Output(other, self, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_02_15"); //Wielkie kamienne jajo?
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_03_05"); //A kto powiedzia³, ¿e jest z kamienia? Mo¿e w œrodku jest per³a wielka jak ludzka g³owa.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_AlignToWP(self);
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_04_10"); //W œrodku nie ma ¿adnych skarbów.
		AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ uwa¿a, ¿e wyci¹gniêto je z dna morza i ¿e jest warte fortunê. Inaczej Baron chyba by siê do niego tak nie rwa³. Sam Baron twierdzi jednak, ¿e w œrodku nie ma ¿adnego skarbu.");
	}
	else if (RiggerMoral_IsScared()
		&& Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit)
		&& (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_BEAST))
	{
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_FEAR_00_05"); //A nie mówi³em? Magowie wyci¹gnêli z morza m³ode jakiejœ bestii.
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_FEAR_01_05"); //W ksiêdze by³o o morzu i ³añcuchach. I co tu mamy? Jajo!
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_FEAR_02_10"); //W ksiêdze by³y zapiski maga. Bajki o potworach sam sobie dopowiadasz.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_FEAR_03_05"); //I tylko mag prze¿y³ katastrofê. Jakby wiedzia³, przed czym uciekaæ!
		AI_LogToDiary(TOPIC_GLOBAL, "Na ³añcuchu pod statkiem wisi coœ w rodzaju jaja. Czy¿by jajo morskiej bestii, jak podejrzewa³ Wêze³? Baron uwa¿a to za bajki o potworach.");
	}
	else
	{
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_NO_THEORY_00_05"); //Co to, do cholery, jest?
		AI_Output(other, self, "DIA_RIGGER_EGG_INTRO_NO_THEORY_01_15"); //Wygl¹da jak jajo.
	};

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_INTRO_BARON_ANSWER_00_10"); //To artefakt, który mamy odzyskaæ.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_INTRO_BARON_ANSWER_01_05"); //I tyle? „Artefakt”?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_INTRO_BARON_ANSWER_02_10"); //A czego siê spodziewa³eœ?

	AI_WaitTillEnd(hero, self);
	AI_Function(hero, DIA_Rigger_Egg_Info_UnlockCam);

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_00_05"); //Opletli to ³añcuchami, podwiesili pod statkiem i przewozili po kryjomu!
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_01_05"); //Wiêc to broñ albo skarb. Albo jedno i drugie.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_02_10"); //To tajemnica wojskowa.
		AI_Output(other, self, "DIA_RIGGER_EGG_REACTION_GREED_03_15"); //Zaszliœmy ju¿ chyba doœæ daleko, ¿eby siê dowiedzieæ?
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_04_10"); //Powiedzia³em wam tyle, ile trzeba do wykonania zadania. Ani s³owa wiêcej.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_05_05"); //No jasne. Mamy wzi¹æ swoje grosze i siedzieæ cicho.
		AI_LogToDiary(TOPIC_GLOBAL, "Baron najwyraŸniej nie zamierza zdradziæ nam szczegó³ów. Tajemnica wojskowa. Wêze³ ju¿ siê wœcieka, bo czuje, ¿e za¿¹da³ za ma³o.");
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_00_05"); //Kto w ogóle wpad³ na pomys³, ¿eby ci¹gn¹æ to na ³añcuchu?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_01_10"); //Królewscy magowie.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_02_05"); //A czyje to jajo? Jakiejœ morskiej bestii?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_03_10"); //To nie jest ¿ywe stworzenie.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_04_05"); //A sk¹d wiedz¹? ZnaleŸli drugie i czekali, a¿ siê wykluje?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_05_10"); //Nie pieprz g³upot.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_06_05"); //Te g³upoty wisz¹ teraz nad wod¹! A statek, który je wióz³, nadzia³ siê na rafê!
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_07_05"); //A jeœli morska bestia wzburzy³a morze, bo ukradli jej jajo?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_08_10"); //Nie ma ¿adnej bestii.
		AI_LogToDiary(TOPIC_GLOBAL, "Baron zaprzecza, by artefakt mia³ coœ wspólnego z morskimi bestiami. Twierdzi, ¿e to nie jest ¿ywe stworzenie. Ale sk¹d mo¿e mieæ pewnoœæ?");
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_09_05"); //No jasne. Statek sam wlaz³ na ska³ê.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_00_05"); //To co to za artefakt?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_01_10"); //ród³o magicznej mocy z dna morza.
		AI_LogToDiary(TOPIC_GLOBAL, "Baron twierdzi, ¿e to Ÿród³o magicznej mocy z dna morza.");
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_02_05"); //Kamieñ? Kryszta³? ¯ywe stworzenie?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_03_10"); //Mag nie zdo³a³ ustaliæ jego pochodzenia.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_04_05"); //Czyli prawie nic o nim nie wiadomo.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_05_10"); //Wiemy doœæ, ¿eby go przewieŸæ.
	};

	if (RiggerMoral_IsGreedy()
		&& (Npc_KnowsInfo(hero, DIA_Rigger_GreedNecklaceFound)
		|| Npc_KnowsInfo(hero, DIA_Rigger_GreedNecklaceEquipped)
		|| Npc_KnowsInfo(hero, DIA_Rigger_GreedRingFound)
		|| Npc_KnowsInfo(hero, DIA_Rigger_GreedRingEquipped)))
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_00_05"); //We wraku by³y te¿ kosztownoœci.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_01_05"); //Tylko jakoœ nikogo nie obchodzi³y.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_02_05"); //Teraz ju¿ wiem dlaczego. Prawdziwy skarb ca³y czas wisia³ tutaj.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_03_10"); //Porównujesz b³yskotki z artefaktem o znaczeniu pañstwowym.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_04_05"); //Porównujê ceny. I widzê, jak ma³o nam obiecano.
	};

	TRIA_Finish();
	AI_StopProcessInfos(self);
};

func int MIS_Final_CanDiscussEgg()
{
	if (MIS_Final_status != MIS_ACTIVE) { return false; };
	if Final_GrottoTrialogueFinished || Npc_IsDead(Baron) { return false; };
	if !Npc_KnowsInfo(hero, DIA_Rigger_Egg) { return false; };
	return (Npc_GetDistToNpc(Rigger, Baron) <= Dist_WaypointFar);
};

// ------------------ Optional grotto questions -------------------

instance DIA_Baron_FinalTrialogeStart (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 8;
	condition	= DIA_Baron_FinalTrialogeStart_Condition;
	information	= DIA_Baron_FinalTrialogeStart_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_FinalTrialogeStart_Condition()
{
	return Final_GrottoTrialogueStarted && !Final_GrottoTrialogueFinished;
};

func void DIA_Baron_FinalTrialogeStart_Info() {};

instance DIA_Baron_EggQuestionTransport (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 3;
	condition	= DIA_Baron_EggQuestionTransport_Condition;
	information	= DIA_Baron_EggQuestionTransport_Info;
	permanent	= false;
	important	= false;
	description = "Dlaczego przewo¿ono go za burt¹?";
};

func int DIA_Baron_EggQuestionTransport_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionTransport_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_TRANSPORT_00_15"); //Dlaczego przewo¿ono go za burt¹?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_TRANSPORT_01_10"); //¯eby trzymaæ go pod wod¹. Tylko tam artefakt zachowuje siê stabilnie.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_TRANSPORT_02_05"); //Œwietnie. A my stoimy tu i gadamy, kiedy wisi nad wod¹!
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_TRANSPORT_03_10"); //Dlatego musimy dzia³aæ szybko.

	TRIA_Finish();
};

instance DIA_Baron_EggQuestionBreak (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 6;
	condition	= DIA_Baron_EggQuestionBreak_Condition;
	information	= DIA_Baron_EggQuestionBreak_Info;
	permanent	= false;
	important	= false;
	description = "Co siê stanie, jeœli pêknie skorupa?";
};

func int DIA_Baron_EggQuestionBreak_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionBreak_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_BREAK_00_15"); //Co siê stanie, jeœli pêknie skorupa?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_01_10"); //Nie wiem. Obyœmy siê nie dowiedzieli.
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_02_10"); //Bêdziemy dzia³aæ bardzo ostro¿nie.

	if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_03_05"); //To mo¿e w ogóle go nie ruszaæ?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_04_10"); //Za póŸno, ¿eby siê wycofaæ.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_05_05"); //Bosmanie, ca³a nadzieja w tobie!
	};

	TRIA_Finish();
};

instance DIA_Baron_EggQuestionStormCause (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_EggQuestionStormCause_Condition;
	information	= DIA_Baron_EggQuestionStormCause_Info;
	permanent	= false;
	important	= false;
	description = "Czy to artefakt wywo³a³ sztorm?";
};

func int DIA_Baron_EggQuestionStormCause_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionStormCause_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_00_15"); //Czy to artefakt wywo³a³ sztorm?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_01_10"); //Mag twierdzi³, ¿e jest do tego zdolny. Ale ja nie mam pewnoœci.
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_02_10"); //Szczerze mówi¹c, on sam co chwila zmienia³ zdanie.

	if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_03_05"); //I teraz my mamy to za niego sprawdziæ?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_04_10"); //Mamy go opuœciæ z powrotem do wody. To jedyne rozs¹dne wyjœcie.
	};

	TRIA_Finish();
};

func void MIS_Final_SayAssassinationPassword()
{
	Final_AssassinationPasswordUsed = true;
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_RIGGER_ASSASSINATION_SAY_PASSWORD_00_15"); //Mewy siê dr¹.
	AI_Function_NS(other, Snd_Play3D, hero, "RF_SEAGULLS_MASSIVE");
	AI_Wait(self, 2.0);
	AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SAY_PASSWORD_01_05"); //A dr¹ siê.
};

func void MIS_Final_EndGrottoDialogue()
{
	Final_GrottoTrialogueFinished = true;
	AI_StopProcessInfos(self);
	AI_WaitTillEnd(hero, self);
	AI_Function(hero, RiggerMoral_FinalizeConfrontation);
};

func int MIS_Final_CanSayAssassinationPassword()
{
	return RiggerAssassinationPlayerAgreed
		&& Npc_KnowsInfo(hero, DIA_Rigger_Egg)
		&& !Final_AssassinationPasswordUsed
		&& !Npc_IsDead(Rigger)
		&& !Npc_IsDead(Baron)
		&& !Final_BaronFightResolved
		&& !Final_LastCutsceneStarted;
};

func void DIA_Baron_EggFinishGreedSilence_Info()
{
	Info_ClearChoices(DIA_Baron_EggLetsUseWinch);
	TRIA_Finish();
	MIS_Final_EndGrottoDialogue();
};

func void DIA_Baron_EggFinishGreedPassword_Info()
{
	Info_ClearChoices(DIA_Baron_EggLetsUseWinch);
	TRIA_Next(Rigger);
	TRIA_Wait();
	MIS_Final_SayAssassinationPassword();
	TRIA_Finish();
	MIS_Final_EndGrottoDialogue();
	AI_Function(hero, MIS_Final_OutroStartBaronFightWithRigger);
};

func void DIA_Baron_EggFinishGreedHeroSupport_Info()
{
	Info_ClearChoices(DIA_Baron_EggLetsUseWinch);
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(hero, self);
	AI_Output(other, self, "DIA_BARON_EGG_FINISH_GREED_HERO_SUPPORT_00_15"); //To naprawdê trudna robota. Na coœ takiego siê nie umawialiœmy.
	AI_TurnToNpc(self, other);
	AI_Output(self, other, "DIA_BARON_EGG_FINISH_GREED_HERO_SUPPORT_01_10"); //Nie bêdê siê powtarza³! O nagrodzie porozmawiamy póŸniej.
	Info_AddChoice(DIA_Baron_EggLetsUseWinch, "(Milcz)", DIA_Baron_EggFinishGreedSilence_Info);
	if MIS_Final_CanSayAssassinationPassword()
	{
		Info_AddChoice(DIA_Baron_EggLetsUseWinch, "Mewy siê dr¹.", DIA_Baron_EggFinishGreedPassword_Info);
	};
};

instance DIA_Baron_EggLetsUseWinch (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 100;
	condition	= DIA_Baron_EggLetsUseWinch_Condition;
	information	= DIA_Baron_EggLetsUseWinch_Info;
	permanent	= false;
	important	= false;
	description = "(KONIEC) Dobrze. Co trzeba zrobiæ?";
};

func int DIA_Baron_EggLetsUseWinch_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggLetsUseWinch_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_00_15"); //Dobrze. Co trzeba zrobiæ?
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_01_10"); //Trzeba powoli opuœciæ jajo do wody okrêtow¹ wci¹gark¹.
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_02_10"); //Ostro¿nie, bez szarpania. Musi ca³e znaleŸæ siê pod wod¹.
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_03_15"); //I wtedy morze siê uspokoi?
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_04_10"); //Powinno.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger); // TRIA swap magic - turn to Baron
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_05_05"); //A jeœli siê nie uspokoi?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_06_10"); //Wtedy zobaczymy, co robiæ.
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_07_15"); //A jeœli siê uda, to co dalej?
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_08_10"); //Podprowadzimy tu ³ódŸ. Owi¹¿emy go linami i zdejmiemy z ³añcucha.
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_09_10"); //Przymocujemy liny do obu burt. Artefakt pop³ynie za ³odzi¹, ca³y czas pod wod¹.
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_10_15"); //Czyli wracam na górê.
	
	AI_Output(other, self, "DIA_BARON_EGG_YOU_TWO_00_15"); //A wy dwaj?
	AI_Output(self, other, "DIA_BARON_EGG_YOU_TWO_01_10"); //Zostaniemy tutaj i bêdziemy pilnowaæ ³añcucha.
	AI_Output(self, other, "DIA_BARON_EGG_YOU_TWO_02_10"); //Jeœli siê zaklinuje, krzykniemy, ¿ebyœ przesta³.
	AI_LogToDiary(TOPIC_GLOBAL, "Baron ka¿e ostro¿nie opuœciæ artefakt do wody. Uwa¿a, ¿e to uspokoi morze. Ciekawa teoria. W takim razie mam wróciæ do wci¹garki i powoli opuszczaæ ³añcuch. A mo¿e zrobiæ coœ innego?");

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_TurnToNpc(self, Rigger); // TRIA swap magic: turn to Baron
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_00_05"); //Chwileczkê. Wci¹¿ nie ustaliliœmy, ile teraz jest warta nasza robota.
		AI_TurnToNpc(hero, self);
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_TurnToNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_01_10"); //Ustalimy to, kiedy wrócimy z ³adunkiem w ca³oœci.
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_02_05"); //Najpierw ustalimy udzia³y. Potem Bosman pójdzie do wci¹garki.
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_03_10"); //Nie bêdzie ¿adnych udzia³ów.
		AI_LogToDiary(TOPIC_GLOBAL, "Chyba dosz³o do konfliktu. Wêze³ chce ustaliæ nagrodê na nowo, a Baron ka¿e natychmiast opuœciæ ³añcuch. Czas wybraæ, po czyjej jestem stronie.");
		Info_ClearChoices(DIA_Baron_EggLetsUseWinch);
		Info_AddChoice(DIA_Baron_EggLetsUseWinch, "(Milcz)", DIA_Baron_EggFinishGreedSilence_Info);
		Info_AddChoice(DIA_Baron_EggLetsUseWinch, "To naprawdê trudna robota. Na coœ takiego siê nie umawialiœmy.", DIA_Baron_EggFinishGreedHeroSupport_Info);
		return;
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_00_05"); //Chwileczkê! Mo¿e siê wycofamy, póki jeszcze mo¿na?
		AI_TurnToNpc(hero, self);
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_TurnToNpc(self, Rigger);
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_01_05"); //Jeœli pod wod¹ siê uspokaja, zrzuæmy ³añcuch na dno i zapomnijmy o tym koszmarze.
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_02_10"); //Twoje obawy to ¿aden powód, ¿eby zniszczyæ królewski artefakt.
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_03_05"); //A jeœli morze siê uspokoi dopiero wtedy, gdy damy mu spokój i st¹d pójdziemy?
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_04_10"); //Spokojnie. Zajmiemy siê wci¹gark¹, a potem zostanie ju¿ tylko drobiazg.
		AI_LogToDiary(TOPIC_GLOBAL, "Wêze³ chyba wpad³ w panikê. Nie chce ju¿ przewoziæ artefaktu, tylko zrzuciæ go na dno. Tak czy inaczej, wci¹garkê muszê naprawiæ ja.");
	}
	else
	{
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_TurnToNpc(self, Rigger);
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_NEUTRAL_00_05"); //Dobra. Dopilnujê, ¿eby ³añcuch siê nie zaklinowa³.
		AI_TurnToNpc(hero, self);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_NEUTRAL_01_05"); //Tylko opuszczaj powoli.
		AI_Output(other, self, "DIA_RIGGER_EGG_FINISH_NEUTRAL_02_15"); //Postaram siê was nie zmia¿d¿yæ.
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_NEUTRAL_03_10"); //Koniec gadania. Do roboty.
	};

	TRIA_Finish();
	MIS_Final_EndGrottoDialogue();
};

instance DIA_Baron_EggStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 998;
	condition	= DIA_Baron_EggStatus_Condition;
	information	= DIA_Baron_EggStatus_Info;
	permanent	= true;
	important	= false;
	description = "Jaki jest plan?";
};

func int DIA_Baron_EggStatus_Condition()
{
	if MIS_Final_status != MIS_ACTIVE { return false; };
	if Final_EggDecision != EGG_STILL_HANGING { return false; };
	return Npc_KnowsInfo(hero, DIA_Baron_EggLetsUseWinch);
};

func void DIA_Baron_EggStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Jaki jest plan?
	AI_Output(self, other, "DIA_BARON_EGG_STATUS_00_10"); //Bosmanie, do wci¹garki! Czas leci.
	AI_StopProcessInfos(self);
};

instance DIA_Rigger_EggLadderHint (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 2;
	condition	= DIA_Rigger_EggLadderHint_Condition;
	information	= DIA_Rigger_EggLadderHint_Info;
	permanent	= true;
	important	= false;
	description = "Jak mam siê dostaæ na statek?";
};

func int DIA_Rigger_EggLadderHint_Condition()
{
	if MIS_Final_status != MIS_ACTIVE { return false; };
	if Final_EggDecision != EGG_STILL_HANGING { return false; };
	return Npc_KnowsInfo(hero, DIA_Baron_EggLetsUseWinch);
};

func void DIA_Rigger_EggLadderHint_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_EGG_LADDER_HINT_00_15"); //Jak mam siê dostaæ na statek?
	AI_Output(self, other, "DIA_RIGGER_EGG_LADDER_HINT_01_05"); //Jeœli nie chcesz wracaæ przez jaskiniê, wejdŸ po wantach.
	AI_Output(self, other, "DIA_RIGGER_EGG_LADDER_HINT_02_05"); //Jak wyjdziesz z groty, zobaczysz drabinkê. Trzyma siê mocno, spokojnie!
};

func void MIS_Final_SetChainWinchRepaired()
{
	PrintScreen(WINCH_REPAIRED_TEXT, -1, _YPOS_MESSAGE_GIVEN, "FONT_OLD_20_WHITE.TGA", _TIME_MESSAGE_GIVEN);
	Final_ShipChainWinch_Repaired = true;
};

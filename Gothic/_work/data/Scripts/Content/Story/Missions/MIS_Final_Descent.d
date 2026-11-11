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
	if Final_BaronFightResolved || Final_BaronKilledBeforeOutro { return false; };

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
	Log_AddEntry(TOPIC_CARGO, "Мы спустились вниз. Груз и правда оказался под кораблем.");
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
	AI_LogToDiary(TOPIC_GLOBAL, "На цепи под кораблем висит нечто вроде каменного яйца. Что это?");

	if (RiggerMoral_IsGreedy()
		&& Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit)
		&& (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_TREASURE))
	{
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_00_05"); //Помнишь, я говорил про затонувший купеческий корабль?
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_01_05"); //Выходит, маги достали со дна не сундуки, а вот это.
		AI_Output(other, self, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_02_15"); //Огромное каменное яйцо?
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_03_05"); //А кто сказал, что оно каменное? Может, внутри жемчужина с человеческую голову.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_AlignToWP(self);
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_GREED_04_10"); //Внутри нет никаких сокровищ.
		AI_LogToDiary(TOPIC_GLOBAL, "Канат считает, что его достали со дна моря, и что оно представляет огромную ценность. Действительно, зачем бы иначе Барон так к нему рвался? Но сам Барон отрицает наличие в нем сокровищ.");
	}
	else if (RiggerMoral_IsScared()
		&& Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit)
		&& (RiggerFoliantTheory == RIGGER_FOLIANT_THEORY_BEAST))
	{
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_FEAR_00_05"); //Я же говорил! Маги вытащили из моря детеныша какой-то твари.
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_FEAR_01_05"); //В книге было про море и цепи. И что мы видим? Яйцо!
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_FEAR_02_10"); //В книге были наблюдения мага, а не сказки о чудовищах.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_FOLIANT_FEAR_03_05"); //И маг единственный пережил крушение. Как знал, от чего надо бежать!
		AI_LogToDiary(TOPIC_GLOBAL, "На цепи под кораблем висит нечто вроде яйца. Неужели это яйцо морской бестии, как и догадывался Канат? Барон же считает это 'сказками о чудовищах'.");
	}
	else
	{
		AI_Output(self, other, "DIA_RIGGER_EGG_INTRO_NO_THEORY_00_05"); //Вот же хрень.
		AI_Output(other, self, "DIA_RIGGER_EGG_INTRO_NO_THEORY_01_15"); //На яйцо похоже.
	};

	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_INTRO_BARON_ANSWER_00_10"); //Это артефакт, который мы должны вернуть.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_INTRO_BARON_ANSWER_01_05"); //Вот так просто? «Артефакт»?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_INTRO_BARON_ANSWER_02_10"); //А чего ты ожидал?

	AI_WaitTillEnd(hero, self);
	AI_Function(hero, DIA_Rigger_Egg_Info_UnlockCam);

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_00_05"); //Обмотали цепями, свесили под корабль и тайно перевозили!
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_01_05"); //Значит, это или оружие, или сокровище. А может, и то и другое.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_02_10"); //Это военная тайна.
		AI_Output(other, self, "DIA_RIGGER_EGG_REACTION_GREED_03_15"); //Разве мы забрались не достаточно далеко, чтобы знать?
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_04_10"); //Я уже сказал вам то, что необходимо для дела. Не больше.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_05_05"); //Ну конечно. Чтобы мы взяли свои гроши и замолчали.
		AI_LogToDiary(TOPIC_GLOBAL, "Барон, похоже, не собирается сообщать нам никаких подробностей. 'Военная тайна'. Канат уже на взводе - чувствует, что продешевил.");
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_00_05"); //Кто вообще решил, что эту штуку надо тащить на цепи?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_01_10"); //Королевские маги.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_02_05"); //И чье это яйцо? Морской твари?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_03_10"); //Это не живое существо.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_04_05"); //Откуда они знают? Нашли другое и дождались, пока оно вылупится?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_05_10"); //Не пори херни.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_06_05"); //Херня сейчас висит над водой! А корабль, что ее вез, нанизан на риф!
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_07_05"); //А если тварь морская подняла волну потому, что у нее украли яйцо?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_08_10"); //Никакой твари нет.
		AI_LogToDiary(TOPIC_GLOBAL, "Барон отрицает связь с морскими тварями. Говорит, это не живое существо. Но может ли он знать наверняка?");
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_09_05"); //Ну конечно. А корабль сам очутился на скале.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_00_05"); //Так а что это за артефакт?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_01_10"); //Это источник магической силы со дна моря.
		AI_LogToDiary(TOPIC_GLOBAL, "Барон заявил, что это источник магической силы со дна моря.");
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_02_05"); //Это камень? Кристалл? Живое существо?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_03_10"); //Маг не смог определить его происхождение.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_04_05"); //То есть о нем почти ничего не известно.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_05_10"); //Известно достаточно для его транспортировки.
	};

	if (RiggerMoral_IsGreedy()
		&& (Npc_KnowsInfo(hero, DIA_Rigger_GreedNecklaceFound)
		|| Npc_KnowsInfo(hero, DIA_Rigger_GreedNecklaceEquipped)
		|| Npc_KnowsInfo(hero, DIA_Rigger_GreedRingFound)
		|| Npc_KnowsInfo(hero, DIA_Rigger_GreedRingEquipped)))
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_00_05"); //Среди обломков были и драгоценности.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_01_05"); //Но что-то никому до них даже дела не было.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_02_05"); //Теперь понятно, почему. Настоящее сокровище все это время висело здесь.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_03_10"); //Ты сравниваешь безделушки с артефактом государственной важности.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_VALUABLES_GREED_04_05"); //Я сравниваю цены. И разницу в том, сколько обещали нам.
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
	description = "Почему его перевозили под водой?";
};

func int DIA_Baron_EggQuestionTransport_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionTransport_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_TRANSPORT_00_15"); //Почему его перевозили под водой?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_TRANSPORT_01_10"); //Только под водой артефакт остается стабильным.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_TRANSPORT_02_05"); //Отлично, а мы стоим и болтаем у нестабильного!
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_TRANSPORT_03_10"); //Поэтому и надо действовать быстро.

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
	description = "Что случится, если оболочка треснет?";
};

func int DIA_Baron_EggQuestionBreak_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionBreak_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_BREAK_00_15"); //Что случится, если оболочка треснет?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_01_10"); //Не знаю. Проверять не будем.
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_02_10"); //Действовать будем очень аккуратно.

	if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_03_05"); //Может, вообще его не трогать тогда?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_04_10"); //Поздно отказываться от задания.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_05_05"); //Боцман, на тебя вся надежда!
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
	description = "Шторм вызван артефактом?";
};

func int DIA_Baron_EggQuestionStormCause_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionStormCause_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_00_15"); //Шторм вызван артефактом?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_01_10"); //Маг говорил, что артефакт способен на такое. Но лично я не знаю наверняка.
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_02_10"); //Да и он сам, честно говоря, метался между разными теориями.

	if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_03_05"); //И теперь мы должны узнать вместо него?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_CAUSE_04_10"); //Мы должны вернуть его в воду. Это единственное правильное решение.
	};

	TRIA_Finish();
};

func void MIS_Final_SayAssassinationPassword()
{
	Final_AssassinationPasswordUsed = true;
	AI_TurnToNpc(other, self);
	AI_Output(other, self, "DIA_RIGGER_ASSASSINATION_SAY_PASSWORD_00_15"); //Чайки орут.
	AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SAY_PASSWORD_01_05"); //Орут, да.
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
	if Final_BaronFightResolved || Final_BaronKilledBeforeOutro { return false; };

	return RiggerAssassinationPlayerAgreed
		&& Npc_KnowsInfo(hero, DIA_Rigger_Egg)
		&& !Final_AssassinationPasswordUsed
		&& !Npc_IsDead(Rigger)
		&& !Npc_IsDead(Baron)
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
	AI_Output(other, self, "DIA_BARON_EGG_FINISH_GREED_HERO_SUPPORT_00_15"); //Работа и правда непростая. Мы не на такое соглашались.
	AI_TurnToNpc(self, other);
	AI_Output(self, other, "DIA_BARON_EGG_FINISH_GREED_HERO_SUPPORT_01_10"); //Я не буду повторять еще раз! Мы обсудим награду позже.
	Info_AddChoice(DIA_Baron_EggLetsUseWinch, "(промолчать)", DIA_Baron_EggFinishGreedSilence_Info);
	if MIS_Final_CanSayAssassinationPassword()
	{
		Info_AddChoice(DIA_Baron_EggLetsUseWinch, "Чайки орут.", DIA_Baron_EggFinishGreedPassword_Info);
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
	description = "(КОНЕЦ) Хорошо. Что нужно сделать?";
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
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_00_15"); //Хорошо. Что нужно сделать?
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_01_10"); //Яйцо нужно медленно опустить в воду с помощью корабельной лебедки.
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_02_10"); //Без рывков, осторожно. Оно должно целиком уйти под воду.
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_03_15"); //После этого море успокоится?
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_04_10"); //Должно.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_TurnToNpc(self, Rigger); // TRIA swap magic - turn to Baron
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_05_05"); //А если не успокоится?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_06_10"); //Тогда будем решать по обстоятельствам.
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_07_15"); //Если получится, то что дальше?
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_08_10"); //Подведем сюда лодку. Обвяжем его веревками и снимем с цепи.
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_09_10"); //Закрепим веревки по обоим бортам. Артефакт пойдет за лодкой, оставаясь в воде.
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_10_15"); //Значит, мне обратно наверх.
	
	AI_Output(other, self, "DIA_BARON_EGG_YOU_TWO_00_15"); //А вы двое?
	AI_Output(self, other, "DIA_BARON_EGG_YOU_TWO_01_10"); //Мы останемся здесь и проследим за цепью.
	AI_Output(self, other, "DIA_BARON_EGG_YOU_TWO_02_10"); //Если она застрянет, остановим тебя криком.
	AI_LogToDiary(TOPIC_GLOBAL, "Барон требует осторожно опустить артефакт в воду. Он считает, что это повлияет на море, и оно успокоится. Интересная теория. Тогда мне нужно вернуться к корабельной лебедке и медленно опускать цепь. Или что?");

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_TurnToNpc(self, Rigger); // TRIA swap magic: turn to Baron
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_00_05"); //Постойте. Мы так и не решили, сколько теперь стоит наша работа.
		AI_TurnToNpc(hero, self);
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_TurnToNpc(self, Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_01_10"); //Решим после того, как вернемся с целым грузом.
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_02_05"); //Сначала договоримся о долях. Потом Боцман полезет к лебедке.
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_03_10"); //Никаких долей не будет.
		AI_LogToDiary(TOPIC_GLOBAL, "Похоже, дошло до конфликта. Канат требует пересмотра награды, Барон требует спускать цепь сейчас же. Настало время выбирать, на чьей я стороне.");
		Info_ClearChoices(DIA_Baron_EggLetsUseWinch);
		Info_AddChoice(DIA_Baron_EggLetsUseWinch, "(промолчать)", DIA_Baron_EggFinishGreedSilence_Info);
		Info_AddChoice(DIA_Baron_EggLetsUseWinch, "Работа и правда непростая. Мы не на такое соглашались.", DIA_Baron_EggFinishGreedHeroSupport_Info);
		return;
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_00_05"); //Постойте! Может, отступим, пока не поздно?
		AI_TurnToNpc(hero, self);
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_TurnToNpc(self, Rigger);
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_01_05"); //Если оно успокаивается под водой, надо сбросить цепь на дно и забыть это все как страшный сон.
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_02_10"); //Мы не уничтожим королевский артефакт из-за твоих страхов.
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_03_05"); //А что, если море успокоится только тогда, когда мы уйдем и перестанем его трогать?
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_04_10"); //Успокойся. Сейчас мы разберемся с лебедкой и дело останется за малым.
		AI_LogToDiary(TOPIC_GLOBAL, "Похоже, Канат в панике. Он уже не хочет участвовать в перевозке артефакта, а хочет вместо этого сбросить груз на дно. Как бы то ни было, чинить лебедку мне.");
	}
	else
	{
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_TurnToNpc(self, Rigger);
		TRIA_Next(Rigger);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_NEUTRAL_00_05"); //Ладно. Я прослежу, чтобы цепь не застряла.
		AI_TurnToNpc(hero, self);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_NEUTRAL_01_05"); //Только опускай медленно.
		AI_Output(other, self, "DIA_RIGGER_EGG_FINISH_NEUTRAL_02_15"); //Постараюсь вас не раздавить.
		TRIA_Next(Baron);
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_NEUTRAL_03_10"); //Закончили. За дело.
	};

	TRIA_Finish();
	MIS_Final_EndGrottoDialogue();
};

instance DIA_Baron_EggStatus (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_EggStatus_Condition;
	information	= DIA_Baron_EggStatus_Info;
	permanent	= true;
	important	= false;
	description = "Каков план?";
};

func int DIA_Baron_EggStatus_Condition()
{
	if MIS_Final_status != MIS_ACTIVE { return false; };
	if Final_EggDecision != EGG_STILL_HANGING { return false; };
	return Npc_KnowsInfo(hero, DIA_Baron_EggLetsUseWinch);
};

func void DIA_Baron_EggStatus_Info()
{
	AI_Output(hero, self, "DIA_HERO_ASK_BARON_STATUS_00_15"); //Каков план?
	AI_Output(self, other, "DIA_BARON_EGG_STATUS_00_10"); //Боцман, лезь к лебедке! Время идет.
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
	description = "Как мне подняться к кораблю?"; 
};

func int DIA_Rigger_EggLadderHint_Condition()
{
	if MIS_Final_status != MIS_ACTIVE || Final_BaronFightResolved { return false; };
	if Final_EggDecision != EGG_STILL_HANGING { return false; };
	return Npc_KnowsInfo(hero, DIA_Baron_EggLetsUseWinch);
};

func void DIA_Rigger_EggLadderHint_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_EGG_LADDER_HINT_00_15"); //Как мне подняться к кораблю?
	AI_Output(self, other, "DIA_RIGGER_EGG_LADDER_HINT_01_05"); //Если не хочешь лезть назад через пещеру - поднимайся по вантам.
	AI_Output(self, other, "DIA_RIGGER_EGG_LADDER_HINT_02_05"); //Ты увидишь лестницу, когда выйдешь из грота. Держится крепко - не сомневайся!
};

func void MIS_Final_SetChainWinchRepaired()
{
	PrintScreen(WINCH_REPAIRED_TEXT, -1, _YPOS_MESSAGE_GIVEN, "FONT_OLD_20_WHITE.TGA", _TIME_MESSAGE_GIVEN);
	Final_ShipChainWinch_Repaired = true;
};

// ------------------ Assassination ending -------------------

instance DIA_Rigger_AssassinationSayPassword (C_INFO)
{
    npc = NPC_Rigger;
    nr = 1;
    condition = DIA_Rigger_AssassinationSayPassword_Condition;
    information = DIA_Rigger_AssassinationSayPassword_Info;
    permanent = false;
    important = false;
    description = "Чайки орут.";
};

func int DIA_Rigger_AssassinationSayPassword_Condition()
{
	return MIS_Final_CanSayAssassinationPassword();
};

func void DIA_Rigger_AssassinationSayPassword_Info()
{
	MIS_Final_SayAssassinationPassword();
	MIS_Final_EndGrottoDialogue();
	AI_DrawWeapon(hero);
	AI_Function(hero, MIS_Final_OutroStartBaronFightWithRigger);
};

instance DIA_Rigger_AssassinationBaronDead (C_INFO)
{
    npc = NPC_Rigger;
    nr = 0;
    condition = DIA_Rigger_AssassinationBaronDead_Condition;
    information = DIA_Rigger_AssassinationBaronDead_Info;
    permanent = false;
    important = true;
};

func int DIA_Rigger_AssassinationBaronDead_Condition()
{
    if !Final_BaronFightResolved || Final_BaronKilledBeforeOutro { return false; };

    return Npc_IsDead(Baron)
        && !Npc_IsDead(self)
        && !Final_LastCutsceneStarted;
};

func void MIS_Final_EndBaronDeadDialogue(var int decision)
{
    AI_StopProcessInfos(self);
    MIS_Final_QueueWinchScene(decision);
};

func void DIA_Rigger_AssassinationBaronDead_Info()
{
    AI_RemoveWeapon(hero);
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_00_05"); //Вот и все.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_01_15"); //И что теперь?
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_02_05"); //Сбросим тело в воду. Пусть кормит рыб.

    if RiggerMoral_IsNeutral()
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_REWARD_GONE_00_05"); //А ты, выходит, не поверил обещаниям Барона снять с тебя обвинения?
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_REWARD_GONE_01_15"); //Да он просто использовал нас. Только не говори, что ты сам поверил в эти золотые горы.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_REWARD_GONE_02_05"); //Да, все это крайне сомнительно. С каждой минутой будто все больше вязли в этом болоте.
    };

    if LoadedToReefOutro
    {
        AI_StopProcessInfos(self);
        FF_ApplyOnceExt(MIS_Final_StageOutroDeckAfterFight, 0, -1);
        return;
    };

    if RiggerMoral_IsGreedy()
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_00_05"); //А эту хрень зацепим за лодку, как Барон хотел.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_01_05"); //Только осторожно!
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_02_15"); //И куда ее?
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_03_05"); //Честно? Я пока сам не придумал.
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_04_15"); //Человека готов убить, а что с ней делать - не знаешь.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_05_05"); //Да покупатель найдется, ты не беспокойся!
        MIS_Final_EndBaronDeadDialogue(EGG_LOWERED);
    }
    else if RiggerMoral_IsScared()
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_00_05"); //А эту хрень сбросим на дно!
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_01_05"); //Ничего хорошего она не принесет.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_02_05"); //Ее из моря вытащили - там ей и место. Что бы это ни было.
        MIS_Final_EndBaronDeadDialogue(EGG_DROPPED);
    }
    else
    {
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_00_05"); //Так и что теперь будем делать с этим яйцом?
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_01_05"); //Решай ты. Я что-то запутался уже, то ли бояться его стоит, то ли красть.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_02_05"); //Штука явно ценная, но с ней вон и целый корабль не совладал.
    };
};

func int MIS_Final_NeutralWinchChoice_Condition()
{
    return Final_BaronFightResolved
        && !LoadedToReefOutro
        && Final_EggDecision == EGG_STILL_HANGING
        && Npc_KnowsInfo(hero, DIA_Rigger_AssassinationBaronDead)
        && RiggerMoral_IsNeutral();
};

instance DIA_Rigger_AssassinationSuccessNeutralDrop (C_INFO)
{
    npc = NPC_Rigger;
    nr = 1;
    condition = MIS_Final_NeutralWinchChoice_Condition;
    information = DIA_Rigger_AssassinationSuccessNeutralDrop_Info;
    permanent = false;
    important = false;
    description = "Сбросим эту штуку в воду, да и всё.";
};

func void DIA_Rigger_AssassinationSuccessNeutralDrop_Info()
{
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_DROP_00_15"); //Сбросим эту штуку в воду, да и все.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_DROP_01_15"); //Может, шторм и правда прекратится. Хоть спокойно уйдем отсюда морем.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_DROP_02_05"); //Воля твоя.
    MIS_Final_EndBaronDeadDialogue(EGG_DROPPED);
};

instance DIA_Rigger_AssassinationSuccessNeutralLower (C_INFO)
{
    npc = NPC_Rigger;
    nr = 2;
    condition = MIS_Final_NeutralWinchChoice_Condition;
    information = DIA_Rigger_AssassinationSuccessNeutralLower_Info;
    permanent = false;
    important = false;
    description = "Спустим в воду, ровно как Барон хотел.";
};

func void DIA_Rigger_AssassinationSuccessNeutralLower_Info()
{
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_LOWER_00_15"); //Спустим в воду, ровно как Барон хотел.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_LOWER_01_15"); //Может, шторм и правда прекратится. Тогда его и к лодке сможем подцепить.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_NEUTRAL_LOWER_02_05"); //Воля твоя.
    MIS_Final_EndBaronDeadDialogue(EGG_LOWERED);
};

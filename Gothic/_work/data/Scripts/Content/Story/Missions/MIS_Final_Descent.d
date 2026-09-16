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

func void DIA_Rigger_Egg_Info()
{
	Final_GrottoTrialogueStarted = true;
    MIS_Final_InitBaronFight();

	TRIA_Invite(Baron);
	TRIA_Start();

	AI_Output(self, other, "DIA_RIGGER_EGG_00_05"); //Вот и конец цепи.
	AI_Output(other, self, "DIA_RIGGER_EGG_01_15"); //На яйцо похоже.
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_RIGGER_EGG_02_10"); //Это Яйцо морей. Артефакт, который мы должны вернуть.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_RIGGER_EGG_03_05"); //Вот так просто? «Артефакт»?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_RIGGER_EGG_04_10"); //А чего ты ожидал?
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_RIGGER_EGG_05_05"); //Не знаю. Но когда вещь прячут под кораблем на цепи, я ожидаю более длинной истории.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_00_05"); //Маги дали этой штуке имя, засекретили весь рейс и подвесили ее под кораблем.
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_01_05"); //Значит, это или оружие, или сокровище. А может, и то и другое.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_02_10"); //Это военная тайна.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_03_05"); //Так говорят, когда страшно назвать правду.
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_04_05"); //Для чего оно магам? Они хотят топить им вражеские корабли? Или внутри спрятано что-то еще?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_05_10"); //Ты рассуждаешь о вещах, которых не понимаешь.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_06_05"); //Так объясни.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_07_10"); //Я сказал вам то, что необходимо для дела. Не больше.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_GREED_08_05"); //Ну конечно. Чтобы мы взяли свои гроши и замолчали.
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
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_07_05"); //А если большая тварь подняла волну потому, что у нее украли яйцо?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_08_10"); //Никакой твари нет.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_FEAR_09_05"); //Удобная позиция. Особенно когда мы не знаем, что там внутри.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_00_05"); //Так а что это за артефакт?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_01_10"); //Это источник магической силы. Найден на дне моря.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_02_05"); //Это камень? Кристалл? Живое существо?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_03_10"); //Маг не смог определить его происхождение.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_04_05"); //Но решил назвать Яйцом морей.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_05_10"); //Название подходит его форме и месту находки.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_06_05"); //То есть о нем почти ничего не известно.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_REACTION_NEUTRAL_07_10"); //Известно достаточно, чтобы понимать, как его перевозить.
	};

	if (Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit) && RiggerMoral_IsGreedy())
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_GREED_00_05"); //Помнишь, я говорил про затонувший купеческий корабль?
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_GREED_01_05"); //Может, маги достали со дна не сундуки, а вот это.
		AI_Output(other, self, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_GREED_02_15"); //Огромное каменное яйцо?
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_GREED_03_05"); //А кто сказал, что оно каменное? Может, внутри жемчужина размером с человеческую голову.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_GREED_04_10"); //Внутри нет никаких сокровищ.
	}
	else if (Npc_KnowsInfo(hero, DIA_Rigger_FoliantQuoteHermit) && RiggerMoral_IsScared())
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_FEAR_00_05"); //Я же говорил: маги могли вытащить из моря детеныша какой-то твари.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_FEAR_01_05"); //В книге было про море и цепи. А теперь перед нами настоящее яйцо.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_FEAR_02_10"); //В книге были наблюдения мага, а не сказки о чудовищах.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_FEAR_03_05"); //И маг единственный пережил крушение. Как знал, от чего надо бежать!
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_FOLIANT_FEAR_04_10"); //Он спасся телепортацией, когда корабль уже был обречен.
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

func int MIS_Final_SecrecyWasDiscussed()
{
	return Npc_KnowsInfo(hero, DIA_Rigger_CommentSecrecyOrder)
		|| Npc_KnowsInfo(hero, DIA_Baron_CommentSecrecyOrder);
};

func int MIS_Final_WeatherWasDiscussed()
{
	return Npc_KnowsInfo(hero, DIA_Rigger_CommentWeatherReport)
		|| Npc_KnowsInfo(hero, DIA_Baron_CommentWeatherReport);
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

instance DIA_Baron_EggQuestionNature (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 8;
	condition	= DIA_Baron_EggQuestionNature_Condition;
	information	= DIA_Baron_EggQuestionNature_Info;
	permanent	= false;
	important	= false;
	description = "Так оно живое или неживое?";
};

func int DIA_Baron_EggQuestionNature_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionNature_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_NATURE_00_15"); //Так оно живое или неживое?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_NATURE_01_10"); //Маг не обнаружил привычных признаков жизни.
	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_NATURE_02_15"); //Это довольно уклончивый ответ.
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_NATURE_03_10"); //Другого у меня нет.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_GREED_00_05"); //Значит, его можно расколоть и посмотреть, что внутри.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_GREED_01_10"); //Никто ничего раскалывать не будет.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_GREED_02_05"); //А если оболочка - только футляр? Вдруг сам артефакт гораздо меньше?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_GREED_03_10"); //Твои догадки не дают тебе права портить королевскую собственность.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_GREED_04_05"); //Да я просто спросил! Вы ведь, выходит, сами не знаете, что охраняете.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_FEAR_00_05"); //Достоверных признаков? Значит, даже маг не был уверен!
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_FEAR_01_05"); //Может, оно спит. Или ему просто нужна вода, чтобы ожить.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_FEAR_02_10"); //Это не живое существо.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_FEAR_03_05"); //Это мы уже слышали! Хоть трижды повторяй - неубедительно.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_NEUTRAL_00_05"); //Может, это вообще не само яйцо, а оболочка.
		AI_Output(other, self, "DIA_RIGGER_EGG_QUESTION_NATURE_NEUTRAL_01_15"); //Или сосуд.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_NEUTRAL_02_10"); //Возможно. В столице это должны были выяснить маги.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_NEUTRAL_03_05"); //Значит, вскрывать его - не лучшая идея.
		AI_Output(other, self, "DIA_RIGGER_EGG_QUESTION_NATURE_NEUTRAL_04_15"); //Удивительно, как оно не разбилось при крушении.
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_NATURE_NEUTRAL_05_05"); //Должно быть, оно прочнее, чем кажется.
	};

	TRIA_Finish();
};

instance DIA_Baron_EggQuestionShape (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 7;
	condition	= DIA_Baron_EggQuestionShape_Condition;
	information	= DIA_Baron_EggQuestionShape_Info;
	permanent	= false;
	important	= false;
	description = "Почему именно яйцо? Из него что-то должно вылупиться?";
};

func int DIA_Baron_EggQuestionShape_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionShape_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_SHAPE_00_15"); //Почему именно яйцо? Из него что-то должно вылупиться?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_SHAPE_01_10"); //Это название. И не более.
	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_SHAPE_02_15"); //А форма?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_SHAPE_03_10"); //А что форма? В природе разные формы имеют право на существование.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_GREED_00_05"); //А может, имя придумали специально.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_GREED_01_10"); //Зачем?
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_GREED_02_05"); //Чтобы все думали о морских бестиях и прочих ужасах! А не о том, сколько стоит то, что спрятано внутри.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_GREED_03_10"); //У тебя золото уже вместо мозгов. Тебе положена солидная награда - куда тебе еще?
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_GREED_04_05"); //Солидная - это теперь как посмотреть.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_FEAR_00_05"); //Название просто так не дают.
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_FEAR_01_05"); //А если это действительно яйцо? А шторм поднял тот, у кого оно украдено?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_FEAR_02_10"); //Тогда эта тварь давно нашла бы корабль.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_FEAR_03_05"); //Так уже и нашла ведь. Потому он теперь и висит на скале.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_NEUTRAL_00_05"); //Может, такую форму ему придали специально.
		AI_Output(other, self, "DIA_RIGGER_EGG_QUESTION_SHAPE_NEUTRAL_01_15"); //Чтобы удобнее каталось по палубе?
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_NEUTRAL_02_05"); //Или чтобы давление воды распределялось равномерно.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_SHAPE_NEUTRAL_03_10"); //Маг считал форму естественной. И таковой она была изначально.
	};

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
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_01_10"); //Никто этого не проверял и не будет проверять.
	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_BREAK_02_15"); //Обнадеживает.
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_BREAK_03_10"); //Поэтому груз нельзя бить о камни или резко дергать цепь.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_GREED_00_05"); //А если самое ценное как раз внутри?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_GREED_01_10"); //Ты оглох? Я сказал: оболочку не трогать.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_GREED_02_05"); //Если бы маги знали, что там, то не пришлось бы так нервничать из-за простого вопроса.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_FEAR_00_05"); //Оно висело под кораблем во время крушения. Откуда мы знаем, что трещин уже нет?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_FEAR_01_10"); //Не знаем.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_FEAR_02_05"); //Тогда почему мы вообще стоим рядом с ним?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_FEAR_03_10"); //Потому что оставлять его здесь еще опаснее.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_FEAR_04_05"); //Это все не к добру. Ох, не к добру...
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_NEUTRAL_00_05"); //Цепь терлась о риф. Надо хотя бы осмотреть оболочку перед спуском.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_BREAK_NEUTRAL_01_10"); //Осмотрим снаружи. Прикасаться к ней без необходимости не будем.
		AI_Output(other, self, "DIA_RIGGER_EGG_QUESTION_BREAK_NEUTRAL_02_15"); //Разумная предосторожность.
	};

	TRIA_Finish();
};

instance DIA_Baron_EggQuestionPower (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 5;
	condition	= DIA_Baron_EggQuestionPower_Condition;
	information	= DIA_Baron_EggQuestionPower_Info;
	permanent	= false;
	important	= false;
	description = "Что вообще делает это Яйцо?";
};

func int DIA_Baron_EggQuestionPower_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionPower_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_POWER_00_15"); //Что вообще делает это Яйцо?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_POWER_01_10"); //Маги связывали его силу с морем и подземными толчками.
	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_POWER_02_15"); //Связывали?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_POWER_03_10"); //Рядом с ним менялись течения, уровень воды и погода.
	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_POWER_04_15"); //А управлять этим они научились?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_POWER_05_10"); //Я бы не стал раскрывать такие детали каждому встречному.
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_POWER_06_10"); //Для вас же будет спокойнее, если вы не будете этого знать.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_GREED_00_05"); //Значит, это оружие.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_GREED_01_10"); //Я этого не говорил.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_GREED_02_05"); //Штука, которая может поднять море и расколоть землю? Конечно. Просто дорогая игрушка для ученых.
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_GREED_03_05"); //Если маги умеют ей управлять, за такое стоило бы потребовать не мешок золота, а целый удел.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_GREED_04_10"); //Груз принадлежит королю, а не тебе. Твой "удел" - это награда за его возвращение в порт.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_GREED_05_05"); //Что-то только не видно здесь короля.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_FEAR_00_05"); //Подземные толчки?
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_FEAR_01_05"); //Риф поднялся из моря и пробил корабль, а вы все еще говорите так, будто это совпадение!
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_FEAR_02_10"); //Маг не указал на то, что крушение вызвало это Яйцо.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_FEAR_03_05"); //Потому что сбежал раньше, чем корабль развалился?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_FEAR_04_10"); //Потому что не успел закончить исследования.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_FEAR_05_05"); //А мы, значит, должны закончить их на себе.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_FEAR_06_10"); //То, что груз магический, еще не означает, что в море не бывает штормов по иным причинам.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_NEUTRAL_00_05"); //Оно может поднять шторм. А успокоить море может?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_NEUTRAL_01_10"); //Ни шторм, ни штиль оно само по себе не вызывало. Я же сказал - маги лишь связывали артефакт с этими событиями.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_NEUTRAL_02_05"); //Тогда это какая-то пустышка. Просто источник неприятностей.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_POWER_NEUTRAL_03_10"); //Поэтому им должны заниматься те, кто изучает магию.
	};

	TRIA_Finish();
};

instance DIA_Baron_EggCallbackSecrecy (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 4;
	condition	= DIA_Baron_EggCallbackSecrecy_Condition;
	information	= DIA_Baron_EggCallbackSecrecy_Info;
	permanent	= false;
	important	= false;
	description = "В приказе было велено скрыть назначение груза даже от команды.";
};

func int DIA_Baron_EggCallbackSecrecy_Condition()
{
	return MIS_Final_CanDiscussEgg()
		&& MIS_Final_SecrecyWasDiscussed();
};

func void DIA_Baron_EggCallbackSecrecy_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_CALLBACK_SECRECY_00_15"); //В приказе было велено скрыть назначение груза даже от команды.
	AI_Output(self, other, "DIA_BARON_EGG_CALLBACK_SECRECY_01_10"); //Я уже объяснял. В военное время секретность защищает корабль от пиратов и лазутчиков.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_GREED_00_05"); //От пиратов? Или от тех, кто мог потребовать свою долю?
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_GREED_01_05"); //Матросы рисковали жизнью, даже не зная, что везут вещь, за которую король раздаст кому-то важные титулы.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_GREED_02_10"); //Команде заплатили за рейс и за молчание.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_GREED_03_05"); //А настоящую цену знал только ты и маг. Очень удобная тайна.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_FEAR_00_05"); //Команде не сказали, что за бортом висит штука, способная поднять шторм.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_FEAR_01_05"); //Они даже не знали, от чего им спасаться!
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_FEAR_02_10"); //Они должны были выполнять приказы капитана.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_FEAR_03_05"); //Среди них были люди, которых я знал...
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_FEAR_04_10"); //И люди, которых знал я. Да, это трагедия.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_FEAR_05_10"); //Но если мы не предпримем действий - жди еще большей беды.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_NEUTRAL_00_05"); //Корабля больше нет. Команды тоже. От кого теперь защищать эту тайну?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_NEUTRAL_01_10"); //От любого, кто решит воспользоваться артефактом.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SECRECY_NEUTRAL_02_05"); //Тогда нам лучше поторапливаться. Не хочу я новых актеров на этой сцене.
	};

	TRIA_Finish();
};

instance DIA_Rigger_EggCallbackSailorLetter (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 4;
	condition	= DIA_Rigger_EggCallbackSailorLetter_Condition;
	information	= DIA_Rigger_EggCallbackSailorLetter_Info;
	permanent	= false;
	important	= false;
	description = "Матрос из письма тоже не знал, что они везут. Ему просто доплатили за молчание.";
};

func int DIA_Rigger_EggCallbackSailorLetter_Condition()
{
	return MIS_Final_CanDiscussEgg()
		&& Npc_KnowsInfo(hero, DIA_Rigger_CommentSailorLetter);
};

func void DIA_Rigger_EggCallbackSailorLetter_Info()
{
	TRIA_Invite(Baron);
	TRIA_Start();

	AI_Output(other, self, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_00_15"); //Матрос из письма тоже не знал, что они везут. Ему просто доплатили за молчание.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_GREED_00_05"); //Лишняя доля за груз, который может менять море.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_GREED_01_05"); //Им бросили объедки, чтобы они не спрашивали, кому достанется настоящее богатство.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_GREED_02_10"); //Они согласились на условия.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_GREED_03_05"); //Потому что вы им не назвали настоящую цену риска.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_FEAR_00_05"); //Он думал, что вернется домой и починит крышу.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_FEAR_01_05"); //А под кораблем все это время висело нечто, о чем ему ничего не сказали.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_FEAR_02_10"); //Мы не знаем, что вызвало шторм.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_FEAR_03_05"); //Мертвецу от этого уже не легче.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_NEUTRAL_00_05"); //Понимаю, матросов не посвящают в военные тайны.
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_NEUTRAL_01_05"); //Но капитан и боцман должны были понимать, что случится, если груз станет нестабилен.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_NEUTRAL_02_10"); //Они получили указания от мага.
		AI_Output(other, self, "DIA_RIGGER_EGG_CALLBACK_SAILOR_LETTER_NEUTRAL_03_15"); //Видимо, недостаточно подробные.
	};

	TRIA_Finish();
};

instance DIA_Baron_EggQuestionTransport (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 3;
	condition	= DIA_Baron_EggQuestionTransport_Condition;
	information	= DIA_Baron_EggQuestionTransport_Info;
	permanent	= false;
	important	= false;
	description = "Почему его нельзя было положить в трюм?";
};

func int DIA_Baron_EggQuestionTransport_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggQuestionTransport_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_TRANSPORT_00_15"); //Почему его нельзя было положить в трюм?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_TRANSPORT_01_10"); //Только под водой артефакт остается стабильным.
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_TRANSPORT_02_10"); //Его закрепили на цепи и должны были держать за бортом весь путь.
	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_TRANSPORT_03_15"); //А в порту?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_TRANSPORT_04_10"); //Перегрузили бы, не вынимая из воды. Маг подготовил для этого отдельную оснастку.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_GREED_00_05"); //Или маг просто не хотел, чтобы команда рассмотрела груз как следует.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_GREED_01_10"); //Команда знала, что он находится за бортом.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_GREED_02_05"); //Но не знала, что это и сколько стоит.
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_GREED_03_05"); //Очень удобно держать сокровище там, куда никто не полезет без приказа.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_FEAR_00_05"); //Значит, над водой с ним что-то происходит.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_FEAR_01_10"); //Его сила становится нестабильной.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_FEAR_02_05"); //А сейчас оно висит над водой неизвестно сколько времени.
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_FEAR_03_05"); //Может, оно уже проснулось. Или копит силу.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_FEAR_04_10"); //Поэтому мы и должны скорее опустить его обратно.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_NEUTRAL_00_05"); //Цепь тянула корму и била по корпусу. Капитану это явно не нравилось.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_NEUTRAL_01_10"); //Маг настаивал, что поднимать груз опасно.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_NEUTRAL_02_05"); //Выходит, безопасного способа перевозки у них и не было. Был только менее опасный.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_TRANSPORT_NEUTRAL_03_10"); //Возможно.
	};

	TRIA_Finish();
};

instance DIA_Baron_EggQuestionStormKnown (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_EggQuestionStormKnown_Condition;
	information	= DIA_Baron_EggQuestionStormKnown_Info;
	permanent	= false;
	important	= false;
	description = "Штурман заметил, как вода отступила от берега еще до крушения.";
};

func int DIA_Baron_EggQuestionStormKnown_Condition()
{
	return MIS_Final_CanDiscussEgg()
		&& MIS_Final_WeatherWasDiscussed();
};

func void DIA_Baron_EggQuestionStormKnown_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_STORM_KNOWN_00_15"); //Штурман заметил, как вода отступила от берега еще до крушения.
	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_STORM_KNOWN_01_15"); //Это яйцо вызвало шторм?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_KNOWN_02_10"); //Мы уже никогда не узнаем. Может быть. А может и совпадение.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_GREED_00_05"); //А может, магу был нужен этот шторм.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_GREED_01_10"); //Что?
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_GREED_02_05"); //Поднял бурю, ушел телепортом, а теперь отправил вас забрать свою вещь.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_GREED_03_10"); //Ты совсем спятил.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_GREED_04_05"); //Он единственный выжил и единственный рассказал вам, как все было.
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_GREED_05_05"); //Удобнее свидетеля не придумать.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_FEAR_00_05"); //Вода отступила. Потом пришла волна, которая подняла корабль выше мачт.
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_FEAR_01_05"); //Какое еще доказательство вам нужно?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_FEAR_02_10"); //Такое, которое отличает магию от обычного шторма.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_FEAR_03_05"); //Обычного? Я видал шторма. Обычно корабли на скалы так не забрасывает!
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_KNOWN_NEUTRAL_00_05"); //Штурман описал признаки большой волны. Такое бывает и без магии.
	};

	TRIA_Finish();
};

instance DIA_Baron_EggQuestionStormUnknown (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 2;
	condition	= DIA_Baron_EggQuestionStormUnknown_Condition;
	information	= DIA_Baron_EggQuestionStormUnknown_Info;
	permanent	= false;
	important	= false;
	description = "Это Яйцо вызвало шторм?";
};

func int DIA_Baron_EggQuestionStormUnknown_Condition()
{
	return MIS_Final_CanDiscussEgg()
		&& !MIS_Final_WeatherWasDiscussed();
};

func void DIA_Baron_EggQuestionStormUnknown_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_STORM_UNKNOWN_00_15"); //Это Яйцо вызвало шторм?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_UNKNOWN_01_10"); //Маг считает, что могло вызвать.
	AI_Output(other, self, "DIA_BARON_EGG_QUESTION_STORM_UNKNOWN_02_15"); //А сам он уверен?
	AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_UNKNOWN_03_10"); //Нет. Крушение не оставило ему времени проверить теорию.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_UNKNOWN_GREED_00_05"); //Значит, вся история держится на словах единственного выжившего.
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_UNKNOWN_GREED_01_05"); //Может, Яйцо вообще ни при чем, а маг просто прикрывает собственную ошибку.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_UNKNOWN_GREED_02_10"); //И ради этого он едва не погиб?
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_UNKNOWN_GREED_03_05"); //Ради репутации люди и не на такое идут.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_UNKNOWN_FEAR_00_05"); //Не успел проверить?
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_UNKNOWN_FEAR_01_05"); //И теперь мы должны проверить вместо него?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_QUESTION_STORM_UNKNOWN_FEAR_02_10"); //Мы должны вернуть его в воду.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_UNKNOWN_NEUTRAL_00_05"); //Если опустим цепь и море успокоится, это будет доказательством?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_UNKNOWN_NEUTRAL_01_10"); //Это будет доводом.
		AI_Output(other, self, "DIA_BARON_EGG_QUESTION_STORM_UNKNOWN_NEUTRAL_02_15"); //А если не успокоится?
		AI_Output(self, other, "DIA_BARON_EGG_QUESTION_STORM_UNKNOWN_NEUTRAL_03_10"); //К чему эти вопросы? Действовать надо - а там посмотрим.
	};

	TRIA_Finish();
};

instance DIA_Baron_EggLetsUseWinch (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 100;
	condition	= DIA_Baron_EggLetsUseWinch_Condition;
	information	= DIA_Baron_EggLetsUseWinch_Info;
	permanent	= false;
	important	= false;
	description = "(КОНЕЦ) Хорошо. Что именно мы должны сделать?";
};

func int DIA_Baron_EggLetsUseWinch_Condition()
{
	return MIS_Final_CanDiscussEgg();
};

func void DIA_Baron_EggLetsUseWinch_Info()
{
	TRIA_Invite(Rigger);
	TRIA_Start();

	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_00_15"); //Хорошо. Что именно мы должны сделать?
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_01_10"); //Яйцо нужно медленно опустить в воду с помощью корабельной лебедки.
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_02_10"); //Без рывков. Оно должно целиком уйти под воду, но не удариться о дно или скалы.
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_03_15"); //После этого море успокоится?
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_04_10"); //Должно.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_05_05"); //А если не успокоится?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_06_10"); //Тогда будем решать по обстоятельствам.
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_07_15"); //Допустим, успокоилось. Что дальше?
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_08_10"); //Подведем лодку к гроту. Обвяжем его веревками и только после этого снимем с цепи.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_09_05"); //Если снять его с цепи, как удержим под водой?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_10_10"); //Закрепим веревки по обоим бортам. Артефакт пойдет за лодкой, не поднимаясь на поверхность.
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_11_15"); //Значит, мне обратно наверх.
	AI_Output(self, other, "DIA_BARON_EGG_LETS_USE_WINCH_12_10"); //Да. Ты же совладаешь с лебедкой?
	AI_Output(other, self, "DIA_BARON_EGG_LETS_USE_WINCH_13_15"); //Конечно.

	AI_Output(other, self, "DIA_BARON_EGG_YOU_TWO_00_15"); //А вы двое?
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_YOU_TWO_01_10"); //Мы останемся здесь и проследим за цепью.
	AI_Output(self, other, "DIA_BARON_EGG_YOU_TWO_02_10"); //Если она зацепится за камни, остановим тебя криком.
	TRIA_Next(Rigger);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_YOU_TWO_03_05"); //А если цепь начнет рваться?
	AI_Output(other, self, "DIA_BARON_EGG_YOU_TWO_04_15"); //Тогда кричите громче.
	TRIA_Next(Baron);
	TRIA_Wait();
	AI_Output(self, other, "DIA_BARON_EGG_YOU_TWO_05_10"); //Боцман, возвращайся к лебедке. Время идет.

	if RiggerMoral_IsGreedy()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_00_05"); //Постойте. Мы так и не решили, сколько теперь стоит наша работа.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_01_10"); //Решим после того, как груз окажется у лодки.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_02_05"); //Нет. После этого у вас будет артефакт, а у нас - снова одни обещания.
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_03_05"); //Сначала договоримся о долях. Потом Боцман полезет к лебедке.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_04_10"); //Никаких долей не будет.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_GREED_05_05"); //Тогда нам действительно есть что обсудить.
	}
	else if RiggerMoral_IsScared()
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_00_05"); //Я все еще не понимаю, зачем его вообще забирать.
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_01_05"); //Если оно успокаивается под водой, надо сбросить цепь на дно и забыть это все как страшный сон.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_02_10"); //Мы не уничтожим королевский артефакт из-за твоих страхов.
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_03_05"); //А если море успокоится только тогда, когда мы уйдем и перестанем его трогать?
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_FEAR_04_10"); //Успокойся. Сейчас мы разберемся с лебедкой и дело останется за малым.
	}
	else
	{
		TRIA_Next(Rigger);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_NEUTRAL_00_05"); //Ладно. Я прослежу, чтобы цепь не зацепилась за выступы.
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_NEUTRAL_01_05"); //Только опускай медленно.
		AI_Output(other, self, "DIA_RIGGER_EGG_FINISH_NEUTRAL_02_15"); //Постараюсь вас не раздавить.
		TRIA_Next(Baron);
		TRIA_Wait();
		AI_Output(self, other, "DIA_RIGGER_EGG_FINISH_NEUTRAL_03_10"); //Закончили. За дело.
	};

	Final_GrottoTrialogueFinished = true;
	TRIA_Finish();
	AI_StopProcessInfos(self);
    AI_WaitTillEnd(hero, self);
    AI_Function(hero, RiggerMoral_FinalizeConfrontation);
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
    // TODO: Neutral Rigger can decline the password in a future dialogue.
    return RiggerAssassinationPlayerAgreed
        && Npc_KnowsInfo(hero, DIA_Baron_EggLetsUseWinch)
        && !RiggerMoral_IsNeutral()
        && !Npc_IsDead(Baron)
        && !Final_CutsceneStarted;
};

func void DIA_Rigger_AssassinationSayPassword_Info()
{
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SAY_PASSWORD_00_15"); //Чайки орут.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SAY_PASSWORD_01_05"); //Орут, да.
    AI_StopProcessInfos(self);
    AI_WaitTillEnd(hero, self);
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
    return Final_BaronFightResolved
        && Npc_IsDead(Baron)
        && !Npc_IsDead(self)
        && !Final_CutsceneStarted;
};

func void DIA_Rigger_AssassinationBaronDead_Info()
{
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_00_05"); //Вот и все.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_01_15"); //И что теперь?
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_BARON_DEAD_02_05"); //Сбросим тело в воду. Пусть кормит рыб.
    if RiggerMoral_IsGreedy()
    {
        Final_EggDecision = EGG_LOWERED;
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_00_05"); //А эту хрень зацепим за лодку, как Барон хотел.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_01_05"); //Только осторожно!
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_02_15"); //И куда ее?
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_03_05"); //Честно? Я пока сам не придумал.
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_04_15"); //Человека готов убить, а что с ней делать - не знаешь.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_GREED_05_05"); //Да покупатель найдется, ты не беспокойся!
    }
    else if RiggerMoral_IsScared()
    {
        Final_EggDecision = EGG_DROPPED;
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_00_05"); //А эту хрень сбросим на дно!
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_01_05"); //Ничего хорошего она не принесет.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_FEAR_02_05"); //Ее из моря вытащили - там ей и место. Что бы это ни было.
    }
    else if Final_EggDecision == EGG_STILL_HANGING
    {
        Final_EggDecision = EGG_LOWERED;
    };
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_00_15"); //Натворили мы дел.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_01_05"); //Барона не найдут. Свидетелей нет. О миссии никто не знает.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_02_15"); //Так меня за прошлые дела в порту снова схватят.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_03_05"); //Ну, значит, в тот порт не пойдем.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_04_05"); //Да и ты натворил-то пустяк такой!
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_05_05"); //Думаешь, будут теперь по всему королевству искать? Да кому ты нужен!
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_SUCCESS_CRIME_06_05"); //Не отправят тебя в долину рудников, не боись!
    AI_StopProcessInfos(self);
    AI_WaitTillEnd(hero, self);
    AI_Function(hero, MIS_Final_StartCutscene);
};

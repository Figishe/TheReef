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
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_00_05"); //Ты многое пропустил, пока был под стражей.
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_01_05"); //Я расскажу тебе, что было в порту на неделе. Корабль Барона куда-то снаряжали.
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_02_05"); //Матросы, которых на него взяли, как-то неохотно рассказывали о рейсе. Да что уж там! Как будто им языки повырывали всем.
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_03_05"); //А одного в кабаке напоили - так он сказал, что им за трехдневный рейс заплатили как за две недели!
	AI_Output(hero, self, "DIA_RIGGER_TRIPLE_SALARY_04_15"); //Интересно. Что же они такое перевозили?
	AI_RiggerMoral_AddGreed(self, 20); // additional talks in chapter 1
	AI_Output(self, hero, "DIA_RIGGER_TRIPLE_SALARY_05_05"); //А знаешь, что еще интересно? Три дня с отплытия уже прошло. Корабль не вернулся. И я вот думаю - а не тот ли мы корабль ищем?
	AI_LogToDiary(TOPIC_GLOBAL, "Канат говорит, что матросам Барона за три дня плавания заплатили как за две недели. Судно до сих пор не вернулось. Может, его мы и ищем? И что же они перевозили?");
};


instance DIA_Rigger_HiringConcerns (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 4;
	condition	= DIA_Rigger_HiringConcerns_Condition;
	information	= DIA_Rigger_HiringConcerns_Info;
	permanent	= 0;
	important 	= 0;
    description = "Тебя не смущает, что Барон взял именно нас?";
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
	AI_Output(hero, self, "DIA_RIGGER_RIGGER_NO_CONCERNS_00_15"); //Тебя не смущает, что Барон взял именно нас?
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_NO_CONCERNS_01_05"); //Ты о том, готов ли я был пойти на дело, несмотря на то, что он неохотно раскрывает детали?
	AI_RiggerMoral_AddGreed(self, 10); // additional talks in chapter 1
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_NO_CONCERNS_02_05"); //Знаешь, я тебе так скажу. За деньги - да.
};


instance DIA_Rigger_RiggerPayment (C_INFO)
{
	npc			= NPC_Rigger;
	nr			= 4;
	condition	= DIA_Rigger_RiggerPayment_Condition;
	information	= DIA_Rigger_RiggerPayment_Info;
	permanent	= 0;
	important 	= 0;
    description = "Как ты ввязался в эту авантюру?";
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
	AI_Output(hero, self, "DIA_RIGGER_RIGGER_PAYMENT_00_15"); //Как ты ввязался в эту авантюру?
	AI_RiggerMoral_AddGreed(self, 10); // additional talks in chapter 1
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_PAYMENT_01_05"); //Все просто. Барон обещал мне кучу золота.
	AI_Output(self, hero, "DIA_RIGGER_RIGGER_PAYMENT_02_05"); //А всего-то надо веревки прокинуть да путь проложить.
	AI_LogToDiary(TOPIC_GLOBAL, "Канат ввязался в дело Барона ради денег. Похоже, тот пообещал ему золотые горы.");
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
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_00_05"); //Слушай, приятель, мне все меньше нравится, как Барон ведет это дело.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_01_05"); //Он знает больше, чем говорит. А мы лезем первыми, пока он там сзади со своим арбалетом наготове.
	
	AI_RiggerMoral_AddGreed(Rigger, 10); // chapter 1 end - fool proposal

	AI_Output(self, other, "DIA_RIGGER_SCARED_OF_BARON_00_05"); //Знаешь, что меня беспокоит?
	AI_Output(self, other, "DIA_RIGGER_SCARED_OF_BARON_01_05"); //Если это такая важная миссия - почему мы? Почему Барон не взял своих людей?
	AI_Output(self, other, "DIA_RIGGER_SCARED_OF_BARON_02_05"); //Он не доверяет им?
	AI_Output(self, other, "DIA_RIGGER_SCARED_OF_BARON_03_05"); //Все это не просто так.

	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_02_05"); //Мы и вдвоем доберемся до корабля и заберем все! Зачем он нам?
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_03_15"); //Если ты не понял, он обещал мне свободу. Я не хотел бы остаток жизни провести в шахте, если план сорвется.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_04_05"); //Свободу? Так ты уже не под стражей! Бери свою долю да и все!
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_05_05"); //Зачем тебе пустые обещания? Думаешь, ему есть до тебя дело? Думаешь, тебя не отправят на рудники, когда ты перестанешь быть нужен?

	Info_ClearChoices(DIA_Rigger_FoolBaron);
	Info_AddChoice(DIA_Rigger_FoolBaron, "(СОГЛАСИЕ) Может, ты и прав.", DIA_Rigger_FoolBaronAgree);
	Info_AddChoice(DIA_Rigger_FoolBaron, "(НЕЙТРАЛИТЕТ) Я предпочту синицу в руках.", DIA_Rigger_FoolBaronDecline);
};

func void DIA_Rigger_FoolBaronAgree()
{
	Info_ClearChoices(DIA_Rigger_FoolBaron);
	RiggerFoolBaronPlayerAgreed = TRUE;
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_AGREE_00_15"); //Пожалуй, ты прав.
	AI_RiggerMoral_AddGreed(Rigger, 25); // chapter 1 end - fool agreement with hero
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_AGREE_01_05"); //Я рад, что мы понимаем друг друга.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_AGREE_02_05"); //Не будем делать резких движений. Кто знает? Может, никакого корабля и вовсе нет?
	AI_LogToDiary(TOPIC_GLOBAL, "Канат недоволен тем, что Барон, как лидер, недоговаривает нам все детали миссии. Он считает, что мы и вдвоем, без Барона, можем теперь претендовать на груз. Я дал понять, что готов об этом подумать. Сперва надо еще найти этот корабль.");
	AI_StopProcessInfos(Rigger);
};

func void DIA_Rigger_FoolBaronDecline()
{
	Info_ClearChoices(DIA_Rigger_FoolBaron);
	AI_Output(hero, Rigger, "DIA_RIGGER_FOOL_BARON_DECLINE_00_15"); //Я предпочту синицу в руках.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_DECLINE_01_05"); //Ладно, я понял твою позицию. Но ты поразмысли над моими словами.
	AI_Output(Rigger, hero, "DIA_RIGGER_FOOL_BARON_DECLINE_02_05"); //Ведь твоя синица - это лишь слово барона.
	RiggerFoolBaronPlayerAgreed = FALSE;
	AI_LogToDiary(TOPIC_GLOBAL, "Канат недоволен тем, что Барон, как лидер, недоговаривает нам все детали миссии. Он считает, что мы и вдвоем, без Барона, можем теперь претендовать на груз. Я пока не готов импульсивно соглашаться на такие интриги. Без слова Барона меня все еще могут отправить на рудники - тогда как он лично обещал мне свободу.");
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
	description = "Смотри, какой перстень нашел!";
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
		Info_AddChoice(DIA_Rigger_GreedRingEquipped, "Снял с мертвеца.", DIA_Rigger_GreedRingCorpse_Info);
		Info_AddChoice(DIA_Rigger_GreedRingEquipped, "Тут, недалеко, среди обломков.", DIA_Rigger_GreedRingDebris_Info);
	}
	else
	{
		Info_ClearChoices(DIA_Rigger_GreedRingFound);
		Info_AddChoice(DIA_Rigger_GreedRingFound, "Снял с мертвеца.", DIA_Rigger_GreedRingCorpse_Info);
		Info_AddChoice(DIA_Rigger_GreedRingFound, "Тут, недалеко, среди обломков.", DIA_Rigger_GreedRingDebris_Info);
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
	AI_Output(hero, self, "DIA_RIGGER_GREED_RING_FOUND_02_15"); //Тут, недалеко, среди обломков.
	AI_RiggerMoral_AddGreed(self, 10); // MIS_Ascent loot
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_FOUND_03_05"); //Повезло. А я тут с веревками вожусь.
	DIA_Rigger_GreedRingAnswer_Finish();
};

func void DIA_Rigger_GreedRingCorpse_Info()
{
	Info_ClearChoices(DIA_Rigger_GreedRingFound);
	Info_ClearChoices(DIA_Rigger_GreedRingEquipped);
	RiggerGreedRingTakenFromCorpse = true;
	AI_Output(hero, self, "DIA_RIGGER_GREED_RING_CORPSE_00_15"); //Снял с мертвеца.
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_CORPSE_01_05"); //Фу.
	AI_Output(hero, self, "DIA_RIGGER_GREED_RING_CORPSE_02_15"); //А что, ему-то больше не носить.
	AI_RiggerMoral_AddFear(self, 10); // chapter 2: loot - fear bite
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_CORPSE_03_05"); //Не хочу думать, что мы тут пир на костях устраиваем.
	DIA_Rigger_GreedRingAnswer_Finish();
};

func void DIA_Rigger_GreedRingFound_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_GREED_RING_FOUND_00_15"); //Смотри, какой перстень нашел!
	AI_RiggerMoral_AddGreed(self, 10); // MIS_Ascent loot
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_FOUND_01_05"); //Дорогая штуковина. Это где?
	DIA_Rigger_GreedRingAnswer_Info();
};

func void DIA_Rigger_GreedRingEquipped_Info()
{
	AI_Output(self, other, "DIA_RIGGER_GREED_RING_EQUIPPED_00_05"); //Постой-ка! Где это ты такой перстень нашел?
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
	description = "Смотри, какое ожерелье нашел!";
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
	AI_Output(self, other, "DIA_RIGGER_GREED_NECKLACE_FOUND_01_05"); //Настоящий жемчуг. Такое дорого стоит.
	RiggerGreedLootFoundByHero += 1;
	AI_StopProcessInfos(self);
};

func void DIA_Rigger_GreedNecklaceFound_Info()
{
	AI_Output(hero, self, "DIA_RIGGER_GREED_NECKLACE_FOUND_00_15"); //Смотри, какое ожерелье нашел!
	DIA_Rigger_GreedNecklace_Ending_Info();
};

func void DIA_Rigger_GreedNecklaceEquipped_Info()
{
	AI_Output(self, other, "DIA_RIGGER_GREED_NECKLACE_EQUIPPED_00_05"); //Где ты нашел это ожерелье?
	AI_Output(hero, self, "DIA_RIGGER_GREED_NECKLACE_EQUIPPED_01_15"); //Среди обломков грузов.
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
	AI_Output(self, other, "DIA_RIGGER_GREED_ASK_TO_SHARE_00_05"); //Слушай, ты уже прибрал к карману одну вещичку.
	AI_Output(self, other, "DIA_RIGGER_GREED_ASK_TO_SHARE_01_05"); //А у меня вот нет времени тоже поискать что-то ценное вокруг. Я занят подъемом.
	AI_Output(self, other, "DIA_RIGGER_GREED_ASK_TO_SHARE_02_05"); //Может, поделим пополам?
	AI_RiggerMoral_AddGreed(self, 5); // MIS_Ascent loot

	Info_ClearChoices   (DIA_Rigger_GreedAskToShare);
	if Npc_HasItems(other, Signet_Ring) {
		Info_AddChoice(DIA_Rigger_GreedAskToShare, "Почему бы и нет? Держи. (отдать перстень)", DIA_Rigger_GreedShareLootRing);
	};
	if Npc_HasItems(other, Necklace) {
		Info_AddChoice(DIA_Rigger_GreedAskToShare, "Почему бы и нет? Держи. (отдать ожерелье)", DIA_Rigger_GreedShareLootNecklace);
	};
	
	Info_AddChoice(DIA_Rigger_GreedAskToShare,	"Кто нашел - того и добыча.", 	DIA_Rigger_GreedKeepLoot);
};

func void DIA_Rigger_GreedShareLoot()
{
	AI_Output(other, self, "DIA_RIGGER_GREED_SHARE_LOOT_00_15"); //Почему бы и нет? Держи.
	AI_RiggerMoral_AddGreed(self, 20); // MIS_Ascent loot: share
	AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_01_05"); //Спасибо, дружище!
	AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_02_05"); //Знаешь, если бы не Барон за спиной - мы бы и не такого урвали!
	AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_03_05"); //Но ничего, и его бдительность не вечна.
	AI_LogToDiary(TOPIC_GLOBAL, "В обломках под кораблем уже нашлась пара ценных вещичек. Я поделился с Канатом частью добычи. Раз уж он пока занят веревкам - так будет честно. Уверен, что как только мы доберемся до корабля - наберем там еще больше.");
	AI_StopProcessInfos(self);
};

func void DIA_Rigger_GreedKeepLoot()
{
	AI_Output(other, self, "DIA_RIGGER_GREED_KEEP_LOOT_00_15"); //Кто нашел - того и добыча.
	AI_Output(self, other, "DIA_RIGGER_GREED_KEEP_LOOT_01_05"); //Да если бы на меня не смотрел Барон - я бы и не такого урвал!
	AI_Output(self, other, "DIA_RIGGER_GREED_KEEP_LOOT_02_05"); //Но пока что обстоятельства не в мою пользу.
	AI_RiggerMoral_AddGreed(self, 10); // MIS_Ascent loot: do not share
	AI_Output(self, other, "DIA_RIGGER_GREED_KEEP_LOOT_03_05"); //Но ничего, я еще получу свою долю!
	AI_LogToDiary(TOPIC_GLOBAL, "В обломках под кораблем уже нашлась пара ценных вещичек. Похоже, у нас с Канатом гонка - кто приберет к рукам больше. Пока что он занят веревками, но я уверен, что как только он доберется до корабля - его будет не остановить.");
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
		AI_Output(other, self, "DIA_RIGGER_GREED_SHARE_LOOT_00_15"); //Почему бы и нет? Держи.
		AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_DECLINE_SIGNET_00_05"); //Перстень с мертвеца ты лучше себе оставь.
		AI_Output(self, other, "DIA_RIGGER_GREED_SHARE_LOOT_DECLINE_SIGNET_01_05"); //Ожерельем поделишься?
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
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_00_10"); //Это ожерелье - ты нашел его среди грузов?
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_01_10"); //Смотрю, ты не стесняешься щеголять в награбленном?
	AI_Output(hero, self, "DIA_BARON_GREED_NECKLACE_STOLEN_02_15"); //Это лучше, чем просто оставить его валяться там.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_03_10"); //Дело тут не в ожерельи, а в отношении к произошедшему.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_04_10"); //Мне не важно, прикарманишь ты его или нет.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_STOLEN_05_10"); //Но хотя бы не выставляй этот факт напоказ.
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
	description = "Я нашел это ожерелье среди грузов.";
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
	AI_Output(hero, self, "DIA_BARON_GREED_NECKLACE_RETURN_00_15"); //Я нашел это ожерелье среди грузов.
	if DIA_Baron_TryAbortIfHeadache() { return; };

	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_RETURN_01_10"); //И подумал, что именно его я ищу? Нет, не все так просто.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_RETURN_02_10"); //Я бы не стал рисковать жизнью ради какой-то побрякушки.
	AI_Output(self, other, "DIA_BARON_GREED_NECKLACE_RETURN_03_10"); //Можешь оставить его себе. Продать. Мне все равно.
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
	AI_Output(self, other, "DIA_BARON_GREED_RING_STORY_00_10"); //Я знал его. А теперь он мертв - погиб в этом крушении. Хороший был человек.
	AI_Output(self, other, "DIA_BARON_GREED_RING_STORY_01_10"); //Давай перстень сюда. Я передам его вдове.
	AI_Output(self, other, "DIA_BARON_GREED_RING_STORY_02_10"); //Это реликвия их фамилии, а не какая-то безделушка на продажу.
	B_GiveInvItems(other, self, Signet_Ring, 1);
};

func void DIA_Baron_GreedRingStolen_Info()
{
	AI_Output(self, other, "DIA_BARON_GREED_RING_STOLEN_00_10"); //Постой-ка, этот перстень. Ты нашел его среди обломков?
	AI_Output(hero, self, "DIA_BARON_GREED_RING_STOLEN_01_15"); //Да, он был там.
	AI_Output(self, other, "DIA_BARON_GREED_RING_STOLEN_02_10"); //Ты же понимаешь, что это перстень знатного купца?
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
	description = "Я нашел этот перстень среди обломков.";
};

func int DIA_Baron_GreedRingReturn_Condition()
{
	if (MIS_Headache_status == MIS_ACTIVE) { return false; };
	if DIA_Baron_GreedRingReturn_Answered  { return false; };
	return Npc_HasItems(other, Signet_Ring);
};

func void DIA_Baron_GreedRingReturn_Info()
{
	AI_Output(hero, self, "DIA_BARON_GREED_RING_RETURN_00_15"); //Я нашел этот перстень среди обломков.
	if DIA_Baron_TryAbortIfHeadache() { return; };

	AI_Output(self, other, "DIA_BARON_GREED_RING_RETURN_01_10"); //Ну-ка, покажи.
	AI_Output(self, other, "DIA_BARON_GREED_RING_RETURN_02_10"); //Знакомая печать. Это перстень одного знатного купца.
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
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_00_15"); //Я поддержу тебя.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_01_05"); //Другого я и не ожидал.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_02_05"); //Давай так - нам нужен пароль. Фраза, после которой мы готовы схватить оружие.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_03_05"); //Предлагаю такую: "Чайки орут!"
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_04_05"); //Он не поймет, а у нас будет преимущество.
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_AGREE_05_15"); //Чайки орут. Я запомню.
    AI_LogToDiary(TOPIC_GLOBAL, "Я согласился поддержать Каната в случае конфликта с Бароном. Если решусь взяться за оружие, скажу пароль: 'Чайки орут'.");
    AI_StopProcessInfos(self);
};

func void DIA_Rigger_AssassinationDecline()
{
    DIA_Rigger_AssassinationClearChoices();
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_00_15"); //Ты перегибаешь палку.
    if RiggerMoral_IsScared()
    {
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_FEAR_00_15"); //Нет никакой ловушки. Есть корабль, до которого он бы без нас не добрался.
		AI_RiggerMoral_AddFear(hero, -15); // calm down before chapter 3
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_FEAR_01_15"); //Мы ему нужны.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_FEAR_02_05"); //Да? А будем ли нужны после того, как доберемся до груза?
    }
    else
    {
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_00_15"); //Не думаю, что стоит идти в открытый конфликт ради наживы.
		AI_RiggerMoral_AddGreed(hero, -15); // calm down before chapter 3
        AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_01_15"); //Мне обещана свобода. Лично меня это устраивает.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_02_05"); //Все эти обещания держатся на честном слове Барона.
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_03_05"); //Думаешь, он самый благородный человек в округе?
        AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_GREED_04_05"); //Мы можем рассчитывать только на то, что возьмем сами. Здесь и сейчас.
    };
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_DECLINE_THINK_00_05"); //Ты подумай. Только дай знать. Хочу понимать, что я могу рассчитывать на тебя.
    AI_LogToDiary(TOPIC_GLOBAL, "Канат хочет пойти против Барона. Я попытался переубедить его, но, похоже, он настроен категорично. Теперь ждет от меня, что я все-таки соглашусь с ним.");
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
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_FEAR_00_05"); //Послушай, я серьезно обеспокоен.
	AI_RiggerMoral_AddFear(self, 5); // mark moral close to chapter 3
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_FEAR_01_05"); //Чем больше думаю над всем этим - тем больше кажется, что Барон ведет нас в ловушку.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_FEAR_02_05"); //Я бы не хотел доходить до крайностей. Но, видимо, либо мы его остановим, либо все погибнем.
	AI_LogToDiary(TOPIC_GLOBAL, "Канат боится, что Барон заведет нас в ловушку с этой миссией. И теперь считает, что мы должны остановить Барона. Похоже, он неслабо перепугался от увиденного.");
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_ASK_00_05"); //Поэтому я спрошу прямо. В решающий момент ты поддержишь меня?
    Info_ClearChoices(DIA_Rigger_AssassinationProposalFear);
    Info_AddChoice(DIA_Rigger_AssassinationProposalFear, "Я поддержу тебя.", DIA_Rigger_AssassinationAgree);
    Info_AddChoice(DIA_Rigger_AssassinationProposalFear, "Ты перегибаешь палку.", DIA_Rigger_AssassinationDecline);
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
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_00_05"); //Послушай, я тут взвесил все "за" и "против".
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_01_05"); //Те гроши, что Барон мне обещал... Да что уж там!
	AI_RiggerMoral_AddGreed(self, 5); // mark moral close to chapter 3
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_02_05"); //То, что он обещал тебе свободу - это ничто по сравнению с настоящей ценой.
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_03_05"); //Я бы не хотел доходить до крайностей, но либо мы договоримся...
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_GREED_04_05"); //Либо придется взять свое силой.
	AI_LogToDiary(TOPIC_GLOBAL, "Канат считает, что продешевил. Он хочет договориться с Бароном на новых условиях или же взять свое силой.");
    AI_Output(self, other, "DIA_RIGGER_ASSASSINATION_PROPOSAL_PROPOSAL_ASK_00_05"); //Поэтому я спрошу прямо. В решающий момент ты поддержишь меня?
    Info_ClearChoices(DIA_Rigger_AssassinationProposalGreed);
    Info_AddChoice(DIA_Rigger_AssassinationProposalGreed, "Я поддержу тебя.", DIA_Rigger_AssassinationAgree);
    Info_AddChoice(DIA_Rigger_AssassinationProposalGreed, "Ты перегибаешь палку.", DIA_Rigger_AssassinationDecline);
};

instance DIA_Rigger_AssassinationThoughtAbout (C_INFO)
{
    npc = NPC_Rigger;
    nr = 1;
    condition = DIA_Rigger_AssassinationThoughtAbout_Condition;
    information = DIA_Rigger_AssassinationThoughtAbout_Info;
    permanent = true;
    important = false;
    description = "Я подумал над твоими словами...";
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
    AI_Output(hero, self, "DIA_RIGGER_ASSASSINATION_PROPOSAL_THOUGHT_ABOUT_00_15"); //Я подумал над твоими словами...
    Info_ClearChoices(DIA_Rigger_AssassinationThoughtAbout);
    Info_AddChoice(DIA_Rigger_AssassinationThoughtAbout, "Я поддержу тебя.", DIA_Rigger_AssassinationAgree);
    Info_AddChoice(DIA_Rigger_AssassinationThoughtAbout, "(Назад)", DIA_Rigger_AssassinationBack);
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
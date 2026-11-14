instance DIA_Diego_FriendsIntro (C_INFO)
{
	npc			= PC_Thief;
	nr			= 1;
	condition	= DIA_Diego_FriendsIntro_Condition;
	information	= DIA_Diego_FriendsIntro_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Diego_FriendsIntro_Condition()
{
	return true;
};

func void DIA_Diego_HeroStoryStart_Info()
{
	AI_Output(hero, self, "DIA_DIEGO_HERO_STORY_START_00_15"); //История долгая, да и в голове туман уже. Даже не знаю, с чего начать...
	AI_Output(self, other, "DIA_DIEGO_HERO_STORY_START_01_11"); //А ты не ерзай. Времени у нас тут полно.
	AI_Output(self, other, "DIA_DIEGO_HERO_STORY_START_02_11"); //У Гомеза пьянка была ночью - так они дрыхнуть будут до обеда.
	AI_Output(hero, self, "DIA_DIEGO_HERO_STORY_START_03_15"); //Ладно, слушайте. Дело было так:
};

func void DIA_Diego_FriendsIntro_Info()
{
    CreateInvItem(hero, ItMiJoint_1);
    CreateInvItem(Diego, ItMiJoint_1);
    CreateInvItem(Lester, ItMiJoint_1);

    AI_TurnToNpc(Diego, Lester);
    AI_TurnToNpc(Lester, Diego);

    TRIA_Invite(Lester);
    TRIA_Start();
	AI_Output(self, other, "DIA_DIEGO_FRIENDS_INTRO_00_11"); //... вот так башня и рухнула. Люблю туда по ночам заглядывать.
	TRIA_Next(Lester);
    AI_Output(self, other, "DIA_DIEGO_FRIENDS_INTRO_01_05"); //История мощная!
	AI_Output(self, other, "DIA_DIEGO_FRIENDS_INTRO_02_05"); //Ну что, еще по одной?
    TRIA_Next(Diego);
    AI_TurnToNpc(Diego, Lester);
	AI_Output(self, other, "DIA_DIEGO_FRIENDS_INTRO_03_11"); //А ты еще спрашиваешь!
	AI_Output(hero, self, "DIA_DIEGO_FRIENDS_INTRO_04_15"); //Пока еще стоим на ногах.
    B_DrawJoint(Diego);
    B_DrawJoint(hero);
    B_DrawJoint(Lester);
    AI_TurnToNpc(Diego, hero);
	AI_Output(self, other, "DIA_DIEGO_FRIENDS_INTRO_05_11"); //Давай-ка теперь ты рассказывай! Тебя-то за что сюда закинули?
    DIA_Diego_HeroStoryStart_Info();
    TRIA_Finish();
};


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

func void MIS_Intro_TransitionToReefIntro()
{
    if (!InfoManager_HasFinished()) { return; };
    if (hero.aivar[AIV_INVINCIBLE]) { return; };
    if (hero.aivar[AIV_IMPORTANT]) { return; };

    FF_Remove(MIS_Intro_TransitionToReefIntro);
    AI_Teleport(hero, "TO_REEFINTRO");
};

func void DIA_Diego_HeroStoryStart_Info()
{
	AI_Output(hero, self, "DIA_DIEGO_HERO_STORY_START_00_15"); //D³uga historia, a mnie ju¿ siê w g³owie m¹ci. Nawet nie wiem, od czego zacz¹æ...
	AI_Output(self, other, "DIA_DIEGO_HERO_STORY_START_01_11"); //Nie wieræ siê. Mamy tu mnóstwo czasu.
	AI_Output(self, other, "DIA_DIEGO_HERO_STORY_START_02_11"); //U Gomeza w nocy by³a popijawa. Bêd¹ chrapaæ do po³udnia.
    AI_Function_N(hero, AI_StopLookAt, hero);
	AI_Output(hero, self, "DIA_DIEGO_HERO_STORY_START_03_15"); //Dobra, s³uchajcie. By³o tak...
    AI_Output(hero, self, "DIA_DIEGO_HERO_STORY_START_04_15"); //Stra¿ zaci¹gnê³a mnie do miejscowego barona...
    AI_StopProcessInfos(self);
    FF_ApplyOnceExt(MIS_Intro_TransitionToReefIntro, 100, -1);
};

func void TRIA_Friends_SmokeJoint(var C_NPC actor)
{
    AI_UseItemToState(actor, ItMiJoint_1, 0);
    AI_PlayAni(actor, "T_JOINT_RANDOM_1");
    AI_UseItemToState(actor, ItMiJoint_1, -1);
};

func void DIA_Diego_FriendsIntro_Info()
{
    DiaCAM_Disable();
    Wld_SendTrigger("CAM_TRIA_FRIENDS");

    CreateInvItems(hero, ItMiJoint_1, 1);
    // Diego and Lester both use the dialogue owner's inventory through self.
    CreateInvItems(self, ItMiJoint_1, 2);

    AI_TurnToNpc(Diego, Lester);
    AI_TurnToNpc(Lester, Diego);

    TRIA_Invite(Lester);
    TRIA_Start();
    AI_TurnToNpc(hero, Lester);
    TRIA_Next(Lester);
    TRIA_Wait();
    AI_TurnToNpc(Diego, Lester); // TRIA swap magic: Lester turns 
    TRIA_Next(Diego);
	AI_Output(self, other, "DIA_DIEGO_FRIENDS_INTRO_00_11"); //...i tak siê zawali³a wie¿a. Lubiê tam zagl¹daæ po nocach.
    AI_TurnToNpc(hero, Lester);
	TRIA_Next(Lester);
    AI_Output(self, other, "DIA_DIEGO_FRIENDS_INTRO_01_05"); //Ale historia!
	AI_Output(self, other, "DIA_DIEGO_FRIENDS_INTRO_02_05"); //No to co, po jeszcze jednym?
    TRIA_Next(Diego);
    TRIA_Wait();
    AI_TurnToNpc(Diego, Lester);
	AI_Output(self, other, "DIA_DIEGO_FRIENDS_INTRO_03_11"); //I ty siê jeszcze pytasz!
    TRIA_Friends_SmokeJoint(self);
    AI_Output(hero, null, "DIA_DIEGO_FRIENDS_INTRO_04_15"); //Jeszcze siê trzymamy na nogach.
    TRIA_Friends_SmokeJoint(hero);

    TRIA_Next(Diego);
	
    AI_WaitTillEnd(Diego, hero);
    AI_Function_NN(Diego, AI_LookAtNpc, Diego, Hero);
    AI_Wait(hero, 1);
    AI_Function_NN(hero, AI_LookAtNpc, hero, Diego);
	AI_Output(self, null, "DIA_DIEGO_FRIENDS_INTRO_05_11"); //No, teraz ty opowiadaj! Za co ciê tu wrzucili?
    TRIA_Wait();
    TRIA_Friends_SmokeJoint(Lester);
    AI_WaitTillEnd(hero, self);
    DIA_Diego_HeroStoryStart_Info();
    TRIA_Finish();
    AI_Function(hero, DiaCAM_Enable);
};


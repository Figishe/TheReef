var int HarpiesAttackedCamp;
var int HeroDefeatedHarpiesInFort;

// part of Ascent mission, placed here for linking fix
func void DIA_Rigger_AscentToMiddle_Info()
{
    AscentLevel = 1;
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_00_05"); //А я только закончил с лестницей, слышу - шум у лагеря.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_01_05"); //Ну я и рванул сюда!
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_02_05"); //Ладно, я пойду прокладывать путь выше.
	AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_03_05"); //Там уже придется цеплять веревки за сам риф.

    AI_Output(self, other, "DIA_RIGGER_ASCENT_TO_MIDDLE_04_10"); //Вперед. Нам нужно закончить до заката.
    AI_StopProcessInfos(self);
};


instance DIA_Baron_CrossbowStolen (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CrossbowStolen_Condition;
	information	= DIA_Baron_CrossbowStolen_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CrossbowStolen_Condition()
{
	return HarpiesAttackedCamp;
};

func void DIA_Baron_CrossbowStolen_Info()
{
    HarpiesAttackedCamp = true; // TODO: move to attack trigger
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_00_10"); //Вот же твари!
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_01_10"); //Мой арбалет! Я не успел среагировать, а эта паскуда схватила его и полетела!
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_02_05"); //Я видел! Когда услышал шум, побежал сюда и видел, как гарпия унесла его куда-то наверх!
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_03_10"); //Сверху на скалах - развалины старого форта. Думаю, они гнездятся там.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STOLEN_04_10"); //Наверняка и утащили туда!

    DIA_Rigger_AscentToMiddle_Info();
};

func void DIA_Baron_CrossbowStatus_Info()
{
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STATUS_00_10"); //А если тебе нечем заняться - попробуй вернуть мой арбалет.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_STATUS_01_10"); //Я сам пока не в состоянии. Хотя чувствую себя уже лучше.
};


instance DIA_Baron_CrossbowLucky (C_INFO)
{
	npc			= NPC_Baron;
	nr			= 1;
	condition	= DIA_Baron_CrossbowLucky_Condition;
	information	= DIA_Baron_CrossbowLucky_Info;
	permanent	= false;
	important	= true;
};

func int DIA_Baron_CrossbowLucky_Condition()
{
	return HarpiesAttackedCamp;
};

func void DIA_Baron_CrossbowLucky_Info()
{
    HarpiesAttackedCamp = true; // TODO: move to attack trigger
	AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_00_10"); //Вот же твари! Чуть не унесли мой арбалет!
	AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_01_05"); //Наверняка слетелись после крушения. Гарпии такое любят.
	AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_02_10"); //Сохраняйте бдительность! Мы не знаем, сколько их еще тут.

    // TODO: tria

    if (HeroDefeatedHarpiesInFort)
    {
        AI_Output(hero, self, "DIA_BARON_CROSSBOW_LUCKY_03_15"); //Я тоже уже видел нескольких. Удалось прикончить.
        AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_04_10"); //Так вошел во вкус на охоте?
        AI_Output(self, other, "DIA_BARON_CROSSBOW_LUCKY_05_05"); //Вы охотьтесь на кого хотите, но гарпий я есть точно не буду!
    };

    DIA_Rigger_AscentToMiddle_Info();
};



var int Final_GrottoTrialogueStarted;
var int Final_GrottoTrialogueFinished;
var int Final_ShipChainWinch_Repaired;
var int Final_BaronKilledBeforeOutro;
var int Final_AssassinationPasswordUsed;

var int Final_EggDecision;

const int EGG_STILL_HANGING = 0;
const int EGG_LOWERED		= 1;
const int EGG_DROPPED 		= 2;

var int Final_LastCutsceneStarted;
var int Final_WeatherCalmDownCutsceneStarted;
var int Final_WeatherCalmDownCutsceneActive;
var int Final_BaronFightResolved;

var int Final_RiggerDestiny;
const int RIGGER_DESTINY_SURVIVED = 0;
const int RIGGER_DESTINY_KILLED_IN_FIGHT = 1;
const int RIGGER_DESTINY_FEEDING_FISH = 2;

var int ShipChainWinch_ChoiceActive;

func void MIS_Final_QueueWinchScene(var int decision)
{
    if Final_EggDecision != EGG_STILL_HANGING { return; };
    ShipChainWinch_ChoiceActive = false;
    Final_EggDecision = decision;
    FF_ApplyOnceExt(MIS_Final_StartWinchScene, 0, -1);
};

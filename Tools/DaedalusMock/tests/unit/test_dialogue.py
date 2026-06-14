import pytest

from daedalus_mock.builtins import GothicRuntime
from daedalus_mock.dialogue import (
    DialogueEngine,
    DialogueLoopError,
    DialogueRangeError,
    UnavailableDialogueOptionError,
)
from daedalus_mock.interpreter import Interpreter
from daedalus_mock.linker import Linker
from daedalus_mock.parser import parse_source
from daedalus_mock.waynet import Waynet, Waypoint
from daedalus_mock.world import World


SOURCE = """
class C_NPC {
    var int id;
};
class C_INFO {
    var C_NPC npc;
    var int nr;
    var int important;
    var func condition;
    var func information;
    var string description;
    var int permanent;
};

var C_NPC self;
var C_NPC other;
var C_NPC hero;
var int normal_runs;
var int permanent_runs;
var int important_order;
var int choice_runs;
var int unlock_second;

instance PC_Hero(C_NPC) { id = 1; };
instance Target(C_NPC) { id = 2; };
instance Stranger(C_NPC) { id = 3; };

instance DIA_Normal(C_INFO) {
    npc = Target;
    nr = 20;
    condition = Normal_Condition;
    information = Normal_Info;
    description = "Normal";
};

instance DIA_Permanent(C_INFO) {
    npc = Target;
    nr = 30;
    permanent = 1;
    condition = Always;
    information = Permanent_Info;
    description = "Permanent";
};

instance DIA_HiddenKnown(C_INFO) {
    npc = Target;
    nr = 40;
    condition = Always;
    information = Empty_Info;
    description = "Hidden known";
};

instance DIA_ImportantSecond(C_INFO) {
    npc = Target;
    nr = 20;
    important = 1;
    condition = Second_Condition;
    information = Important_Second_Info;
    description = "Important second";
};

instance DIA_ImportantFirst(C_INFO) {
    npc = Target;
    nr = 10;
    important = 1;
    condition = Always;
    information = Important_First_Info;
    description = "Important first";
};

func int Always() {
    return 1;
};

func int Normal_Condition() {
    return self.id == 2 && other.id == 1 && hero.id == 1;
};

func int Second_Condition() {
    return unlock_second;
};

func void Normal_Info() {
    normal_runs += 1;
    AI_Output(self, other, "DIA_TEST_NORMAL");
    Info_ClearChoices(DIA_Normal);
    Info_AddChoice(DIA_Normal, "Choose me", Choice_Callback);
};

func void Permanent_Info() {
    permanent_runs += 1;
    AI_StopProcessInfos(self);
};

func void Empty_Info() {};

func void Important_First_Info() {
    important_order = important_order * 10 + 1;
    unlock_second = 1;
};

func void Important_Second_Info() {
    important_order = important_order * 10 + 2;
};

func void Choice_Callback() {
    choice_runs += 1;
    Info_ClearChoices(DIA_Normal);
};
"""


def _dialogue(*, talk_distance: float = 500.0, max_auto_infos: int = 100):
    world = World(
        Waynet(
            (
                Waypoint("HERO", (0.0, 0.0, 0.0)),
                Waypoint("TARGET", (100.0, 0.0, 0.0)),
                Waypoint("FAR", (1000.0, 0.0, 0.0)),
            )
        )
    )
    runtime = GothicRuntime(world)
    interpreter = Interpreter(
        Linker().link([parse_source(SOURCE, "Story/Dialogues/Test.d")]),
        builtin_registry=runtime.registry,
    )
    hero_template = interpreter.get_instance("PC_Hero")
    target_template = interpreter.get_instance("Target")
    stranger_template = interpreter.get_instance("Stranger")
    interpreter.set_global("hero", hero_template)
    hero = world.insert_npc(hero_template, "HERO")
    target = world.insert_npc(target_template, "TARGET")
    stranger = world.insert_npc(stranger_template, "TARGET")
    engine = DialogueEngine(
        interpreter,
        runtime,
        hero,
        talk_distance=talk_distance,
        max_auto_infos=max_auto_infos,
    )
    runtime.mark_info_known(engine.info("DIA_HiddenKnown"))
    return engine, interpreter, runtime, target, stranger


def test_discovers_infos_with_bindings_source_order_and_known_filtering() -> None:
    engine, _interpreter, runtime, target, _stranger = _dialogue()

    snapshot = engine.start(target)

    assert [info.name for info in snapshot.infos] == [
        "DIA_Normal",
        "DIA_Permanent",
    ]
    assert snapshot.active
    assert not snapshot.ended


def test_important_infos_execute_automatically_by_nr_and_unlock_more() -> None:
    engine, interpreter, runtime, target, _stranger = _dialogue()

    snapshot = engine.start(target)

    assert interpreter.get_global("important_order") == 12
    assert runtime.knows_info(engine.info("DIA_ImportantFirst"))
    assert runtime.knows_info(engine.info("DIA_ImportantSecond"))
    assert [info.name for info in snapshot.infos] == [
        "DIA_Normal",
        "DIA_Permanent",
    ]


def test_important_info_loop_guard_is_deterministic() -> None:
    engine, _interpreter, _runtime, target, _stranger = _dialogue(
        max_auto_infos=1
    )

    with pytest.raises(DialogueLoopError, match="1"):
        engine.start(target)


def test_select_info_marks_known_and_permanent_info_remains_available() -> None:
    engine, interpreter, runtime, target, _stranger = _dialogue()
    engine.start(target)

    after_normal = engine.select_info("DIA_Normal")

    assert interpreter.get_global("normal_runs") == 1
    assert runtime.knows_info(engine.info("DIA_Normal"))
    assert [choice.text for choice in after_normal.choices] == ["Choose me"]
    assert after_normal.events[-1].name == "AI_Output"
    assert after_normal.events[-1].arguments[-1] == "'DIA_TEST_NORMAL'"

    after_choice = engine.select_choice("Choose me")
    assert interpreter.get_global("choice_runs") == 1
    assert after_choice.choices == ()

    after_permanent = engine.select_info("DIA_Permanent")
    assert interpreter.get_global("permanent_runs") == 1
    assert after_permanent.ended
    assert not after_permanent.active

    reopened = engine.start(target)
    assert [info.name for info in reopened.infos] == ["DIA_Permanent"]


def test_unavailable_selection_error_lists_current_options() -> None:
    engine, _interpreter, _runtime, target, _stranger = _dialogue()
    engine.start(target)

    with pytest.raises(
        UnavailableDialogueOptionError,
        match=r"DIA_Missing.*DIA_Normal.*DIA_Permanent",
    ):
        engine.select_info("DIA_Missing")


def test_talk_requires_matching_nearby_spawned_npc() -> None:
    engine, _interpreter, _runtime, _target, stranger = _dialogue(
        talk_distance=50.0
    )

    with pytest.raises(DialogueRangeError, match="50"):
        engine.start(stranger)

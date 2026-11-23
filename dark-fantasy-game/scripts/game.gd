extends Node
# Global game state (autoload "Game").

enum Stage { START, CHAPEL, MILL, BRIDGE, SHRINE, HUNT, FIGHT, FLEE, FINAL, DONE }

var stage: int = Stage.START
var has_sword := false
var in_cutscene := false
var god := false

var objectives := {
	Stage.START: "Walk into the forest. Follow the old road.",
	Stage.CHAPEL: "Reach the ruined chapel.",
	Stage.MILL: "Find the drowned mill.",
	Stage.BRIDGE: "Cross the hanging bridge.",
	Stage.SHRINE: "Reach the shrine of the sword.",
	Stage.HUNT: "The dragon is awake. Climb the burnt hill.",
	Stage.FIGHT: "Slay the dragon.",
	Stage.FLEE: "It flees, bleeding. Hunt it back to the shrine.",
	Stage.FINAL: "Finish it.",
	Stage.DONE: "",
}

func objective() -> String:
	return objectives.get(stage, "")

func reset() -> void:
	stage = Stage.START
	has_sword = false
	in_cutscene = false
	god = false

func _ready() -> void:
	_setup_input()

func _setup_input() -> void:
	_key("move_forward", KEY_W); _key("move_forward", KEY_UP)
	_key("move_back", KEY_S); _key("move_back", KEY_DOWN)
	_key("move_left", KEY_A); _key("move_left", KEY_LEFT)
	_key("move_right", KEY_D); _key("move_right", KEY_RIGHT)
	_key("sprint", KEY_SHIFT)
	_key("dodge", KEY_SPACE)
	_key("interact", KEY_E)
	_key("lantern", KEY_F)
	_key("heavy_attack", KEY_Q)
	_key("pause", KEY_ESCAPE)
	_key("music", KEY_M)
	_key("start", KEY_ENTER)
	_mouse("light_attack", MOUSE_BUTTON_LEFT)
	_mouse("block", MOUSE_BUTTON_RIGHT)
	_mouse("start", MOUSE_BUTTON_LEFT)

func _key(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	InputMap.action_add_event(action, ev)

func _mouse(action: String, button: MouseButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)

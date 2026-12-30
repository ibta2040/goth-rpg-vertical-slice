extends Node
## Gamepad mapping and button hints.

const ACTIONS: Array = ["move_forward", "move_back", "move_left", "move_right", "jump", "sprint", "dodge", "attack_light", "attack_heavy", "block", "lock_on", "interact", "pause"]

var gamepad_map: Dictionary = {
	"move_forward": "left_stick_up",
	"move_back": "left_stick_down",
	"move_left": "left_stick_left",
	"move_right": "left_stick_right",
	"jump": "A",
	"sprint": "left_stick_click",
	"dodge": "B",
	"attack_light": "right_trigger",
	"attack_heavy": "left_trigger",
	"block": "left_bumper",
	"lock_on": "right_bumper",
	"interact": "X",
	"pause": "start",
}

var using_pad: bool = false

func action_count() -> int:
	return ACTIONS.size()

func actions() -> Array:
	return ACTIONS.duplicate()

func gamepad_button(action: String) -> String:
	return str(gamepad_map.get(action, ""))

func gamepad_map_for(action: String) -> String:
	return gamepad_button(action)

func set_using_gamepad(value: bool) -> void:
	using_pad = value

func using_gamepad() -> bool:
	return using_pad

func is_using_gamepad() -> bool:
	return using_pad

func button_hint(action: String, using_gamepad_flag: bool = using_pad) -> String:
	if using_gamepad_flag:
		return gamepad_button(action)
	return "key_" + action

func hint_for(action: String, using_gamepad_flag: bool = using_pad) -> String:
	return button_hint(action, using_gamepad_flag)

func hints(using_gamepad_flag: bool = using_pad) -> Dictionary:
	var result: Dictionary = {}
	for action in ACTIONS:
		result[action] = button_hint(action, using_gamepad_flag)
	return result

func controller_hints(using_gamepad_flag: bool = using_pad) -> Dictionary:
	return hints(using_gamepad_flag)
extends Node
## Controller remap screen data with saved bindings.

const SAVE_PATH := "user://controller_remap.json"
const SAVE_VERSION := 1

var bindings: Dictionary = {}
var screen_open: bool = false
var listening_action: String = ""

func _ready() -> void:
	load_remap()

func remap_screen_actions() -> Array:
	if ControllerSupport:
		return ControllerSupport.actions()
	return ["move_forward", "jump", "dodge", "interact"]

func action_count() -> int:
	return remap_screen_actions().size()

func open_screen() -> bool:
	screen_open = true
	return true

func close_screen() -> bool:
	screen_open = false
	listening_action = ""
	return true

func is_screen_open() -> bool:
	return screen_open

func listen_for(action: String) -> bool:
	if not remap_screen_actions().has(action):
		return false
	listening_action = action
	return true

func listening() -> String:
	return listening_action

func button_for(action: String) -> String:
	if bindings.has(action):
		return str(bindings[action])
	if ControllerSupport:
		return ControllerSupport.gamepad_button(action)
	return ""

func gamepad_button(action: String) -> String:
	return button_for(action)

func remap_action(action: String, button: String) -> bool:
	if not remap_screen_actions().has(action):
		return false
	if button == "":
		return false
	bindings[action] = button
	listening_action = ""
	save_remap()
	return true

func set_binding(action: String, button: String) -> bool:
	return remap_action(action, button)

func saved_binding(action: String) -> String:
	return str(bindings.get(action, ""))

func save_remap() -> bool:
	var data: Dictionary = {"save_version": SAVE_VERSION, "bindings": bindings.duplicate()}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
		return true
	return false

func load_remap() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return true
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	var raw = d.get("bindings", {})
	bindings.clear()
	if typeof(raw) == TYPE_DICTIONARY:
		for k in raw.keys():
			bindings[str(k)] = str(raw[k])
	return true

func reset_remap() -> bool:
	bindings.clear()
	save_remap()
	return true

func reset() -> void:
	bindings.clear()
	screen_open = false
	listening_action = ""
	save_remap()
extends Node
## Hard-plus difficulty: unlocks after the first ending.

const SAVE_PATH := "user://hard_plus.json"
const SAVE_VERSION := 1
const DIFFICULTY_NAME: String = "Hard+"
const HEALTH_MULTIPLIER: float = 1.6
const DAMAGE_MULTIPLIER: float = 1.6
const REWARD_MULTIPLIER: float = 0.8

var unlocked: bool = false
var selected: bool = false

func _ready() -> void:
	load_state()

func reset() -> void:
	unlocked = false
	selected = false

func unlock() -> bool:
	unlocked = true
	save_state()
	return true

func unlock_after_ending(ending_name: String) -> bool:
	if ending_name == "":
		return false
	return unlock()

func is_unlocked() -> bool:
	return unlocked

func can_select() -> bool:
	return unlocked

func set_hard_plus() -> bool:
	if not unlocked:
		return false
	if Difficulty:
		if Difficulty.set_difficulty(DIFFICULTY_NAME):
			selected = true
			save_state()
			return true
	return false

func is_active() -> bool:
	if selected:
		return true
	return Difficulty != null and Difficulty.difficulty == DIFFICULTY_NAME

func difficulty_name() -> String:
	return DIFFICULTY_NAME

func enemy_health_multiplier() -> float:
	return HEALTH_MULTIPLIER

func enemy_damage_multiplier() -> float:
	return DAMAGE_MULTIPLIER

func reward_multiplier() -> float:
	return REWARD_MULTIPLIER

func health_multiplier() -> float:
	return HEALTH_MULTIPLIER

func damage_multiplier() -> float:
	return DAMAGE_MULTIPLIER

func save_state() -> bool:
	var data: Dictionary = {"save_version": SAVE_VERSION, "unlocked": unlocked, "selected": selected}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
		return true
	return false

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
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
	unlocked = bool(d.get("unlocked", unlocked))
	selected = bool(d.get("selected", selected))
	return true

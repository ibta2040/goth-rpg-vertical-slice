extends Node
## New game plus.

var active: bool = false
var kept_gear: Array = []
var kept_perk: String = ""
var enemy_multiplier: float = 1.5
var save_slot: String = "ngplus"
const SAVE_PATH := "user://new_game_plus.json"

func start(ending: String = "", gear: Array = [], perk: String = "") -> void:
	active = true
	kept_gear = gear.duplicate()
	kept_perk = perk
	enemy_multiplier = 1.5
	save_slot = "ngplus"
	save_state()

func start_new_game_plus(ending: String = "", gear: Array = [], perk: String = "") -> void:
	start(ending, gear, perk)

func begin(ending: String = "", gear: Array = [], perk: String = "") -> void:
	start(ending, gear, perk)

func activate(ending: String = "", gear: Array = [], perk: String = "") -> void:
	start(ending, gear, perk)

func is_active() -> bool:
	return active

func get_active() -> bool:
	return active

func get_kept_gear() -> Array:
	return kept_gear

func get_kept_perk() -> String:
	return kept_perk

func get_enemy_multiplier() -> float:
	return enemy_multiplier

func get_save_slot() -> String:
	return save_slot

func save_state() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"active": active,
			"kept_gear": kept_gear,
			"kept_perk": kept_perk,
			"enemy_multiplier": enemy_multiplier,
			"save_slot": save_slot,
		}))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	active = bool(d.get("active", active))
	kept_gear = d.get("kept_gear", kept_gear)
	kept_perk = str(d.get("kept_perk", kept_perk))
	enemy_multiplier = float(d.get("enemy_multiplier", enemy_multiplier))
	save_slot = str(d.get("save_slot", save_slot))
	return true
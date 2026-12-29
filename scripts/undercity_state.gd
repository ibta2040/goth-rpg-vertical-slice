extends Node
## Undercity state, save and migration. Self-contained; no game_manager edits.

var undercity_quests_started: Array = []
var undercity_quests_finished: Array = []
var undercity_decision: String = ""
var undercity_building_visited: bool = false
var fast_travel_unlocked: Array = []
var wet_status: float = 0.0
var cold_status: float = 0.0
var gear: Array = []
var save_version: int = 3
var last_load_message: String = ""

const SAVE_PATH := "user://undercity_save.json"

func _ready() -> void:
	load_state()

func load_state() -> bool:
	last_load_message = ""
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return _bad_save()
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return _bad_save()
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return _bad_save()
	_apply_dict(d)
	if int(d.get("save_version", 1)) < 3:
		_migrate(d)
		print("Undercity save migrated to v0.8.")
	save_version = 3
	return true

func _apply_dict(d: Dictionary) -> void:
	undercity_quests_started = d.get("undercity_quests_started", [])
	undercity_quests_finished = d.get("undercity_quests_finished", [])
	undercity_decision = str(d.get("undercity_decision", ""))
	undercity_building_visited = bool(d.get("undercity_building_visited", false))
	fast_travel_unlocked = d.get("fast_travel_unlocked", [])
	wet_status = float(d.get("wet_status", 0.0))
	cold_status = float(d.get("cold_status", 0.0))
	gear = d.get("gear", [])

func _migrate(d: Dictionary) -> void:
	if not d.has("undercity_quests_started"):
		undercity_quests_started = []
	if not d.has("undercity_quests_finished"):
		undercity_quests_finished = []
	if not d.has("undercity_decision"):
		undercity_decision = ""
	if not d.has("undercity_building_visited"):
		undercity_building_visited = false
	if not d.has("fast_travel_unlocked"):
		fast_travel_unlocked = []
	if not d.has("wet_status"):
		wet_status = 0.0
	if not d.has("cold_status"):
		cold_status = 0.0
	if not d.has("gear"):
		gear = []

func _bad_save() -> bool:
	last_load_message = "Undercity save could not be read. A new undercity game was started."
	print(last_load_message)
	reset_state()
	return false

func reset_state() -> void:
	undercity_quests_started = []
	undercity_quests_finished = []
	undercity_decision = ""
	undercity_building_visited = false
	fast_travel_unlocked = []
	wet_status = 0.0
	cold_status = 0.0
	gear = []
	save_version = 3

func save_state() -> void:
	var data = {
		"undercity_quests_started": undercity_quests_started,
		"undercity_quests_finished": undercity_quests_finished,
		"undercity_decision": undercity_decision,
		"undercity_building_visited": undercity_building_visited,
		"fast_travel_unlocked": fast_travel_unlocked,
		"wet_status": wet_status,
		"cold_status": cold_status,
		"gear": gear,
		"save_version": save_version,
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func has_gear(item: String) -> bool:
	return gear.has(item)

func add_gear(item: String) -> void:
	if not gear.has(item):
		gear.append(item)
	save_state()

func apply_wet(amount: float) -> void:
	wet_status = clampf(wet_status + amount, 0.0, 100.0)
	if has_gear("lantern"):
		wet_status = clampf(wet_status - 10.0, 0.0, 100.0)
	if has_gear("sewer_charm"):
		wet_status = clampf(wet_status - 15.0, 0.0, 100.0)

func apply_cold(amount: float) -> void:
	cold_status = clampf(cold_status + amount, 0.0, 100.0)
	if has_gear("sewer_charm"):
		cold_status = clampf(cold_status - 20.0, 0.0, 100.0)

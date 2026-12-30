extends Node
## Undercity state, save and migration. Self-contained; no game_manager edits.

const SAVE_PATH := "user://undercity.json"
const SAVE_VERSION := 3
const KNOWN_VERSIONS := [1, 2, 3]

var undercity_quests_started: Array = []
var undercity_quests_finished: Array = []
var undercity_decision: String = ""
var undercity_building_visited: bool = false
var fast_travel_unlocked: Array = []
var wet_status: float = 0.0
var cold_status: float = 0.0
var gear: Array = []
var arena_tier: int = 1
var arena_tier2_unlocked: bool = false
var save_version: int = SAVE_VERSION
var last_load_message: String = ""

func _ready() -> void:
	load_state()

func _normalize_gear(item: String) -> String:
	var t := item.strip_edges().to_lower()
	match t:
		"chain", "chain_weapon", "weapon_chain":
			return "chain_weapon"
		"lantern":
			return "lantern"
		"key", "keys", "key_ring", "keyring":
			return "key_ring"
		"charm", "sewer_charm":
			return "sewer_charm"
	return t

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
	var file_version := int(d.get("save_version", 1))
	if not KNOWN_VERSIONS.has(file_version):
		last_load_message = "Undercity save is from an unknown version (v%d). A new undercity game was started." % file_version
		print(last_load_message)
		reset_state()
		return false
	_apply_dict(d)
	if file_version < SAVE_VERSION:
		_migrate(d)
		print("Undercity save migrated to v0.8.")
	save_version = SAVE_VERSION
	return true

func _apply_dict(d: Dictionary) -> void:
	undercity_quests_started = d.get("undercity_quests_started", [])
	undercity_quests_finished = d.get("undercity_quests_finished", [])
	undercity_decision = str(d.get("undercity_decision", ""))
	undercity_building_visited = bool(d.get("undercity_building_visited", false))
	fast_travel_unlocked = d.get("fast_travel_unlocked", [])
	wet_status = float(d.get("wet_status", 0.0))
	cold_status = float(d.get("cold_status", 0.0))
	arena_tier = int(d.get("arena_tier", 1))
	arena_tier2_unlocked = bool(d.get("arena_tier2_unlocked", false))
	var raw_gear = d.get("gear", [])
	gear = []
	for g in raw_gear:
		add_gear(str(g))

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
	if not d.has("arena_tier"):
		arena_tier = 1
	if not d.has("arena_tier2_unlocked"):
		arena_tier2_unlocked = false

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
	arena_tier = 1
	arena_tier2_unlocked = false
	save_version = SAVE_VERSION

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
		"arena_tier": arena_tier,
		"arena_tier2_unlocked": arena_tier2_unlocked,
		"save_version": save_version,
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func has_gear(item: String) -> bool:
	return gear.has(_normalize_gear(item))

func add_gear(item: String) -> void:
	var key := _normalize_gear(item)
	if not gear.has(key):
		gear.append(key)
	save_state()

func remove_gear(item: String) -> void:
	gear.erase(_normalize_gear(item))
	save_state()

func gear_damage_bonus() -> float:
	if has_gear("chain_weapon"):
		return 5.0
	return 0.0

func has_lantern() -> bool:
	return has_gear("lantern")

func has_key_ring() -> bool:
	return has_gear("key_ring")

func wet_gain_multiplier() -> float:
	var m := 1.0
	if has_gear("sewer_charm"):
		m *= 0.5
	match GameManager.difficulty:
		"Story":
			m *= 0.7
		"Hard":
			m *= 1.3
	return m

func apply_wet(amount: float) -> void:
	var gain := amount * wet_gain_multiplier()
	wet_status = clampf(wet_status + gain, 0.0, 100.0)
	if has_gear("lantern"):
		wet_status = clampf(wet_status - 10.0, 0.0, 100.0)

func apply_cold(amount: float) -> void:
	cold_status = clampf(cold_status + amount, 0.0, 100.0)
	if has_gear("sewer_charm"):
		cold_status = clampf(cold_status - 20.0, 0.0, 100.0)

func reset_wet() -> void:
	wet_status = 0.0
	save_state()

func reset_cold() -> void:
	cold_status = 0.0
	save_state()

func speed_multiplier() -> float:
	if wet_status >= 30.0:
		return 0.85
	return 1.0
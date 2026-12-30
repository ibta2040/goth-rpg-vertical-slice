extends Node
## Endgame pass: run summary before credits, stood list, NG+ bonus and hard-plus unlock.

const SAVE_PATH := "user://run_summary.json"
const SAVE_VERSION := 1
const NGP_GOLD_BONUS: int = 500
const NGP_GEAR_TIER_BONUS: int = 1

var summary_open: bool = false
var summary_stats: Dictionary = {}
var stood_list: Array = []
var last_ending: String = ""
var endings_seen: Array = []
var ngp_bonus_granted: bool = false
var hard_plus_ready: bool = false

func _ready() -> void:
	load_state()

func reset() -> void:
	summary_open = false
	summary_stats = {}
	stood_list.clear()
	last_ending = ""
	endings_seen.clear()
	ngp_bonus_granted = false
	hard_plus_ready = false

func build_summary(stats: Dictionary = {}) -> Dictionary:
	var out: Dictionary = stats.duplicate(true)
	if not out.has("level"):
		out["level"] = int(GameManager.level) if GameManager else 1
	if not out.has("gold"):
		out["gold"] = int(GameManager.coin) if GameManager else 0
	if not out.has("play_time"):
		out["play_time"] = float(StatsScreen.play_time) if StatsScreen else 0.0
	if not out.has("ending"):
		out["ending"] = last_ending
	return out

func show_summary(stats: Dictionary = {}) -> Dictionary:
	summary_stats = build_summary(stats)
	summary_open = true
	return summary_stats.duplicate(true)

func summary() -> Dictionary:
	return summary_stats.duplicate(true)

func is_summary_open() -> bool:
	return summary_open

func summary_before_credits() -> bool:
	return summary_open

func record_ending(ending_name: String, stats: Dictionary = {}, stood: Array = []) -> Dictionary:
	last_ending = ending_name
	if ending_name != "" and not endings_seen.has(ending_name):
		endings_seen.append(ending_name)
	hard_plus_ready = true
	if HardPlus:
		HardPlus.unlock_after_ending(ending_name)
	save_stood(stood)
	var s: Dictionary = build_summary(stats)
	s["ending"] = ending_name
	summary_stats = s
	summary_open = true
	save_state()
	return s

func save_stood(list: Array) -> void:
	stood_list = []
	for v in list:
		var s: String = str(v)
		if s != "" and not stood_list.has(s):
			stood_list.append(s)
	save_state()

func stood_with_you() -> Array:
	return stood_list.duplicate()

func who_stood_with_you() -> Array:
	return stood_list.duplicate()

func saved_stood_list() -> Array:
	return stood_list.duplicate()

func ngplus_gold_bonus() -> int:
	return NGP_GOLD_BONUS

func ngplus_gear_tier_bonus() -> int:
	return NGP_GEAR_TIER_BONUS

func apply_ngplus_bonus() -> Dictionary:
	if ngp_bonus_granted:
		return {"gold": 0, "gear_tier": 0}
	ngp_bonus_granted = true
	if GameManager:
		GameManager.coin += NGP_GOLD_BONUS
		GameManager.weapon_level += NGP_GEAR_TIER_BONUS
	save_state()
	return {"gold": NGP_GOLD_BONUS, "gear_tier": NGP_GEAR_TIER_BONUS}

func hard_plus_unlocked() -> bool:
	return hard_plus_ready

func is_hard_plus_unlocked() -> bool:
	return hard_plus_ready

func unlock_hard_plus() -> bool:
	hard_plus_ready = true
	if HardPlus:
		HardPlus.unlock_after_ending("first_ending")
	save_state()
	return true

func endings_completed() -> Array:
	return endings_seen.duplicate()

func save_state() -> bool:
	var data: Dictionary = {
		"save_version": SAVE_VERSION,
		"summary_open": summary_open,
		"summary_stats": summary_stats.duplicate(true),
		"stood_list": stood_list.duplicate(),
		"last_ending": last_ending,
		"endings_seen": endings_seen.duplicate(),
		"ngp_bonus_granted": ngp_bonus_granted,
		"hard_plus_ready": hard_plus_ready,
	}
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
	summary_open = bool(d.get("summary_open", summary_open))
	var ss = d.get("summary_stats", summary_stats)
	if typeof(ss) == TYPE_DICTIONARY:
		summary_stats = ss
	stood_list.clear()
	var raw_stood = d.get("stood_list", [])
	if typeof(raw_stood) == TYPE_ARRAY:
		for v in raw_stood:
			stood_list.append(str(v))
	last_ending = str(d.get("last_ending", last_ending))
	endings_seen.clear()
	var raw_end = d.get("endings_seen", [])
	if typeof(raw_end) == TYPE_ARRAY:
		for v in raw_end:
			endings_seen.append(str(v))
	ngp_bonus_granted = bool(d.get("ngp_bonus_granted", ngp_bonus_granted))
	hard_plus_ready = bool(d.get("hard_plus_ready", hard_plus_ready))
	return true

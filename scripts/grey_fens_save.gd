extends Node
## Piece 44 save migration: old saves move to save_version 3 with safe defaults
## for every Grey Fens field. Old keys stay intact and old files are not changed.

const SAVE_VERSION: int = 3
const GAME_VERSION: String = "v3.7"
const SAVE_PATH: String = "user://grey_fens_save.json"
const LEGACY_PATH: String = "user://save.json"
const D = preload("res://scripts/grey_fens_quest_data.gd")
const VENDOR_STOCK: Array = ["fen_token", "bog_scale", "reed_fiber", "witch_hexbag", "fen_charm"]
const WEATHER_KINDS: Array = ["clear", "fog", "mire_mist"]
const OUTCOME_IDS: Array = ["", "spare_fen_witch", "break_the_hex"]
const DEFAULT_FIELDS: Dictionary = {
	"fen_door_open": false,
	"fen_weather": "clear",
	"fen_token": 0,
	"fen_quests": {"active": {}, "completed": [], "outcomes": {}},
	"fen_guide": {"recruited": false, "loyalty": 0, "growth": 0, "cooldown_left": 0.0},
	"mire_sovereign": {"defeated": false, "dropped": false, "phase_index": 0},
	"fen_crafting": {"tier": 5, "restock_day": 1, "stock": ["fen_token", "bog_scale", "reed_fiber", "witch_hexbag", "fen_charm"]},
	"fen_loot": {"token_found": false, "token_drops": 0},
	"fen_outcome": "",
}

var last_version: int = 0

func default_fields() -> Dictionary:
	return DEFAULT_FIELDS.duplicate(true)

func save_version() -> int:
	return SAVE_VERSION

func game_version() -> String:
	return GAME_VERSION

func field_count() -> int:
	return DEFAULT_FIELDS.size()

func needs_migration(old_save: Dictionary) -> bool:
	return int(old_save.get("save_version", 1)) < SAVE_VERSION

func last_save_version() -> int:
	return last_version

func _to_int(value, fallback: int = 0) -> int:
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
		return int(value)
	if typeof(value) == TYPE_STRING and str(value).is_valid_int():
		return int(value)
	return fallback

func _to_float(value, fallback: float = 0.0) -> float:
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
		return float(value)
	if typeof(value) == TYPE_STRING and str(value).is_valid_float():
		return float(value)
	return fallback

func migrate(old_save: Dictionary) -> Dictionary:
	var out: Dictionary = old_save.duplicate(true)
	var defaults: Dictionary = default_fields()
	for key in defaults.keys():
		if not out.has(key):
			out[key] = defaults[key]
	out["save_version"] = SAVE_VERSION
	out["game_version"] = GAME_VERSION
	out["fen_door_open"] = bool(out.get("fen_door_open", false))
	var w: String = str(out.get("fen_weather", "clear"))
	out["fen_weather"] = w if WEATHER_KINDS.has(w) else "clear"
	out["fen_token"] = maxi(0, _to_int(out.get("fen_token", 0), 0))
	out["fen_quests"] = _clean_quests(out.get("fen_quests", {}))
	out["fen_guide"] = _clean_guide(out.get("fen_guide", {}))
	out["mire_sovereign"] = _clean_boss(out.get("mire_sovereign", {}))
	out["fen_crafting"] = _clean_crafting(out.get("fen_crafting", {}))
	out["fen_loot"] = _clean_loot(out.get("fen_loot", {}))
	var oc: String = str(out.get("fen_outcome", ""))
	out["fen_outcome"] = oc if OUTCOME_IDS.has(oc) else ""
	return out

func _clean_quests(raw) -> Dictionary:
	var q: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
	var active_in = q.get("active", {})
	var active: Dictionary = {}
	if typeof(active_in) == TYPE_DICTIONARY:
		for k in active_in.keys():
			if D.QUESTS.has(str(k)):
				active[str(k)] = maxi(0, _to_int(active_in[k], 0))
	var completed: Array = []
	var comp_in = q.get("completed", [])
	if typeof(comp_in) == TYPE_ARRAY:
		for x in comp_in:
			if D.QUESTS.has(str(x)) and not completed.has(str(x)):
				completed.append(str(x))
	var outcomes: Dictionary = {}
	var out_in = q.get("outcomes", {})
	if typeof(out_in) == TYPE_DICTIONARY:
		for k in out_in.keys():
			var qid: String = str(k)
			var ch: String = str(out_in[k])
			if D.OUTCOMES.has(qid) and D.OUTCOMES[qid].has(ch):
				outcomes[qid] = ch
	return {"active": active, "completed": completed, "outcomes": outcomes}

func _clean_guide(raw) -> Dictionary:
	var g: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
	return {
		"recruited": bool(g.get("recruited", false)),
		"loyalty": clampi(_to_int(g.get("loyalty", 0), 0), 0, 10),
		"growth": clampi(_to_int(g.get("growth", 0), 0), 0, 2),
		"cooldown_left": maxf(0.0, _to_float(g.get("cooldown_left", 0.0), 0.0)),
	}

func _clean_boss(raw) -> Dictionary:
	var b: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
	var phase: int = _to_int(b.get("phase_index", 0), 0)
	if phase < 0 or phase > 2:
		phase = 0
	return {
		"defeated": bool(b.get("defeated", false)),
		"dropped": bool(b.get("dropped", false)),
		"phase_index": phase,
	}

func _clean_crafting(raw) -> Dictionary:
	var c: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
	var stock: Array = []
	var raw_stock = c.get("stock", [])
	if typeof(raw_stock) == TYPE_ARRAY:
		for x in raw_stock:
			if VENDOR_STOCK.has(str(x)):
				stock.append(str(x))
	else:
		stock = VENDOR_STOCK.duplicate()
	if stock.is_empty() and not c.has("stock"):
		stock = VENDOR_STOCK.duplicate()
	return {
		"tier": 5,
		"restock_day": maxi(1, _to_int(c.get("restock_day", 1), 1)),
		"stock": stock,
	}

func _clean_loot(raw) -> Dictionary:
	var l: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
	return {
		"token_found": bool(l.get("token_found", false)),
		"token_drops": maxi(0, _to_int(l.get("token_drops", 0), 0)),
	}

func migrate_file(old_path: String = LEGACY_PATH, new_path: String = SAVE_PATH) -> bool:
	var source: Dictionary = {}
	for path in [new_path, old_path]:
		if FileAccess.file_exists(path):
			var f = FileAccess.open(path, FileAccess.READ)
			if f != null:
				var txt: String = f.get_as_text()
				f.close()
				var json = JSON.new()
				if json.parse(txt) == OK and typeof(json.data) == TYPE_DICTIONARY:
					source = json.data
			if not source.is_empty():
				break
	var migrated: Dictionary = migrate(source)
	var out = FileAccess.open(new_path, FileAccess.WRITE)
	if out == null:
		return false
	out.store_string(JSON.stringify(migrated))
	out.close()
	last_version = SAVE_VERSION
	return true

func save_state(data: Dictionary) -> bool:
	var migrated: Dictionary = migrate(data)
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(migrated))
	f.close()
	last_version = SAVE_VERSION
	return true

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	var migrated: Dictionary = migrate(json.data)
	last_version = int(migrated.get("save_version", SAVE_VERSION))
	apply_to_modules(migrated)
	return true

func apply_to_modules(migrated: Dictionary) -> bool:
	var d = GreyFens.mod("district")
	if d != null:
		d.gate_open = bool(migrated.get("fen_door_open", false))
		d.weather_applied = str(migrated.get("fen_weather", "clear"))
	var qu = GreyFens.mod("quests")
	if qu != null and qu.has_method("apply_saved"):
		qu.call("apply_saved", migrated.get("fen_quests", {}))
	var gu = GreyFens.mod("guide")
	if gu != null and gu.has_method("apply_saved"):
		gu.call("apply_saved", migrated.get("fen_guide", {}))
	var bo = GreyFens.mod("boss")
	if bo != null:
		var bs: Dictionary = migrated.get("mire_sovereign", {})
		bo.defeated = bool(bs.get("defeated", false))
		bo.dropped = bool(bs.get("dropped", false))
		bo.phase_index = clampi(int(bs.get("phase_index", 0)), 0, 2)
	var cr = GreyFens.mod("crafting")
	if cr != null and cr.has_method("apply_saved"):
		cr.call("apply_saved", migrated.get("fen_crafting", {}))
	return true

func reset() -> void:
	last_version = 0

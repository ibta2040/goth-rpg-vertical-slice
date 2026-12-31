extends Node
## Piece 43 court intrigue: one decree per week from the Council Chamber desk.

const SAVE_PATH: String = "user://court_intrigue.json"
const WEEK_SECONDS: float = 420.0
const DECREES: Dictionary = {
	"tax_cut": {"name": "Tax Cut", "effect": "gold income +30%", "income": 1.3, "price": 1.0, "speed": 1.0},
	"grain_store": {"name": "Grain Store", "effect": "district prices -20%", "income": 1.0, "price": 0.8, "speed": 1.0},
	"road_levy": {"name": "Road Levy", "effect": "travel speed +25%", "income": 1.0, "price": 1.0, "speed": 1.25},
}
const CONSEQUENCES: Dictionary = {
	"grain_store": "Later: the royal grain store feeds the Keep, and bread stays cheap in the market.",
	"road_levy": "Later: repaired roads speed every traveller through the White Keep.",
}

var week: int = 1
var week_timer: float = 0.0
var current_decree: String = ""
var chosen_week: int = 0
var pending_consequence: String = ""
var consequence_active: bool = false
var consequence_decree: String = ""

func _ready() -> void:
	load_state()

func attach(_game: Node) -> void:
	_refresh_ui()

func tick(delta: float) -> void:
	if delta <= 0.0:
		return
	week_timer += delta
	while week_timer >= WEEK_SECONDS:
		week_timer -= WEEK_SECONDS
		advance_week()

func decree_count() -> int:
	return DECREES.size()

func decrees() -> Array:
	return DECREES.keys()

func has_decree(id: String) -> bool:
	return DECREES.has(id)

func decree_name(id: String) -> String:
	if not DECREES.has(id):
		return ""
	return str(DECREES[id].get("name", ""))

func effect_text(id: String) -> String:
	if not DECREES.has(id):
		return ""
	return str(DECREES[id].get("effect", ""))

func current() -> String:
	return current_decree

func current_name() -> String:
	return decree_name(current_decree)

func can_choose_this_week() -> bool:
	return chosen_week < week

func choose_decree(id: String) -> bool:
	if not DECREES.has(id) or not can_choose_this_week():
		return false
	current_decree = id
	chosen_week = week
	pending_consequence = id if CONSEQUENCES.has(id) else ""
	consequence_active = false
	consequence_decree = ""
	save_state()
	_refresh_ui()
	return true

func advance_week() -> int:
	week += 1
	week_timer = 0.0
	if pending_consequence != "" and CONSEQUENCES.has(pending_consequence):
		consequence_active = true
		consequence_decree = pending_consequence
	pending_consequence = ""
	save_state()
	_refresh_ui()
	return week

func income_multiplier() -> float:
	return float(DECREES.get(current_decree, {}).get("income", 1.0))

func price_multiplier() -> float:
	return float(DECREES.get(current_decree, {}).get("price", 1.0))

func travel_speed_multiplier() -> float:
	return float(DECREES.get(current_decree, {}).get("speed", 1.0))

func gold_income(base_income: int = 10) -> int:
	return int(round(float(base_income) * income_multiplier()))

func district_price(base_price: int = 20) -> int:
	return int(round(float(base_price) * price_multiplier()))

func travel_speed(base_speed: float = 1.0) -> float:
	return base_speed * travel_speed_multiplier()

func consequence_line(id: String = "") -> String:
	var key: String = id if id != "" else consequence_decree
	return str(CONSEQUENCES.get(key, ""))

func has_consequence(id: String) -> bool:
	return CONSEQUENCES.has(id) and str(CONSEQUENCES[id]) != ""

func current_consequence_line() -> String:
	if not consequence_active:
		return ""
	return consequence_line(consequence_decree)

func journal_line() -> String:
	if current_decree == "":
		return "Court decree: none chosen this week (visit the decree desk in the Council Chamber)"
	var line: String = "Court decree: %s (%s)" % [decree_name(current_decree), effect_text(current_decree)]
	if consequence_active and current_consequence_line() != "":
		line += " - " + current_consequence_line()
	return line

func consequence_visible() -> bool:
	return consequence_active and current_consequence_line() != ""

func save_state() -> bool:
	var data: Dictionary = {
		"save_version": 1,
		"week": week,
		"week_timer": week_timer,
		"current_decree": current_decree,
		"chosen_week": chosen_week,
		"pending_consequence": pending_consequence,
		"consequence_active": consequence_active,
		"consequence_decree": consequence_decree,
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	return true

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		reset_state()
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		reset_state()
		return false
	apply_saved(json.data)
	return true

func apply_saved(d: Dictionary) -> void:
	week = max(1, int(d.get("week", 1)))
	week_timer = max(0.0, float(d.get("week_timer", 0.0)))
	var cur: String = str(d.get("current_decree", ""))
	current_decree = cur if DECREES.has(cur) else ""
	chosen_week = int(d.get("chosen_week", 0))
	var pend: String = str(d.get("pending_consequence", ""))
	pending_consequence = pend if CONSEQUENCES.has(pend) else ""
	consequence_active = bool(d.get("consequence_active", false))
	var cdec: String = str(d.get("consequence_decree", ""))
	consequence_decree = cdec if CONSEQUENCES.has(cdec) else ""
	_refresh_ui()

func reset_state() -> void:
	week = 1
	week_timer = 0.0
	current_decree = ""
	chosen_week = 0
	pending_consequence = ""
	consequence_active = false
	consequence_decree = ""
	_refresh_ui()

func _refresh_ui() -> void:
	WhiteKeep.call_module("ui", "refresh_decree_ui")

extends Node
## Sea travel: skiff purchase, three docks, short crossings and sea events.

const SAVE_PATH := "user://sea_travel.json"
const SAVE_VERSION := 1
const SKIFF_COST: int = 200
const CROSSING_TIME: float = 15.0
const EVENTS: Array = ["calm", "squall", "wreck"]
const DOCKS: Array = [
	{"id": "glass_pier", "name": "Glass Harbour Pier"},
	{"id": "rivercamp", "name": "Rivercamp Dock"},
	{"id": "lighthouse_isle", "name": "Lighthouse Isle"},
]

var owned: bool = false
var current_dock: String = "glass_pier"
var last_event: String = "calm"
var crossings: int = 0
var forced_event: String = ""

func _ready() -> void:
	load_state()

func reset() -> void:
	owned = false
	current_dock = "glass_pier"
	last_event = "calm"
	crossings = 0
	forced_event = ""

func skiff_cost() -> int:
	return SKIFF_COST

func has_skiff() -> bool:
	return owned

func owns_skiff() -> bool:
	return owned

func buy_skiff() -> bool:
	if owned:
		return false
	if GameManager.coin < SKIFF_COST:
		return false
	GameManager.coin -= SKIFF_COST
	owned = true
	save_state()
	return true

func dock_count() -> int:
	return DOCKS.size()

func docks() -> Array:
	return DOCKS.duplicate(true)

func dock_ids() -> Array:
	var ids: Array = []
	for d in DOCKS:
		ids.append(d["id"])
	return ids

func dock_names() -> Array:
	var names: Array = []
	for d in DOCKS:
		names.append(d["name"])
	return names

func has_dock(dock_id: String) -> bool:
	for d in DOCKS:
		if d["id"] == dock_id:
			return true
	return false

func dock_name(dock_id: String) -> String:
	for d in DOCKS:
		if d["id"] == dock_id:
			return d["name"]
	return ""

func dock_to(dock_id: String) -> bool:
	if not owned:
		return false
	if not has_dock(dock_id):
		return false
	current_dock = dock_id
	save_state()
	return true

func crossing_time() -> float:
	return CROSSING_TIME

func is_short_crossing() -> bool:
	return CROSSING_TIME <= 30.0

func set_next_event(event_name: String) -> bool:
	if not EVENTS.has(event_name):
		return false
	forced_event = event_name
	return true

func roll_event() -> String:
	if forced_event != "":
		var e: String = forced_event
		forced_event = ""
		return e
	return str(EVENTS[randi() % EVENTS.size()])

func cross() -> String:
	if not owned:
		return ""
	last_event = roll_event()
	crossings += 1
	save_state()
	return last_event

func cross_to(dock_id: String) -> String:
	if not owned or not has_dock(dock_id):
		return ""
	current_dock = dock_id
	return cross()

func event_names() -> Array:
	return EVENTS.duplicate()

func last_crossing() -> String:
	return last_event

func total_crossings() -> int:
	return crossings

func save_state() -> bool:
	var data: Dictionary = {
		"save_version": SAVE_VERSION,
		"owned": owned,
		"current_dock": current_dock,
		"last_event": last_event,
		"crossings": crossings,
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
	owned = bool(d.get("owned", owned))
	var cd: String = str(d.get("current_dock", current_dock))
	if has_dock(cd):
		current_dock = cd
	var le: String = str(d.get("last_event", last_event))
	if EVENTS.has(le):
		last_event = le
	crossings = int(d.get("crossings", crossings))
	return true
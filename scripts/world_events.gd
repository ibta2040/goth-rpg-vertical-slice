extends Node
## Random world events.

const EVENTS: Array = [
	{"id": "street_ambush", "name": "Street ambush", "reward": 15, "hint": "Ambush nearby", "end_state": "survived"},
	{"id": "lost_merchant", "name": "Lost merchant", "reward": 20, "hint": "Merchant needs help", "end_state": "helped"},
	{"id": "runaway_cart", "name": "Runaway cart", "reward": 10, "hint": "Cart is loose", "end_state": "stopped"},
	{"id": "pickpocket_chase", "name": "Pickpocket chase", "reward": 12, "hint": "Chase the thief", "end_state": "caught"},
	{"id": "street_singer", "name": "Street singer", "reward": 5, "hint": "Music in the street", "end_state": "listened"},
	{"id": "broken_cart_wheel", "name": "Broken cart wheel", "reward": 8, "hint": "Cart wheel broken", "end_state": "fixed"},
	{"id": "crying_child", "name": "Crying child", "reward": 6, "hint": "Child is crying", "end_state": "comforted"},
	{"id": "drunk_guard", "name": "Drunk guard", "reward": 7, "hint": "Guard is drunk", "end_state": "sobered"},
	{"id": "stray_dog", "name": "Stray dog", "reward": 9, "hint": "Dog is stray", "end_state": "fed"},
	{"id": "burning_stall", "name": "Burning stall", "reward": 25, "hint": "Stall is burning", "end_state": "extinguished"},
]

var active_event: String = ""
var active_district: String = ""
var event_timer: float = 0.0
var event_interval: float = 60.0
var hud_hint: String = ""
var last_reward: int = 0
var last_end_state: String = ""
const SAVE_PATH := "user://world_events.json"

func events() -> Array:
	return EVENTS

func event_count() -> int:
	return EVENTS.size()

func find(id: String) -> Dictionary:
	for e in EVENTS:
		if str(e.get("id", "")) == id:
			return e
	return {}

func reward_for(id: String) -> int:
	return int(find(id).get("reward", 0))

func end_state_for(id: String) -> String:
	return str(find(id).get("end_state", ""))

func hint_for(id: String) -> String:
	return str(find(id).get("hint", ""))

func start_event(id: String, district: String = "") -> bool:
	var e: Dictionary = find(id)
	if e.is_empty() or active_event != "":
		return false
	active_event = id
	active_district = district
	hud_hint = str(e.get("hint", ""))
	last_end_state = ""
	return true

func start_random_event(district: String = "") -> String:
	if active_event != "":
		return active_event
	var idx: int = int(Time.get_ticks_msec() % EVENTS.size())
	var id: String = str(EVENTS[idx].get("id", ""))
	if start_event(id, district):
		return id
	return ""

func end_event(result: String = "") -> bool:
	if active_event == "":
		return false
	var e: Dictionary = find(active_event)
	last_reward = int(e.get("reward", 0))
	last_end_state = result
	if result == "":
		last_end_state = str(e.get("end_state", ""))
	hud_hint = ""
	active_event = ""
	active_district = ""
	return true

func tick(delta: float) -> void:
	event_timer += delta
	if event_timer >= event_interval and active_event == "":
		event_timer = 0.0
		start_random_event("city")

func is_active() -> bool:
	return active_event != ""

func save_state() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"active_event": active_event, "active_district": active_district, "hud_hint": hud_hint}))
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
	active_event = str(d.get("active_event", ""))
	active_district = str(d.get("active_district", ""))
	hud_hint = str(d.get("hud_hint", ""))
	return true
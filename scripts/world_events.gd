extends Node
## Ten random world events.

const EVENTS: Dictionary = {
	"street_ambush": {"reward": 15, "end_state": "defeated", "hint": "Ambush in the street!"},
	"lost_merchant": {"reward": 20, "end_state": "helped", "hint": "A merchant is lost."},
	"runaway_cart": {"reward": 12, "end_state": "stopped", "hint": "A cart is running away!"},
	"pickpocket_chase": {"reward": 18, "end_state": "caught", "hint": "Chase the pickpocket!"},
	"street_singer": {"reward": 8, "end_state": "listened", "hint": "A singer draws a crowd."},
	"broken_cart_wheel": {"reward": 10, "end_state": "repaired", "hint": "A cart wheel is broken."},
	"crying_child": {"reward": 10, "end_state": "comforted", "hint": "A child is crying."},
	"drunk_guard": {"reward": 14, "end_state": "sobered", "hint": "A guard is drunk."},
	"stray_dog": {"reward": 6, "end_state": "befriended", "hint": "A stray dog wanders."},
	"burning_stall": {"reward": 25, "end_state": "extinguished", "hint": "A stall is burning!"},
}

var active_event: String = ""
var active_district: String = ""
var active: bool = false
var is_active_flag: bool = false
var hud_hint: String = ""
var last_reward: int = 0
var last_end_state: String = ""
var timer: float = 0.0

func event_count() -> int:
	return EVENTS.size()

func events() -> Array:
	return EVENTS.keys()

func reward_for(name: String) -> int:
	if EVENTS.has(name):
		return int(EVENTS[name].get("reward", 0))
	return 0

func end_state_for(name: String) -> String:
	if EVENTS.has(name):
		return str(EVENTS[name].get("end_state", ""))
	return ""

func hint_for(name: String) -> String:
	if EVENTS.has(name):
		return str(EVENTS[name].get("hint", ""))
	return ""

func start_event(name: String, district: String = "city") -> bool:
	if not EVENTS.has(name):
		return false
	active_event = name
	active_district = district
	active = true
	is_active_flag = true
	hud_hint = hint_for(name)
	return true

func is_active() -> bool:
	return is_active_flag

func end_event(end_state: String = "") -> bool:
	if not is_active_flag:
		return false
	last_reward = reward_for(active_event)
	last_end_state = end_state if end_state != "" else end_state_for(active_event)
	active = false
	is_active_flag = false
	active_event = ""
	hud_hint = ""
	return true
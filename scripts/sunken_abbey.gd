extends Node
## Sunken Abbey region: six rooms, tide gate and low tide window.

const DISTRICT_NAME: String = "Sunken Abbey"
const FAST_TRAVEL_LINK: String = "sunken_abbey"
const TIDE_WINDOW: float = 30.0
const ROOMS: Array = [
	{"id": "flooded_nave", "name": "Flooded Nave"},
	{"id": "crypt", "name": "Crypt"},
	{"id": "bell_tower", "name": "Bell Tower"},
	{"id": "drowned_garden", "name": "Drowned Garden"},
	{"id": "reliquary", "name": "Reliquary"},
	{"id": "tide_gate", "name": "Tide Gate"},
]

var current_room: String = "flooded_nave"
var low_tide: bool = false
var tide_gate_open: bool = false
var tide_timer: float = 0.0

func district_name() -> String:
	return DISTRICT_NAME

func room_count() -> int:
	return ROOMS.size()

func rooms() -> Array:
	var ids: Array = []
	for r in ROOMS:
		ids.append(r["id"])
	return ids

func room_names() -> Array:
	var names: Array = []
	for r in ROOMS:
		names.append(r["name"])
	return names

func has_room(room_id: String) -> bool:
	for r in ROOMS:
		if r["id"] == room_id:
			return true
	return false

func room_name(room_id: String) -> String:
	for r in ROOMS:
		if r["id"] == room_id:
			return r["name"]
	return ""

func connects_to_glass_harbour() -> bool:
	return true

func travel_from_glass_harbour() -> bool:
	current_room = "flooded_nave"
	return true

func travel_to_room(room_id: String) -> bool:
	if not has_room(room_id):
		return false
	if room_id == "tide_gate" and not tide_gate_open:
		return false
	current_room = room_id
	return true

func travel_back() -> bool:
	current_room = "flooded_nave"
	return true

func tide_window() -> float:
	return TIDE_WINDOW

func tide_window_remaining() -> float:
	return tide_timer

func tide_time_left() -> float:
	return tide_timer

func is_low_tide() -> bool:
	return low_tide

func is_tide_window_open() -> bool:
	return low_tide and tide_timer > 0.0

func tide_gate_accessible() -> bool:
	return tide_gate_open

func start_low_tide() -> bool:
	low_tide = true
	tide_gate_open = true
	tide_timer = TIDE_WINDOW
	return true

func open_tide_gate() -> bool:
	return start_low_tide()

func tick_tide(delta: float) -> void:
	if not low_tide:
		return
	tide_timer = max(0.0, tide_timer - max(0.0, delta))
	if tide_timer <= 0.0:
		end_low_tide()

func end_low_tide() -> void:
	low_tide = false
	tide_gate_open = false
	tide_timer = 0.0
	if current_room == "tide_gate":
		current_room = "reliquary"

func reset() -> void:
	current_room = "flooded_nave"
	low_tide = false
	tide_gate_open = false
	tide_timer = 0.0

func fast_travel_link() -> String:
	return FAST_TRAVEL_LINK

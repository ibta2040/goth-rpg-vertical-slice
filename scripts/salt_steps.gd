extends Node
## Salt Steps district: cliff pass, travel links, weather.

const DISTRICT_NAME: String = "Salt Steps"
const FAST_TRAVEL_LINK: String = "salt_steps"
const ROOMS: Array = [
	{"id": "lower_steps", "name": "Lower Steps"},
	{"id": "cliff_path", "name": "Cliff Path"},
	{"id": "wind_terrace", "name": "Wind Terrace"},
	{"id": "summit_gate", "name": "Summit Gate"},
]

var current_room: String = "lower_steps"

func district_name() -> String:
	return DISTRICT_NAME

func room_count() -> int:
	return ROOMS.size()

func rooms() -> Array:
	var ids: Array = []
	for r in ROOMS:
		ids.append(r["id"])
	return ids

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

func travel_to_room(room_id: String) -> bool:
	if not has_room(room_id):
		return false
	current_room = room_id
	return true

func travel_back() -> bool:
	return travel_to_room("lower_steps")

func connects_to_harbour_quarter() -> bool:
	return true

func connects_to_rivercamp() -> bool:
	return true

func connects_to_ashen_foothills() -> bool:
	return true

func travel_from_harbour_quarter() -> bool:
	return travel_to_room("lower_steps")

func travel_from_rivercamp() -> bool:
	return travel_to_room("cliff_path")

func apply_weather() -> void:
	if Weather:
		Weather.set_weather("snow")

func fast_travel_link() -> String:
	return FAST_TRAVEL_LINK

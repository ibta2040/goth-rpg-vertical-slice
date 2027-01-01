extends Node
## Glass Harbour district: six rooms, storm weather, travel links.

const DISTRICT_NAME: String = "Glass Harbour"
const FAST_TRAVEL_LINK: String = "glass_harbour"
const ROOMS: Array = [
	{"id": "fish_market", "name": "Fish Market"},
	{"id": "glassworks", "name": "Glassworks"},
	{"id": "pier", "name": "Pier"},
	{"id": "lighthouse_base", "name": "Lighthouse Base"},
	{"id": "warehouse", "name": "Warehouse"},
	{"id": "sea_gate", "name": "Sea Gate"},
]

var current_room: String = "pier"
var stormy: bool = true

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

func connects_to_harbour_quarter() -> bool:
	return true

func connects_to_rivercamp() -> bool:
	return true

func travel_from_harbour_quarter() -> bool:
	current_room = "pier"
	return true

func travel_from_rivercamp() -> bool:
	current_room = "sea_gate"
	return true

func travel_to_room(room_id: String) -> bool:
	if not has_room(room_id):
		return false
	current_room = room_id
	return true

func travel_back() -> bool:
	return travel_to_room("pier")

func apply_weather() -> void:
	if Weather:
		Weather.set_weather("storm")
		stormy = Weather.is_storm()

func is_stormy() -> bool:
	return stormy or (Weather != null and Weather.is_storm())

func current_room_name() -> String:
	return room_name(current_room)

func fast_travel_link() -> String:
	return FAST_TRAVEL_LINK

func connects_to_sunken_abbey() -> bool:
	return true

func connects_to_grey_fens() -> bool:
	return true

func travel_from_grey_fens() -> bool:
	current_room = "pier"
	return true

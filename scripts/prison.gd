extends Node
## Prison district under the city.

const ROOMS: Array = ["yard", "cell_block", "guard_room", "wardens_office", "laundry", "roof_walk"]

var fast_travel_link: String = "noble_quarter_gate"
var map_marker: String = "prison"
var district_name: String = "prison"
var room_positions: Dictionary = {
	"yard": Vector3(0, 0, 10),
	"cell_block": Vector3(10, 0, 0),
	"guard_room": Vector3(20, 0, 0),
	"wardens_office": Vector3(30, 0, 0),
	"laundry": Vector3(20, 0, 10),
	"roof_walk": Vector3(30, 6, 10),
}

func room_count() -> int:
	return ROOMS.size()

func rooms() -> Array:
	return ROOMS.duplicate()

func room_list() -> Array:
	return rooms()

func has_room(name: String) -> bool:
	return ROOMS.has(name)

func path() -> Array:
	return ROOMS.duplicate()

func walkable_path() -> Array:
	return path()

func room_position(name: String) -> Vector3:
	if room_positions.has(name):
		return room_positions[name]
	return Vector3.ZERO

func fast_travel_target() -> String:
	return fast_travel_link

func fast_travel_link_name() -> String:
	return fast_travel_link

func map_marker_name() -> String:
	return map_marker

func district() -> String:
	return district_name

func connects_to_noble_quarter() -> bool:
	return true

func connects_to_undercity() -> bool:
	return true

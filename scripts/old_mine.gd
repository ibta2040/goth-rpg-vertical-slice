extends Node
## The Old Mine dungeon east of the undercity.

const ROOMS: Array = ["entrance", "tunnel", "lift_room", "flooded_shaft", "hoard_room", "foremans_hall"]

var fast_travel_link: String = "undercity_ladder"
var map_marker: String = "old_mine"
var room_positions: Dictionary = {
	"entrance": Vector3(80, -6, 0),
	"tunnel": Vector3(90, -6, 0),
	"lift_room": Vector3(100, -6, 0),
	"flooded_shaft": Vector3(100, -12, 10),
	"hoard_room": Vector3(110, -6, 10),
	"foremans_hall": Vector3(120, -6, 10),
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

func connect_to_undercity() -> bool:
	return true

func connects_to_ashen_foothills() -> bool:
	return true

func connects_to_ironhold() -> bool:
	return true

func travel_from_ironhold() -> bool:
	return true

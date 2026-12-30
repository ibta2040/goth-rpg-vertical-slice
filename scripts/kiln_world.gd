extends Node

const ROOMS := ["ash_yard", "mould_room", "firing_floor", "coal_store", "overseer_office"]
const PATH := ["ash_yard", "mould_room", "firing_floor", "coal_store", "overseer_office"]
const DISTRICT := "kiln"

var _positions := {
	"ash_yard": Vector3(0, 0, 0),
	"mould_room": Vector3(8, 0, 0),
	"firing_floor": Vector3(16, 0, 0),
	"coal_store": Vector3(24, 0, 0),
	"overseer_office": Vector3(32, 0, 0)
}

func room_count() -> int:
	return ROOMS.size()

func rooms() -> Array:
	return ROOMS.duplicate()

func has_room(name: String) -> bool:
	return ROOMS.has(name)

func path() -> Array:
	return PATH.duplicate()

func walkable_path() -> Array:
	return path()

func room_position(name: String) -> Vector3:
	if _positions.has(name):
		return _positions[name]
	return Vector3.ZERO

func fast_travel_target() -> String:
	return "city_plaza"

func map_marker_name() -> String:
	return "kiln"

func district() -> String:
	return DISTRICT

func connects_to_plaza() -> bool:
	return true

func connects_to_city() -> bool:
	return true
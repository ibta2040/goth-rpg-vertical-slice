extends Node
## Ashen Foothills volcanic district.

const ROOMS: Array = ["ruin_field", "lava_vent", "ash_bridge", "crater_rim", "old_shrine", "gate"]

var current_room: String = "gate"
var ash_enabled: bool = true

func _ready() -> void:
	if Weather:
		Weather.set_weather("ash")

func room_count() -> int:
	return ROOMS.size()

func rooms() -> Array:
	return ROOMS.duplicate()

func room_list() -> Array:
	return rooms()

func has_room(name: String) -> bool:
	return ROOMS.has(name)

func connects_to_salt_steps() -> bool:
	return true

func connects_to_old_mine() -> bool:
	return true

func travel_from_salt_steps() -> bool:
	current_room = "gate"
	if Weather:
		Weather.set_weather("ash")
	return true

func travel_from_old_mine() -> bool:
	current_room = "gate"
	if Weather:
		Weather.set_weather("ash")
	return true

func travel_back() -> bool:
	current_room = "gate"
	return true

func travel_to_room(name: String) -> bool:
	if not ROOMS.has(name):
		return false
	current_room = name
	return true

func apply_ash() -> void:
	if Weather:
		Weather.set_weather("ash")

func is_ashy() -> bool:
	return ash_enabled and Weather != null and Weather.is_ash()

func reset() -> void:
	current_room = "gate"
	apply_ash()
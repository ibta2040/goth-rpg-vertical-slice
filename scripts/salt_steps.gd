extends Node
## Salt Steps mountain pass district.

const ROOMS: Array = ["switchback", "rope_bridge", "shrine", "watch_post", "summit_gate"]

var current_room: String = "switchback"
var snow_enabled: bool = true

func _ready() -> void:
	if Weather:
		Weather.set_weather("snow")

func room_count() -> int:
	return ROOMS.size()

func rooms() -> Array:
	return ROOMS.duplicate()

func has_room(name: String) -> bool:
	return ROOMS.has(name)

func connects_to_noble() -> bool:
	return true

func connects_to_kiln() -> bool:
	return true

func travel_from_noble() -> bool:
	current_room = "switchback"
	if Weather:
		Weather.set_weather("snow")
	return true

func travel_from_kiln() -> bool:
	current_room = "switchback"
	if Weather:
		Weather.set_weather("snow")
	return true

func travel_back() -> bool:
	current_room = "switchback"
	return true

func travel_to_room(name: String) -> bool:
	if not ROOMS.has(name):
		return false
	current_room = name
	return true

func is_snowy() -> bool:
	return snow_enabled and Weather != null and Weather.is_snow()

func apply_snow() -> void:
	if Weather:
		Weather.set_weather("snow")

func reset() -> void:
	current_room = "switchback"
	apply_snow()

func connects_to_ashen_foothills() -> bool:
	return true
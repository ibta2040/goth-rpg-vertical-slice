extends Node
## Escape heat in restricted prison rooms.

var heat: float = 0.0
var max_heat: float = 100.0
var calm_threshold: float = 30.0
var watched_threshold: float = 70.0
var restricted_seen_heat: float = 25.0
var hide_reduction: float = 30.0
var hiding_spots: Array = ["laundry", "roof_walk"]

func heat_value() -> float:
	return heat

func stage() -> String:
	if heat >= watched_threshold:
		return "hunted"
	if heat >= calm_threshold:
		return "watched"
	return "calm"

func is_calm() -> bool:
	return stage() == "calm"

func is_watched() -> bool:
	return stage() == "watched"

func is_hunted() -> bool:
	return stage() == "hunted"

func stages() -> Array:
	return ["calm", "watched", "hunted"]

func seen_in_restricted_room() -> void:
	heat = clampf(heat + restricted_seen_heat, 0.0, max_heat)

func heat_multiplier() -> float:
	if GameManager.inventory.has("pale_envoy_cloak"):
		return 0.5
	return 1.0

func cloak_reduces_heat() -> bool:
	return true

func add_heat(amount: float) -> void:
	heat = clampf(heat + amount * heat_multiplier(), 0.0, max_heat)

func hide_in(spot: String) -> bool:
	if not hiding_spots.has(spot):
		return false
	heat = clampf(heat - hide_reduction, 0.0, max_heat)
	return true

func hiding_spot_count() -> int:
	return hiding_spots.size()

func has_hiding_spot(spot: String) -> bool:
	return hiding_spots.has(spot)

func hunt_timeout() -> String:
	heat = 0.0
	return "yard"

func reset() -> void:
	heat = 0.0
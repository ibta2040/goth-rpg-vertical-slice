extends Node
## Sewer line under the city.

const TUNNELS: Array = ["wet_tunnel", "junction", "outfall"]

var fast_travel_link: String = "harbour"
var map_marker: String = "sewers"
var district_name: String = "sewers"
var water_slow: float = 0.15
var water_speed_multiplier: float = 0.85
var grates: Array = ["drain_grate_a", "drain_grate_b"]
var lever_pulled: bool = false

func tunnel_count() -> int:
	return TUNNELS.size()

func tunnels() -> Array:
	return TUNNELS.duplicate()

func tunnel_list() -> Array:
	return tunnels()

func has_tunnel(name: String) -> bool:
	return TUNNELS.has(name)

func linked_tunnels() -> Array:
	return tunnels()

func path() -> Array:
	return tunnels()

func fast_travel_target() -> String:
	return fast_travel_link

func fast_travel_link_name() -> String:
	return fast_travel_link

func map_marker_name() -> String:
	return map_marker

func district() -> String:
	return district_name

func water_slow_amount() -> float:
	return water_slow

func speed_multiplier() -> float:
	return water_speed_multiplier

func grate_count() -> int:
	return grates.size()

func grate_list() -> Array:
	return grates.duplicate()

func has_grate(name: String) -> bool:
	return grates.has(name)

func pull_lever() -> bool:
	lever_pulled = true
	return lever_pulled

func lever_state() -> bool:
	return lever_pulled

func is_grate_open(name: String) -> bool:
	if not grates.has(name):
		return false
	return lever_pulled

func reset_lever() -> void:
	lever_pulled = false

extends Node
## Traps in the Old Mine.

const TRAPS: Array = ["spike_floor", "falling_rock", "gas_vent"]

var disarm_times: Dictionary = {"spike_floor": 1.0, "falling_rock": 1.2, "gas_vent": 1.0}
var damage_values: Dictionary = {"spike_floor": 12.0, "falling_rock": 18.0, "gas_vent": 8.0}
var disarmed: Dictionary = {}

func trap_count() -> int:
	return TRAPS.size()

func traps() -> Array:
	return TRAPS.duplicate()

func has_trap(name: String) -> bool:
	return TRAPS.has(name)

func warning(trap: String) -> String:
	var key: String = "trap_" + trap + "_warning"
	if MineStrings and MineStrings.has(key):
		return MineStrings.value(key)
	return key

func damage(trap: String) -> float:
	return float(damage_values.get(trap, 0.0))

func damage_for(trap: String) -> float:
	return damage(trap)

func disarm_time(trap: String) -> float:
	return float(disarm_times.get(trap, 1.0))

func can_disarm(trap: String) -> bool:
	return TRAPS.has(trap)

func disarm(trap: String, hold_time: float = 0.0) -> bool:
	if not TRAPS.has(trap):
		return false
	if hold_time < disarm_time(trap):
		return false
	disarmed[trap] = true
	return true

func is_disarmed(trap: String) -> bool:
	return bool(disarmed.get(trap, false))

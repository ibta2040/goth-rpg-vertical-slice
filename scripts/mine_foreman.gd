extends Node
## Mini boss in the foreman's hall.

var max_health: float = 100.0
var health: float = 100.0
var phase: int = 1
var phase_count_value: int = 2
var summon_count_value: int = 2
var summoned: Array = []
var summoned_count: int = 0

func phase_count() -> int:
	return phase_count_value

func current_phase() -> int:
	return phase

func phase_value() -> int:
	return phase

func take_damage(amount: float) -> void:
	health = max(0.0, health - amount)
	if health <= max_health * 0.5:
		phase = 2

func is_phase_two() -> bool:
	return phase == 2

func summon_miners() -> Array:
	summoned.clear()
	for i in range(summon_count_value):
		summoned.append("miner_" + str(i))
	summoned_count = summoned.size()
	return summoned.duplicate()

func summons() -> Array:
	return summoned.duplicate()

func summoned_miners() -> Array:
	return summons()

func summon_count() -> int:
	return summon_count_value

func reset() -> void:
	health = max_health
	phase = 1
	summoned.clear()
	summoned_count = 0
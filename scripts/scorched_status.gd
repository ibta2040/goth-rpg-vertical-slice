extends Node
## Scorched status: burns over time and is cleared by water.

var scorched: bool = false
var scorch_amount: float = 0.0
var max_scorch: float = 100.0
var damage_per_second: float = 5.0
var scorch_duration: float = 5.0
var scorch_timer: float = 0.0
var tick_damage: float = 0.0

func value() -> float:
	return scorch_amount

func amount() -> float:
	return scorch_amount

func scorched_value() -> float:
	return scorch_amount

func is_scorched() -> bool:
	return scorched or scorch_amount > 0.0

func scorch() -> bool:
	apply_scorch(max_scorch)
	return true

func apply_scorch(amount: float) -> void:
	scorch_amount = clampf(scorch_amount + amount, 0.0, max_scorch)
	scorched = scorch_amount > 0.0
	if scorched:
		scorch_timer = scorch_duration

func add_scorch(amount: float) -> void:
	apply_scorch(amount)

func set_scorch(amount: float) -> void:
	scorch_amount = clampf(amount, 0.0, max_scorch)
	scorched = scorch_amount > 0.0
	if scorched:
		scorch_timer = scorch_duration

func burns_over_time() -> bool:
	return is_scorched()

func tick(delta: float) -> float:
	if not is_scorched():
		tick_damage = 0.0
		return 0.0
	scorch_timer = max(0.0, scorch_timer - delta)
	scorch_amount = clampf(scorch_amount - delta * 18.0, 0.0, max_scorch)
	tick_damage = damage_per_second * delta
	if scorch_timer <= 0.0 or scorch_amount <= 0.0:
		clear()
	return tick_damage

func tick_scorch(delta: float) -> float:
	return tick(delta)

func clear() -> void:
	scorched = false
	scorch_amount = 0.0
	scorch_timer = 0.0
	tick_damage = 0.0

func clear_scorch() -> void:
	clear()

func clear_by_water() -> bool:
	clear()
	return true

func water_clear() -> bool:
	return clear_by_water()

func clear_in_water() -> bool:
	return clear_by_water()

func reset() -> void:
	clear()
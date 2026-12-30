extends Node
## Chilled status: slows movement and shortens stamina.

var chilled: bool = false
var chill_amount: float = 0.0
var max_chill: float = 100.0
var chill_duration: float = 5.0
var chill_timer: float = 0.0
var movement_multiplier_value: float = 0.5
var stamina_multiplier_value: float = 0.5

func value() -> float:
	return chill_amount

func amount() -> float:
	return chill_amount

func chilled_value() -> float:
	return chill_amount

func is_chilled() -> bool:
	return chilled or chill_amount > 0.0

func is_chill() -> bool:
	return is_chilled()

func chill() -> bool:
	apply_chill(max_chill)
	return true

func apply_chill(amount: float) -> void:
	chill_amount = clampf(chill_amount + amount, 0.0, max_chill)
	chilled = chill_amount > 0.0
	if chilled:
		chill_timer = chill_duration

func add_chill(amount: float) -> void:
	apply_chill(amount)

func set_chill(amount: float) -> void:
	chill_amount = clampf(amount, 0.0, max_chill)
	chilled = chill_amount > 0.0
	if chilled:
		chill_timer = chill_duration

func apply(amount: float) -> void:
	apply_chill(amount)

func tick(delta: float) -> void:
	if not is_chilled():
		return
	chill_timer = max(0.0, chill_timer - delta)
	chill_amount = clampf(chill_amount - delta * 20.0, 0.0, max_chill)
	if chill_timer <= 0.0 or chill_amount <= 0.0:
		clear()

func tick_chill(delta: float) -> void:
	tick(delta)

func clear() -> void:
	chilled = false
	chill_amount = 0.0
	chill_timer = 0.0

func clear_chill() -> void:
	clear()

func clear_by_fire() -> bool:
	clear()
	return true

func clear_by_fire_source() -> bool:
	return clear_by_fire()

func fire_source_clear() -> bool:
	return clear_by_fire()

func clear_by_drink() -> bool:
	clear()
	return true

func clear_by_warm_drink() -> bool:
	return clear_by_drink()

func warm_drink_clear() -> bool:
	return clear_by_drink()

func movement_multiplier() -> float:
	if is_chilled():
		return movement_multiplier_value
	return 1.0

func move_speed_multiplier() -> float:
	return movement_multiplier()

func stamina_duration() -> float:
	if is_chilled():
		return stamina_multiplier_value
	return 1.0

func stamina_multiplier() -> float:
	return stamina_duration()

func slows_movement() -> bool:
	return is_chilled()

func shortens_stamina() -> bool:
	return is_chilled()

func reset() -> void:
	clear()
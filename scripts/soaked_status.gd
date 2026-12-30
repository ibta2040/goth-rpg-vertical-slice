extends Node
## Soaked status: slows climbing and is cleared by a warm fire.

const CLIMB_MULTIPLIER: float = 0.5
const MAX_SOAK: float = 100.0
const DRY_TIME: float = 30.0

var soaked: bool = false
var soak_amount: float = 0.0
var soak_timer: float = 0.0

func reset() -> void:
	clear()

func value() -> float:
	return soak_amount

func amount() -> float:
	return soak_amount

func soaked_value() -> float:
	return soak_amount

func is_soaked() -> bool:
	return soaked or soak_amount > 0.0

func soak(amount: float = MAX_SOAK) -> bool:
	apply_soak(amount)
	return true

func apply_soak(amount: float) -> void:
	soak_amount = clampf(soak_amount + amount, 0.0, MAX_SOAK)
	soaked = soak_amount > 0.0
	if soaked:
		soak_timer = DRY_TIME

func add_soak(amount: float) -> void:
	apply_soak(amount)

func set_soak(amount: float) -> void:
	soak_amount = clampf(amount, 0.0, MAX_SOAK)
	soaked = soak_amount > 0.0
	if soaked:
		soak_timer = DRY_TIME

func climb_speed_multiplier() -> float:
	if is_soaked():
		return CLIMB_MULTIPLIER
	return 1.0

func climb_multiplier() -> float:
	return climb_speed_multiplier()

func slows_climbing() -> bool:
	return is_soaked()

func climb_slowed() -> bool:
	return is_soaked()

func climb_speed(base_speed: float) -> float:
	return base_speed * climb_speed_multiplier()

func tick(delta: float) -> void:
	if not is_soaked():
		return
	soak_timer = max(0.0, soak_timer - delta)
	if soak_timer <= 0.0:
		clear()

func clear() -> void:
	soaked = false
	soak_amount = 0.0
	soak_timer = 0.0

func clear_soak() -> void:
	clear()

func clear_by_warm_fire() -> bool:
	clear()
	return true

func warm_fire_clear() -> bool:
	return clear_by_warm_fire()

func clear_in_warm_fire() -> bool:
	return clear_by_warm_fire()
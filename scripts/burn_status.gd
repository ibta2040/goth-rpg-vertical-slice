extends Node
## Burn status: damage over time, cleared by water or ash yard.

var burn: float = 0.0
var max_burn: float = 100.0
var burn_damage_per_second: float = 4.0
var tick_damage: float = 0.0

func burn_value() -> float:
	return burn

func value() -> float:
	return burn

func amount() -> float:
	return burn

func is_burning() -> bool:
	return burn > 0.0

func is_burned() -> bool:
	return is_burning()

func is_on_fire() -> bool:
	return is_burning()

func apply_burn(amount: float) -> void:
	burn = clampf(burn + amount, 0.0, max_burn)

func add_burn(amount: float) -> void:
	apply_burn(amount)

func set_burn(amount: float) -> void:
	burn = clampf(amount, 0.0, max_burn)

func tick(delta: float) -> float:
	if burn <= 0.0:
		return 0.0
	burn = clampf(burn - delta * 10.0, 0.0, max_burn)
	tick_damage = burn_damage_per_second * delta
	return tick_damage

func damage_this_tick(delta: float) -> float:
	return burn_damage_per_second * delta

func clear_burn() -> void:
	burn = 0.0

func clear() -> void:
	clear_burn()

func clear_by_water() -> bool:
	burn = 0.0
	return true

func clear_in_water() -> bool:
	return clear_by_water()

func water_clear() -> bool:
	return clear_by_water()

func roll_in_ash_yard() -> bool:
	burn = 0.0
	return true

func roll_in_ash() -> bool:
	return roll_in_ash_yard()

func clear_by_rolling() -> bool:
	return roll_in_ash_yard()

func reset() -> void:
	burn = 0.0
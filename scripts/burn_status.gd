extends Node

var _burn: float = 0.0

func burn_value() -> float:
	return _burn

func is_burning() -> bool:
	return _burn > 0.0

func apply_burn(amount: float) -> void:
	_burn += amount
	if _burn < 0.0:
		_burn = 0.0

func tick(delta: float) -> float:
	var dmg := _burn * delta * 0.1
	_burn = max(0.0, _burn - delta * 10.0)
	return dmg

func clear_by_water() -> bool:
	_burn = 0.0
	return true

func roll_in_ash_yard() -> bool:
	_burn = 0.0
	return true

func reset() -> void:
	_burn = 0.0
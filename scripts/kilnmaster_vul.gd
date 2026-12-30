extends Node

const PHASES := 3
const PHASE_HEALTH := [110.0, 110.0, 110.0]
const COAL_BURST := 18.0
const UNIQUE_DROP := "kilnmaster_vul_hammer"

var _phase := 1
var _health := 330.0
var _burning_patch := false
var _summoned := 0

func reset() -> void:
	_phase = 1
	_health = 330.0
	_burning_patch = false
	_summoned = 0

func phase_count() -> int:
	return PHASES

func current_phase() -> int:
	return _phase

func is_phase_two() -> bool:
	return _phase == 2

func is_phase_three() -> bool:
	return _phase == 3

func take_damage(amount: float) -> void:
	_health -= amount
	if _health <= 220.0 and _phase == 1:
		_phase = 2
	if _health <= 110.0 and _phase == 2:
		_phase = 3

func coal_burst() -> float:
	_burning_patch = true
	return COAL_BURST

func has_burning_patch() -> bool:
	return _burning_patch

func summon_ash_hounds() -> Array:
	_summoned += 2
	return ["ash_hound", "ash_hound"]

func summoned_count() -> int:
	return _summoned

func unique_drop_item() -> String:
	return UNIQUE_DROP

func on_defeat() -> Array:
	return [UNIQUE_DROP, "coal", "trophy"]
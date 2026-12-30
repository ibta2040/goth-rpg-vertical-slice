extends Node
## Pale Envoy boss.

const SAVE_PATH := "user://pale_envoy.json"
const PHASES: int = 3
const PHASE_TWO_THRESHOLD: float = 120.0
const PHASE_THREE_THRESHOLD: float = 60.0
const UNIQUE_DROP: String = "pale_envoy_cloak"

var health: float = 180.0
var max_health: float = 180.0
var phase: int = 1
var defeated: bool = false
var guards: Array = []

func _ready() -> void:
	reset()

func reset() -> void:
	health = max_health
	phase = 1
	defeated = false
	guards.clear()

func phase_count() -> int:
	return PHASES

func take_damage(amount: float) -> void:
	if defeated:
		return
	health = max(0.0, health - amount)
	if health <= PHASE_THREE_THRESHOLD and phase < 3:
		phase = 3
	elif health <= PHASE_TWO_THRESHOLD and phase < 2:
		phase = 2
	if health <= 0.0:
		defeated = true

func is_phase_two() -> bool:
	return phase >= 2

func is_phase_three() -> bool:
	return phase >= 3

func current_phase() -> int:
	return phase

func buy_guards() -> Array:
	guards = ["envoy_guard_1", "envoy_guard_2"]
	return guards.duplicate()

func guard_count() -> int:
	return guards.size()

func unique_drop_item() -> String:
	return UNIQUE_DROP

func cloak_item() -> String:
	return UNIQUE_DROP

func reduces_heat_gain() -> bool:
	return true

func heat_gain_multiplier() -> float:
	return 0.5

func on_defeat() -> Array:
	defeated = true
	return [UNIQUE_DROP]

func is_defeated() -> bool:
	return defeated

func smoke() -> bool:
	return true

func blinds_hud() -> bool:
	return true
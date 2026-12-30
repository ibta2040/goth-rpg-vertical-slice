extends Node
## Boss: the Collector in the noble quarter.

var health: float = 100.0
var max_health: float = 100.0
var phase: int = 1
var guards_called: bool = false
var result: String = ""
var warning_time: float = 1.5

func start_fight() -> void:
	health = max_health
	phase = 1
	guards_called = false
	result = ""

func take_damage(amount: float) -> void:
	health = max(0.0, health - amount)
	if health <= 0.0:
		result = "win"
		return
	if health < max_health * 0.5 and not guards_called:
		guards_called = true
		call_guards()
	update_phase()

func update_phase() -> void:
	if health < max_health * 0.5:
		phase = 3
	elif health < max_health * 0.8:
		phase = 2
	else:
		phase = 1

func telegraph(phase_number: int) -> String:
	match phase_number:
		1:
			return "cane swing"
		2:
			return "coin throw warning"
		3:
			return "guard call"
	return ""

func current_telegraph() -> String:
	return telegraph(phase)

func cane_swing() -> String:
	return "slow cane swing"

func coin_throw_warning() -> float:
	return warning_time

func coin_throw_land() -> int:
	return 10

func call_guards() -> int:
	return 2

func resolve(outcome: String) -> String:
	if outcome == "win" or outcome == "loss" or outcome == "draw":
		result = outcome
	return result
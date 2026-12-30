extends Node
## Siege of the plaza.

var faction: String = ""
var wave: int = 0
var total_waves: int = 3
var ally_health: float = 100.0
var max_ally_health: float = 100.0
var result: String = ""

func start(fac: String) -> void:
	faction = fac
	wave = 0
	ally_health = 100.0
	result = ""

func next_wave() -> int:
	if wave < total_waves:
		wave += 1
	return wave

func damage_ally(amount: float) -> void:
	ally_health = max(0.0, ally_health - amount)
	if ally_health <= 0.0 and result == "":
		result = "loss"

func resolve(end: String) -> String:
	if end != "win" and end != "loss" and end != "draw":
		return result
	result = end
	return result

func is_over() -> bool:
	return result != ""

func ally_bar() -> float:
	return ally_health / max_ally_health
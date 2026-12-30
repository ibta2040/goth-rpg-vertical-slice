extends Node
## Gate Warden boss.

var health: float = 150.0
var phase: int = 1
var shield_up: bool = false
var shield_warning: String = "shield rising"
var result: String = ""

func start_fight() -> void:
	health = 150.0
	phase = 1
	shield_up = false
	result = ""

func take_damage(amount: float) -> void:
	if shield_up:
		return
	health -= amount
	if health <= 112 and phase == 1:
		phase = 2
	if health <= 75 and phase == 2:
		phase = 3
		shield_up = true
	if health <= 37 and phase == 3:
		phase = 4
		shield_up = false

func raise_shield() -> void:
	shield_up = true

func break_shield(companion_ability: String) -> bool:
	if companion_ability != "fast row" and companion_ability != "lyra_attention":
		return false
	shield_up = false
	return true

func current_telegraph() -> String:
	if phase == 3 and shield_up:
		return shield_warning
	if phase == 1:
		return "gate slam"
	if phase == 2:
		return "chain pull"
	if phase == 4:
		return "final charge"
	return "idle"

func resolve(end: String) -> String:
	if end != "win" and end != "loss" and end != "draw":
		return result
	result = end
	return result
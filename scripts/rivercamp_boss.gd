extends Node
## River Pirate Captain boss.

var health: float = 120.0
var phase: int = 1
var guards_called: bool = false
var plank_dropped: bool = false
var result: String = ""

func start_fight() -> void:
	health = 120.0
	phase = 1
	guards_called = false
	plank_dropped = false
	result = ""

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 80 and phase == 1:
		phase = 2
	if health <= 40 and phase == 2:
		phase = 3
		guards_called = true

func current_telegraph() -> String:
	if phase == 1:
		return "hook swing"
	if phase == 2:
		return "plank stomp warning"
	return "guard call"

func plank_hazard() -> bool:
	plank_dropped = true
	return plank_dropped

func resolve(end: String) -> String:
	if end != "win" and end != "loss" and end != "draw":
		return ""
	result = end
	return result
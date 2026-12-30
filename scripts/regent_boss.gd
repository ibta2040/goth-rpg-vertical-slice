extends Node
## Regent final boss.

var health: float = 250.0
var phase: int = 1
var ally_helped: bool = false
var result: String = ""

const WARNINGS: Dictionary = {
	1: "blade sweep",
	2: "throne charge",
	3: "guard summons",
	4: "poison mist",
	5: "final decree",
}

func start_fight() -> void:
	health = 250.0
	phase = 1
	ally_helped = false
	result = ""

func start() -> void:
	start_fight()

func take_damage(amount: float) -> void:
	if result != "":
		return
	health -= amount
	if health <= 200 and phase == 1:
		phase = 2
	if health <= 150 and phase == 2:
		phase = 3
	if health <= 100 and phase == 3:
		phase = 4
	if health <= 50 and phase == 4:
		phase = 5

func damage(amount: float) -> void:
	take_damage(amount)

func current_warning() -> String:
	return str(WARNINGS.get(phase, "idle"))

func current_telegraph() -> String:
	return current_warning()

func warning() -> String:
	return current_warning()

func phase_warning() -> String:
	return current_warning()

func ally_help(faction: String = "") -> bool:
	if faction != "" and not HouseWar.factions().has(faction) and faction != Act3Quests.chosen():
		return false
	ally_helped = true
	return true

func trigger_ally_help(faction: String = "") -> bool:
	return ally_help(faction)

func help_from_ally(faction: String = "") -> bool:
	return ally_help(faction)

func has_ally_help() -> bool:
	return ally_helped

func resolve(end: String) -> String:
	if end != "win" and end != "loss" and end != "draw":
		return result
	result = end
	return result
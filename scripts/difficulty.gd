extends Node
## Difficulty scaling.

var difficulty: String = "Normal"

func set_difficulty(value: String) -> bool:
	if value != "Easy" and value != "Normal" and value != "Hard" and value != "Hard+":
		return false
	difficulty = value
	if GameManager:
		GameManager.difficulty = value
	return true

func enemy_health_multiplier() -> float:
	match difficulty:
		"Easy":
			return 0.8
		"Hard":
			return 1.3
		"Hard+":
			return 1.6
	return 1.0

func enemy_damage_multiplier() -> float:
	match difficulty:
		"Easy":
			return 0.8
		"Hard":
			return 1.3
		"Hard+":
			return 1.6
	return 1.0

func fine_multiplier() -> float:
	match difficulty:
		"Easy":
			return 0.8
		"Hard":
			return 1.2
		"Hard+":
			return 1.4
	return 1.0

func reward_multiplier() -> float:
	match difficulty:
		"Easy":
			return 1.2
		"Hard":
			return 0.9
		"Hard+":
			return 0.8
	return 1.0

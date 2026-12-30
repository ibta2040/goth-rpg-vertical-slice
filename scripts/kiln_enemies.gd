extends Node
## Kiln enemy types.

const ENEMIES: Dictionary = {
	"ash_hound": {"fast": true, "lunges": true, "speed": 4.5, "damage": 8.0, "lunge_damage": 16.0, "heavy": false},
	"kiln_smith": {"fast": false, "lunges": false, "speed": 1.2, "damage": 12.0, "lunge_damage": 0.0, "heavy": true, "hammer_damage": 35.0},
}

const ELITES: Dictionary = {
	"ash_hound": "swift",
	"kiln_smith": "armoured",
}

func enemy_count() -> int:
	return ENEMIES.size()

func enemies() -> Array:
	return ENEMIES.keys()

func has_enemy(name: String) -> bool:
	return ENEMIES.has(name)

func is_fast(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("fast", false))

func lunges(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("lunges", false))

func heavy(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("heavy", false))

func speed(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("speed", 0.0))

func damage(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("damage", 0.0))

func lunge_damage(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("lunge_damage", 0.0))

func hammer_damage(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("hammer_damage", 0.0))

func elite_count() -> int:
	return ELITES.size()

func elites() -> Dictionary:
	return ELITES.duplicate()

func elite_for(enemy: String) -> String:
	return enemy + "_elite"

func elite_modifier(enemy: String) -> String:
	if not ELITES.has(enemy):
		return ""
	return str(ELITES[enemy])

func has_elite(enemy: String) -> bool:
	return ELITES.has(enemy)
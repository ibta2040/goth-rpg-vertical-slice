extends Node

const ENEMIES := {
	"ash_hound": {"fast": true, "lunge": true, "speed": 9.0, "damage": 6.0, "lunge_damage": 12.0},
	"kiln_smith": {"heavy": true, "hammer": true, "speed": 2.5, "damage": 14.0, "hammer_damage": 22.0}
}

const ELITES := {
	"ash_hound": "swift",
	"kiln_smith": "armoured"
}

func enemy_count() -> int:
	return ENEMIES.size()

func has_enemy(name: String) -> bool:
	return ENEMIES.has(name)

func is_fast(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return ENEMIES[name].get("fast", false)

func lunges(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return ENEMIES[name].get("lunge", false)

func heavy(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return ENEMIES[name].get("heavy", false)

func speed(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return ENEMIES[name].get("speed", 0.0)

func damage(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return ENEMIES[name].get("damage", 0.0)

func lunge_damage(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return ENEMIES[name].get("lunge_damage", 0.0)

func hammer_damage(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return ENEMIES[name].get("hammer_damage", 0.0)

func elite_count() -> int:
	return ELITES.size()

func has_elite(name: String) -> bool:
	return ELITES.has(name)

func elite_modifier(name: String) -> String:
	if not ELITES.has(name):
		return ""
	return ELITES[name]
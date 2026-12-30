extends Node
## Rivercamp enemy types.

const ENEMIES: Dictionary = {
	"river_pirate": {"health": 30, "speed": 2.0, "special": "hook throw", "warning": "raises hook"},
	"eel_swarm": {"health": 8, "speed": 4.0, "special": "fast dash", "warning": "ripples water", "count": 3},
	"camp_brute": {"health": 60, "speed": 1.0, "special": "knockback", "warning": "stomps ground"},
}

func enemy_types() -> Array:
	return ENEMIES.keys()

func get_enemy(type: String) -> Dictionary:
	if ENEMIES.has(type):
		return ENEMIES[type]
	return {}

func special_move(type: String) -> String:
	return str(get_enemy(type).get("special", ""))

func warning(type: String) -> String:
	return str(get_enemy(type).get("warning", ""))

func count(type: String) -> int:
	return int(get_enemy(type).get("count", 1))

func health(type: String) -> int:
	return int(get_enemy(type).get("health", 0))
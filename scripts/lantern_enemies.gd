extends Node
## Lantern Row enemy types.

const ENEMIES: Dictionary = {
	"lamp_thief": {"fast": true, "steals_gold": true, "runs": true, "speed": 4.5, "damage": 6.0, "steal_amount": 10},
	"row_enforcer": {"fast": false, "shield": true, "calls_help": true, "speed": 1.5, "damage": 14.0, "shield_reduction": 0.5},
}

const ELITES: Dictionary = {
	"lamp_thief": "swift",
	"row_enforcer": "armoured",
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

func steals_gold(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("steals_gold", false))

func steal_gold(name: String) -> bool:
	return steals_gold(name)

func runs(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("runs", false))

func shield(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("shield", false))

func has_shield(name: String) -> bool:
	return shield(name)

func is_shielded(name: String) -> bool:
	return shield(name)

func calls_help(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("calls_help", false))

func speed(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("speed", 0.0))

func damage(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("damage", 0.0))

func steal_amount(name: String) -> int:
	if not ENEMIES.has(name):
		return 0
	return int(ENEMIES[name].get("steal_amount", 0))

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
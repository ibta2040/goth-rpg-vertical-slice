extends Node
## Prison and sewer enemy types.

const ENEMIES: Dictionary = {
	"prison_trustee": {"fast": true, "throws_chain": true, "weak_at_range": true, "speed": 3.0, "damage": 10.0, "range_damage": 4.0, "hides_in_water": false, "hits_hard_once": false},
	"sewer_crawler": {"fast": false, "throws_chain": false, "weak_at_range": false, "speed": 1.0, "damage": 24.0, "range_damage": 0.0, "hides_in_water": true, "hits_hard_once": true},
}

const ELITES: Dictionary = {
	"prison_trustee": "swift",
	"sewer_crawler": "armoured",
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

func throws_chain(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("throws_chain", false))

func weak_at_range(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("weak_at_range", false))

func speed(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("speed", 0.0))

func damage(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("damage", 0.0))

func range_damage(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("range_damage", 0.0))

func hides_in_water(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("hides_in_water", false))

func hits_hard_once(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("hits_hard_once", false))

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

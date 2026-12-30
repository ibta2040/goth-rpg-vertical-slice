extends Node
## Glass Harbour enemies: Glass Archer and Drowned Sailor.

const ENEMIES: Dictionary = {
	"glass_archer": {"name": "Glass Archer", "long_range": true, "attack_range": 14.0, "hides_behind_crates": true, "slow_multiplier": 1.0, "revives_once": false},
	"drowned_sailor": {"name": "Drowned Sailor", "long_range": false, "attack_range": 2.0, "hides_behind_crates": false, "slow_multiplier": 0.5, "revives_once": true},
}

const ELITE_VARIANTS: Dictionary = {
	"glass_archer": "cursed",
	"drowned_sailor": "armoured",
}

func enemy_count() -> int:
	return ENEMIES.size()

func enemies() -> Array:
	return ENEMIES.keys()

func has_enemy(name: String) -> bool:
	return ENEMIES.has(name)

func enemy_name(name: String) -> String:
	if ENEMIES.has(name):
		return str(ENEMIES[name].get("name", ""))
	return ""

func attack_range(name: String) -> float:
	if ENEMIES.has(name):
		return float(ENEMIES[name].get("attack_range", 0.0))
	return 0.0

func is_long_range(name: String) -> bool:
	if ENEMIES.has(name):
		return bool(ENEMIES[name].get("long_range", false))
	return false

func hides_behind_crates(name: String) -> bool:
	if ENEMIES.has(name):
		return bool(ENEMIES[name].get("hides_behind_crates", false))
	return false

func slow_multiplier(name: String) -> float:
	if ENEMIES.has(name):
		return float(ENEMIES[name].get("slow_multiplier", 1.0))
	return 1.0

func is_slow(name: String) -> bool:
	return slow_multiplier(name) < 1.0

func revives_once(name: String) -> bool:
	if ENEMIES.has(name):
		return bool(ENEMIES[name].get("revives_once", false))
	return false

func revive_count(name: String) -> int:
	if revives_once(name):
		return 1
	return 0

func elite_count() -> int:
	return ELITE_VARIANTS.size()

func elite_modifiers_list() -> Array:
	return ELITE_VARIANTS.values()

func has_elite(name: String) -> bool:
	return ELITE_VARIANTS.has(name)

func elite_modifier(name: String) -> String:
	return str(ELITE_VARIANTS.get(name, ""))

func apply_elite(name: String, modifier: String) -> bool:
	if not ENEMIES.has(name):
		return false
	if not EliteEnemies.modifiers().has(modifier):
		return false
	return true

func reset() -> void:
	pass
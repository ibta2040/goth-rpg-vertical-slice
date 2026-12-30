extends Node
## Ashen Foothills enemies.

const ENEMIES: Dictionary = {
	"ash_wraith": {"name": "Ash Wraith", "blinks": true, "blink_distance": 4.0, "chilled_bonus": 2.0, "burning_trail": false, "trail_duration": 0.0},
	"cinder_hound": {"name": "Cinder Hound", "blinks": false, "blink_distance": 0.0, "chilled_bonus": 1.0, "burning_trail": true, "trail_duration": 3.0},
}

const ELITE_VARIANTS: Dictionary = {
	"ash_wraith": "cursed",
	"cinder_hound": "swift",
}

func enemy_count() -> int:
	return ENEMIES.size()

func enemies() -> Array:
	return ENEMIES.keys()

func has_enemy(name: String) -> bool:
	return ENEMIES.has(name)

func blinks(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("blinks", false))

func blink_distance(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("blink_distance", 0.0))

func takes_extra_damage_while_chilled(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return float(ENEMIES[name].get("chilled_bonus", 1.0)) > 1.0

func chilled_damage_multiplier(name: String) -> float:
	if not ENEMIES.has(name):
		return 1.0
	return float(ENEMIES[name].get("chilled_bonus", 1.0))

func leaves_burning_trail(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("burning_trail", false))

func trail_duration(name: String) -> float:
	if not ENEMIES.has(name):
		return 0.0
	return float(ENEMIES[name].get("trail_duration", 0.0))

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
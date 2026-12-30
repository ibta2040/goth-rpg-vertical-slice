extends Node
## Sunken Abbey enemies: Tide Knight and Siren.

const ENEMIES: Dictionary = {
	"tide_knight": {"name": "Tide Knight", "shield_wall": true, "head_on_bonus": 2.0, "pulls_player": false, "disarms": false},
	"siren": {"name": "Siren", "shield_wall": false, "head_on_bonus": 1.0, "pulls_player": true, "disarms": true},
}

const ELITE_VARIANTS: Dictionary = {
	"tide_knight": "armoured",
	"siren": "cursed",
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

func raises_shield_wall(name: String) -> bool:
	if ENEMIES.has(name):
		return bool(ENEMIES[name].get("shield_wall", false))
	return false

func shield_wall(name: String) -> bool:
	return raises_shield_wall(name)

func punishes_head_on(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return float(ENEMIES[name].get("head_on_bonus", 1.0)) > 1.0

func head_on_damage_multiplier(name: String) -> float:
	if ENEMIES.has(name):
		return float(ENEMIES[name].get("head_on_bonus", 1.0))
	return 1.0

func head_on_damage(name: String, damage: float) -> float:
	return damage * head_on_damage_multiplier(name)

func pulls_player(name: String) -> bool:
	if ENEMIES.has(name):
		return bool(ENEMIES[name].get("pulls_player", false))
	return false

func pull_distance(name: String) -> float:
	if ENEMIES.has(name):
		return float(ENEMIES[name].get("pull_distance", 6.0))
	return 0.0

func disarms(name: String) -> bool:
	if ENEMIES.has(name):
		return bool(ENEMIES[name].get("disarms", false))
	return false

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
	return EliteEnemies.modifiers().has(modifier)

func reset() -> void:
	pass

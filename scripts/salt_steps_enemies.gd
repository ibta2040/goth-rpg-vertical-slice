extends Node
## Salt Steps enemies.

const ENEMIES: Dictionary = {
	"frost_ram": {"name": "Frost Ram", "charge": true, "knocked_back_by_fire": true, "throws_stones": false, "keeps_distance": false},
	"pass_raider": {"name": "Pass Raider", "charge": false, "knocked_back_by_fire": false, "throws_stones": true, "keeps_distance": true},
}

var elite_modifiers: Array = ["armoured", "swift"]

func enemy_count() -> int:
	return ENEMIES.size()

func enemies() -> Array:
	return ENEMIES.keys()

func has_enemy(name: String) -> bool:
	return ENEMIES.has(name)

func charge_attack(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("charge", false))

func knocked_back_by_fire(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("knocked_back_by_fire", false))

func throws_stones(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("throws_stones", false))

func keeps_distance(name: String) -> bool:
	if not ENEMIES.has(name):
		return false
	return bool(ENEMIES[name].get("keeps_distance", false))

func elite_count() -> int:
	return elite_modifiers.size()

func elite_modifiers_list() -> Array:
	return elite_modifiers.duplicate()

func has_elite_variant(name: String) -> bool:
	return elite_modifiers.has(name)

func apply_elite(name: String, modifier: String) -> bool:
	if not ENEMIES.has(name):
		return false
	if not elite_modifiers.has(modifier):
		return false
	return true

func reset() -> void:
	pass
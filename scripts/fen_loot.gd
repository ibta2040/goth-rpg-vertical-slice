extends Node
## Piece 44 fen loot table for Bog Skulker, Reed Stalker and Fen Witch.
## Every enemy has guaranteed drops and chance drops; the fen token is findable.

const LOOT_TABLE: Dictionary = {
	"bog_skulker": {
		"guaranteed": ["bog_scale"],
		"chance": {"fen_token": 0.25, "reed_fiber": 0.5, "bog_scale": 0.4},
	},
	"reed_stalker": {
		"guaranteed": ["reed_fiber"],
		"chance": {"fen_token": 0.2, "bog_scale": 0.4, "fen_charm": 0.1},
	},
	"fen_witch": {
		"guaranteed": ["witch_hexbag"],
		"chance": {"fen_token": 0.3, "fen_charm": 0.15, "witch_hexbag": 0.35},
	},
}
const TOKEN_ITEM: String = "fen_token"

func loot_table() -> Dictionary:
	return LOOT_TABLE.duplicate(true)

func enemy_count() -> int:
	return LOOT_TABLE.size()

func enemies() -> Array:
	return LOOT_TABLE.keys()

func has_loot(enemy_id: String) -> bool:
	return LOOT_TABLE.has(enemy_id)

func guaranteed_drops(enemy_id: String) -> Array:
	if not LOOT_TABLE.has(enemy_id):
		return []
	var g = LOOT_TABLE[enemy_id].get("guaranteed", [])
	return (g as Array).duplicate() if typeof(g) == TYPE_ARRAY else []

func chance_drops(enemy_id: String) -> Dictionary:
	if not LOOT_TABLE.has(enemy_id):
		return {}
	var c = LOOT_TABLE[enemy_id].get("chance", {})
	return (c as Dictionary).duplicate() if typeof(c) == TYPE_DICTIONARY else {}

func drop_count(enemy_id: String) -> int:
	return guaranteed_drops(enemy_id).size() + chance_drops(enemy_id).size()

func total_drop_entries() -> int:
	var total: int = 0
	for id in LOOT_TABLE.keys():
		total += drop_count(str(id))
	return total

func loot_for(enemy_id: String, roll: float = 0.0) -> Array:
	var out: Array = guaranteed_drops(enemy_id)
	var chance: Dictionary = chance_drops(enemy_id)
	for item in chance.keys():
		if roll < float(chance[item]) and not out.has(str(item)):
			out.append(str(item))
	return out

func grant_loot(enemy_id: String, roll: float = 0.0) -> Array:
	var drops: Array = loot_for(enemy_id, roll)
	for item in drops:
		var key: String = str(item)
		GameManager.inventory[key] = int(GameManager.inventory.get(key, 0)) + 1
	return drops

func roll_loot(enemy_id: String, roll: float = 0.0) -> Array:
	return grant_loot(enemy_id, roll)

func token_is_findable() -> bool:
	for id in LOOT_TABLE.keys():
		if chance_drops(str(id)).has(TOKEN_ITEM):
			return true
	return false

func token_drop_chance(enemy_id: String) -> float:
	return float(chance_drops(enemy_id).get(TOKEN_ITEM, 0.0))

func token_source(enemy_id: String) -> bool:
	return token_drop_chance(enemy_id) > 0.0

func token_sources() -> Array:
	var out: Array = []
	for id in LOOT_TABLE.keys():
		if token_source(str(id)):
			out.append(str(id))
	return out

func uses_fen_drops(enemy_id: String) -> bool:
	var drops: Array = loot_for(enemy_id, 0.99)
	for item in drops:
		if str(item) in ["bog_scale", "reed_fiber", "witch_hexbag", "fen_token", "fen_charm"]:
			return true
	return false

func reset() -> void:
	pass

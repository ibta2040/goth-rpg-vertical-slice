extends Node
## Loot rarities, drops and daily chest.

const RARITIES: Array = ["common", "fine", "rare"]

var item_rarity: Dictionary = {
	"iron_ore": "common",
	"coal": "common",
	"miner_pick": "fine",
	"gold_nugget": "rare",
	"foreman_key": "rare",
}

var enemy_drops: Dictionary = {
	"miner": 0.35,
	"bat": 0.15,
	"foreman": 1.0,
}

var chest_day: int = -1
var chest_contents_value: Array = []

func rarities() -> Array:
	return RARITIES.duplicate()

func rarity(item: String) -> String:
	return str(item_rarity.get(item, "common"))

func item_rarity_name(item: String) -> String:
	return rarity(item)

func drop_chance(enemy_type: String) -> float:
	return float(enemy_drops.get(enemy_type, 0.0))

func drop_chance_for(enemy_type: String) -> float:
	return drop_chance(enemy_type)

func enemy_types() -> Array:
	return enemy_drops.keys()

func chest_for_day(day: int) -> Array:
	if day == chest_day and chest_contents_value.size() > 0:
		return chest_contents_value.duplicate()
	chest_day = day
	chest_contents_value = _roll_chest(day)
	return chest_contents_value.duplicate()

func reroll_chest(day: int) -> Array:
	chest_day = -1
	return chest_for_day(day)

func chest_contents() -> Array:
	if chest_contents_value.size() == 0:
		return chest_for_day(0)
	return chest_contents_value.duplicate()

func _roll_chest(day: int) -> Array:
	var pool: Array = ["iron_ore", "coal", "miner_pick", "gold_nugget"]
	var result: Array = []
	var index: int = abs(day) % pool.size()
	result.append(pool[index])
	if day % 2 == 0:
		result.append("foreman_key")
	return result
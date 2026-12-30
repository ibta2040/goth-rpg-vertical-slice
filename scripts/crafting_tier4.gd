extends Node
## Crafting tier 4: smith recipes from Ashen Foothills materials.

const TIER: int = 4
const RECIPES: Dictionary = {
	"ashen_blade": {"materials": {"ash_essence": 2, "ember_core": 1}, "gear": "ashen_blade", "weapon_bonus": 12},
	"scorched_plate": {"materials": {"ash_essence": 2, "matriarch_ember": 1}, "gear": "scorched_plate", "armor_bonus": 14},
	"wraith_cloak": {"materials": {"wraith_dust": 2, "ember_core": 1}, "gear": "wraith_cloak", "armor_bonus": 9},
	"hound_treads": {"materials": {"hound_fang": 2, "coal": 1}, "gear": "hound_treads", "armor_bonus": 6},
}

func recipe_count() -> int:
	return RECIPES.size()

func recipe_names() -> Array:
	return RECIPES.keys()

func recipes() -> Array:
	return RECIPES.keys()

func has_recipe(name: String) -> bool:
	return RECIPES.has(name)

func tier() -> int:
	return TIER

func smith_tier() -> int:
	return TIER

func at_smith() -> bool:
	return true

func materials(recipe: String) -> Dictionary:
	if not RECIPES.has(recipe):
		return {}
	return RECIPES[recipe].get("materials", {}).duplicate()

func can_craft(recipe: String) -> bool:
	if not RECIPES.has(recipe):
		return false
	var mats: Dictionary = RECIPES[recipe].get("materials", {})
	for m in mats.keys():
		if int(GameManager.inventory.get(m, 0)) < int(mats[m]):
			return false
	return true

func craft(recipe: String) -> bool:
	if not can_craft(recipe):
		return false
	var r: Dictionary = RECIPES[recipe]
	var mats: Dictionary = r.get("materials", {})
	for m in mats.keys():
		GameManager.inventory[m] = int(GameManager.inventory.get(m, 0)) - int(mats[m])
	var gear_name: String = str(r.get("gear", recipe))
	GameManager.inventory[gear_name] = int(GameManager.inventory.get(gear_name, 0)) + 1
	if r.has("weapon_bonus"):
		GameManager.weapon_bonus += int(r["weapon_bonus"])
	if r.has("armor_bonus"):
		GameManager.armor_bonus += int(r["armor_bonus"])
	return true

func reset() -> void:
	pass
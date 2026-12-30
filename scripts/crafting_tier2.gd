extends Node
## Crafting tier 2: harbour and undercity loot.

const RECIPES: Dictionary = {
	"harbour_chest": {"materials": {"iron_ore": 3, "crystal": 1}, "gear": "harbour_chest", "armor_bonus": 8},
	"undercity_blade": {"materials": {"iron_ore": 2, "crystal": 2}, "gear": "undercity_blade", "weapon_bonus": 6},
	"fisherman_cloak": {"materials": {"mackerel": 2, "herb": 1}, "gear": "fisherman_cloak", "armor_bonus": 3},
	"courier_boots": {"materials": {"wood": 2, "herb": 1}, "gear": "courier_boots", "armor_bonus": 2},
}

func can_craft(recipe: String) -> bool:
	if not RECIPES.has(recipe):
		return false
	var r: Dictionary = RECIPES[recipe]
	var mats: Dictionary = r.get("materials", {})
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
	if StatsScreen:
		StatsScreen.record_gold_earned(0)
	return true

func recipe_count() -> int:
	return RECIPES.size()

func recipe_names() -> Array:
	return RECIPES.keys()
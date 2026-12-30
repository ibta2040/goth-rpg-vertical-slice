extends Node
## Crafting tier 3: kiln recipes needing coal and a kiln item.

const RECIPES: Dictionary = {
	"kiln_blade": {"materials": {"coal": 2, "kiln_core": 1}, "gear": "kiln_blade", "weapon_bonus": 8},
	"ash_armor": {"materials": {"coal": 3, "ash_charm": 1}, "gear": "ash_armor", "armor_bonus": 10},
	"firing_tool": {"materials": {"coal": 1, "ledger_page": 1}, "gear": "firing_tool", "tool_bonus": 4},
}

const VENDOR_STOCK: Array = ["coal", "kiln_core", "ash_charm", "ledger_page", "kiln_blade", "ash_armor"]

var stock: Array = VENDOR_STOCK.duplicate()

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
	return true

func recipe_count() -> int:
	return RECIPES.size()

func recipe_names() -> Array:
	return RECIPES.keys()

func recipes() -> Array:
	return RECIPES.keys()

func has_recipe(name: String) -> bool:
	return RECIPES.has(name)

func materials(recipe: String) -> Dictionary:
	if not RECIPES.has(recipe):
		return {}
	return RECIPES[recipe].get("materials", {}).duplicate()

func needs_coal(recipe: String) -> bool:
	if not RECIPES.has(recipe):
		return false
	return RECIPES[recipe].get("materials", {}).has("coal")

func coal_recipes() -> Array:
	var out: Array = []
	for r in RECIPES.keys():
		if needs_coal(r):
			out.append(r)
	return out

func vendor_stock() -> Array:
	return stock.duplicate()

func vendor_items() -> Array:
	return vendor_stock()

func kiln_vendor_stock() -> Array:
	return vendor_stock()

func restock() -> void:
	stock = VENDOR_STOCK.duplicate()
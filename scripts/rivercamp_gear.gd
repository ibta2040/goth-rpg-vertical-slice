extends Node
## Rivercamp gear and crafting.

const ITEMS: Dictionary = {
	"river_boots": {"stat": "speed", "value": 2},
	"fisher_hat": {"stat": "luck", "value": 1},
	"hook_blade": {"stat": "damage", "value": 5},
	"tide_charm": {"stat": "wet_resist", "value": 3},
}

const RECIPE: Dictionary = {
	"name": "river_captain_coat",
	"needs": ["hook", "eel_tooth", "brute_knuckle"],
}

func items() -> Array:
	return ITEMS.keys()

func stats(item: String) -> Dictionary:
	if ITEMS.has(item):
		return ITEMS[item]
	return {}

func recipe_name() -> String:
	return str(RECIPE.get("name", ""))

func recipe_needs() -> Array:
	return RECIPE.get("needs", [])

func can_craft(drops: Array) -> bool:
	for need in recipe_needs():
		if not drops.has(need):
			return false
	return true

func craft(drops: Array) -> String:
	if not can_craft(drops):
		return ""
	return recipe_name()
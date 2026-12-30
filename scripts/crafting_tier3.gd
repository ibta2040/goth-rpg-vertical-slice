extends Node

const RECIPES := {
	"kiln_blade": {"coal": 2, "kiln_item": true},
	"ash_armor": {"coal": 2, "kiln_item": true},
	"firing_tool": {"coal": 2, "kiln_item": true}
}

const VENDOR_STOCK := ["coal", "kiln_blade", "ash_armor", "firing_tool", "torch"]

func recipe_count() -> int:
	return RECIPES.size()

func has_recipe(name: String) -> bool:
	return RECIPES.has(name)

func needs_coal(name: String) -> bool:
	if not RECIPES.has(name):
		return false
	return RECIPES[name].get("coal", 0) > 0

func coal_recipes() -> Array:
	var out := []
	for r in RECIPES.keys():
		if needs_coal(r):
			out.append(r)
	return out

func vendor_stock() -> Array:
	return VENDOR_STOCK.duplicate()

func vendor_items() -> Array:
	return vendor_stock()

func kiln_vendor_stock() -> Array:
	return vendor_stock()
extends Node
## Fish cooking at the harbour.

const RECIPES: Dictionary = {
	"grilled_fish": {"fish": "mackerel", "count": 1, "heal": 20, "sale_price": 12},
	"fish_stew": {"fish": "salmon", "count": 2, "heal": 45, "sale_price": 40},
}

func fish_available(name: String) -> int:
	var n: int = 0
	if Fishing:
		for f in Fishing.catch_log:
			if str(f) == name:
				n += 1
	return n

func can_cook(recipe: String) -> bool:
	if not RECIPES.has(recipe):
		return false
	var r: Dictionary = RECIPES[recipe]
	return fish_available(str(r.get("fish", ""))) >= int(r.get("count", 1))

func cook(recipe: String) -> int:
	if not can_cook(recipe):
		return -1
	var r: Dictionary = RECIPES[recipe]
	var fish_name: String = str(r.get("fish", ""))
	var count: int = int(r.get("count", 1))
	var removed: int = 0
	if Fishing:
		var new_log: Array = []
		for f in Fishing.catch_log:
			if str(f) == fish_name and removed < count:
				removed += 1
			else:
				new_log.append(f)
		Fishing.catch_log = new_log
	return int(r.get("heal", 0))

func heal_for(recipe: String) -> int:
	if not RECIPES.has(recipe):
		return 0
	return int(RECIPES[recipe].get("heal", 0))

func sale_price(recipe: String) -> int:
	if not RECIPES.has(recipe):
		return 0
	return int(RECIPES[recipe].get("sale_price", 0))

func raw_heal(fish_name: String) -> int:
	match fish_name:
		"mackerel":
			return 8
		"trout":
			return 12
		"salmon":
			return 18
		"goldfish":
			return 30
	return 0
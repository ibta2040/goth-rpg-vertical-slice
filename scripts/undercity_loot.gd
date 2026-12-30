extends Node
## Loot table and recipes for the undercity.

const LOOT_TABLE: Dictionary = {
	13: "jailer_key",
	14: "rat_tail",
	15: "brute_bone",
	16: "crossbow_bolt",
	17: "chain_link",
	20: "warden_trophy",
	21: "pump_beast_trophy",
}

const RECIPES: Dictionary = {
	"warden_blade": {"materials": {"warden_trophy": 1, "jailer_key": 2}, "weapon_bonus": 8},
	"pump_armor": {"materials": {"pump_beast_trophy": 1, "brute_bone": 2}, "armor_bonus": 8},
}

func drop_for(enemy_type: int) -> String:
	return str(LOOT_TABLE.get(enemy_type, ""))

func drop_loot(enemy_type: int, pos: Vector3) -> String:
	var item := drop_for(enemy_type)
	if item == "":
		return ""
	if not has_meta("loot_items"):
		set_meta("loot_items", [])
	var items: Array = get_meta("loot_items")
	items.append({"item": item, "pos": pos})
	set_meta("loot_items", items)
	return item

func can_craft(recipe: String, inventory: Dictionary) -> bool:
	if not RECIPES.has(recipe):
		return false
	var r: Dictionary = RECIPES[recipe]
	var mats: Dictionary = r.get("materials", {})
	for m in mats.keys():
		if int(inventory.get(m, 0)) < int(mats[m]):
			return false
	return true

func craft(recipe: String, inventory: Dictionary) -> bool:
	if not can_craft(recipe, inventory):
		return false
	var r: Dictionary = RECIPES[recipe]
	var mats: Dictionary = r.get("materials", {})
	for m in mats.keys():
		inventory[m] = int(inventory.get(m, 0)) - int(mats[m])
	if r.has("weapon_bonus"):
		GameManager.weapon_bonus += int(r["weapon_bonus"])
	if r.has("armor_bonus"):
		GameManager.armor_bonus += int(r["armor_bonus"])
	return true

extends Node
## Piece 44 fen crafting tier 5 and fen vendor stock with restock.
## Three recipes use fen drops; the vendor sells the fen token on restock.

const TIER: int = 5
const SAVE_PATH: String = "user://fen_crafting.json"
const FEN_DROPS: Array = ["bog_scale", "reed_fiber", "witch_hexbag", "sovereigns_reed", "fen_token"]
const RECIPES: Dictionary = {
	"fen_blade": {
		"name": "Fen Blade", "cost": {"bog_scale": 2, "reed_fiber": 2},
		"item": "fen_blade", "weapon_bonus": 14, "armor_bonus": 0,
	},
	"mire_cloak": {
		"name": "Mire Cloak", "cost": {"reed_fiber": 2, "witch_hexbag": 1},
		"item": "mire_cloak", "weapon_bonus": 0, "armor_bonus": 12,
	},
	"sovereign_guard": {
		"name": "Sovereign Guard", "cost": {"bog_scale": 2, "sovereigns_reed": 1},
		"item": "sovereign_guard", "weapon_bonus": 0, "armor_bonus": 18,
	},
}
const VENDOR_STOCK: Array = ["fen_token", "bog_scale", "reed_fiber", "witch_hexbag", "fen_charm"]
const PRICES: Dictionary = {
	"fen_token": 35, "bog_scale": 8, "reed_fiber": 6, "witch_hexbag": 14, "fen_charm": 30,
}

var stock: Array = []
var restock_day: int = 1
var attached_games: Dictionary = {}

func _ready() -> void:
	stock = VENDOR_STOCK.duplicate()
	load_state()

func attach(game: Node) -> void:
	if game != null:
		attached_games[game.get_instance_id()] = true

func tier() -> int:
	return TIER

func recipe_count() -> int:
	return RECIPES.size()

func recipes() -> Array:
	return RECIPES.keys()

func has_recipe(id: String) -> bool:
	return RECIPES.has(id)

func recipe_name(id: String) -> String:
	return str(RECIPES.get(id, {}).get("name", ""))

func recipe_cost(id: String) -> Dictionary:
	var c = RECIPES.get(id, {}).get("cost", {})
	return (c as Dictionary).duplicate() if typeof(c) == TYPE_DICTIONARY else {}

func recipe_uses_fen_drop(id: String) -> bool:
	for item in recipe_cost(id).keys():
		if FEN_DROPS.has(str(item)):
			return true
	return false

func can_craft(id: String) -> bool:
	if not RECIPES.has(id):
		return false
	var cost: Dictionary = recipe_cost(id)
	for item in cost.keys():
		if int(GameManager.inventory.get(str(item), 0)) < int(cost[item]):
			return false
	return true

func craft(id: String) -> bool:
	if not can_craft(id):
		return false
	var cost: Dictionary = recipe_cost(id)
	for item in cost.keys():
		var key: String = str(item)
		var left: int = int(GameManager.inventory.get(key, 0)) - int(cost[item])
		if left <= 0:
			GameManager.inventory.erase(key)
		else:
			GameManager.inventory[key] = left
	var r: Dictionary = RECIPES[id]
	var out_item: String = str(r.get("item", id))
	GameManager.inventory[out_item] = int(GameManager.inventory.get(out_item, 0)) + 1
	var wb: int = int(r.get("weapon_bonus", 0))
	var ab: int = int(r.get("armor_bonus", 0))
	if wb > 0:
		GameManager.weapon_bonus = int(GameManager.weapon_bonus) + wb
	if ab > 0:
		GameManager.armor_bonus = int(GameManager.armor_bonus) + ab
	return true

func vendor_stock() -> Array:
	return stock.duplicate()

func vendor_stock_count() -> int:
	return stock.size()

func in_stock(item: String) -> bool:
	return stock.has(item)

func restock_count() -> int:
	return VENDOR_STOCK.size()

func price(item: String) -> int:
	return int(PRICES.get(item, 0))

func has_price(item: String) -> bool:
	return PRICES.has(item)

func vendor_has_token() -> bool:
	return VENDOR_STOCK.has("fen_token")

func buy_item(item: String) -> bool:
	if not in_stock(item):
		return false
	var cost: int = price(item)
	if cost <= 0 or int(GameManager.coin) < cost:
		return false
	GameManager.coin = int(GameManager.coin) - cost
	stock.erase(item)
	GameManager.inventory[item] = int(GameManager.inventory.get(item, 0)) + 1
	save_state()
	return true

func restock() -> int:
	stock = VENDOR_STOCK.duplicate()
	restock_day += 1
	save_state()
	return stock.size()

func restock_day_count() -> int:
	return restock_day

func reset() -> void:
	stock = VENDOR_STOCK.duplicate()
	restock_day = 1
	save_state()

func save_state() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"save_version": 1, "restock_day": restock_day, "stock": stock}))
	f.close()
	return true

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	apply_saved(json.data)
	return true

func apply_saved(d: Dictionary) -> void:
	restock_day = max(1, int(d.get("restock_day", 1)))
	stock.clear()
	var raw = d.get("stock", [])
	if typeof(raw) == TYPE_ARRAY:
		for x in raw:
			if VENDOR_STOCK.has(str(x)):
				stock.append(str(x))
	else:
		stock = VENDOR_STOCK.duplicate()
	if stock.is_empty() and not d.has("stock"):
		stock = VENDOR_STOCK.duplicate()

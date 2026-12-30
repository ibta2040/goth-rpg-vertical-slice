extends Node
## Shop restock and pricing.

const SHOPS: Array = ["city", "docks", "market", "palace"]
const BASE_ITEMS: Array = ["sword", "potion", "shield", "bow", "charm"]
const BASE_PRICES: Dictionary = {"sword": 30, "potion": 10, "shield": 25, "bow": 28, "charm": 15}
const RARE_ITEMS: Array = ["rare_blade", "rare_cloak", "rare_ring"]

var stock: Dictionary = {}
var rare_item: String = ""
var rare_shop: String = ""
var restock_day: int = 0

func shops() -> Array:
	return SHOPS

func shop_count() -> int:
	return SHOPS.size()

func restock(day: int = 0) -> void:
	restock_day = day
	stock.clear()
	for shop in SHOPS:
		var items: Array = []
		for i in range(3):
			items.append(BASE_ITEMS[(day + i + shop.hash()) % BASE_ITEMS.size()])
		stock[shop] = items
	var rare_index: int = abs(day) % RARE_ITEMS.size()
	var shop_index: int = abs(day * 7) % SHOPS.size()
	rare_item = RARE_ITEMS[rare_index]
	rare_shop = SHOPS[shop_index]
	if stock.has(rare_shop):
		stock[rare_shop].append(rare_item)

func stock_for(shop: String) -> Array:
	if not stock.has(shop):
		restock(restock_day)
	if stock.has(shop):
		return stock[shop]
	return []

func price(item: String, district: String = "city", faction_standing: int = 0) -> int:
	var base: int = int(BASE_PRICES.get(item, 10))
	if item.begins_with("rare_"):
		base = 80
	var district_factor: float = 1.0
	if district == "docks":
		district_factor = 1.2
	elif district == "market":
		district_factor = 0.9
	elif district == "palace":
		district_factor = 1.5
	var standing_factor: float = 1.0 - (float(faction_standing) / 100.0)
	var result: float = float(base) * district_factor * standing_factor
	return max(1, int(round(result)))

func has_rare() -> bool:
	return rare_item != ""

func rare_item_name() -> String:
	return rare_item

func rare_shop_name() -> String:
	return rare_shop
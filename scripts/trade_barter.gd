extends Node
## Trade and barter at shops: sell back at 60 percent, barter checks, daily restock timer.

const SELL_RATE: float = 0.6
const BARTER_DISCOUNT: float = 0.2
const MERCHANTS: Array = ["smith", "tavern_keeper"]
const DAILY_SECONDS: float = 86400.0
const SAVE_PATH: String = "user://trade_barter.json"

var restock_day: int = 1
var restock_timer: float = DAILY_SECONDS
var bartered_today: Array = []

func _ready() -> void:
	if not load_state():
		reset()
	ShopRestock.restock(restock_day)

func sell_rate() -> float:
	return SELL_RATE

func daily_seconds() -> float:
	return DAILY_SECONDS

func sell_price(item: String, district: String = "city", standing: int = 0) -> int:
	var full: int = ShopRestock.price(item, district, standing)
	return max(1, int(round(float(full) * SELL_RATE)))

func sell_value(item: String, district: String = "city", standing: int = 0) -> int:
	return sell_price(item, district, standing)

func sell_item(item: String, district: String = "city", standing: int = 0) -> int:
	var count: int = int(GameManager.inventory.get(item, 0))
	if count <= 0:
		return 0
	var value: int = sell_price(item, district, standing)
	if count == 1:
		GameManager.inventory.erase(item)
	else:
		GameManager.inventory[item] = count - 1
	GameManager.coin += value
	return value

func merchants() -> Array:
	return MERCHANTS.duplicate()

func can_barter(merchant: String) -> bool:
	return MERCHANTS.has(merchant)

func barter_threshold(merchant: String) -> int:
	if merchant == "smith":
		return 10
	if merchant == "tavern_keeper":
		return 5
	return -1

func barter_check(merchant: String, item: String, standing: int = 0, reputation: int = 0) -> bool:
	if not can_barter(merchant) or item.strip_edges() == "":
		return false
	return standing + reputation >= barter_threshold(merchant)

func barter_discount() -> float:
	return BARTER_DISCOUNT

func barter_total(merchant: String, item: String, district: String = "city", standing: int = 0, reputation: int = 0) -> int:
	var full: int = ShopRestock.price(item, district, standing)
	if barter_check(merchant, item, standing, reputation):
		full = int(round(float(full) * (1.0 - BARTER_DISCOUNT)))
	return max(1, full)

func record_barter(merchant: String) -> bool:
	if not can_barter(merchant):
		return false
	if bartered_today.has(merchant):
		return false
	bartered_today.append(merchant)
	save_state()
	return true

func has_bartered(merchant: String) -> bool:
	return bartered_today.has(merchant)

func time_to_restock() -> float:
	return restock_timer

func restock_day_number() -> int:
	return restock_day

func tick_restock(delta: float) -> bool:
	restock_timer = max(0.0, restock_timer - max(0.0, delta))
	if restock_timer > 0.0:
		return false
	restock_day += 1
	restock_timer = DAILY_SECONDS
	bartered_today.clear()
	ShopRestock.restock(restock_day)
	save_state()
	return true

func restock_now() -> int:
	restock_day += 1
	restock_timer = DAILY_SECONDS
	bartered_today.clear()
	ShopRestock.restock(restock_day)
	save_state()
	return restock_day

func save_state() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({
		"restock_day": restock_day,
		"restock_timer": restock_timer,
		"bartered_today": bartered_today,
		"version": 1,
	}))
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
	var data: Dictionary = json.data
	restock_day = max(1, int(data.get("restock_day", 1)))
	restock_timer = clampf(float(data.get("restock_timer", DAILY_SECONDS)), 1.0, DAILY_SECONDS)
	bartered_today.clear()
	var saved_barter = data.get("bartered_today", [])
	if typeof(saved_barter) == TYPE_ARRAY:
		for m in saved_barter:
			if can_barter(str(m)):
				bartered_today.append(str(m))
	return true

func reset() -> void:
	restock_day = 1
	restock_timer = DAILY_SECONDS
	bartered_today.clear()

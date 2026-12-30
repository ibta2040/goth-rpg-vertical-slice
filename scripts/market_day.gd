extends Node
## Market Day festival logic.

var festival_active: bool = false
var festival_timer: float = 0.0
var festival_duration: float = 60.0
var stalls_open: bool = false
var crowd: Array = []
var owned_festival_items: Array = []

# Lantern Row market day (weekly festival)
var game_week: int = 1
var week: int = 1
var market_day_active: bool = false
var market_day_timer: float = 0.0
var market_day_duration: float = 60.0
var price_drop: float = 0.2
var price_multiplier_value: float = 0.8
var rare_vendors: Array = ["rare_blade_vendor", "rare_charm_vendor", "rare_relic_vendor"]
var rare_vendor_stock: Array = ["lantern_blade", "lantern_charm", "hidden_chest_map"]
var festival_quest_unlocked: bool = false
var festival_quest: String = "Main: Broker's bargain"

func _process(delta: float) -> void:
	if not festival_active:
		return
	festival_timer = max(0.0, festival_timer - delta)
	if festival_timer <= 0.0:
		end_festival()

func start_festival() -> void:
	festival_active = true
	festival_timer = festival_duration
	stalls_open = true
	_spawn_crowd()

func end_festival() -> void:
	festival_active = false
	stalls_open = false
	for c in crowd:
		if is_instance_valid(c):
			c.queue_free()
	crowd.clear()

func is_stall_open() -> bool:
	return festival_active and stalls_open

func stall_count() -> int:
	return MarketStalls.STALLS.size()

func buy_item(item_name: String, price: int) -> bool:
	if not is_stall_open():
		return false
	if GameManager.coin < price:
		return false
	GameManager.coin -= price
	Sound.play("coin_pickup")
	if MarketStalls.FESTIVAL_ITEMS.has(item_name):
		if not owned_festival_items.has(item_name):
			owned_festival_items.append(item_name)
		apply_festival_item(item_name)
	return true

func apply_festival_item(item_name: String) -> void:
	if item_name == "festival_charm":
		UndercityState.add_gear("sewer_charm")
	elif item_name == "festival_blade":
		GameManager.weapon_bonus += 5
		UndercityState.add_gear("chain_weapon")

const FESTIVAL_MAIN_QUESTS: Array = ["Main: Market Day 1", "Main: Market Day 2", "Main: Market Day 3"]
const FESTIVAL_SIDE_QUESTS: Array = ["Side: Market Day 1", "Side: Market Day 2", "Side: Market Day 3"]

const FESTIVAL_QUESTS: Dictionary = {
	"Main: Market Day 1": {"type": "main", "objective": "Open the festival stalls.", "reward": "festival_charm"},
	"Main: Market Day 2": {"type": "main", "objective": "Spend 25 gold at the stalls.", "reward": "gold_10"},
	"Main: Market Day 3": {"type": "main", "objective": "Close the festival at evening.", "reward": "festival_blade"},
	"Side: Market Day 1": {"type": "side", "objective": "Buy bread from the Bread Stall.", "reward": "bread"},
	"Side: Market Day 2": {"type": "side", "objective": "Buy a book from the Book Stall.", "reward": "book"},
	"Side: Market Day 3": {"type": "side", "objective": "Help the pickpocket's victim.", "reward": "coin_5"},
}

func start_festival_quest(quest_name: String) -> bool:
	if not FESTIVAL_QUESTS.has(quest_name):
		return false
	return GameManager.start_quest(quest_name)

func finish_festival_quest(quest_name: String) -> bool:
	if not FESTIVAL_QUESTS.has(quest_name):
		return false
	if not GameManager.finish_quest(quest_name):
		return false
	apply_festival_reward(quest_name)
	return true

func journal_hint(quest_name: String) -> String:
	if not FESTIVAL_QUESTS.has(quest_name):
		return ""
	return str(FESTIVAL_QUESTS[quest_name].get("objective", ""))

func apply_festival_reward(quest_name: String) -> void:
	if not FESTIVAL_QUESTS.has(quest_name):
		return
	var reward: String = str(FESTIVAL_QUESTS[quest_name].get("reward", ""))
	if reward == "festival_charm":
		apply_festival_item("festival_charm")
	elif reward == "festival_blade":
		apply_festival_item("festival_blade")
	elif reward == "gold_10":
		GameManager.coin += 10
	elif reward == "coin_5":
		GameManager.coin += 5

func has_festival_item(item_name: String) -> bool:
	return owned_festival_items.has(item_name)

func _spawn_crowd() -> void:
	for i in range(6):
		var walker := Node3D.new()
		walker.name = "CrowdWalker%d" % i
		add_child(walker)
		walker.position = Vector3(-10 + i * 4, 0, 50)
		crowd.append(walker)

# Weekly market day festival (Lantern Row)
func is_market_day() -> bool:
	return market_day_active

func market_day() -> bool:
	return market_day_active

func festival_state() -> bool:
	return market_day_active

func start_market_day() -> void:
	market_day_active = true
	market_day_timer = market_day_duration
	festival_active = true
	stalls_open = true
	festival_timer = market_day_duration
	_spawn_crowd()
	unlock_festival_quest()

func trigger_market_day() -> void:
	start_market_day()

func begin_market_day() -> void:
	start_market_day()

func open_market_day() -> void:
	start_market_day()

func end_market_day() -> void:
	market_day_active = false
	market_day_timer = 0.0
	end_festival()
	festival_quest_unlocked = false

func close_market_day() -> void:
	end_market_day()

func stop_market_day() -> void:
	end_market_day()

func advance_week() -> void:
	game_week += 1
	week = game_week
	if game_week % 1 == 0:
		start_market_day()

func next_week() -> void:
	advance_week()

func week_number() -> int:
	return game_week

func current_week() -> int:
	return game_week

func prices_drop_by_fifth() -> bool:
	return true

func price_drop_amount() -> float:
	return price_drop

func price_multiplier() -> float:
	if market_day_active:
		return price_multiplier_value
	return 1.0

func price_factor() -> float:
	return price_multiplier()

func discounted_price(price: int) -> int:
	return int(round(price * price_multiplier()))

func rare_vendor_count() -> int:
	return rare_vendors.size()

func rare_vendors_list() -> Array:
	return rare_vendors.duplicate()

func rare_vendor_stock_list() -> Array:
	return rare_vendor_stock.duplicate()

func rare_stock() -> Array:
	return rare_vendor_stock.duplicate()

func new_vendors() -> Array:
	return rare_vendors.duplicate()

func three_new_vendors() -> bool:
	return rare_vendors.size() == 3

func unlock_festival_quest() -> void:
	festival_quest_unlocked = true

func festival_quest_unlocked_flag() -> bool:
	return festival_quest_unlocked

func festival_quest_name() -> String:
	return festival_quest

func unlock_quest() -> void:
	unlock_festival_quest()

func save_state() -> Dictionary:
	return {
		"game_week": game_week,
		"week": week,
		"market_day_active": market_day_active,
		"market_day_timer": market_day_timer,
		"festival_active": festival_active,
		"stalls_open": stalls_open,
		"festival_timer": festival_timer,
		"festival_quest_unlocked": festival_quest_unlocked,
		"owned_festival_items": owned_festival_items.duplicate(),
	}

func load_state(data: Dictionary) -> void:
	if data.has("game_week"):
		game_week = int(data["game_week"])
	if data.has("week"):
		week = int(data["week"])
	if data.has("market_day_active"):
		market_day_active = bool(data["market_day_active"])
	if data.has("market_day_timer"):
		market_day_timer = float(data["market_day_timer"])
	if data.has("festival_active"):
		festival_active = bool(data["festival_active"])
	if data.has("stalls_open"):
		stalls_open = bool(data["stalls_open"])
	if data.has("festival_timer"):
		festival_timer = float(data["festival_timer"])
	if data.has("festival_quest_unlocked"):
		festival_quest_unlocked = bool(data["festival_quest_unlocked"])
	if data.has("owned_festival_items"):
		owned_festival_items = data["owned_festival_items"].duplicate()

func to_dict() -> Dictionary:
	return save_state()

func from_dict(data: Dictionary) -> void:
	load_state(data)

func save_market_day() -> Dictionary:
	return save_state()

func load_market_day(data: Dictionary) -> void:
	load_state(data)

func save_festival() -> Dictionary:
	return save_state()

func load_festival(data: Dictionary) -> void:
	load_state(data)

func save() -> Dictionary:
	return save_state()

func load(data: Dictionary) -> void:
	load_state(data)

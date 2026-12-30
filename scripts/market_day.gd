extends Node
## Market Day festival logic.

var festival_active: bool = false
var festival_timer: float = 0.0
var festival_duration: float = 60.0
var stalls_open: bool = false
var crowd: Array = []
var owned_festival_items: Array = []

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

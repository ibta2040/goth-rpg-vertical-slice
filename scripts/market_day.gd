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

func has_festival_item(item_name: String) -> bool:
	return owned_festival_items.has(item_name)

func _spawn_crowd() -> void:
	for i in range(6):
		var walker := Node3D.new()
		walker.name = "CrowdWalker%d" % i
		add_child(walker)
		walker.position = Vector3(-10 + i * 4, 0, 50)
		crowd.append(walker)

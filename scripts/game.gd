extends Node3D

@export var day_length: float = 120.0
var time_of_day: float = 0.25

func _ready() -> void:
	_spawn_enemies()
	_spawn_shop()
	_start_main_quest_if_needed()

func _process(delta: float) -> void:
	time_of_day = fmod(time_of_day + delta / day_length, 1.0)
	_update_lighting()

func _update_lighting() -> void:
	var sun = $Sun
	var angle = time_of_day * TAU
	sun.rotation.x = angle - PI/2
	var height = sin(angle)
	sun.light_energy = clamp(height + 0.2, 0.05, 1.2)
	if height < 0:
		sun.light_color = Color(0.3, 0.3, 0.5)
	else:
		sun.light_color = Color(1.0, 0.95, 0.85)

func _spawn_enemies() -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	var g = enemy_scene.instantiate()
	g.enemy_type = 0
	add_child(g)
	g.global_position = Vector3(0, 0, -18)
	var c = enemy_scene.instantiate()
	c.enemy_type = 1
	add_child(c)
	c.global_position = Vector3(-8, 0, 5)
	var ch = enemy_scene.instantiate()
	ch.enemy_type = 2
	add_child(ch)
	ch.global_position = Vector3(12, 0, 8)

func _spawn_shop() -> void:
	var area = Area3D.new()
	area.name = "Shop"
	add_child(area)
	area.global_position = Vector3(5, 0, 5)
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(2, 2, 2)
	col.shape = shape
	area.add_child(col)
	area.body_entered.connect(_on_shop_entered)

func _on_shop_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_open_shop()

func _open_shop() -> void:
	var db = get_node("DialogueBox")
	var choices = ["Buy sword (50 coin)", "Buy potion (20 coin)", "Buy food (10 coin)", "Leave"]
	db.show_dialogue("Shopkeeper: What do you need, sellsword?", choices)
	db.choice_made.connect(_on_shop_choice, CONNECT_ONE_SHOT)

func _on_shop_choice(index: int, _text: String) -> void:
	match index:
		0:
			if GameManager.coin >= 50:
				GameManager.coin -= 50
				GameManager.inventory["sword"] = GameManager.inventory.get("sword", 0) + 1
				_show_msg("Bought a sword.")
			else:
				_show_msg("Not enough coin.")
		1:
			if GameManager.coin >= 20:
				GameManager.coin -= 20
				GameManager.inventory["potion"] = GameManager.inventory.get("potion", 0) + 1
				_show_msg("Bought a potion.")
			else:
				_show_msg("Not enough coin.")
		2:
			if GameManager.coin >= 10:
				GameManager.coin -= 10
				GameManager.inventory["food"] = GameManager.inventory.get("food", 0) + 1
				_show_msg("Bought food.")
			else:
				_show_msg("Not enough coin.")
		3:
			pass
	GameManager.save_game()

func _show_msg(text: String) -> void:
	var db = get_node("DialogueBox")
	db.show_dialogue(text)

func _start_main_quest_if_needed() -> void:
	if GameManager.main_quest_step == 0 and GameManager.active_quests.size() == 0:
		GameManager.active_quests.append("Speak to Lord Vane at the castle gate")
		GameManager.main_quest_step = 1
		var db = get_node("DialogueBox")
		var choices = ["I will serve House Vane.", "I serve no house.", "Tell me more."]
		db.show_dialogue("Lord Vane: The king is dead. House Vane needs a blade. Will you stand with us?", choices)
		db.choice_made.connect(_on_lord_vane_choice, CONNECT_ONE_SHOT)

func _on_lord_vane_choice(index: int, _text: String) -> void:
	match index:
		0:
			GameManager.add_reputation("Vane", 10)
			GameManager.active_quests[0] = "Investigate the docks for Krell spies"
			GameManager.main_quest_step = 2
		1:
			GameManager.add_reputation("Vane", -5)
			GameManager.active_quests[0] = "Find your own path in Ashford"
			GameManager.main_quest_step = 2
		2:
			GameManager.active_quests[0] = "Decide your allegiance"
			var db = get_node("DialogueBox")
			db.show_dialogue("Lord Vane: House Krell murdered the king. House Morren plots from the sea. Choose a side, or die alone.")
	GameManager.save_game()

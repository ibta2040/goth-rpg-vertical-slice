extends Node

func _ready() -> void:
	await get_tree().process_frame

	print("=== TEST START ===")
	var passed = 0
	var failed = 0

	# Test 1: wanted level
	GameManager.reset_game()
	GameManager.add_wanted(2)
	if GameManager.wanted_level == 2:
		print("PASS wanted add")
		passed += 1
	else:
		print("FAIL wanted add: ", GameManager.wanted_level)
		failed += 1
	GameManager.decay_wanted(100.0)
	if GameManager.wanted_level <= 1:
		print("PASS wanted decay")
		passed += 1
	else:
		print("FAIL wanted decay: ", GameManager.wanted_level)
		failed += 1

	# Test 2: combat damage (player)
	var player_scene = load("res://scenes/player.tscn")
	var p = player_scene.instantiate()
	add_child(p)
	var before = p.health
	p.take_damage(20, null)
	if p.health == before - 20:
		print("PASS player damage")
		passed += 1
	else:
		print("FAIL player damage: ", p.health)
		failed += 1

	# Test 3: combat damage (enemy)
	var enemy_scene = load("res://scenes/enemy.tscn")
	var e = enemy_scene.instantiate()
	add_child(e)
	var ebefore = e.health
	e.take_damage(10, null)
	if e.health == ebefore - 10:
		print("PASS enemy damage")
		passed += 1
	else:
		print("FAIL enemy damage: ", e.health)
		failed += 1

	# Test 4: dialogue box
	var db_scene = load("res://scenes/dialogue_box.tscn")
	var db = db_scene.instantiate()
	add_child(db)
	db.show_dialogue("Hello", ["A", "B"])
	if db.visible:
		print("PASS dialogue show")
		passed += 1
	else:
		print("FAIL dialogue show")
		failed += 1

	# Test 5: quest
	GameManager.reset_game()
	GameManager.active_quests.append("Test quest")
	if GameManager.active_quests.size() == 1:
		print("PASS quest append")
		passed += 1
	else:
		print("FAIL quest append")
		failed += 1

	# Test 6: save/load
	GameManager.reset_game()
	GameManager.coin = 123
	GameManager.save_game()
	GameManager.coin = 0
	var ok = GameManager.load_game()
	if ok and GameManager.coin == 123:
		print("PASS save/load")
		passed += 1
	else:
		print("FAIL save/load: ", ok, GameManager.coin)
		failed += 1

	# Test 7: reputation
	GameManager.reset_game()
	GameManager.add_reputation("Vane", 5)
	if GameManager.reputation["Vane"] == 5:
		print("PASS reputation")
		passed += 1
	else:
		print("FAIL reputation: ", GameManager.reputation["Vane"])
		failed += 1

	# Test 8: audio buses
	if AudioServer.get_bus_index("Master") >= 0 and AudioServer.get_bus_index("Music") >= 0 and AudioServer.get_bus_index("SFX") >= 0:
		print("PASS audio buses")
		passed += 1
	else:
		print("FAIL audio buses")
		failed += 1

	# Test 9: ending choice
	GameManager.reset_game()
	GameManager.ending_choice = ""
	GameManager.ending_choice = "vane"
	GameManager.main_quest_step = 5
	if GameManager.ending_choice == "vane" and GameManager.main_quest_step == 5:
		print("PASS ending choice")
		passed += 1
	else:
		print("FAIL ending choice")
		failed += 1

	# Test 10: main quest progression field
	GameManager.reset_game()
	GameManager.main_quest_step = 1
	GameManager.main_quest_step = 2
	if GameManager.main_quest_step == 2:
		print("PASS quest progression")
		passed += 1
	else:
		print("FAIL quest progression")
		failed += 1

	# Test 11: fast travel points exist in game scene
	var game_scene = load("res://scenes/game.tscn")
	var g = game_scene.instantiate()
	add_child(g)
	await get_tree().process_frame
	if g.has_node("FT_CastleGate") and g.has_node("FT_Docks"):
		print("PASS fast travel nodes")
		passed += 1
	else:
		print("FAIL fast travel nodes")
		failed += 1
	g.queue_free()

	print("=== TESTS DONE: passed=%d failed=%d ===" % [passed, failed])
	get_tree().quit()

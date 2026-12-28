extends SceneTree

var GameManager

func _init() -> void:
	var gm_script = load("res://scripts/game_manager.gd")
	GameManager = gm_script.new()
	root.add_child(GameManager)

	print("=== TEST START ===")
	var passed = 0
	var failed = 0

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

	var player_scene = load("res://scenes/player.tscn")
	var p = player_scene.instantiate()
	root.add_child(p)
	var before = p.health
	p.take_damage(20, null)
	if p.health == before - 20:
		print("PASS player damage")
		passed += 1
	else:
		print("FAIL player damage: ", p.health)
		failed += 1

	var enemy_scene = load("res://scenes/enemy.tscn")
	var e = enemy_scene.instantiate()
	root.add_child(e)
	var ebefore = e.health
	e.take_damage(10, null)
	if e.health == ebefore - 10:
		print("PASS enemy damage")
		passed += 1
	else:
		print("FAIL enemy damage: ", e.health)
		failed += 1

	var db_scene = load("res://scenes/dialogue_box.tscn")
	var db = db_scene.instantiate()
	root.add_child(db)
	db.show_dialogue("Hello", ["A", "B"])
	if db.visible:
		print("PASS dialogue show")
		passed += 1
	else:
		print("FAIL dialogue show")
		failed += 1

	GameManager.reset_game()
	GameManager.active_quests.append("Test quest")
	if GameManager.active_quests.size() == 1:
		print("PASS quest append")
		passed += 1
	else:
		print("FAIL quest append")
		failed += 1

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

	GameManager.reset_game()
	GameManager.add_reputation("Vane", 5)
	if GameManager.reputation["Vane"] == 5:
		print("PASS reputation")
		passed += 1
	else:
		print("FAIL reputation: ", GameManager.reputation["Vane"])
		failed += 1

	print("=== TESTS DONE: passed=%d failed=%d ===" % [passed, failed])
	quit()

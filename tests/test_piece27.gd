extends Node

var passed := 0
var failed := 0

func chk(cond: bool, test_name: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		print("FAIL: " + test_name)

func _ready() -> void:
	chk(Rivercamp != null, "rivercamp autoload")
	chk(RivercampQuests != null, "rivercamp quests autoload")
	chk(RivercampEnemies != null, "rivercamp enemies autoload")
	chk(RivercampBoss != null, "rivercamp boss autoload")
	chk(RivercampGear != null, "rivercamp gear autoload")
	chk(RivercampCompanion != null, "rivercamp companion autoload")

	# District
	chk(Rivercamp.district_name() == "Rivercamp", "district name")
	chk(Rivercamp.building_count() == 12, "twelve buildings")
	chk(Rivercamp.has_building("Hut1"), "hut exists")
	chk(Rivercamp.has_building("Watchtower"), "watchtower exists")
	chk(Rivercamp.fast_travel_link() == "docks", "fast travel link")
	chk(Rivercamp.map_marker() != Vector2.ZERO, "map marker")
	chk(Rivercamp.has_path(), "walkable path")
	chk(Rivercamp.has_water(), "water side")
	# types
	var huts: int = 0
	for b in Rivercamp.buildings():
		if str(b.get("type", "")) == "hut":
			huts += 1
	chk(huts == 6, "six huts")

	# Quests
	chk(RivercampQuests.main_quests().size() == 5, "five main quests")
	chk(RivercampQuests.side_quests().size() == 4, "four side quests")
	var q: Dictionary = RivercampQuests.find_quest(RivercampQuests.main_quests(), "missing_boat")
	chk(q.has("objective"), "main objective")
	chk(q.has("marker"), "main marker")
	chk(q.has("reward"), "main reward")
	chk(RivercampQuests.reward_for("missing_boat") == 20, "main reward value")
	chk(RivercampQuests.start_main("missing_boat") == true, "start main")
	chk(RivercampQuests.finish_main("missing_boat") == true, "finish main")
	chk(RivercampQuests.is_finished("missing_boat"), "main finished")
	chk(RivercampQuests.finish_main("missing_boat") == false, "main once only")
	chk(RivercampQuests.start_side("cook_fish") == true, "start side")
	chk(RivercampQuests.finish_side("cook_fish") == true, "finish side")
	chk(RivercampQuests.is_finished("cook_fish"), "side finished")
	chk(RivercampQuests.journal_text().find("Rivercamp main:") >= 0, "journal text")
	# rewards total
	var before: int = GameManager.coin
	RivercampQuests.finish_main("eel_nets")
	chk(GameManager.coin == before + 25, "main reward paid")

	# Enemies
	chk(RivercampEnemies.enemy_types().size() == 3, "three enemies")
	chk(RivercampEnemies.special_move("river_pirate") == "hook throw", "pirate special")
	chk(RivercampEnemies.warning("river_pirate") == "raises hook", "pirate warning")
	chk(RivercampEnemies.special_move("eel_swarm") == "fast dash", "eel special")
	chk(RivercampEnemies.warning("eel_swarm") == "ripples water", "eel warning")
	chk(RivercampEnemies.count("eel_swarm") == 3, "eel comes in threes")
	chk(RivercampEnemies.special_move("camp_brute") == "knockback", "brute special")
	chk(RivercampEnemies.warning("camp_brute") == "stomps ground", "brute warning")
	chk(RivercampEnemies.health("camp_brute") > RivercampEnemies.health("eel_swarm"), "brute high health")

	# Boss
	RivercampBoss.start_fight()
	chk(RivercampBoss.health == 120.0, "boss health")
	chk(RivercampBoss.phase == 1, "boss phase1")
	chk(RivercampBoss.current_telegraph() == "hook swing", "phase1 telegraph")
	RivercampBoss.take_damage(50.0)
	chk(RivercampBoss.phase == 2, "boss phase2")
	chk(RivercampBoss.current_telegraph() == "plank stomp warning", "phase2 telegraph")
	RivercampBoss.take_damage(50.0)
	chk(RivercampBoss.phase == 3, "boss phase3")
	chk(RivercampBoss.guards_called == true, "guards called")
	chk(RivercampBoss.current_telegraph() == "guard call", "phase3 telegraph")
	chk(RivercampBoss.plank_hazard() == true, "plank hazard")
	chk(RivercampBoss.plank_dropped == true, "plank dropped")
	chk(RivercampBoss.resolve("win") == "win", "boss win")
	chk(RivercampBoss.resolve("loss") == "loss", "boss loss")
	chk(RivercampBoss.resolve("draw") == "draw", "boss draw")

	# Gear
	chk(RivercampGear.items().size() == 4, "four items")
	chk(RivercampGear.stats("river_boots").has("stat"), "item stats")
	chk(RivercampGear.stats("hook_blade").get("value", 0) == 5, "item value")
	chk(RivercampGear.recipe_needs().size() == 3, "recipe needs three drops")
	chk(RivercampGear.can_craft(["hook", "eel_tooth", "brute_knuckle"]) == true, "can craft")
	chk(RivercampGear.can_craft(["hook"]) == false, "cannot craft missing")
	chk(RivercampGear.craft(["hook", "eel_tooth", "brute_knuckle"]) == "river_captain_coat", "craft result")

	# Companion
	chk(RivercampCompanion.joined == false, "companion not joined")
	RivercampCompanion.join()
	chk(RivercampCompanion.joined == true, "companion joined")
	chk(RivercampCompanion.ability() == "fast row", "companion ability")
	chk(RivercampCompanion.ability_moves_across_water() == true, "fast row across water")
	chk(RivercampCompanion.line(10) != RivercampCompanion.line(0), "two reputation lines")

	print("passed=%d failed=%d" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit()
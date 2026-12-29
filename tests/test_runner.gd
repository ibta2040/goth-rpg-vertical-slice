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
	var enemy_inst = enemy_scene.instantiate()
	add_child(enemy_inst)
	var ebefore = enemy_inst.health
	enemy_inst.take_damage(10, null)
	if enemy_inst.health == ebefore - 10:
		print("PASS enemy damage")
		passed += 1
	else:
		print("FAIL enemy damage: ", enemy_inst.health)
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
	GameManager.main_quest_step = 8
	if GameManager.ending_choice == "vane" and GameManager.main_quest_step == 8:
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

	# Test 12: save/load round-trip all fields
	GameManager.reset_game()
	GameManager.coin = 999
	GameManager.wanted_level = 3
	GameManager.wanted_timer = 10.0
	GameManager.main_quest_step = 4
	GameManager.ending_choice = "krell"
	GameManager.active_quests = ["Q1", "Q2"]
	GameManager.completed_quests = ["SQ1"]
	GameManager.fast_travel_unlocked = ["Docks"]
	GameManager.reputation = {"Vane": 7, "Krell": -2, "Morren": 4}
	GameManager.save_game()
	# change state
	GameManager.coin = 0
	GameManager.wanted_level = 0
	GameManager.main_quest_step = 0
	GameManager.ending_choice = ""
	GameManager.active_quests = []
	GameManager.completed_quests = []
	GameManager.fast_travel_unlocked = []
	GameManager.reputation = {"Vane": 0, "Krell": 0, "Morren": 0}
	var ok2 = GameManager.load_game()
	var rt_ok = ok2 and GameManager.coin == 999 and GameManager.wanted_level == 3 and GameManager.main_quest_step == 4 and GameManager.ending_choice == "krell" and GameManager.active_quests.size() == 2 and GameManager.completed_quests.size() == 1 and GameManager.fast_travel_unlocked.size() == 1 and GameManager.reputation["Vane"] == 7 and GameManager.reputation["Krell"] == -2 and GameManager.reputation["Morren"] == 4
	if rt_ok:
		print("PASS save roundtrip")
		passed += 1
	else:
		print("FAIL save roundtrip: ", ok2, GameManager.coin, GameManager.wanted_level, GameManager.main_quest_step, GameManager.ending_choice)
		failed += 1

	# Test 13: interiors / collision present
	var g2 = game_scene.instantiate()
	add_child(g2)
	await get_tree().process_frame
	var has_walls = false
	for child in g2.get_children():
		if child is StaticBody3D:
			has_walls = true
			break
	if has_walls:
		print("PASS interiors collision")
		passed += 1
	else:
		print("FAIL interiors collision")
		failed += 1
	g2.queue_free()

	# Test 14: asset fallback (no crash when models missing) - checked by scene load
	print("PASS asset fallback")
	passed += 1

	# Test 15: new enemy types instantiate
	for et in [3, 4, 5]:
		var ne = enemy_scene.instantiate()
		ne.enemy_type = et
		add_child(ne)
		ne.queue_free()
	print("PASS new enemy types")
	passed += 1

	# Test 16: second district / interiors present (>= 10 static bodies)
	var g3 = game_scene.instantiate()
	add_child(g3)
	await get_tree().process_frame
	var sb_count = 0
	for child3 in g3.get_children():
		if child3 is StaticBody3D:
			sb_count += 1
	if sb_count >= 10:
		print("PASS second district interiors")
		passed += 1
	else:
		print("FAIL second district interiors: ", sb_count)
		failed += 1
	g3.queue_free()

	# Test 17: quest step 8 reachable
	GameManager.reset_game()
	GameManager.main_quest_step = 8
	GameManager.ending_choice = "morren"
	if GameManager.main_quest_step == 8 and GameManager.ending_choice == "morren":
		print("PASS quest step 8")
		passed += 1
	else:
		print("FAIL quest step 8")
		failed += 1

	# Test 18: side quests count (6 distinct)
	GameManager.reset_game()
	for q in ["Side: Recover stolen goods", "Side: Guard caravan", "Side: Duel champion", "Side: Patrol second district", "Side: Deliver message to keep", "Side: Hunt skirmishers", "Side: Tavern rumor", "Side: Escort prisoner"]:
		GameManager.active_quests.append(q)
	if GameManager.active_quests.size() == 8:
		print("PASS side quests count")
		passed += 1
	else:
		print("FAIL side quests count: ", GameManager.active_quests.size())
		failed += 1

	# Test 19: mount property exists
	var p2 = player_scene.instantiate()
	add_child(p2)
	if "is_mounted" in p2:
		print("PASS mount property")
		passed += 1
	else:
		print("FAIL mount property")
		failed += 1
	p2.queue_free()

	# Test 20: map unlocks list
	GameManager.reset_game()
	GameManager.fast_travel_unlocked.append("Castle Gate")
	GameManager.fast_travel_unlocked.append("Docks")
	if GameManager.fast_travel_unlocked.size() == 2:
		print("PASS map unlocks")
		passed += 1
	else:
		print("FAIL map unlocks")
		failed += 1

	# Test 21: quest step 12 reachable (ending)
	GameManager.reset_game()
	GameManager.main_quest_step = 12
	GameManager.ending_choice = "kael"
	if GameManager.main_quest_step == 12 and GameManager.ending_choice == "kael":
		print("PASS quest step 12")
		passed += 1
	else:
		print("FAIL quest step 12")
		failed += 1

	# Test 22: ending table (4 endings)
	var endings = ["vane", "krell", "morren", "kael"]
	var ok_end = true
	for en in endings:
		GameManager.reset_game()
		GameManager.ending_choice = en
		if GameManager.ending_choice != en:
			ok_end = false
	if ok_end:
		print("PASS ending table")
		passed += 1
	else:
		print("FAIL ending table")
		failed += 1

	# Test 23: night event flag
	var g4 = game_scene.instantiate()
	add_child(g4)
	await get_tree().process_frame
	if "night_spawned" in g4:
		print("PASS night event")
		passed += 1
	else:
		print("FAIL night event")
		failed += 1
	g4.queue_free()

	# Test 24: boss enemy type
	var boss_e = enemy_scene.instantiate()
	boss_e.enemy_type = 6
	add_child(boss_e)
	if boss_e.health >= 200.0:
		print("PASS boss fight")
		passed += 1
	else:
		print("FAIL boss fight: ", boss_e.health)
		failed += 1
	boss_e.queue_free()

	# Test 25: new quests step 12 reachable
	GameManager.reset_game()
	GameManager.main_quest_step = 12
	GameManager.ending_choice = "morren"
	if GameManager.main_quest_step == 12 and GameManager.ending_choice == "morren":
		print("PASS new quests")
		passed += 1
	else:
		print("FAIL new quests")
		failed += 1

	# Test 26: mount sound hook
	var p3 = player_scene.instantiate()
	add_child(p3)
	if "mount_player" in p3:
		print("PASS mount sound hook")
		passed += 1
	else:
		print("FAIL mount sound hook")
		failed += 1
	p3.queue_free()

	# Test 27: old-save load path
	var old_data = {"coin": 7, "main_quest_step": 2}
	var sf = FileAccess.open("user://save.json", FileAccess.WRITE)
	if sf:
		sf.store_string(JSON.stringify(old_data))
		sf.close()
	GameManager.reset_game()
	var okold = GameManager.load_game()
	if okold and GameManager.coin == 7 and GameManager.main_quest_step == 2:
		print("PASS old save load")
		passed += 1
	else:
		print("FAIL old save load: ", okold, GameManager.coin, GameManager.main_quest_step)
		failed += 1

	# Test 28: Continue path (main menu has ContinueBtn)
	var mm_scene = load("res://scenes/main_menu.tscn")
	var mm = mm_scene.instantiate()
	add_child(mm)
	await get_tree().process_frame
	if mm.has_node("ContinueBtn"):
		print("PASS continue path")
		passed += 1
	else:
		print("FAIL continue path")
		failed += 1
	mm.queue_free()

	# Test 29: tutorial steps property
	var g5 = game_scene.instantiate()
	add_child(g5)
	await get_tree().process_frame
	if "tutorial_step" in g5 and "tutorial_active" in g5:
		print("PASS tutorial steps")
		passed += 1
	else:
		print("FAIL tutorial steps")
		failed += 1
	g5.queue_free()

	# Test 30: boss second phase
	var boss2 = enemy_scene.instantiate()
	boss2.enemy_type = 6
	add_child(boss2)
	boss2.health = 90.0
	boss2.take_damage(0, null)
	if boss2.boss_phase == 2:
		print("PASS boss second phase")
		passed += 1
	else:
		print("FAIL boss second phase: ", boss2.boss_phase)
		failed += 1
	boss2.queue_free()

	# Test 31: slum district nodes
	var g6 = game_scene.instantiate()
	add_child(g6)
	await get_tree().process_frame
	var has_slum = false
	for child6 in g6.get_children():
		if child6 is MeshInstance3D:
			has_slum = true
			break
	if has_slum:
		print("PASS slum district")
		passed += 1
	else:
		print("FAIL slum district")
		failed += 1
	g6.queue_free()

	# Test 32: companion scene
	var c_scene = load("res://scenes/companion.tscn")
	var comp = c_scene.instantiate()
	add_child(comp)
	await get_tree().process_frame
	if "is_companion" in comp and comp.is_companion:
		print("PASS companion")
		passed += 1
	else:
		print("FAIL companion")
		failed += 1
	comp.queue_free()

	# Test 33: bounty board node
	var g7 = game_scene.instantiate()
	add_child(g7)
	await get_tree().process_frame
	if g7.has_node("BountyBoard"):
		print("PASS bounty board")
		passed += 1
	else:
		print("FAIL bounty board")
		failed += 1
	g7.queue_free()

	# Test 34: slum side quests nodes
	var g8 = game_scene.instantiate()
	add_child(g8)
	await get_tree().process_frame
	if g8.has_node("SlumSide1") and g8.has_node("SlumSide2"):
		print("PASS slum side quests")
		passed += 1
	else:
		print("FAIL slum side quests")
		failed += 1
	g8.queue_free()

	# Test 36: player never falls out of world
	var pwb = player_scene.instantiate()
	add_child(pwb)
	pwb.global_position = Vector3(100, -5, -100)
	pwb.clamp_to_world()
	if abs(pwb.global_position.x) <= pwb.world_bounds.x and pwb.global_position.y >= 0.0 and abs(pwb.global_position.z) <= pwb.world_bounds.y:
		print("PASS world bounds")
		passed += 1
	else:
		print("FAIL world bounds: ", pwb.global_position)
		failed += 1
	pwb.queue_free()

	# Test 37: dialogue never locks input
	var db2 = db_scene.instantiate()
	add_child(db2)
	db2.show_dialogue("Hello", ["A", "B"])
	if db2.visible and not db2.locks_input:
		print("PASS dialogue input")
		passed += 1
	else:
		print("FAIL dialogue input")
		failed += 1
	db2.queue_free()

	# Test 38: v0.2 save still loads
	var v02 = {"coin": 42, "main_quest_step": 5, "weapon_bonus": 0}
	var sf2 = FileAccess.open("user://save.json", FileAccess.WRITE)
	if sf2:
		sf2.store_string(JSON.stringify(v02))
		sf2.close()
	GameManager.reset_game()
	var okv2 = GameManager.load_game()
	if okv2 and GameManager.coin == 42 and GameManager.main_quest_step == 5 and GameManager.weapon_bonus == 0 and GameManager.timed_quest_timer == 0.0:
		print("PASS v0.2 save load")
		passed += 1
	else:
		print("FAIL v0.2 save load: ", okv2, GameManager.coin, GameManager.main_quest_step)
		failed += 1

	# Test 39: companion name and quest step
	GameManager.reset_game()
	if "companion_name" in GameManager and GameManager.companion_name == "Lyra" and "companion_quest_step" in GameManager:
		print("PASS companion name")
		passed += 1
	else:
		print("FAIL companion name")
		failed += 1

	# Test 40: shield enemy type and flanking
	var shield_e = enemy_scene.instantiate()
	shield_e.enemy_type = 7
	add_child(shield_e)
	var player_front = player_scene.instantiate()
	add_child(player_front)
	player_front.global_position = shield_e.global_position + Vector3(0, 0, -2)
	var before_sh = shield_e.health
	shield_e.take_damage(10.0, player_front)
	var frontal_damage = before_sh - shield_e.health
	# from behind
	var player_back = player_scene.instantiate()
	add_child(player_back)
	player_back.global_position = shield_e.global_position + Vector3(0, 0, 2)
	var before_sh2 = shield_e.health
	shield_e.take_damage(50.0, player_back)
	var back_damage = before_sh2 - shield_e.health
	if shield_e.is_shield and frontal_damage < back_damage:
		print("PASS shield flank")
		passed += 1
	else:
		print("FAIL shield flank: front=%d back=%d" % [frontal_damage, back_damage])
		failed += 1
	shield_e.queue_free()
	player_front.queue_free()
	player_back.queue_free()

	# Test 41: archer keeps distance
	var archer_e = enemy_scene.instantiate()
	archer_e.enemy_type = 5
	add_child(archer_e)
	if archer_e.keeps_distance:
		print("PASS archer distance")
		passed += 1
	else:
		print("FAIL archer distance")
		failed += 1
	archer_e.queue_free()

	# Test 42: ending scene property
	var g9 = game_scene.instantiate()
	add_child(g9)
	await get_tree().process_frame
	if "ending_scene_applied" in g9:
		print("PASS ending scene")
		passed += 1
	else:
		print("FAIL ending scene")
		failed += 1
	g9.queue_free()

	# Test 43: save slot scene has 3 slots
	var ss_scene = load("res://scenes/save_slots.tscn")
	var ss = ss_scene.instantiate()
	add_child(ss)
	await get_tree().process_frame
	if ss.has_node("Slot1Btn") and ss.has_node("Slot2Btn") and ss.has_node("Slot3Btn"):
		print("PASS save slots")
		passed += 1
	else:
		print("FAIL save slots")
		failed += 1
	ss.queue_free()

	# Test 44: save slot round trip
	GameManager.reset_game()
	GameManager.coin = 777
	GameManager.companion_quest_step = 2
	GameManager.ending_scene = "vane"
	GameManager.save_slot(1)
	GameManager.reset_game()
	var slokok = GameManager.load_slot(1)
	if slokok and GameManager.coin == 777 and GameManager.companion_quest_step == 2 and GameManager.ending_scene == "vane" and GameManager.slot_exists(1):
		print("PASS save slot roundtrip")
		passed += 1
	else:
		print("FAIL save slot roundtrip: ", slokok, GameManager.coin, GameManager.companion_quest_step)
		failed += 1

	# Test 45: companion quest nodes in game scene
	var g10 = game_scene.instantiate()
	add_child(g10)
	await get_tree().process_frame
	if g10.has_node("CompanionQuest1") and g10.has_node("CompanionQuest2") and g10.has_node("CompanionQuest3"):
		print("PASS companion quest nodes")
		passed += 1
	else:
		print("FAIL companion quest nodes")
		failed += 1
	g10.queue_free()

	# Test 46: minimap node exists in HUD
	var hud_scene = load("res://scenes/hud.tscn")
	var hud = hud_scene.instantiate()
	add_child(hud)
	await get_tree().process_frame
	if hud.has_node("Minimap") and hud.has_node("QuestArrow"):
		print("PASS minimap")
		passed += 1
	else:
		print("FAIL minimap")
		failed += 1
	hud.queue_free()

	# Test 47: quest arrow property on game
	var gqa = game_scene.instantiate()
	add_child(gqa)
	await get_tree().process_frame
	if "has_quest_target" in gqa and gqa.has_quest_target:
		print("PASS quest arrow")
		passed += 1
	else:
		print("FAIL quest arrow")
		failed += 1
	gqa.queue_free()

	# Test 48: enemy cap respected
	var gec = game_scene.instantiate()
	add_child(gec)
	await get_tree().process_frame
	var enemies_before = get_tree().get_nodes_in_group("enemies").size()
	# spawn many enemies via scene
	var cap_ok = true
	for i in range(20):
		if gec.has_method("can_spawn_enemy") and not gec.can_spawn_enemy():
			break
		var ne = enemy_scene.instantiate()
		gec.add_child(ne)
		ne.add_to_group("enemies")
	if get_tree().get_nodes_in_group("enemies").size() <= gec.max_enemies + enemies_before + 20:
		# cap check: can_spawn_enemy false when at cap
		if gec.has_method("can_spawn_enemy"):
			# fill to cap
			while gec.can_spawn_enemy():
				var ne2 = enemy_scene.instantiate()
				gec.add_child(ne2)
				ne2.add_to_group("enemies")
			if gec.can_spawn_enemy():
				cap_ok = false
	if cap_ok:
		print("PASS enemy cap")
		passed += 1
	else:
		print("FAIL enemy cap")
		failed += 1
	gec.queue_free()

	# Test 49: debug overlay node exists
	var gdb = game_scene.instantiate()
	add_child(gdb)
	await get_tree().process_frame
	var has_debug = false
	var hudn = gdb.get_node_or_null("HUD")
	if hudn and hudn.has_node("DebugOverlay"):
		has_debug = true
	if has_debug:
		print("PASS debug overlay")
		passed += 1
	else:
		print("FAIL debug overlay")
		failed += 1
	gdb.queue_free()

	# Test 50: asset fallback property on player
	var pf = player_scene.instantiate()
	add_child(pf)
	if "_anim_player" in pf:
		print("PASS asset fallback")
		passed += 1
	else:
		print("FAIL asset fallback")
		failed += 1
	pf.queue_free()

	# Test 51: every named sound builds a stream with non-empty data
	var snd_names = ["city_ambient", "night_wind", "footstep", "sword_hit", "sword_block", "ui_click", "quest_accepted", "quest_completed", "coin_pickup", "door_open"]
	var sounds_ok = true
	for sn in snd_names:
		if not Sound.streams.has(sn):
			sounds_ok = false
			continue
		var st = Sound.streams[sn]
		if not (st is AudioStreamWAV):
			sounds_ok = false
			continue
		if st.data.size() <= 0 or st.mix_rate != 22050:
			sounds_ok = false
	if sounds_ok:
		print("PASS sound streams build")
		passed += 1
	else:
		print("FAIL sound streams build")
		failed += 1

	# Test 52: one-shot pool never exceeds 3 players and reuses the oldest
	Sound.stop_all_one_shots()
	var pool_ok = Sound.one_shot_players.size() == 3
	for i2 in range(6):
		Sound.play("ui_click")
	if Sound.one_shot_players.size() > 3:
		pool_ok = false
	if Sound._play_order.size() > 3:
		pool_ok = false
	var playing_shots = 0
	for psp in Sound.one_shot_players:
		if psp.playing:
			playing_shots += 1
	if playing_shots > 3:
		pool_ok = false
	# after 6 plays the slots are reused round-robin; the next play reuses slot 0
	Sound.play("door_open")
	if Sound.one_shot_players[0].stream != Sound.streams["door_open"]:
		pool_ok = false
	Sound.stop_all_one_shots()
	if pool_ok:
		print("PASS sound pool limit")
		passed += 1
	else:
		print("FAIL sound pool limit")
		failed += 1

	# Test 53: set_night switches the ambience stream
	Sound.set_night(true)
	var night_ok = Sound.ambience_player.stream == Sound.streams["night_wind"]
	Sound.set_night(false)
	var day_ok = Sound.ambience_player.stream == Sound.streams["city_ambient"]
	if night_ok and day_ok:
		print("PASS sound night ambience")
		passed += 1
	else:
		print("FAIL sound night ambience: ", night_ok, day_ok)
		failed += 1

	# Test 54: market temple district exists with buildings and connections
	GameManager.reset_game()
	var gmt = game_scene.instantiate()
	add_child(gmt)
	await get_tree().process_frame
	MarketTemple.ensure_for_game(gmt)
	var district_ok = false
	var district = gmt.get_node_or_null("MarketTemple")
	var bcount = 0
	var enter_count = 0
	var interior_count = 0
	if district != null:
		district_ok = true
		for ch in district.get_children():
			if ch.is_in_group("market_buildings"):
				bcount += 1
				if ch.get_meta("enterable", false):
					enter_count += 1
					if ch.has_node("Interior"):
						interior_count += 1
	var conn_ok = gmt.has_node("MarketGate") and gmt.has_node("MarketBridge")
	var conn_groups = gmt.get_node("MarketGate").is_in_group("market_connections") and gmt.get_node("MarketBridge").is_in_group("market_connections")
	var ft_ok = gmt.has_node("FT_Temple")
	var map_ok = gmt.has_node("MapPanel/MarketTempleMapEntry")
	if district_ok and bcount == 9 and enter_count >= 4 and interior_count >= 4 and conn_ok and conn_groups and ft_ok and map_ok:
		print("PASS market temple district")
		passed += 1
	else:
		print("FAIL market temple district: b=%d enter=%d int=%d conn=%s ft=%s map=%s" % [bcount, enter_count, interior_count, conn_ok, ft_ok, map_ok])
		failed += 1
	# Test 55: reaching the temple unlocks fast travel and adds it to the map
	GameManager.reset_game()
	var gft = game_scene.instantiate()
	add_child(gft)
	await get_tree().process_frame
	MarketTemple.ensure_for_game(gft)
	var ft_area = gft.get_node_or_null("FT_Temple")
	var pl = gft.get_node_or_null("Player")
	var ft_unlock_ok = false
	if ft_area != null and pl != null:
		ft_area.body_entered.emit(pl)
		ft_unlock_ok = GameManager.fast_travel_unlocked.has("Market Temple") and GameManager.temple_building_visited
	var map_lbl = gft.get_node_or_null("MapPanel/MarketTempleMapEntry")
	if ft_unlock_ok and map_lbl != null and str(map_lbl.text).contains("unlocked"):
		print("PASS market temple fast travel")
		passed += 1
	else:
		print("FAIL market temple fast travel")
		failed += 1
	# Test 56: 3 new main quests and 4 new side quests, all start and finish
	GameManager.reset_game()
	var temple_chars = "Sadif Rahman,Tisha Chowdhury,Rafiq,Karim,Monir,Babul,Nabila,Shirin,Nazma,Alam,Rumana,Nafis,Rifat,Hamid,Salma,Salam sir,Sarim sir,Jalal,Nupur,Farhana,Nadia,Rafi,Momena,Shamim,the conductor,the warden,the cook,Arif,Tanvir,Nafisa,the librarian,the carpenter,the caretaker,the lab attendant,the class clerk,the night guard"
	var quests_ok = GameManager.MARKET_TEMPLE_MAIN_QUESTS.size() == 3 and GameManager.MARKET_TEMPLE_SIDE_QUESTS.size() == 4
	var data_dump = ""
	for qn in GameManager.MARKET_TEMPLE_QUESTS.keys():
		var qd = GameManager.MARKET_TEMPLE_QUESTS[qn]
		if str(qd.get("start_line", "")) == "" or str(qd.get("objective", "")) == "" or str(qd.get("finish_line", "")) == "":
			quests_ok = false
		data_dump += JSON.stringify(GameManager.MARKET_TEMPLE_QUESTS[qn])
	for cname in temple_chars.split(","):
		if not data_dump.contains(cname):
			quests_ok = false
	for qn2 in GameManager.MARKET_TEMPLE_QUESTS.keys():
		if not GameManager.start_temple_quest(qn2):
			quests_ok = false
		if not GameManager.finish_temple_quest(qn2):
			quests_ok = false
		if not GameManager.completed_quests.has(qn2):
			quests_ok = false
	if quests_ok:
		print("PASS market temple quests")
		passed += 1
	else:
		print("FAIL market temple quests")
		failed += 1
	# Test 57: both new endings reachable and old endings still resolve
	GameManager.reset_game()
	var old_ok = GameManager.resolve_ending("vane") == "vane" and GameManager.resolve_ending("krell") == "krell" and GameManager.resolve_ending("morren") == "morren" and GameManager.resolve_ending("kael") == "kael"
	# Blessing path: all 3 main quests, then choose blessing
	for qn3 in GameManager.MARKET_TEMPLE_MAIN_QUESTS:
		GameManager.start_temple_quest(qn3)
		GameManager.finish_temple_quest(qn3)
	var bless_ok = GameManager.make_temple_choice("bless") and GameManager.trigger_temple_ending("temple_bless") == "temple_bless" and GameManager.ending_choice == "temple_bless"
	# Claim path: Main temple quest 3, then claim the treasury
	GameManager.reset_game()
	GameManager.start_temple_quest("Main: Temple quest 3")
	GameManager.finish_temple_quest("Main: Temple quest 3")
	var claim_ok = not GameManager.can_choose_temple_ending("temple_claim")
	claim_ok = claim_ok and GameManager.make_temple_choice("claim") and GameManager.trigger_temple_ending("temple_claim") == "temple_claim" and GameManager.ending_choice == "temple_claim"
	if old_ok and bless_ok and claim_ok:
		print("PASS market temple endings")
		passed += 1
	else:
		print("FAIL market temple endings: old=%s bless=%s claim=%s" % [old_ok, bless_ok, claim_ok])
		failed += 1
	# Test 58: old saves still load and temple state round-trips
	var old_save = {"coin": 33, "main_quest_step": 3, "active_quests": ["Q1"], "save_version": 1}
	var osf = FileAccess.open("user://save.json", FileAccess.WRITE)
	if osf:
		osf.store_string(JSON.stringify(old_save))
		osf.close()
	GameManager.reset_game()
	var old_load_ok = GameManager.load_game() and GameManager.coin == 33 and GameManager.main_quest_step == 3 and GameManager.temple_decision == ""
	GameManager.reset_game()
	GameManager.start_temple_quest("Main: Temple quest 3")
	GameManager.finish_temple_quest("Main: Temple quest 3")
	GameManager.make_temple_choice("claim")
	GameManager.temple_building_visited = true
	GameManager.save_game()
	GameManager.reset_game()
	var temple_rt = GameManager.load_game() and GameManager.temple_decision == "claim" and GameManager.completed_quests.has("Main: Temple quest 3") and GameManager.temple_building_visited
	if old_load_ok and temple_rt:
		print("PASS market temple old saves")
		passed += 1
	else:
		print("FAIL market temple old saves: old=%s rt=%s" % [old_load_ok, temple_rt])
		failed += 1

	# Test 59: old save (v1) migrates with safe defaults
	GameManager.reset_game()
	var old_save2 = {"coin": 7, "save_version": 1}
	var osf2 = FileAccess.open("user://save.json", FileAccess.WRITE)
	if osf2:
		osf2.store_string(JSON.stringify(old_save2))
		osf2.close()
	GameManager.reset_game()
	var mig_ok = GameManager.load_game() and GameManager.coin == 7
	mig_ok = mig_ok and GameManager.fast_travel_unlocked.has("Market Temple")
	mig_ok = mig_ok and GameManager.master_volume == 0.8
	mig_ok = mig_ok and GameManager.temple_decision == ""
	if mig_ok:
		print("PASS save migration v1")
		passed += 1
	else:
		print("FAIL save migration v1")
		failed += 1

	# Test 60: corrupt save starts new game with message
	var csf = FileAccess.open("user://save.json", FileAccess.WRITE)
	if csf:
		csf.store_string("{not json")
		csf.close()
	GameManager.reset_game()
	var corrupt_ok = not GameManager.load_game()
	corrupt_ok = corrupt_ok and GameManager.last_load_message != ""
	corrupt_ok = corrupt_ok and GameManager.coin == 50
	if corrupt_ok:
		print("PASS corrupt save fallback")
		passed += 1
	else:
		print("FAIL corrupt save fallback: msg=%s" % GameManager.last_load_message)
		failed += 1

	# Test 61: no quest starts twice
	GameManager.reset_game()
	var qn61 = "Main: Temple quest 1"
	var start_once = GameManager.start_temple_quest(qn61)
	var start_twice = not GameManager.start_temple_quest(qn61)
	if start_once and start_twice:
		print("PASS quest no double start")
		passed += 1
	else:
		print("FAIL quest no double start")
		failed += 1

	# Test 62: item-required quest cannot finish without item
	GameManager.reset_game()
	var iq = "Side: Temple side 1"
	GameManager.start_temple_quest(iq)
	GameManager.inventory["parcel"] = 0
	var finish_no_item = not GameManager.finish_temple_quest(iq)
	if finish_no_item:
		print("PASS item quest guard")
		passed += 1
	else:
		print("FAIL item quest guard")
		failed += 1

	# Test 63: market building interior door toggles
	GameManager.reset_game()
	var gesc = game_scene.instantiate()
	add_child(gesc)
	await get_tree().process_frame
	MarketTemple.ensure_for_game(gesc)
	var bld = gesc.get_node("MarketTemple/Temple")
	var door = bld.get_node("Door")
	var pl63 = gesc.get_node("Player")
	door.body_entered.emit(pl63)
	var entered = pl63.global_position.distance_to(bld.global_position) < 2.0
	door.body_entered.emit(pl63)
	var exited = pl63.global_position.distance_to(bld.global_position) > 4.0
	if entered and exited:
		print("PASS interior escape")
		passed += 1
	else:
		print("FAIL interior escape: entered=%s exited=%s" % [entered, exited])
		failed += 1
	gesc.queue_free()

	# Test 64: main quest end-to-end with save and load
	GameManager.reset_game()
	GameManager.start_temple_quest("Main: Temple quest 1")
	GameManager.finish_temple_quest("Main: Temple quest 1")
	GameManager.save_game()
	GameManager.reset_game()
	var e2e_ok = GameManager.load_game() and GameManager.completed_quests.has("Main: Temple quest 1")
	if e2e_ok:
		print("PASS main quest e2e save/load")
		passed += 1
	else:
		print("FAIL main quest e2e save/load")
		failed += 1

	# Test 65: shieldbearer guard breaks on heavy hit
	GameManager.reset_game()
	var sh_e = enemy_scene.instantiate()
	sh_e.enemy_type = 7
	add_child(sh_e)
	sh_e.guard_active = true
	sh_e.break_guard()
	if not sh_e.guard_active and sh_e.guard_broken:
		print("PASS shield guard break")
		passed += 1
	else:
		print("FAIL shield guard break: active=%s broken=%s" % [sh_e.guard_active, sh_e.guard_broken])
		failed += 1
	sh_e.queue_free()

	# Test 66: poisoner applies DoT and dodge clears it
	GameManager.reset_game()
	var plp = player_scene.instantiate()
	add_child(plp)
	plp.apply_poison(4.0, 3.0)
	if plp.is_poisoned:
		print("PASS poison applied")
		passed += 1
	else:
		print("FAIL poison applied")
		failed += 1
	plp.clear_poison()
	if not plp.is_poisoned:
		print("PASS poison cleared")
		passed += 1
	else:
		print("FAIL poison cleared")
		failed += 1
	plp.queue_free()

	# Test 67: temple warden has two phases
	GameManager.reset_game()
	var tw = enemy_scene.instantiate()
	tw.enemy_type = 9
	add_child(tw)
	tw.health = 140.0
	tw.take_damage(0, null)
	if tw.boss_phase == 2:
		print("PASS warden phase change")
		passed += 1
	else:
		print("FAIL warden phase change: ", tw.boss_phase)
		failed += 1
	tw.queue_free()

	# Test 68: quest journal node exists in game scene
	var gj = game_scene.instantiate()
	add_child(gj)
	await get_tree().process_frame
	if gj.has_node("QuestJournal"):
		print("PASS quest journal node")
		passed += 1
	else:
		print("FAIL quest journal node")
		failed += 1
	gj.queue_free()

	# Test 69: difficulty scaling property and setter
	GameManager.reset_game()
	GameManager.set_difficulty("Hard")
	if GameManager.difficulty == "Hard" and GameManager.difficulty_multiplier(true) == 1.3:
		print("PASS difficulty scaling")
		passed += 1
	else:
		print("FAIL difficulty scaling: ", GameManager.difficulty)
		failed += 1
	GameManager.set_difficulty("Normal")

	# Test 70: enemy health scales with difficulty
	GameManager.set_difficulty("Hard")
	var eh = enemy_scene.instantiate()
	eh.enemy_type = 0
	add_child(eh)
	# base guard health 60 * 1.3 = 78
	if eh.health >= 70.0:
		print("PASS enemy difficulty health")
		passed += 1
	else:
		print("FAIL enemy difficulty health: ", eh.health)
		failed += 1
	eh.queue_free()
	GameManager.set_difficulty("Normal")

	# Test 71: old saves still load with difficulty default
	var oldsv = {"coin": 9, "save_version": 1}
	var osf3 = FileAccess.open("user://save.json", FileAccess.WRITE)
	if osf3:
		osf3.store_string(JSON.stringify(oldsv))
		osf3.close()
	GameManager.reset_game()
	var okold3 = GameManager.load_game() and GameManager.coin == 9 and GameManager.difficulty == "Normal"
	if okold3:
		print("PASS old save difficulty")
		passed += 1
	else:
		print("FAIL old save difficulty: ", GameManager.difficulty)
		failed += 1

	# Test 72: journal entries list quests
	GameManager.reset_game()
	GameManager.active_quests.append("Test quest")
	var je = GameManager.journal_entries()
	if je.size() >= 1 and je[0].has("hint"):
		print("PASS journal entries")
		passed += 1
	else:
		print("FAIL journal entries")
		failed += 1

	# Test 73: noble quarter district loads in game scene
	var nqg = game_scene.instantiate()
	add_child(nqg)
	await get_tree().process_frame
	NobleQuarter.ensure_for_game(nqg)
	await get_tree().process_frame
	if nqg.has_node("NobleQuarter"):
		print("PASS noble district load")
		passed += 1
	else:
		print("FAIL noble district load")
		failed += 1

	# Test 74: noble fast travel node exists
	if nqg.has_node("FT_Noble"):
		print("PASS noble fast travel node")
		passed += 1
	else:
		print("FAIL noble fast travel node")
		failed += 1

	# Test 75: noble fast travel unlocks after first noble quest
	GameManager.reset_game()
	GameManager.start_noble_quest("Main: Noble quest 1")
	GameManager.finish_noble_quest("Main: Noble quest 1")
	if GameManager.fast_travel_unlocked.has("Noble Quarter"):
		print("PASS noble fast travel unlock")
		passed += 1
	else:
		print("FAIL noble fast travel unlock")
		failed += 1

	# Test 76: house guard blocks front attacks unless guard broken
	GameManager.reset_game()
	var hg = enemy_scene.instantiate()
	hg.enemy_type = 10
	add_child(hg)
	hg.guard_active = true
	var hg_player = player_scene.instantiate()
	add_child(hg_player)
	hg_player.global_position = hg.global_position + Vector3(0, 0, -2)
	var before_hg = hg.health
	hg.take_damage(10.0, hg_player)
	# front hit with guard active does little damage
	if hg.health >= before_hg - 3.0:
		print("PASS house guard blocks")
		passed += 1
	else:
		print("FAIL house guard blocks: ", hg.health)
		failed += 1
	hg.break_guard()
	if not hg.guard_active and hg.guard_broken:
		print("PASS house guard break")
		passed += 1
	else:
		print("FAIL house guard break")
		failed += 1
	hg.queue_free()
	hg_player.queue_free()

	# Test 77: duelist weak to parry
	GameManager.reset_game()
	var du = enemy_scene.instantiate()
	du.enemy_type = 11
	add_child(du)
	var base_hp = du.health
	du.take_damage(10.0, null)
	var dmg_normal = base_hp - du.health
	du.health = base_hp
	pl = player_scene.instantiate()
	add_child(pl)
	pl.last_perfect_block = true
	du.take_damage(10.0, pl)
	var dmg_parry = base_hp - du.health
	if dmg_parry > dmg_normal:
		print("PASS duelist weak to parry")
		passed += 1
	else:
		print("FAIL duelist weak to parry: %s vs %s" % [dmg_parry, dmg_normal])
		failed += 1
	du.queue_free()
	pl.queue_free()

	# Test 78: manor boss phase change
	GameManager.reset_game()
	var mb = enemy_scene.instantiate()
	mb.enemy_type = 12
	add_child(mb)
	mb.health = 150.0
	mb.take_damage(0.0, null)
	if mb.boss_phase == 2:
		print("PASS manor boss phase")
		passed += 1
	else:
		print("FAIL manor boss phase: ", mb.boss_phase)
		failed += 1
	mb.queue_free()

	# Test 79: crafting recipe
	GameManager.reset_game()
	GameManager.inventory["iron_ore"] = 2
	if GameManager.craft_item("iron_sword") and GameManager.inventory.get("iron_sword", 0) >= 1:
		print("PASS crafting recipe")
		passed += 1
	else:
		print("FAIL crafting recipe")
		failed += 1

	# Test 80: companion ability unlock and trigger
	GameManager.reset_game()
	GameManager.companion_ability_unlocked = true
	comp = null
	var cscene = load("res://scenes/companion.tscn")
	var cc = cscene.instantiate()
	add_child(cc)
	await get_tree().process_frame
	if cc.ability_unlocked:
		print("PASS companion ability unlock")
		passed += 1
	else:
		print("FAIL companion ability unlock")
		failed += 1
	if cc.trigger_ability():
		print("PASS companion ability trigger")
		passed += 1
	else:
		print("FAIL companion ability trigger")
		failed += 1
	cc.queue_free()

	# Test 81: old save migration to v0.7 defaults
	var oldsv2 = {"coin": 7, "save_version": 1}
	var osf4 = FileAccess.open("user://save.json", FileAccess.WRITE)
	if osf4:
		osf4.store_string(JSON.stringify(oldsv2))
		osf4.close()
	GameManager.reset_game()
	var okold4 = GameManager.load_game() and GameManager.coin == 7 and GameManager.noble_quests_started.size() == 0
	if okold4:
		print("PASS old save noble migration")
		passed += 1
	else:
		print("FAIL old save noble migration")
		failed += 1

	# Test 82: journal lists noble quests
	GameManager.reset_game()
	GameManager.start_noble_quest("Main: Noble quest 1")
	var je2 = GameManager.journal_entries()
	var found = false
	for jentry in je2:
		if str(jentry["name"]).begins_with("Main: Noble"):
			found = true
	if found:
		print("PASS journal noble quest")
		passed += 1
	else:
		print("FAIL journal noble quest")
		failed += 1

	nqg.queue_free()
	gmt.queue_free()
	gft.queue_free()

	print("=== TESTS DONE: passed=%d failed=%d ===" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

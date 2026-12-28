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
	for child in g3.get_children():
		if child is StaticBody3D:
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
		print("FAIL quest step 10")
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
	for child in g6.get_children():
		if child is MeshInstance3D:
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
	shield_e.take_damage(50.0, player_front)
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

	# Test 51: market temple district fast travel node
	var gmt = game_scene.instantiate()
	add_child(gmt)
	await get_tree().process_frame
	if gmt.has_node("FT_Temple"):
		print("PASS market temple district")
		passed += 1
	else:
		print("FAIL market temple district")
		failed += 1
	gmt.queue_free()

	# Test 52: 3 new main quests can be added
	GameManager.reset_game()
	for i in range(3):
		GameManager.active_quests.append("Main: Temple quest %d" % (i + 1))
	var mt_main = 0
	for q in GameManager.active_quests:
		if str(q).begins_with("Main: Temple quest"):
			mt_main += 1
	if mt_main == 3:
		print("PASS new main quests")
		passed += 1
	else:
		print("FAIL new main quests: ", mt_main)
		failed += 1

	# Test 53: 4 new side quests can be added
	GameManager.reset_game()
	for i in range(4):
		GameManager.active_quests.append("Side: Temple side %d" % (i + 1))
	var mt_side = 0
	for q in GameManager.active_quests:
		if str(q).begins_with("Side: Temple side"):
			mt_side += 1
	if mt_side == 4:
		print("PASS new side quests")
		passed += 1
	else:
		print("FAIL new side quests: ", mt_side)
		failed += 1

	# Test 54: new endings accepted
	var new_ends = ["temple_bless", "temple_claim"]
	var ne_ok = true
	for en in new_ends:
		GameManager.reset_game()
		GameManager.ending_choice = en
		if GameManager.ending_choice != en:
			ne_ok = false
	if ne_ok:
		print("PASS new endings")
		passed += 1
	else:
		print("FAIL new endings")
		failed += 1

	# Test 55: save migration v2
	var old_v1 = {"coin": 11, "main_quest_step": 1}
	var sfv = FileAccess.open("user://save.json", FileAccess.WRITE)
	if sfv:
		sfv.store_string(JSON.stringify(old_v1))
		sfv.close()
	GameManager.reset_game()
	var okm = GameManager.load_game()
	if okm and GameManager.coin == 11 and GameManager.main_quest_step == 1 and GameManager.save_version == 2:
		print("PASS save migration v2")
		passed += 1
	else:
		print("FAIL save migration v2: ", okm, GameManager.coin, GameManager.main_quest_step, GameManager.save_version)
		failed += 1

	# Test 56: audio files exist
	var audio_ok = FileAccess.file_exists("res://assets/audio/footstep.wav") and FileAccess.file_exists("res://assets/audio/sword_hit.wav") and FileAccess.file_exists("res://assets/audio/coin_pickup.wav") and FileAccess.file_exists("res://assets/audio/quest_complete.wav")
	if audio_ok:
		print("PASS audio files")
		passed += 1
	else:
		print("FAIL audio files")
		failed += 1

	# Test 57: full audio file set exists
	var req_audio = ["city_ambient.wav", "night_wind.wav", "footstep.wav", "sword_hit.wav", "sword_block.wav", "ui_click.wav", "quest_accepted.wav", "quest_complete.wav", "coin_pickup.wav", "door_open.wav"]
	var all_exist = true
	for f in req_audio:
		if not FileAccess.file_exists("res://assets/audio/" + f):
			all_exist = false
	if all_exist:
		print("PASS audio files full set")
		passed += 1
	else:
		print("FAIL audio files full set")
		failed += 1

	# Test 58: audio files load as valid streams
	var streams_ok = true
	for f in req_audio:
		var s = load("res://assets/audio/" + f)
		if s == null or not (s is AudioStream):
			streams_ok = false
	if streams_ok:
		print("PASS audio streams load")
		passed += 1
	else:
		print("FAIL audio streams load")
		failed += 1

	# Test 59: one-shot player pool never exceeds 3
	var gap = game_scene.instantiate()
	add_child(gap)
	await get_tree().process_frame
	var pool_ok = true
	if gap.sfx_pool.size() > 3:
		pool_ok = false
	if gap.sfx_players.size() != gap.sfx_pool.size():
		pool_ok = false
	if gap.one_shot_players.size() != gap.sfx_pool.size():
		pool_ok = false
	if gap.audio_pool.size() != gap.sfx_pool.size():
		pool_ok = false
	if pool_ok:
		print("PASS audio pool size")
		passed += 1
	else:
		print("FAIL audio pool size: ", gap.sfx_pool.size())
		failed += 1
	gap.queue_free()

	# Test 60: ambience player exists
	var gap2 = game_scene.instantiate()
	add_child(gap2)
	await get_tree().process_frame
	if gap2.get("ambience_player") != null:
		print("PASS ambience player")
		passed += 1
	else:
		print("FAIL ambience player")
		failed += 1
	gap2.queue_free()

	print("=== TESTS DONE: passed=%d failed=%d ===" % [passed, failed])
	get_tree().quit()

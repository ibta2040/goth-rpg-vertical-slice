extends Node3D

@export var day_length: float = 120.0
var time_of_day: float = 0.25 # 0..1
var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var night_spawned: bool = false
var night_ambient_player: AudioStreamPlayer
var tavern_player: AudioStreamPlayer
var quest_sting_player: AudioStreamPlayer
var ending_sting_player: AudioStreamPlayer
var tutorial_step: int = 0
var tutorial_timer: float = 0.0
var tutorial_active: bool = true
var ending_scene_applied: String = ""
var max_enemies: int = 8
var max_townsfolk: int = 12
var debug_overlay: Label = null
var debug_visible: bool = false
var quest_target: Vector3 = Vector3.ZERO
var has_quest_target: bool = false
var quest_journal: Control = null
var quest_journal_visible: bool = false

func _ready() -> void:
	add_to_group("game")
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	music_player.stream = load("res://assets/audio/music_loop.wav")
	music_player.autoplay = true
	add_child(music_player)
	music_player.play()
	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "SFX"
	add_child(sfx_player)
	# extra audio players
	night_ambient_player = AudioStreamPlayer.new()
	night_ambient_player.bus = "SFX"
	add_child(night_ambient_player)
	tavern_player = AudioStreamPlayer.new()
	tavern_player.bus = "SFX"
	add_child(tavern_player)
	quest_sting_player = AudioStreamPlayer.new()
	quest_sting_player.bus = "SFX"
	add_child(quest_sting_player)
	ending_sting_player = AudioStreamPlayer.new()
	ending_sting_player.bus = "SFX"
	add_child(ending_sting_player)
	# enemies deferred
	call_deferred("_spawn_enemies")
	# ground disabled; use y-clamp in player instead
	# interiors
	call_deferred("_spawn_interiors")
	call_deferred("_spawn_more_interiors")
	# map panel
	var mp = Control.new()
	mp.name = "MapPanel"
	mp.visible = false
	add_child(mp)
	var ml = Label.new()
	ml.name = "MapLabel"
	ml.text = "Map: (no unlocks)"
	mp.add_child(ml)
	# market + tavern
	_spawn_market_tavern()
	# visual floor
	var fmi = MeshInstance3D.new()
	var fbm = BoxMesh.new()
	fbm.size = Vector3(80, 0.2, 80)
	fmi.mesh = fbm
	add_child(fmi)
	fmi.global_position = Vector3(0, -0.1, 0)
	# spawn shop NPC
	_spawn_shop()
	_spawn_smith()
	# stable
	_spawn_stable()
	# start the player on the approach path for a new game
	var _ps = get_tree().get_nodes_in_group("player")
	if _ps.size() > 0 and GameManager.main_quest_step == 0:
		_ps[0].global_position = Vector3(0, 1, 8)
	# connect quest trigger
	_start_main_quest_if_needed()
	_spawn_fast_travel()
	_spawn_start_area()
	_spawn_fine()
	_spawn_expanded_district()
	_spawn_side_quests()
	_spawn_quest_triggers()
	_spawn_slum_district()
	_spawn_slum_quests()
	_spawn_slum_side_quests2()
	_spawn_bounty_board()
	_spawn_world_life()
	_spawn_new_main_quests()
	_spawn_companion_quests()
	_spawn_shield_archer()
	_spawn_quest_journal()
	call_deferred("_spawn_companion")
	_setup_world_environment()
	_setup_debug_overlay()
	_setup_lamps()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F3:
		debug_visible = not debug_visible
		if debug_overlay:
			debug_overlay.visible = debug_visible
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_J:
		_toggle_quest_journal()
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_C:
		_activate_companion_ability()
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_M:
		var mp = get_node_or_null("MapPanel")
		if mp:
			mp.visible = not mp.visible
			var ml = mp.get_node_or_null("MapLabel")
			if ml:
				var txt = "Fast travel unlocks:\n"
				for u in GameManager.fast_travel_unlocked:
					txt += "- " + str(u) + "\n"
				if GameManager.fast_travel_unlocked.size() == 0:
					txt += "(none yet)"
				ml.text = txt

func _process(delta: float) -> void:
	time_of_day = fmod(time_of_day + delta / day_length, 1.0)
	_update_lighting()
	if debug_overlay and debug_visible:
		debug_overlay.text = "nodes: %d\nframe: %.2f ms" % [get_tree().get_node_count(), delta * 1000.0]
	if tutorial_active:
		tutorial_timer += delta
		var db = get_node_or_null("DialogueBox")
		if db and not db.visible:
			if tutorial_step == 0 and tutorial_timer > 2.0:
				tutorial_step = 1
				db.show_dialogue("Tutorial: Move with WASD.")
			elif tutorial_step == 1 and tutorial_timer > 10.0:
				tutorial_step = 2
				db.show_dialogue("Tutorial: Attack with left mouse.")
			elif tutorial_step == 2 and tutorial_timer > 20.0:
				tutorial_step = 3
				db.show_dialogue("Tutorial: Block with Q.")
			elif tutorial_step == 3 and tutorial_timer > 30.0:
				tutorial_step = 4
				db.show_dialogue("Tutorial: Talk with E.")
			elif tutorial_step == 4 and tutorial_timer > 40.0:
				tutorial_step = 5
				db.show_dialogue("Tutorial: Mount at the stable.")
				tutorial_active = false
	# night-only event
	var is_night = time_of_day > 0.7 or time_of_day < 0.2
	if is_night and not night_spawned:
		night_spawned = true
		if can_spawn_enemy():
			var enemy_scene = load("res://scenes/enemy.tscn")
			var ne = enemy_scene.instantiate()
			ne.enemy_type = 3 # SKIRMISHER
			add_child(ne)
			ne.global_position = Vector3(-10, 0, -5)
		# night ambient
		if not night_ambient_player.playing and FileAccess.file_exists("res://assets/audio/night_ambient.wav"):
			night_ambient_player.stream = load("res://assets/audio/night_ambient.wav")
			night_ambient_player.play()
	if not is_night:
		night_spawned = false
		if night_ambient_player.playing:
			night_ambient_player.stop()
	# timed quest countdown
	if GameManager.timed_quest_active:
		GameManager.timed_quest_timer -= delta
		if GameManager.timed_quest_timer <= 0.0:
			GameManager.timed_quest_active = false
			GameManager.timed_quest_timer = 0.0
			if GameManager.active_quests.has("Timed: reach the keep"):
				GameManager.active_quests.erase("Timed: reach the keep")
			if not GameManager.failed_quests.has("Timed: reach the keep"):
				GameManager.failed_quests.append("Timed: reach the keep")
			_show_msg("Timed quest failed.")

func _update_lighting() -> void:
	var sun = $Sun
	# rotate sun around X
	var angle = time_of_day * TAU
	sun.rotation.x = angle - PI/2
	# energy based on height
	var height = sin(angle)
	sun.light_energy = clamp(height + 0.2, 0.05, 1.2)
	if height < 0:
		sun.light_color = Color(0.3, 0.3, 0.5)
	else:
		sun.light_color = Color(1.0, 0.85, 0.65)
	# warm evening tint near sunset
	if height >= 0 and height < 0.3:
		sun.light_color = Color(1.0, 0.6, 0.35)
		sun.light_energy = 0.9
	# night lamps brighter
	var market_lamp = get_node_or_null("MarketLamp")
	var dock_lamp = get_node_or_null("DockLamp")
	var is_night = height < 0
	if market_lamp:
		market_lamp.light_energy = 1.8 if is_night else 0.6
	if dock_lamp:
		dock_lamp.light_energy = 1.6 if is_night else 0.5

func _spawn_enemies() -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	# guard near castle gate
	var g = enemy_scene.instantiate()
	g.enemy_type = 0 # GUARD
	add_child(g)
	g.global_position = Vector3(0, 0, -18)
	# cutthroat in alley
	var c = enemy_scene.instantiate()
	c.enemy_type = 1 # CUTTHROAT
	add_child(c)
	c.global_position = Vector3(-8, 0, 5)
	# champion at docks
	var ch = enemy_scene.instantiate()
	ch.enemy_type = 2 # CHAMPION
	add_child(ch)
	ch.global_position = Vector3(12, 0, 8)

func _spawn_market_tavern() -> void:
	# market stalls
	for i in range(5):
		var stall = MeshInstance3D.new()
		var sm = BoxMesh.new()
		sm.size = Vector3(2, 1.5, 2)
		stall.mesh = sm
		add_child(stall)
		stall.global_position = Vector3(-12 + i*3, 0.75, 10)
	# tavern building + interior
	var tavern = MeshInstance3D.new()
	var tm = BoxMesh.new()
	tm.size = Vector3(6, 3, 6)
	tavern.mesh = tm
	add_child(tavern)
	tavern.global_position = Vector3(-18, 1.5, 10)
	_make_room(Vector3(-18, 1.5, 10), Vector3(6, 3, 6), Vector3(0, -0.5, -3.2))
	# tavern ambient area
	var tarea = Area3D.new()
	tarea.name = "TavernArea"
	add_child(tarea)
	tarea.global_position = Vector3(-18, 0, 10)
	var tcol = CollisionShape3D.new()
	var tsh = BoxShape3D.new()
	tsh.size = Vector3(6, 3, 6)
	tcol.shape = tsh
	tarea.add_child(tcol)
	tarea.body_entered.connect(func(b):
		if b.is_in_group("player") and FileAccess.file_exists("res://assets/audio/tavern_loop.wav"):
			tavern_player.stream = load("res://assets/audio/tavern_loop.wav")
			tavern_player.play()
	)
	tarea.body_exited.connect(func(b):
		if b.is_in_group("player"):
			tavern_player.stop()
	)
	# side quest start area inside tavern
	var tq = Area3D.new()
	tq.name = "TavernQuest"
	add_child(tq)
	tq.global_position = Vector3(-18, 0, 10)
	var tc = CollisionShape3D.new()
	var ts = BoxShape3D.new()
	ts.size = Vector3(2,2,2)
	tc.shape = ts
	tq.add_child(tc)
	tq.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Tavern rumor"):
			GameManager.active_quests.append("Side: Tavern rumor")
			var db = get_node("DialogueBox")
			db.show_dialogue("Bartender: A stranger asks for you. Meet him at midnight.", ["Accept", "Decline"])
	)

func _spawn_stable() -> void:
	var area = Area3D.new()
	area.name = "Stable"
	area.add_to_group("stable")
	add_child(area)
	area.global_position = Vector3(-5, 0, -10)
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(3, 2, 3)
	col.shape = shape
	area.add_child(col)
	# visual stable
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(4, 2, 4)
	mi.mesh = bm
	add_child(mi)
	mi.global_position = Vector3(-5, 1, -10)

func _spawn_shop() -> void:
	# create a simple shop area with label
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
				sfx_player.stream = load("res://assets/audio/coin_pickup.wav")
				sfx_player.play()
			else:
				_show_msg("Not enough coin.")
		1:
			if GameManager.coin >= 20:
				GameManager.coin -= 20
				GameManager.inventory["potion"] = GameManager.inventory.get("potion", 0) + 1
				_show_msg("Bought a potion.")
				sfx_player.stream = load("res://assets/audio/coin_pickup.wav")
				sfx_player.play()
			else:
				_show_msg("Not enough coin.")
		2:
			if GameManager.coin >= 10:
				GameManager.coin -= 10
				GameManager.inventory["food"] = GameManager.inventory.get("food", 0) + 1
				_show_msg("Bought food.")
				sfx_player.stream = load("res://assets/audio/coin_pickup.wav")
				sfx_player.play()
			else:
				_show_msg("Not enough coin.")
		3:
			pass
	GameManager.save_game()

func _spawn_fast_travel() -> void:
	# Castle gate point
	var p1 = Area3D.new()
	p1.name = "FT_CastleGate"
	add_child(p1)
	p1.global_position = Vector3(0, 0, -20)
	var c1 = CollisionShape3D.new()
	var s1 = BoxShape3D.new()
	s1.size = Vector3(3, 3, 3)
	c1.shape = s1
	p1.add_child(c1)
	p1.body_entered.connect(func(b): if b.is_in_group("player"): 
		if not GameManager.fast_travel_unlocked.has("Castle Gate"):
			GameManager.fast_travel_unlocked.append("Castle Gate")
		_fast_travel_prompt("Docks", Vector3(15, 1, 15)))
	# Docks point
	var p2 = Area3D.new()
	p2.name = "FT_Docks"
	add_child(p2)
	p2.global_position = Vector3(15, 0, 15)
	var c2 = CollisionShape3D.new()
	var s2 = BoxShape3D.new()
	s2.size = Vector3(3, 3, 3)
	c2.shape = s2
	p2.add_child(c2)
	p2.body_entered.connect(func(b): if b.is_in_group("player"): 
		if not GameManager.fast_travel_unlocked.has("Docks"):
			GameManager.fast_travel_unlocked.append("Docks")
		_fast_travel_prompt("Castle Gate", Vector3(0, 1, -20)))

func _fast_travel_prompt(dest_name: String, dest_pos: Vector3) -> void:
	var db = get_node("DialogueBox")
	db.show_dialogue("Fast travel to " + dest_name + "?", ["Yes", "No"])
	db.choice_made.connect(func(idx, _t):
		if idx == 0:
			var players = get_tree().get_nodes_in_group("player")
			if players.size() > 0:
				players[0].global_position = dest_pos
	, CONNECT_ONE_SHOT)

func _spawn_expanded_district() -> void:
	# Dock area (water plane + crates)
	var dock = MeshInstance3D.new()
	var dm = BoxMesh.new()
	dm.size = Vector3(12, 0.2, 8)
	dock.mesh = dm
	add_child(dock)
	dock.global_position = Vector3(15, 0.1, 15)
	# Alley (narrow passage)
	var alley = MeshInstance3D.new()
	var am = BoxMesh.new()
	am.size = Vector3(2, 3, 10)
	alley.mesh = am
	add_child(alley)
	alley.global_position = Vector3(-6, 1.5, 0)
	# Interior (a room)
	var room = MeshInstance3D.new()
	var rm = BoxMesh.new()
	rm.size = Vector3(6, 3, 6)
	room.mesh = rm
	add_child(room)
	room.global_position = Vector3(-15, 1.5, -5)

	# Second district: bridge/gate connecting to new street
	var bridge = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(4, 0.3, 12)
	bridge.mesh = bm
	add_child(bridge)
	bridge.global_position = Vector3(10, 0.15, 0)
	# gate arch
	var gate = MeshInstance3D.new()
	var gm = BoxMesh.new()
	gm.size = Vector3(4, 4, 0.5)
	gate.mesh = gm
	add_child(gate)
	gate.global_position = Vector3(10, 2, -6)
	# second street ground visual
	var street2 = MeshInstance3D.new()
	var s2m = BoxMesh.new()
	s2m.size = Vector3(24, 0.2, 80)
	street2.mesh = s2m
	add_child(street2)
	street2.global_position = Vector3(28, 0.1, 0)
	# landmark keep/temple
	var keep = MeshInstance3D.new()
	var km = BoxMesh.new()
	km.size = Vector3(8, 12, 8)
	keep.mesh = km
	add_child(keep)
	keep.global_position = Vector3(40, 6, 0)
	var spire = MeshInstance3D.new()
	var sm = BoxMesh.new()
	sm.size = Vector3(2, 6, 2)
	spire.mesh = sm
	add_child(spire)
	spire.global_position = Vector3(40, 15, 0)

func _play_quest_sting() -> void:
	if FileAccess.file_exists("res://assets/audio/quest_complete.wav"):
		quest_sting_player.stream = load("res://assets/audio/quest_complete.wav")
		quest_sting_player.play()

func _on_boss_defeated() -> void:
	var db = get_node("DialogueBox")
	db.show_dialogue("The Iron Champion falls. The arena is yours.", ["Continue"])
	_play_quest_sting()

func _show_msg(text: String) -> void:
	var db = get_node("DialogueBox")
	db.show_dialogue(text)

func _start_main_quest_if_needed() -> void:
	if GameManager.main_quest_step == 0 and GameManager.active_quests.size() == 0:
		GameManager.active_quests.append("Speak to Lord Vane at the castle gate")
		GameManager.main_quest_step = 1
		# trigger dialogue with Lord Vane
		var db = get_node("DialogueBox")
		var choices = ["I will serve House Vane.", "I serve no house.", "Tell me more."]
		db.show_dialogue("Lord Vane: The king is dead. House Vane needs a blade. Will you stand with us?", choices)
		db.choice_made.connect(_on_lord_vane_choice, CONNECT_ONE_SHOT)

func _on_lord_vane_choice(index: int, _text: String) -> void:
	match index:
		0:
			GameManager.add_reputation("Vane", 10)
			_play_quest_sting()
			GameManager.active_quests[0] = "Investigate the docks for Krell spies"
			GameManager.main_quest_step = 2
		1:
			GameManager.add_reputation("Vane", -5)
			_play_quest_sting()
			GameManager.active_quests[0] = "Find your own path in Ashford"
			GameManager.main_quest_step = 2
		2:
			_play_quest_sting()
			GameManager.active_quests[0] = "Decide your allegiance"
			# show follow-up
			var db = get_node("DialogueBox")
			db.show_dialogue("Lord Vane: House Krell murdered the king. House Morren plots from the sea. Choose a side, or die alone.")
	GameManager.save_game()

func _spawn_side_quests() -> void:
	var a = Area3D.new()
	a.name = "SQ1"
	add_child(a)
	a.global_position = Vector3(-8, 0, 5)
	var c = CollisionShape3D.new()
	var sh = BoxShape3D.new()
	sh.size = Vector3(2,2,2)
	c.shape = sh
	a.add_child(c)
	a.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Recover stolen goods"):
			GameManager.active_quests.append("Side: Recover stolen goods")
			var db = get_node("DialogueBox")
			db.show_dialogue("Merchant: Thieves stole my goods. Defeat the cutthroats!", ["Accept", "Decline"])
	)

	var a2 = Area3D.new()
	a2.name = "SQ2"
	add_child(a2)
	a2.global_position = Vector3(5, 0, 0)
	var c2 = CollisionShape3D.new()
	var sh2 = BoxShape3D.new()
	sh2.size = Vector3(2,2,2)
	c2.shape = sh2
	a2.add_child(c2)
	a2.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Guard caravan"):
			GameManager.active_quests.append("Side: Guard caravan")
			var db = get_node("DialogueBox")
			db.show_dialogue("Caravan master: Guard my caravan to the docks.", ["Accept", "Decline"])
	)

	var a3 = Area3D.new()
	a3.name = "SQ3"
	add_child(a3)
	a3.global_position = Vector3(12, 0, 8)
	var c3 = CollisionShape3D.new()
	var sh3 = BoxShape3D.new()
	sh3.size = Vector3(2,2,2)
	c3.shape = sh3
	a3.add_child(c3)
	a3.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Duel champion"):
			GameManager.active_quests.append("Side: Duel champion")
			var db = get_node("DialogueBox")
			db.show_dialogue("Champion: Face me in single combat!", ["Accept", "Decline"])
	)

	# SQ4: patrol second district
	var a4 = Area3D.new()
	a4.name = "SQ4"
	add_child(a4)
	a4.global_position = Vector3(28, 0, 0)
	var c4 = CollisionShape3D.new()
	var sh4 = BoxShape3D.new()
	sh4.size = Vector3(2,2,2)
	c4.shape = sh4
	a4.add_child(c4)
	a4.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Patrol second district"):
			GameManager.active_quests.append("Side: Patrol second district")
			var db = get_node("DialogueBox")
			db.show_dialogue("Guard captain: Patrol the new district for bandits.", ["Accept", "Decline"])
	)

	# SQ5: deliver message to keep
	var a5 = Area3D.new()
	a5.name = "SQ5"
	add_child(a5)
	a5.global_position = Vector3(40, 0, 0)
	var c5 = CollisionShape3D.new()
	var sh5 = BoxShape3D.new()
	sh5.size = Vector3(2,2,2)
	c5.shape = sh5
	a5.add_child(c5)
	a5.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Deliver message to keep"):
			GameManager.active_quests.append("Side: Deliver message to keep")
			var db = get_node("DialogueBox")
			db.show_dialogue("Messenger: Take this sealed letter to the keep.", ["Accept", "Decline"])
	)

	# SQ6: hunt skirmishers
	var a6 = Area3D.new()
	a6.name = "SQ6"
	add_child(a6)
	a6.global_position = Vector3(24, 0, -8)
	var c6 = CollisionShape3D.new()
	var sh6 = BoxShape3D.new()
	sh6.size = Vector3(2,2,2)
	c6.shape = sh6
	a6.add_child(c6)
	a6.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Hunt skirmishers"):
			GameManager.active_quests.append("Side: Hunt skirmishers")
			var db = get_node("DialogueBox")
			db.show_dialogue("Hunter: Skirmishers raid the alleys. Hunt them.", ["Accept", "Decline"])
	)

	# SQ7: tavern rumor (already started in tavern)
	var a7 = Area3D.new()
	a7.name = "SQ7"
	add_child(a7)
	a7.global_position = Vector3(-18, 0, 10)
	var c7 = CollisionShape3D.new()
	var sh7 = BoxShape3D.new()
	sh7.size = Vector3(2,2,2)
	c7.shape = sh7
	a7.add_child(c7)
	a7.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Tavern rumor"):
			GameManager.active_quests.append("Side: Tavern rumor")
			var db = get_node("DialogueBox")
			db.show_dialogue("Bartender: A stranger asks for you. Meet him at midnight.", ["Accept", "Decline"])
	)

	# SQ8: escort prisoner
	var a8 = Area3D.new()
	a8.name = "SQ8"
	add_child(a8)
	a8.global_position = Vector3(10, 0, 0)
	var c8 = CollisionShape3D.new()
	var sh8 = BoxShape3D.new()
	sh8.size = Vector3(2,2,2)
	c8.shape = sh8
	a8.add_child(c8)
	a8.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Escort prisoner"):
			GameManager.active_quests.append("Side: Escort prisoner")
			var db = get_node("DialogueBox")
			db.show_dialogue("Guard: Escort this prisoner to the keep.", ["Accept", "Decline"])
	)

func _trigger_ending(choice: String) -> void:
	GameManager.ending_choice = choice
	GameManager.ending_scene = choice
	ending_scene_applied = choice
	GameManager.main_quest_step = 12
	if FileAccess.file_exists("res://assets/audio/ending_sting.wav"):
		ending_sting_player.stream = load("res://assets/audio/ending_sting.wav")
		ending_sting_player.play()
	var db = get_node("DialogueBox")
	match choice:
		"vane":
			db.show_dialogue("Ending: House Vane takes the Iron Seat. Ashford is safe but unfree.")
		"krell":
			db.show_dialogue("Ending: House Krell seizes power. Order returns, but taxes rise.")
		"morren":
			db.show_dialogue("Ending: House Morren opens trade. Wealth grows, but Vane falls.")
		"kael":
			db.show_dialogue("Ending: Kael takes the seat. All houses turn against him.")
	GameManager.save_game()

func _spawn_quest_triggers() -> void:
	# Quest 2 trigger at docks
	var q2 = Area3D.new()
	q2.name = "Q2"
	add_child(q2)
	q2.global_position = Vector3(15, 0, 15)
	var c = CollisionShape3D.new()
	var sh = BoxShape3D.new()
	sh.size = Vector3(3,3,3)
	c.shape = sh
	q2.add_child(c)
	q2.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.main_quest_step == 2:
			GameManager.main_quest_step = 3
			_play_quest_sting()
			GameManager.active_quests[0] = "Find the truth about the king's death"
			var db = get_node("DialogueBox")
			db.show_dialogue("A Krell spy: The king was poisoned by Morren's hand.", ["Continue"])
	)
	# Quest 4 trigger: confront killer (castle gate)
	var q4 = Area3D.new()
	q4.name = "Q4"
	add_child(q4)
	q4.global_position = Vector3(0, 0, -20)
	var c4 = CollisionShape3D.new()
	var sh4 = BoxShape3D.new()
	sh4.size = Vector3(3,3,3)
	c4.shape = sh4
	q4.add_child(c4)
	q4.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.main_quest_step == 3:
			GameManager.main_quest_step = 4
			_play_quest_sting()
			GameManager.active_quests[0] = "Choose a side for the Iron Seat"
			var db = get_node("DialogueBox")
			db.show_dialogue("Lord Vane: The killer is found. Now choose: support Vane, Krell, Morren, or take the seat yourself.", ["Support Vane", "Support Krell", "Support Morren", "Take the seat"])
			db.choice_made.connect(func(idx, _t):
				match idx:
					0: _trigger_ending("vane")
					1: _trigger_ending("krell")
					2: _trigger_ending("morren")
					3: _trigger_ending("kael")
			, CONNECT_ONE_SHOT)
	)

	# Quest 5 trigger: gather allies (second district)
	var q5 = Area3D.new()
	q5.name = "Q5"
	add_child(q5)
	q5.global_position = Vector3(28, 0, 0)
	var c5 = CollisionShape3D.new()
	var sh5 = BoxShape3D.new()
	sh5.size = Vector3(3,3,3)
	c5.shape = sh5
	q5.add_child(c5)
	q5.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.main_quest_step == 4:
			GameManager.main_quest_step = 5
			_play_quest_sting()
			GameManager.active_quests[0] = "Gather allies for the final push"
			var db = get_node("DialogueBox")
			db.show_dialogue("Lord Vane: Rally the houses. The Iron Seat awaits.", ["Continue"])
	)
	# Quest 6 trigger: assault keep
	var q6 = Area3D.new()
	q6.name = "Q6"
	add_child(q6)
	q6.global_position = Vector3(40, 0, 0)
	var c6 = CollisionShape3D.new()
	var sh6 = BoxShape3D.new()
	sh6.size = Vector3(3,3,3)
	c6.shape = sh6
	q6.add_child(c6)
	q6.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.main_quest_step == 5:
			GameManager.main_quest_step = 6
			_play_quest_sting()
			GameManager.active_quests[0] = "Assault the keep"
			var db = get_node("DialogueBox")
			db.show_dialogue("Champion: The keep is breached. Press on!", ["Continue"])
	)
	# Quest 7 trigger: confrontation
	var q7 = Area3D.new()
	q7.name = "Q7"
	add_child(q7)
	q7.global_position = Vector3(0, 0, -20)
	var c7 = CollisionShape3D.new()
	var sh7 = BoxShape3D.new()
	sh7.size = Vector3(3,3,3)
	c7.shape = sh7
	q7.add_child(c7)
	q7.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.main_quest_step == 6:
			GameManager.main_quest_step = 7
			_play_quest_sting()
			GameManager.active_quests[0] = "Confront the usurper"
			var db = get_node("DialogueBox")
			db.show_dialogue("Usurper: You come too late. The seat is mine.", ["Continue"])
	)
	# Quest 8 trigger: breach inner keep (opens south side)
	var q8 = Area3D.new()
	q8.name = "Q8"
	add_child(q8)
	q8.global_position = Vector3(40, 0, 0)
	var c8 = CollisionShape3D.new()
	var sh8 = BoxShape3D.new()
	sh8.size = Vector3(3,3,3)
	c8.shape = sh8
	q8.add_child(c8)
	q8.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.main_quest_step == 7:
			GameManager.main_quest_step = 8
			_play_quest_sting()
			GameManager.active_quests[0] = "Breach the inner keep"
			var db = get_node("DialogueBox")
			db.show_dialogue("The south gate opens. The inner keep is yours to take.", ["Continue"])
	)
	# Quest 9 trigger: final fight begins
	var q9 = Area3D.new()
	q9.name = "Q9"
	add_child(q9)
	q9.global_position = Vector3(0, 0, -20)
	var c9 = CollisionShape3D.new()
	var sh9 = BoxShape3D.new()
	sh9.size = Vector3(3,3,3)
	c9.shape = sh9
	q9.add_child(c9)
	q9.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.main_quest_step == 8:
			GameManager.main_quest_step = 9
			_play_quest_sting()
			GameManager.active_quests[0] = "Defeat the usurper's champion"
			var db = get_node("DialogueBox")
			db.show_dialogue("Usurper: So, you survived. My champion will break you.", ["Continue"])
	)

	# Quest 10 trigger: boss arena
	var q10 = Area3D.new()
	q10.name = "Q10"
	add_child(q10)
	q10.global_position = Vector3(28, 0, -8)
	var c10 = CollisionShape3D.new()
	var sh10 = BoxShape3D.new()
	sh10.size = Vector3(4,4,4)
	c10.shape = sh10
	q10.add_child(c10)
	q10.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.main_quest_step == 9:
			GameManager.main_quest_step = 10
			_play_quest_sting()
			GameManager.active_quests[0] = "Boss: defeat the Iron Champion"
			_spawn_boss()
			var db = get_node("DialogueBox")
			db.show_dialogue("The Iron Champion appears in the arena!", ["Fight"])
	)

	# Quest 11 trigger: final choice
	var q11 = Area3D.new()
	q11.name = "Q11"
	add_child(q11)
	q11.global_position = Vector3(0, 0, -20)
	var c11 = CollisionShape3D.new()
	var sh11 = BoxShape3D.new()
	sh11.size = Vector3(3,3,3)
	c11.shape = sh11
	q11.add_child(c11)
	q11.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.main_quest_step == 10:
			GameManager.main_quest_step = 11
			_play_quest_sting()
			GameManager.active_quests[0] = "Claim the Iron Seat"
			var db = get_node("DialogueBox")
			db.show_dialogue("Lord Vane: The seat is yours to claim. Choose your ending.", ["Support Vane", "Support Krell", "Support Morren", "Take the seat"])
			db.choice_made.connect(func(idx, _t):
				match idx:
					0: _trigger_ending("vane")
					1: _trigger_ending("krell")
					2: _trigger_ending("morren")
					3: _trigger_ending("kael")
			, CONNECT_ONE_SHOT)
	)

func _spawn_bounty_enemy(enemy_type: int, pos: Vector3) -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	if enemy_scene == null:
		return
	var e = enemy_scene.instantiate()
	e.enemy_type = enemy_type
	add_child(e)
	e.global_position = pos

func _spawn_boss() -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	var boss = enemy_scene.instantiate()
	boss.enemy_type = 6 # BOSS
	add_child(boss)
	boss.global_position = Vector3(28, 0, -8)
	# arena visual
	var arena = MeshInstance3D.new()
	var am = CylinderMesh.new()
	am.top_radius = 6.0
	am.bottom_radius = 6.0
	am.height = 0.1
	arena.mesh = am
	add_child(arena)
	arena.global_position = Vector3(28, 0.05, -8)

func _spawn_slum_district() -> void:
	# riverbank ground
	var river = MeshInstance3D.new()
	var rm = BoxMesh.new()
	rm.size = Vector3(20, 0.1, 30)
	river.mesh = rm
	add_child(river)
	river.global_position = Vector3(-30, 0.05, 0)
	# slum shacks
	for i in range(4):
		var shack = MeshInstance3D.new()
		var sm = BoxMesh.new()
		sm.size = Vector3(3, 2, 3)
		shack.mesh = sm
		add_child(shack)
		shack.global_position = Vector3(-34 + i*4, 1, -8)
	# slum fence
	var fence = MeshInstance3D.new()
	var fm = BoxMesh.new()
	fm.size = Vector3(20, 1.5, 0.3)
	fence.mesh = fm
	add_child(fence)
	fence.global_position = Vector3(-30, 0.75, 6)

func _spawn_slum_quests() -> void:
	for i in range(3):
		var a = Area3D.new()
		a.name = "SlumQ%d" % i
		add_child(a)
		a.global_position = Vector3(-32 + i*4, 0, -4)
		var c = CollisionShape3D.new()
		var sh = BoxShape3D.new()
		sh.size = Vector3(2,2,2)
		c.shape = sh
		a.add_child(c)
		a.body_entered.connect(func(b):
			if b.is_in_group("player"):
				var db = get_node("DialogueBox")
				db.show_dialogue("Slum resident: Help us in the slums.", ["Accept", "Decline"])
		)

func _spawn_companion() -> void:
	var cscene = load("res://scenes/companion.tscn")
	if cscene == null:
		return
	var c = cscene.instantiate()
	if "companion_name" in c:
		c.companion_name = GameManager.companion_name
	add_child(c)
	c.global_position = Vector3(-5, 0, -8)

func _spawn_bounty_board() -> void:
	var area = Area3D.new()
	area.name = "BountyBoard"
	add_child(area)
	area.global_position = Vector3(0, 0, 5)
	var col = CollisionShape3D.new()
	var sh = BoxShape3D.new()
	sh.size = Vector3(2, 2, 2)
	col.shape = sh
	area.add_child(col)
	area.body_entered.connect(func(b):
		if b.is_in_group("player"):
			var db = get_node("DialogueBox")
			var choices = ["Hunt cutthroat", "Guard caravan", "Deliver letter", "Hunt shieldbearer", "Stop poisoner", "Hunt house guard", "Duel the duelist", "Leave"]
			db.show_dialogue("Bounty board: pick a job.", choices)
			db.choice_made.connect(func(idx, _t):
				match idx:
					0:
						if not GameManager.active_quests.has("Bounty: Hunt cutthroat"):
							GameManager.active_quests.append("Bounty: Hunt cutthroat")
					1:
						if not GameManager.active_quests.has("Bounty: Guard caravan"):
							GameManager.active_quests.append("Bounty: Guard caravan")
					2:
						if not GameManager.active_quests.has("Bounty: Deliver letter"):
							GameManager.active_quests.append("Bounty: Deliver letter")
					3:
						if not GameManager.active_quests.has("Bounty: Hunt shieldbearer"):
							GameManager.active_quests.append("Bounty: Hunt shieldbearer")
							_spawn_bounty_enemy(7, Vector3(0, 0, 5))
					4:
						if not GameManager.active_quests.has("Bounty: Stop poisoner"):
							GameManager.active_quests.append("Bounty: Stop poisoner")
							_spawn_bounty_enemy(8, Vector3(4, 0, 5))
					5:
						if not GameManager.active_quests.has("Bounty: Hunt house guard"):
							GameManager.active_quests.append("Bounty: Hunt house guard")
							_spawn_bounty_enemy(10, Vector3(2, 0, 5))
					6:
						if not GameManager.active_quests.has("Bounty: Duel the duelist"):
							GameManager.active_quests.append("Bounty: Duel the duelist")
							_spawn_bounty_enemy(11, Vector3(6, 0, 5))
					7:
						pass
			, CONNECT_ONE_SHOT)
	)

func _spawn_slum_side_quests2() -> void:
	var a = Area3D.new()
	a.name = "SlumSide1"
	add_child(a)
	a.global_position = Vector3(-30, 0, -4)
	var c = CollisionShape3D.new()
	var sh = BoxShape3D.new()
	sh.size = Vector3(2, 2, 2)
	c.shape = sh
	a.add_child(c)
	a.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Slum rescue"):
			GameManager.active_quests.append("Side: Slum rescue")
			var db = get_node("DialogueBox")
			db.show_dialogue("Slum guard: Rescue the trapped residents.", ["Accept", "Decline"])
	)

	var a2 = Area3D.new()
	a2.name = "SlumSide2"
	add_child(a2)
	a2.global_position = Vector3(-26, 0, -4)
	var c2 = CollisionShape3D.new()
	var sh2 = BoxShape3D.new()
	sh2.size = Vector3(2, 2, 2)
	c2.shape = sh2
	a2.add_child(c2)
	a2.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Side: Riverbank cleanup"):
			GameManager.active_quests.append("Side: Riverbank cleanup")
			var db = get_node("DialogueBox")
			db.show_dialogue("Slum elder: Clear the riverbank debris.", ["Accept", "Decline"])
	)

func _spawn_start_area() -> void:
	# approach road
	var road = MeshInstance3D.new()
	var rm = BoxMesh.new()
	rm.size = Vector3(4, 0.1, 16)
	road.mesh = rm
	add_child(road)
	road.global_position = Vector3(0, 0.05, 8)
	# gate into the city
	var gate = MeshInstance3D.new()
	var gm = BoxMesh.new()
	gm.size = Vector3(8, 4, 1)
	gate.mesh = gm
	add_child(gate)
	gate.global_position = Vector3(0, 2, 0)
	var gate_area = Area3D.new()
	gate_area.name = "StartGate"
	add_child(gate_area)
	gate_area.global_position = Vector3(0, 0, 0)
	var gc = CollisionShape3D.new()
	var gsh = BoxShape3D.new()
	gsh.size = Vector3(8, 4, 2)
	gc.shape = gsh
	gate_area.add_child(gc)
	gate_area.body_entered.connect(func(b):
		if b.is_in_group("player"):
			if GameManager.main_quest_step <= 1:
				GameManager.main_quest_step = 1
				if not GameManager.active_quests.has("Speak to Lord Vane at the castle gate"):
					GameManager.active_quests.append("Speak to Lord Vane at the castle gate")
				var db = get_node("DialogueBox")
				db.show_dialogue("You pass the gate into Ashford. Find Lord Vane at the castle gate.", ["Continue"])
	)
	# side walls to keep the approach readable
	for x in [-5.0, 5.0]:
		var w = MeshInstance3D.new()
		var wm = BoxMesh.new()
		wm.size = Vector3(1, 2, 16)
		w.mesh = wm
		add_child(w)
		w.global_position = Vector3(x, 1, 8)

func _spawn_world_life() -> void:
	# 12 wandering townsfolk
	var ts_script = load("res://scripts/townsfolk.gd")
	var lines = ["The streets are restless tonight.", "House Vane taxes us to ruin.", "Krell soldiers march at dawn.", "Morren's ships bring strange cargo.", "Beware the alley after dark.", "The king's death smells of poison.", "I saw a spy at the docks.", "The beggar knows secrets.", "Coin is scarce this season.", "The keep is heavily guarded.", "A champion waits at the arena.", "Ashford will burn if houses war."]
	for i in range(12):
		var t = Node3D.new()
		t.set_script(ts_script)
		t.line = lines[i]
		var mi = MeshInstance3D.new()
		var cm = CapsuleMesh.new()
		cm.radius = 0.3
		cm.height = 1.2
		mi.mesh = cm
		t.add_child(mi)
		mi.position = Vector3(0, 0.6, 0)
		add_child(t)
		var pos = Vector3(-24 + (i % 4) * 6, 0, -12 + int(i / 4) * 8)
		t.global_position = pos
		t.point_a = pos
		t.point_b = pos + Vector3(4, 0, 2)
	# 2 patrol guards
	var enemy_scene = load("res://scenes/enemy.tscn")
	for i in range(2):
		var g = enemy_scene.instantiate()
		g.enemy_type = 0
		g.is_patrol_guard = true
		g.guard_line = "Move along, citizen." if i == 0 else "Keep the peace."
		g.patrol_offset = float(i) * 1.5
		add_child(g)
		g.global_position = Vector3(-4 + i * 12, 0, -14)
	# beggar
	var barea = Area3D.new()
	barea.name = "Beggar"
	add_child(barea)
	barea.global_position = Vector3(3, 0, 3)
	var bcol = CollisionShape3D.new()
	var bsh = SphereShape3D.new()
	bsh.radius = 2.0
	bcol.shape = bsh
	barea.add_child(bcol)
	var bmi = MeshInstance3D.new()
	var bmesh = CapsuleMesh.new()
	bmesh.radius = 0.3
	bmesh.height = 1.2
	bmi.mesh = bmesh
	add_child(bmi)
	bmi.global_position = Vector3(3, 0.6, 3)
	barea.body_entered.connect(func(body):
		if body.is_in_group("player"):
			var db = get_node("DialogueBox")
			db.show_dialogue("Beggar: Coin for a hint?", ["Give 5 coin", "Walk away"])
			db.choice_made.connect(func(idx, _t):
				if idx == 0:
					if GameManager.coin >= 5:
						GameManager.coin -= 5
						var db2 = get_node("DialogueBox")
						db2.show_dialogue("Beggar: The king's poison came from the docks.")
					else:
						var db3 = get_node("DialogueBox")
						db3.show_dialogue("Beggar: You have no coin.")
			, CONNECT_ONE_SHOT)
	)

func _spawn_smith() -> void:
	var area = Area3D.new()
	area.name = "Smith"
	add_child(area)
	area.global_position = Vector3(-5, 0, 5)
	var col = CollisionShape3D.new()
	var sh = BoxShape3D.new()
	sh.size = Vector3(2, 2, 2)
	col.shape = sh
	area.add_child(col)
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(2, 2, 2)
	mi.mesh = bm
	add_child(mi)
	mi.global_position = Vector3(-5, 1, 5)
	area.body_entered.connect(func(b):
		if b.is_in_group("player"):
			_open_smith()
	)

func _open_smith() -> void:
	var db = get_node("DialogueBox")
	var choices = ["Buy iron sword +5 damage (80 coin)", "Buy steel armor +5 defence (100 coin)", "Craft: iron sword (2 iron_ore)", "Craft: steel blade (4 iron_ore + 1 crystal)", "Craft: kite shield (3 iron_ore + 2 wood)", "Craft: healing potion (2 herb)", "Craft: stamina potion (1 herb + 1 crystal)", "Craft: lucky charm (2 crystal + 1 gold_dust)", "Leave"]
	db.show_dialogue("Smith: Steel and iron for a price.", choices)
	db.choice_made.connect(func(idx, _t):
		match idx:
			0:
				if GameManager.coin >= 80:
					GameManager.coin -= 80
					GameManager.weapon_bonus += 5
					GameManager.weapon_level += 1
					_show_msg("Bought iron sword. Damage increased.")
				else:
					_show_msg("Not enough coin.")
			1:
				if GameManager.coin >= 100:
					GameManager.coin -= 100
					GameManager.armor_bonus += 5
					GameManager.armor_level += 1
					_show_msg("Bought steel armor. Defence increased.")
				else:
					_show_msg("Not enough coin.")
			2:
				if GameManager.craft_item("iron_sword"):
					_show_msg("Crafted iron sword.")
				else:
					_show_msg("Not enough materials.")
			3:
				if GameManager.craft_item("steel_blade"):
					_show_msg("Crafted steel blade.")
				else:
					_show_msg("Not enough materials.")
			4:
				if GameManager.craft_item("kite_shield"):
					_show_msg("Crafted kite shield.")
				else:
					_show_msg("Not enough materials.")
			5:
				if GameManager.craft_item("healing_potion"):
					_show_msg("Crafted healing potion.")
				else:
					_show_msg("Not enough materials.")
			6:
				if GameManager.craft_item("stamina_potion"):
					_show_msg("Crafted stamina potion.")
				else:
					_show_msg("Not enough materials.")
			7:
				if GameManager.craft_item("lucky_charm"):
					_show_msg("Crafted lucky charm.")
				else:
					_show_msg("Not enough materials.")
			8:
				pass
		GameManager.save_game()
	, CONNECT_ONE_SHOT)

func _spawn_fine() -> void:
	var area = Area3D.new()
	area.name = "FineGate"
	add_child(area)
	area.global_position = Vector3(0, 0, -20)
	var col = CollisionShape3D.new()
	var sh = BoxShape3D.new()
	sh.size = Vector3(3, 3, 3)
	col.shape = sh
	area.add_child(col)
	area.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.wanted_level >= 4:
			var db = get_node("DialogueBox")
			db.show_dialogue("Guard captain: Pay a fine of 50 coin or fight.", ["Pay 50 coin", "Fight"])
			db.choice_made.connect(func(idx, _t):
				if idx == 0:
					if GameManager.coin >= 50:
						GameManager.coin -= 50
						GameManager.wanted_level = 0
						GameManager.wanted_timer = 0.0
						_show_msg("Fine paid. Wanted cleared.")
					else:
						_show_msg("Not enough coin. Guards attack!")
						_spawn_fine_guards()
						GameManager.wanted_level = 0
				else:
					_spawn_fine_guards()
					GameManager.wanted_level = 0
			, CONNECT_ONE_SHOT)
	)

func _spawn_fine_guards() -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	for i in range(2):
		var g = enemy_scene.instantiate()
		g.enemy_type = 0
		add_child(g)
		g.global_position = Vector3(-2 + i*4, 0, -20)

func _spawn_new_main_quests() -> void:
	# Slum main quest
	var sa = Area3D.new()
	sa.name = "QSlumMain"
	add_child(sa)
	sa.global_position = Vector3(-30, 0, 0)
	var sc = CollisionShape3D.new()
	var ssh = BoxShape3D.new()
	ssh.size = Vector3(3, 3, 3)
	sc.shape = ssh
	sa.add_child(sc)
	sa.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Main: Slum conspiracy"):
			GameManager.active_quests.append("Main: Slum conspiracy")
			var db = get_node("DialogueBox")
			db.show_dialogue("Slum leader: The poison trail leads through the slums.", ["Continue"])
	)
	# Keep main quest
	var ka = Area3D.new()
	ka.name = "QKeepMain"
	add_child(ka)
	ka.global_position = Vector3(40, 0, 0)
	var kc = CollisionShape3D.new()
	var ksh = BoxShape3D.new()
	ksh.size = Vector3(3, 3, 3)
	kc.shape = ksh
	ka.add_child(kc)
	ka.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Main: Keep siege"):
			GameManager.active_quests.append("Main: Keep siege")
			var db = get_node("DialogueBox")
			db.show_dialogue("Guard captain: The keep must be taken.", ["Continue"])
	)
	# Timed quest start
	var ta = Area3D.new()
	ta.name = "TimedStart"
	add_child(ta)
	ta.global_position = Vector3(0, 0, 5)
	var tc = CollisionShape3D.new()
	var tsh = BoxShape3D.new()
	tsh.size = Vector3(3, 3, 3)
	tc.shape = tsh
	ta.add_child(tc)
	ta.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.timed_quest_active and not GameManager.failed_quests.has("Timed: reach the keep") and not GameManager.completed_quests.has("Timed: reach the keep"):
			GameManager.timed_quest_active = true
			GameManager.timed_quest_timer = 30.0
			if not GameManager.active_quests.has("Timed: reach the keep"):
				GameManager.active_quests.append("Timed: reach the keep")
			var db = get_node("DialogueBox")
			db.show_dialogue("Messenger: Reach the keep within 30 seconds!", ["Continue"])
	)
	# Timed quest completion at keep
	var tca = Area3D.new()
	tca.name = "TimedComplete"
	add_child(tca)
	tca.global_position = Vector3(40, 0, 0)
	var tcc = CollisionShape3D.new()
	var tcsh = BoxShape3D.new()
	tcsh.size = Vector3(3, 3, 3)
	tcc.shape = tcsh
	tca.add_child(tcc)
	tca.body_entered.connect(func(b):
		if b.is_in_group("player") and GameManager.timed_quest_active:
			GameManager.timed_quest_active = false
			GameManager.timed_quest_timer = 0.0
			if GameManager.active_quests.has("Timed: reach the keep"):
				GameManager.active_quests.erase("Timed: reach the keep")
			if not GameManager.completed_quests.has("Timed: reach the keep"):
				GameManager.completed_quests.append("Timed: reach the keep")
			_show_msg("Timed quest complete!")
	)

func _spawn_companion_quests() -> void:
	var companion_name = GameManager.companion_name
	for i in range(3):
		var a = Area3D.new()
		a.name = "CompanionQuest%d" % (i + 1)
		add_child(a)
		a.global_position = Vector3(-10 + i * 5, 0, -5)
		var c = CollisionShape3D.new()
		var sh = BoxShape3D.new()
		sh.size = Vector3(2, 2, 2)
		c.shape = sh
		a.add_child(c)
		a.body_entered.connect(func(b):
			if b.is_in_group("player") and GameManager.companion_quest_step == i:
				GameManager.companion_quest_step = i + 1
				var db = get_node("DialogueBox")
				db.show_dialogue("%s: Step %d of our quest begins." % [companion_name, i + 1], ["Continue"])
		)
	quest_target = Vector3(-10, 0, -5)
	has_quest_target = true

func _spawn_shield_archer() -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	if enemy_scene == null:
		return
	var shield_e = enemy_scene.instantiate()
	shield_e.enemy_type = 7 # SHIELD
	add_child(shield_e)
	shield_e.global_position = Vector3(6, 0, -6)
	var archer_e = enemy_scene.instantiate()
	archer_e.enemy_type = 5 # RANGED (archer)
	add_child(archer_e)
	archer_e.global_position = Vector3(12, 0, -6)

func _spawn_ground() -> void:
	var body = StaticBody3D.new()
	body.name = "Ground"
	add_child(body)
	var col = CollisionShape3D.new()
	var sh = BoxShape3D.new()
	sh.size = Vector3(80, 1, 80)
	col.shape = sh
	body.add_child(col)
	body.global_position = Vector3(0, -0.5, 0)
	# visual floor
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(80, 0.2, 80)
	mi.mesh = bm
	body.add_child(mi)

func _spawn_more_interiors() -> void:
	_make_room(Vector3(12, 1.5, -10), Vector3(5, 3, 5), Vector3(0, -0.5, -2.8))
	_make_room(Vector3(20, 1.5, -4), Vector3(6, 3, 6), Vector3(0, -0.5, -3.2))
	_make_room(Vector3(30, 1.5, -12), Vector3(7, 3, 5), Vector3(0, -0.5, -2.8))
	_make_room(Vector3(36, 1.5, 8), Vector3(6, 3, 6), Vector3(0, -0.5, -3.2))
	_make_room(Vector3(-10, 1.5, -12), Vector3(5, 3, 5), Vector3(0, -0.5, -2.8))
	_make_room(Vector3(0, 1.5, 12), Vector3(6, 3, 6), Vector3(0, -0.5, -3.2))
	_make_room(Vector3(16, 1.5, 4), Vector3(5, 3, 5), Vector3(0, -0.5, -2.8))
	_make_room(Vector3(42, 1.5, -6), Vector3(6, 3, 6), Vector3(0, -0.5, -3.2))

func _make_room(center: Vector3, size: Vector3, door_pos: Vector3) -> void:
	# floor
	var floor_body = StaticBody3D.new()
	add_child(floor_body)
	floor_body.global_position = center
	var fcol = CollisionShape3D.new()
	var fsh = BoxShape3D.new()
	fsh.size = Vector3(size.x, 0.2, size.z)
	fcol.shape = fsh
	floor_body.add_child(fcol)
	# walls (4)
	var gap = 1.8
	var side_w = (size.x - gap) * 0.5
	var walls = [
		[Vector3(-(gap * 0.5 + side_w * 0.5), size.y/2, -size.z/2), Vector3(side_w, size.y, 0.3)],
		[Vector3(gap * 0.5 + side_w * 0.5, size.y/2, -size.z/2), Vector3(side_w, size.y, 0.3)],
		[Vector3(0, size.y/2, size.z/2), Vector3(size.x, size.y, 0.3)],
		[Vector3(-size.x/2, size.y/2, 0), Vector3(0.3, size.y, size.z)],
		[Vector3(size.x/2, size.y/2, 0), Vector3(0.3, size.y, size.z)],
	]
	for w in walls:
		var wb = StaticBody3D.new()
		add_child(wb)
		wb.global_position = center + w[0]
		var wcol = CollisionShape3D.new()
		var wsh = BoxShape3D.new()
		wsh.size = w[1]
		wcol.shape = wsh
		wb.add_child(wcol)
		var wmi = MeshInstance3D.new()
		var wmesh = BoxMesh.new()
		wmesh.size = w[1]
		wmi.mesh = wmesh
		wb.add_child(wmi)
	# door trigger
	var door = Area3D.new()
	add_child(door)
	door.name = "Door_" + str(center)
	door.global_position = center + door_pos
	var dcol = CollisionShape3D.new()
	var dsh = BoxShape3D.new()
	dsh.size = Vector3(1.5, 2.5, 1.5)
	dcol.shape = dsh
	door.add_child(dcol)
	door.body_entered.connect(func(b):
		if b.is_in_group("player"):
			var local = b.global_position - center
			var inside = absf(local.x) < size.x * 0.45 and absf(local.z) < size.z * 0.45 and absf(local.y) < size.y * 0.45
			if inside:
				b.global_position = door.global_position + Vector3(0, 0, -3)
			else:
				b.global_position = center
	)

func _spawn_interiors() -> void:
	# interior 1
	_make_room(Vector3(-15, 1.5, -5), Vector3(6, 3, 6), Vector3(0, -0.5, -3.2))
	# interior 2 (upper floor above)
	_make_room(Vector3(-15, 5, -5), Vector3(6, 3, 6), Vector3(0, -0.5, -3.2))
	# interior 3 (dock warehouse)
	_make_room(Vector3(20, 1.5, 15), Vector3(8, 3, 6), Vector3(0, -0.5, -3.2))
	# interior 4 (second district house A)
	_make_room(Vector3(24, 1.5, -8), Vector3(6, 3, 6), Vector3(0, -0.5, -3.2))
	# interior 5 (second district house B)
	_make_room(Vector3(32, 1.5, 6), Vector3(6, 3, 6), Vector3(0, -0.5, -3.2))
	# interior 6 (second district shop)
	_make_room(Vector3(28, 1.5, -2), Vector3(7, 3, 5), Vector3(0, -0.5, -3.2))

func _setup_world_environment() -> void:
	var we = get_node_or_null("WorldEnvironment")
	if we == null:
		we = WorldEnvironment.new()
		we.name = "WorldEnvironment"
		add_child(we)
	var env = Environment.new()
	# sky
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.35, 0.45, 0.7)
	sky_mat.sky_horizon_color = Color(0.85, 0.6, 0.45)
	sky_mat.ground_bottom_color = Color(0.15, 0.1, 0.08)
	var sky = Sky.new()
	sky.sky_material = sky_mat
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	# ambient
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.6
	# fog
	env.fog_enabled = true
	env.fog_light_color = Color(0.9, 0.7, 0.5)
	env.fog_density = 0.012
	env.fog_aerial_perspective = 0.5
	# glow
	env.glow_enabled = true
	env.glow_intensity = 0.4
	we.environment = env

func _setup_lamps() -> void:
	# warm lamps at market and docks
	var market_lamp = OmniLight3D.new()
	market_lamp.name = "MarketLamp"
	market_lamp.light_color = Color(1.0, 0.75, 0.45)
	market_lamp.light_energy = 1.2
	market_lamp.omni_range = 12.0
	add_child(market_lamp)
	market_lamp.global_position = Vector3(5, 3, 0)
	var dock_lamp = OmniLight3D.new()
	dock_lamp.name = "DockLamp"
	dock_lamp.light_color = Color(0.6, 0.75, 1.0)
	dock_lamp.light_energy = 1.0
	dock_lamp.omni_range = 12.0
	add_child(dock_lamp)
	dock_lamp.global_position = Vector3(15, 3, 15)

func _spawn_quest_journal() -> void:
	var jl = Control.new()
	jl.name = "QuestJournal"
	jl.visible = false
	jl.position = Vector2(20, 20)
	add_child(jl)
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.size = Vector2(320, 400)
	jl.add_child(bg)
	var lbl = Label.new()
	lbl.name = "QuestJournalLabel"
	lbl.text = "Quest Journal"
	lbl.position = Vector2(8, 8)
	lbl.size = Vector2(304, 384)
	jl.add_child(lbl)
	quest_journal = jl

func _toggle_quest_journal() -> void:
	if quest_journal == null:
		return
	quest_journal_visible = not quest_journal_visible
	quest_journal.visible = quest_journal_visible
	if quest_journal_visible:
		_refresh_quest_journal()

func _refresh_quest_journal() -> void:
	if quest_journal == null:
		return
	var lbl = quest_journal.get_node_or_null("QuestJournalLabel")
	if lbl == null:
		return
	var txt = "QUEST JOURNAL\n\nACTIVE:\n"
	for e in GameManager.journal_entries():
		if e["state"] == "active":
			txt += "- " + str(e["name"]) + "\n  Hint: " + str(e["hint"]) + "\n"
	txt += "\nFINISHED:\n"
	for e in GameManager.journal_entries():
		if e["state"] == "finished":
			txt += "- " + str(e["name"]) + "\n"
	lbl.text = txt

func _setup_debug_overlay() -> void:
	debug_overlay = Label.new()
	debug_overlay.name = "DebugOverlay"
	debug_overlay.visible = false
	debug_overlay.text = "debug"
	debug_overlay.position = Vector2(10, 10)
	# attach to HUD if present, else game
	var hud = get_node_or_null("HUD")
	if hud:
		hud.add_child(debug_overlay)
	else:
		add_child(debug_overlay)

	# ensure debug overlay is a Control-compatible? Label is Control, ok

func _unhandled_input_debug(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F3:
		debug_visible = not debug_visible
		if debug_overlay:
			debug_overlay.visible = debug_visible

func can_spawn_enemy() -> bool:
	return get_tree().get_nodes_in_group("enemies").size() < max_enemies

func _activate_companion_ability() -> void:
	for c in get_tree().get_nodes_in_group("companions"):
		if is_instance_valid(c) and c.has_method("trigger_ability"):
			c.trigger_ability()
			var db = get_node_or_null("DialogueBox")
			if db and db.has_method("show_dialogue"):
				db.show_dialogue("Companion draws enemy attention.")

extends Node
## Market and temple quarter autoload. Builds the new district on top of any
## game scene, adds fast travel and the map entry, and wires quest and ending
## interactions. Sound and quest data live in code.

const DISTRICT_CENTER := Vector3(0.0, 0.0, 55.0)
const DISTRICT_NAME := "MarketTemple"
const FAST_TRAVEL_NAME := "Market Temple"
const BUILDING_LAYOUT: Array = [
	{"name": "Temple", "pos": Vector3(0, 0, 67), "size": Vector3(10, 4, 8), "enterable": true, "color": Color(0.8, 0.72, 0.45)},
	{"name": "MarketHall", "pos": Vector3(-18, 0, 58), "size": Vector3(8, 4, 6), "enterable": true, "color": Color(0.65, 0.5, 0.35)},
	{"name": "Library", "pos": Vector3(18, 0, 58), "size": Vector3(8, 4, 6), "enterable": true, "color": Color(0.45, 0.5, 0.65)},
	{"name": "Clinic", "pos": Vector3(-18, 0, 48), "size": Vector3(7, 4, 5), "enterable": true, "color": Color(0.55, 0.65, 0.55)},
	{"name": "Bakery", "pos": Vector3(-8, 0, 70), "size": Vector3(6, 4, 5), "enterable": false, "color": Color(0.7, 0.55, 0.4)},
	{"name": "Carpentry", "pos": Vector3(8, 0, 70), "size": Vector3(6, 4, 5), "enterable": false, "color": Color(0.55, 0.42, 0.3)},
	{"name": "HouseA", "pos": Vector3(18, 0, 48), "size": Vector3(6, 4, 5), "enterable": false, "color": Color(0.6, 0.55, 0.5)},
	{"name": "HouseB", "pos": Vector3(-24, 0, 68), "size": Vector3(6, 4, 5), "enterable": false, "color": Color(0.55, 0.5, 0.48)},
	{"name": "GuardPost", "pos": Vector3(22, 0, 68), "size": Vector3(5, 4, 5), "enterable": false, "color": Color(0.5, 0.45, 0.4)},
]

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	call_deferred("_scan_existing")

func _scan_existing() -> void:
	for g in get_tree().get_nodes_in_group("game"):
		_attach_to_game(g)

func _on_node_added(node: Node) -> void:
	if node is Node3D:
		call_deferred("_try_attach", node)

func _try_attach(node: Node) -> void:
	if is_instance_valid(node) and node.is_inside_tree() and node.is_in_group("game"):
		_attach_to_game(node)

func ensure_for_game(game: Node) -> void:
	_attach_to_game(game)

func _attach_to_game(game: Node) -> void:
	if not is_instance_valid(game) or game.has_meta("market_temple_built"):
		return
	game.set_meta("market_temple_built", true)
	_expand_player_bounds()
	_build_connections(game)
	_build_district(game)
	_build_fast_travel(game)
	_build_quest_triggers(game)
	_build_ending_altar(game)
	_spawn_market_enemies(game)
	_add_map_entry(game)

func _expand_player_bounds() -> void:
	for p in get_tree().get_nodes_in_group("player"):
		if p is Node3D and "world_bounds" in p:
			p.world_bounds = Vector2(70.0, 95.0)

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	return m

func _make_box(parent: Node, name: String, pos: Vector3, size: Vector3, color: Color, collision: bool) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name
	body.position = pos
	parent.add_child(body)
	if collision:
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _mat(color)
	body.add_child(mi)
	return body

func _build_connections(game: Node) -> void:
	# One gate and one bridge, both walkable in both directions.
	var gate := _make_box(game, "MarketGate", Vector3(0, 0.1, 32), Vector3(4, 0.2, 10), Color(0.45, 0.42, 0.38), true)
	gate.add_to_group("market_connections")
	var post_l := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(0.5, 4, 0.5)
	post_l.mesh = pm
	post_l.material_override = _mat(Color(0.35, 0.3, 0.25))
	gate.add_child(post_l)
	post_l.position = Vector3(-2.2, 2.0, 0)
	var post_r := MeshInstance3D.new()
	post_r.mesh = pm
	post_r.material_override = _mat(Color(0.35, 0.3, 0.25))
	gate.add_child(post_r)
	post_r.position = Vector3(2.2, 2.0, 0)
	var arch := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(5, 0.6, 0.6)
	arch.mesh = am
	arch.material_override = _mat(Color(0.35, 0.3, 0.25))
	gate.add_child(arch)
	arch.position = Vector3(0, 4.3, 0)

	var bridge := _make_box(game, "MarketBridge", Vector3(0, 0.1, 42), Vector3(4, 0.2, 12), Color(0.5, 0.4, 0.28), true)
	bridge.add_to_group("market_connections")
	for side in [-2.1, 2.1]:
		var rail := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(0.2, 0.6, 12)
		rail.mesh = rm
		rail.material_override = _mat(Color(0.4, 0.32, 0.22))
		bridge.add_child(rail)
		rail.position = Vector3(side, 0.4, 0)

func _build_district(game: Node) -> void:
	var district := Node3D.new()
	district.name = DISTRICT_NAME
	district.position = DISTRICT_CENTER
	district.add_to_group("market_temple")
	game.add_child(district)
	# Ground floor of the quarter (collision + visual).
	_make_box(district, "QuarterGround", Vector3(0, 0.1, 0), Vector3(60, 0.2, 44), Color(0.42, 0.38, 0.32), true)
	# Temple landmark spire.
	var spire := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.5
	sm.bottom_radius = 1.5
	sm.height = 6.0
	spire.mesh = sm
	spire.material_override = _mat(Color(0.85, 0.75, 0.4))
	district.add_child(spire)
	spire.position = Vector3(0, 7.0, 12) # district local coords = world (0, 7, 67)

	for spec in BUILDING_LAYOUT:
		var local_pos: Vector3 = spec["pos"] - DISTRICT_CENTER
		_make_building(district, spec["name"], local_pos, spec["size"], spec["enterable"], spec["color"])
	# Street lamps.
	for lp in [Vector2(-4, 2), Vector2(4, 2), Vector2(-12, 8), Vector2(12, 8)]:
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.8, 0.5)
		lamp.light_energy = 1.1
		lamp.omni_range = 10.0
		district.add_child(lamp)
		lamp.position = Vector3(lp.x, 3.0, lp.y)

func _make_building(parent: Node, bname: String, pos: Vector3, size: Vector3, enterable: bool, color: Color) -> void:
	var b := StaticBody3D.new()
	b.name = bname
	b.position = pos
	b.add_to_group("market_buildings")
	b.set_meta("enterable", enterable)
	parent.add_child(b)
	if not enterable:
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(size.x, 3.0, size.z)
		col.shape = shape
		col.position = Vector3(0, 1.5, 0)
		b.add_child(col)
		var mi := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(size.x, 3.0, size.z)
		mi.mesh = mesh
		mi.material_override = _mat(color)
		mi.position = Vector3(0, 1.5, 0)
		b.add_child(mi)
		return
	# Enterable building: floor and four walls with collision, plus an interior.
	b.add_to_group("enterable_buildings")
	var floor_col := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(size.x, 0.2, size.z)
	floor_col.shape = floor_shape
	floor_col.position = Vector3(0, 0.1, 0)
	b.add_child(floor_col)
	var floor_mi := MeshInstance3D.new()
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(size.x, 0.2, size.z)
	floor_mi.mesh = floor_mesh
	floor_mi.material_override = _mat(Color(0.5, 0.45, 0.36))
	floor_mi.position = Vector3(0, 0.1, 0)
	b.add_child(floor_mi)
	var h := 3.0
	var gap := 1.8
	var side_w := (size.x - gap) * 0.5
	var walls := [
		[Vector3(-(gap * 0.5 + side_w * 0.5), h / 2, -size.z / 2), Vector3(side_w, h, 0.3)],
		[Vector3(gap * 0.5 + side_w * 0.5, h / 2, -size.z / 2), Vector3(side_w, h, 0.3)],
		[Vector3(0, h / 2, size.z / 2), Vector3(size.x, h, 0.3)],
		[Vector3(-size.x / 2, h / 2, 0), Vector3(0.3, h, size.z)],
		[Vector3(size.x / 2, h / 2, 0), Vector3(0.3, h, size.z)],
	]
	for w in walls:
		var wall := StaticBody3D.new()
		wall.position = w[0]
		b.add_child(wall)
		var wcol := CollisionShape3D.new()
		var wsh := BoxShape3D.new()
		wsh.size = w[1]
		wcol.shape = wsh
		wall.add_child(wcol)
		var wmi := MeshInstance3D.new()
		var wmesh := BoxMesh.new()
		wmesh.size = w[1]
		wmi.mesh = wmesh
		wmi.material_override = _mat(color)
		wall.add_child(wmi)
	var interior := Node3D.new()
	interior.name = "Interior"
	interior.set_meta("is_interior", true)
	b.add_child(interior)
	var inner_light := OmniLight3D.new()
	inner_light.light_energy = 1.0
	inner_light.omni_range = 8.0
	interior.add_child(inner_light)
	inner_light.position = Vector3(0, 2.4, 0)
	var prop := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(1.2, 0.8, 1.2)
	prop.mesh = pm
	prop.material_override = _mat(Color(0.55, 0.45, 0.3))
	interior.add_child(prop)
	prop.position = Vector3(size.x * 0.25, 0.5, size.z * 0.2)
	var door := Area3D.new()
	door.name = "Door"
	door.position = Vector3(0, 1.2, -size.z / 2 - 0.4)
	b.add_child(door)
	var dcol := CollisionShape3D.new()
	var dsh := BoxShape3D.new()
	dsh.size = Vector3(1.8, 2.4, 1.0)
	dcol.shape = dsh
	door.add_child(dcol)
	door.body_entered.connect(_on_door_entered.bind(b, door, size))

func _on_door_entered(body: Node, building: Node3D, door: Area3D, size: Vector3) -> void:
	if body == null or not body.is_in_group("player") or not (body is Node3D):
		return
	var p: Node3D = body
	var local: Vector3 = building.to_local(p.global_position)
	var inside: bool = absf(local.x) < size.x * 0.45 and absf(local.z) < size.z * 0.45
	if inside:
		p.global_position = door.global_position + Vector3(0, 0.6, -1.8)
	else:
		p.global_position = building.global_position + Vector3(0, 0.6, 0)
	Sound.play("door_open")

func _build_fast_travel(game: Node) -> void:
	var ft := Area3D.new()
	ft.name = "FT_Temple"
	ft.position = Vector3(0, 1.5, 38)
	ft.add_to_group("fast_travel")
	game.add_child(ft)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(5, 3, 4)
	col.shape = shape
	ft.add_child(col)
	ft.body_entered.connect(_on_temple_reached.bind(game))

	# Fast-travel board inside the quarter (works after Market Temple is unlocked).
	var board := Area3D.new()
	board.name = "FT_TempleBoard"
	board.position = Vector3(0, 1.5, 62)
	game.add_child(board)
	var bcol := CollisionShape3D.new()
	var bshape := BoxShape3D.new()
	bshape.size = Vector3(3, 3, 3)
	bcol.shape = bshape
	board.add_child(bcol)
	board.body_entered.connect(_on_travel_board.bind(game))

func _on_temple_reached(body: Node, game: Node) -> void:
	if body == null or not body.is_in_group("player"):
		return
	var first_unlock: bool = not GameManager.fast_travel_unlocked.has(FAST_TRAVEL_NAME)
	if first_unlock:
		GameManager.fast_travel_unlocked.append(FAST_TRAVEL_NAME)
		GameManager.temple_building_visited = true
		Sound.play("quest_accepted")
	# Always mark that the district was reached, even if unlocked before.
	GameManager.temple_building_visited = true
	_update_map_entry(game)
	if first_unlock:
		_say(game, "Market Temple is now a fast travel point. Open the map with M.")
		GameManager.save_game()

func _on_travel_board(body: Node, game: Node) -> void:
	if body == null or not body.is_in_group("player"):
		return
	if not GameManager.fast_travel_unlocked.has(FAST_TRAVEL_NAME):
		return
	var db = game.get_node_or_null("DialogueBox")
	if db == null or db.visible:
		return
	db.show_dialogue("Temple fast travel board. Where do you go?", ["Castle Gate", "Docks", "Stay"])
	db.choice_made.connect(_on_travel_choice.bind(game), CONNECT_ONE_SHOT)

func _on_travel_choice(idx: int, _text: String, game: Node) -> void:
	var dest := Vector3.ZERO
	match idx:
		0:
			dest = Vector3(0, 1, -20)
		1:
			dest = Vector3(15, 1, 15)
		_:
			return
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0 and players[0] is Node3D:
		players[0].global_position = dest
		Sound.play("ui_click")

func _add_map_entry(game: Node) -> void:
	var mp = game.get_node_or_null("MapPanel")
	if mp == null:
		return
	if mp.has_node("MarketTempleMapEntry"):
		return
	var lbl := Label.new()
	lbl.name = "MarketTempleMapEntry"
	lbl.position = Vector2(0, 24)
	lbl.text = "Market Temple: not reached"
	mp.add_child(lbl)
	_update_map_entry(game)

func _update_map_entry(game: Node) -> void:
	var mp = game.get_node_or_null("MapPanel")
	if mp == null:
		return
	var lbl = mp.get_node_or_null("MarketTempleMapEntry")
	if lbl:
		if GameManager.fast_travel_unlocked.has(FAST_TRAVEL_NAME):
			lbl.text = "Market Temple: fast travel unlocked"
		else:
			lbl.text = "Market Temple: not reached"

func _spawn_market_enemies(game: Node) -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	if enemy_scene == null:
		return
	# Shieldbearer guarding the market gate
	var sh = enemy_scene.instantiate()
	sh.enemy_type = 7 # SHIELD
	game.add_child(sh)
	sh.global_position = Vector3(-18, 0, 58)
	# Poisoner in the alley
	var po = enemy_scene.instantiate()
	po.enemy_type = 8 # POISONER
	game.add_child(po)
	po.global_position = Vector3(18, 0, 58)
	# Temple Warden boss near the altar
	var w = enemy_scene.instantiate()
	w.enemy_type = 9 # TEMPLE_WARDEN
	game.add_child(w)
	w.global_position = Vector3(0, 0, 65)

func _say(game: Node, text: String) -> void:
	var db = game.get_node_or_null("DialogueBox")
	if db and not db.visible:
		db.show_dialogue(text)

func _build_quest_triggers(game: Node) -> void:
	var quests_root := Node3D.new()
	quests_root.name = "TempleQuestAreas"
	quests_root.position = DISTRICT_CENTER
	game.add_child(quests_root)
	var idx := 0
	for quest_name in GameManager.MARKET_TEMPLE_QUESTS.keys():
		var q: Dictionary = GameManager.MARKET_TEMPLE_QUESTS[quest_name]
		var sx := -22.0 + float(idx % 4) * 12.0
		var sz := 40.0 + float(idx / 4) * 8.0
		var start_area := Area3D.new()
		start_area.name = "TempleQuestStart%d" % (idx + 1)
		start_area.position = Vector3(sx, 1.2, sz) - DISTRICT_CENTER
		start_area.add_to_group("temple_quest_starts")
		quests_root.add_child(start_area)
		var scol := CollisionShape3D.new()
		var ssh := BoxShape3D.new()
		ssh.size = Vector3(2.2, 2.4, 2.2)
		scol.shape = ssh
		start_area.add_child(scol)
		_add_npc_label(start_area, str(q["giver"]) + " (start)")
		start_area.body_entered.connect(_on_quest_start.bind(game, quest_name))

		var fx := -18.0 + float(idx % 4) * 12.0
		var fz := 46.0 + float(idx / 4) * 8.0
		var finish_area := Area3D.new()
		finish_area.name = "TempleQuestFinish%d" % (idx + 1)
		finish_area.position = Vector3(fx, 1.2, fz) - DISTRICT_CENTER
		finish_area.add_to_group("temple_quest_finishes")
		quests_root.add_child(finish_area)
		var fcol := CollisionShape3D.new()
		var fsh := BoxShape3D.new()
		fsh.size = Vector3(2.2, 2.4, 2.2)
		fcol.shape = fsh
		finish_area.add_child(fcol)
		_add_npc_label(finish_area, str(q["finisher"]) + " (objective)")
		finish_area.body_entered.connect(_on_quest_finish.bind(game, quest_name))
		idx += 1

func _add_npc_label(parent: Node, text: String) -> void:
	var lbl := Label3D.new()
	lbl.text = text
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 32
	lbl.position = Vector3(0, 2.0, 0)
	parent.add_child(lbl)
	var mi := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.3
	capsule.height = 1.2
	mi.mesh = capsule
	mi.position = Vector3(0, 0.6, 0)
	parent.add_child(mi)

func _on_quest_start(body: Node, game: Node, quest_name: String) -> void:
	if body == null or not body.is_in_group("player"):
		return
	if GameManager.start_temple_quest(quest_name):
		var q: Dictionary = GameManager.MARKET_TEMPLE_QUESTS[quest_name]
		_say(game, str(q["start_line"]) + "\nObjective: " + str(q["objective"]))

func _on_quest_finish(body: Node, game: Node, quest_name: String) -> void:
	if body == null or not body.is_in_group("player"):
		return
	if GameManager.finish_temple_quest(quest_name):
		var q: Dictionary = GameManager.MARKET_TEMPLE_QUESTS[quest_name]
		_say(game, str(q["finish_line"]))

func _build_ending_altar(game: Node) -> void:
	var altar := Area3D.new()
	altar.name = "TempleAltar"
	altar.position = Vector3(0, 1.2, 65)
	altar.add_to_group("temple_altar")
	game.add_child(altar)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3, 2.4, 3)
	col.shape = shape
	altar.add_child(col)
	altar.body_entered.connect(_on_altar_entered.bind(game))

func _on_altar_entered(body: Node, game: Node) -> void:
	if body == null or not body.is_in_group("player"):
		return
	var db = game.get_node_or_null("DialogueBox")
	if db == null or db.visible:
		return
	if GameManager.temple_main_done():
		db.show_dialogue("The temple altar glows. Choose the path of the temple.", ["Seek the temple blessing", "Claim the temple treasury", "Leave"])
		db.choice_made.connect(_on_altar_choice.bind(game), CONNECT_ONE_SHOT)
	elif GameManager.completed_quests.has("Main: Temple quest 3"):
		db.show_dialogue("The temple treasury is open. Take the gold or walk away.", ["Claim the temple treasury", "Leave"])
		db.choice_made.connect(_on_altar_choice.bind(game), CONNECT_ONE_SHOT)

func _on_altar_choice(idx: int, _text: String, game: Node) -> void:
	var choice := ""
	if idx == 0:
		choice = "bless" if GameManager.temple_main_done() else "claim"
	elif idx == 1 and GameManager.temple_main_done():
		choice = "claim"
	else:
		return
	if not GameManager.make_temple_choice(choice):
		return
	var ending: String = "temple_bless" if choice == "bless" else "temple_claim"
	var result: String = GameManager.trigger_temple_ending(ending)
	if result == "":
		return
	if "ending_scene_applied" in game:
		game.ending_scene_applied = result
	var line := "Ending: The temple blesses Ashford. Bread and peace return to the market streets."
	if result == "temple_claim":
		line = "Ending: You claim the temple treasury. The quarter grows rich, but the shrine grows cold."
	_say(game, line)
	Sound.play("quest_completed")

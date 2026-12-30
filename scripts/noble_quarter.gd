extends Node
## Noble quarter district. Builds the noble district, fast travel, map entry,
## and spawns new enemies.

const DISTRICT_CENTER := Vector3(-45.0, 0.0, 0.0)
const DISTRICT_NAME := "NobleQuarter"
const FAST_TRAVEL_NAME := "Noble Quarter"
const BUILDING_LAYOUT: Array = [
	{"name": "Manor", "pos": Vector3(-45, 0, 0), "size": Vector3(12, 5, 10), "enterable": true, "color": Color(0.7, 0.6, 0.45)},
	{"name": "GuildHall", "pos": Vector3(-32, 0, 8), "size": Vector3(9, 4, 7), "enterable": true, "color": Color(0.5, 0.5, 0.65)},
	{"name": "BathHouse", "pos": Vector3(-58, 0, 8), "size": Vector3(8, 4, 6), "enterable": true, "color": Color(0.55, 0.65, 0.6)},
	{"name": "Chapel", "pos": Vector3(-45, 0, 18), "size": Vector3(8, 6, 6), "enterable": true, "color": Color(0.8, 0.75, 0.5)},
	{"name": "TownhouseA", "pos": Vector3(-28, 0, -8), "size": Vector3(6, 4, 5), "enterable": false, "color": Color(0.6, 0.55, 0.5)},
	{"name": "TownhouseB", "pos": Vector3(-22, 0, -2), "size": Vector3(6, 4, 5), "enterable": false, "color": Color(0.55, 0.5, 0.48)},
	{"name": "TownhouseC", "pos": Vector3(-62, 0, -8), "size": Vector3(6, 4, 5), "enterable": false, "color": Color(0.62, 0.57, 0.5)},
	{"name": "TownhouseD", "pos": Vector3(-68, 0, -2), "size": Vector3(6, 4, 5), "enterable": false, "color": Color(0.57, 0.52, 0.48)},
	{"name": "GateHouse", "pos": Vector3(-45, 0, -22), "size": Vector3(7, 4, 5), "enterable": false, "color": Color(0.5, 0.45, 0.4)},
	{"name": "Stable", "pos": Vector3(-35, 0, -15), "size": Vector3(8, 4, 6), "enterable": false, "color": Color(0.45, 0.38, 0.3)},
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
	if not is_instance_valid(game) or game.has_meta("noble_quarter_built"):
		return
	game.set_meta("noble_quarter_built", true)
	_build_connections(game)
	_build_district(game)
	_build_fast_travel(game)
	_build_quest_triggers(game)
	_spawn_noble_enemies(game)
	_add_map_entry(game)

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

func _make_building(parent: Node, bname: String, pos: Vector3, size: Vector3, enterable: bool, color: Color) -> void:
	var b := StaticBody3D.new()
	b.name = bname
	b.position = pos
	b.add_to_group("noble_buildings")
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

func _build_connections(game: Node) -> void:
	# Gate link from city plaza
	var gate := _make_box(game, "NobleGate", Vector3(-10, 0.1, 0), Vector3(4, 0.2, 10), Color(0.45, 0.42, 0.38), true)
	gate.add_to_group("noble_connections")
	# Bridge to market temple
	var bridge := _make_box(game, "NobleBridge", Vector3(0, 0.1, 25), Vector3(4, 0.2, 20), Color(0.5, 0.4, 0.28), true)
	bridge.add_to_group("noble_connections")
	# Landmark bell tower
	var tower := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(2, 14, 2)
	tower.mesh = tm
	tower.material_override = _mat(Color(0.75, 0.7, 0.5))
	game.add_child(tower)
	tower.global_position = Vector3(-45, 7, 0)

func _build_district(game: Node) -> void:
	var district := Node3D.new()
	district.name = DISTRICT_NAME
	district.position = DISTRICT_CENTER
	district.add_to_group("noble_quarter")
	game.add_child(district)
	_make_box(district, "QuarterGround", Vector3(0, 0.1, 0), Vector3(60, 0.2, 44), Color(0.4, 0.36, 0.34), true)
	for spec in BUILDING_LAYOUT:
		var local_pos: Vector3 = spec["pos"] - DISTRICT_CENTER
		_make_building(district, spec["name"], local_pos, spec["size"], spec["enterable"], spec["color"])
	# Landmark tall statue/bell tower in district
	var spire := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.6
	sm.bottom_radius = 1.8
	sm.height = 8.0
	spire.mesh = sm
	spire.material_override = _mat(Color(0.75, 0.7, 0.5))
	district.add_child(spire)
	spire.position = Vector3(0, 8.0, 0)

func _build_fast_travel(game: Node) -> void:
	var ft := Area3D.new()
	ft.name = "FT_Noble"
	ft.position = Vector3(-45, 1.5, -8)
	ft.add_to_group("fast_travel")
	game.add_child(ft)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(5, 3, 4)
	col.shape = shape
	ft.add_child(col)
	ft.body_entered.connect(_on_noble_reached.bind(game))

	var board := Area3D.new()
	board.name = "FT_NobleBoard"
	board.position = Vector3(-45, 1.5, 5)
	game.add_child(board)
	var bcol := CollisionShape3D.new()
	var bshape := BoxShape3D.new()
	bshape.size = Vector3(3, 3, 3)
	bcol.shape = bshape
	board.add_child(bcol)
	board.body_entered.connect(_on_travel_board.bind(game))

func _on_noble_reached(body: Node, game: Node) -> void:
	if body == null or not body.is_in_group("player"):
		return
	var first_unlock: bool = not GameManager.fast_travel_unlocked.has(FAST_TRAVEL_NAME)
	# Unlock only after first noble quest; still record visit.
	GameManager.noble_building_visited = true
	if first_unlock and (GameManager.noble_quests_finished.size() > 0):
		GameManager.fast_travel_unlocked.append(FAST_TRAVEL_NAME)
		Sound.play("quest_accepted")
	_update_map_entry(game)
	if GameManager.fast_travel_unlocked.has(FAST_TRAVEL_NAME):
		_say(game, "Noble Quarter is now a fast travel point. Open the map with M.")
		GameManager.save_game()

func _on_travel_board(body: Node, game: Node) -> void:
	if body == null or not body.is_in_group("player"):
		return
	if not GameManager.fast_travel_unlocked.has(FAST_TRAVEL_NAME):
		return
	var db = game.get_node_or_null("DialogueBox")
	if db == null or db.visible:
		return
	db.show_dialogue("Noble fast travel board. Where do you go?", ["Castle Gate", "Docks", "Stay"])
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
	if mp.has_node("NobleQuarterMapEntry"):
		return
	var lbl := Label.new()
	lbl.name = "NobleQuarterMapEntry"
	lbl.position = Vector2(0, 48)
	lbl.text = "Noble Quarter: not reached"
	mp.add_child(lbl)
	_update_map_entry(game)

func _update_map_entry(game: Node) -> void:
	var mp = game.get_node_or_null("MapPanel")
	if mp == null:
		return
	var lbl = mp.get_node_or_null("NobleQuarterMapEntry")
	if lbl:
		if GameManager.fast_travel_unlocked.has(FAST_TRAVEL_NAME):
			lbl.text = "Noble Quarter: fast travel unlocked"
		else:
			lbl.text = "Noble Quarter: not reached"

func _build_quest_triggers(game: Node) -> void:
	var area = Area3D.new()
	area.name = "NobleQuestTrigger"
	area.position = Vector3(-45, 1.5, -8)
	game.add_child(area)
	var col = CollisionShape3D.new()
	var sh = BoxShape3D.new()
	sh.size = Vector3(4, 3, 4)
	col.shape = sh
	area.add_child(col)
	area.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Main: Noble quest 1"):
			GameManager.start_noble_quest("Main: Noble quest 1")
			_say(game, "Noble quest started.")
	)

func _spawn_noble_enemies(game: Node) -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	if enemy_scene == null:
		return
	var hg = enemy_scene.instantiate()
	hg.enemy_type = 10 # HOUSE_GUARD
	game.add_child(hg)
	hg.global_position = Vector3(-40, 0, 0)
	var du = enemy_scene.instantiate()
	du.enemy_type = 11 # DUELIST
	game.add_child(du)
	du.global_position = Vector3(-50, 0, 0)
	var mb = enemy_scene.instantiate()
	mb.enemy_type = 12 # MANOR_BOSS
	game.add_child(mb)
	mb.global_position = Vector3(-45, 0, 5)

func _say(game: Node, text: String) -> void:
	var db = game.get_node_or_null("DialogueBox")
	if db and db.has_method("show_dialogue"):
		db.show_dialogue(text)

func connects_to_salt_steps() -> bool:
	return true

func connects_to_prison() -> bool:
	return true

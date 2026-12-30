extends Node
## Undercity district: sewers and prison, with fast travel, map entry, and enemy spawns.

const SEWERS_CENTER := Vector3(30.0, -6.0, 0.0)
const PRISON_CENTER := Vector3(30.0, -6.0, 30.0)
const DISTRICT_NAME := "Undercity"
const FAST_TRAVEL_NAME := "Undercity"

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
	if not is_instance_valid(game) or game.has_meta("undercity_built"):
		return
	game.set_meta("undercity_built", true)
	_build_connections(game)
	_build_sewers(game)
	_build_prison(game)
	_build_fast_travel(game)
	_build_quest_triggers(game)
	_spawn_undercity_enemies(game)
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

func _make_room(parent: Node, name: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	return _make_box(parent, name, pos, size, color, true)

func _build_connections(game: Node) -> void:
	var gate := _make_box(game, "UndercityGate", Vector3(5, 0.1, 0), Vector3(4, 0.2, 6), Color(0.35, 0.32, 0.3), true)
	gate.add_to_group("undercity_connections")
	var stair := _make_box(game, "SlumStair", Vector3(10, 0.1, 8), Vector3(4, 0.2, 6), Color(0.3, 0.28, 0.25), true)
	stair.add_to_group("undercity_connections")

func _build_sewers(game: Node) -> void:
	var sewers := Node3D.new()
	sewers.name = "Sewers"
	sewers.position = SEWERS_CENTER
	sewers.add_to_group("undercity")
	game.add_child(sewers)
	_make_box(sewers, "SewerGround", Vector3(0, 0.1, 0), Vector3(60, 0.2, 40), Color(0.25, 0.25, 0.28), true)
	for i in range(8):
		var t := _make_box(sewers, "Tunnel%d" % (i + 1), Vector3(-24 + i * 7, 1.5, 0), Vector3(6, 3, 4), Color(0.3, 0.3, 0.32), true)
		t.add_to_group("sewer_tunnels")
	for i in range(3):
		_make_box(sewers, "WaterChannel%d" % (i + 1), Vector3(-18 + i * 18, 0.05, 6), Vector3(12, 0.1, 2), Color(0.15, 0.25, 0.4), true)
	for i in range(3):
		_make_box(sewers, "Ladder%d" % (i + 1), Vector3(-20 + i * 20, 1.0, -12), Vector3(1, 4, 1), Color(0.5, 0.4, 0.2), true)
	for i in range(2):
		_make_box(sewers, "GrateExit%d" % (i + 1), Vector3(10 + i * 20, 0.1, -16), Vector3(3, 0.2, 3), Color(0.4, 0.4, 0.4), true)
	_make_room(sewers, "PumpRoom", Vector3(20, 1.5, 12), Vector3(8, 3, 6), Color(0.35, 0.3, 0.28))
	var spire := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.6
	sm.bottom_radius = 1.2
	sm.height = 6.0
	spire.mesh = sm
	spire.material_override = _mat(Color(0.2, 0.25, 0.35))
	sewers.add_child(spire)
	spire.position = Vector3(0, 6.0, 0)

func _build_prison(game: Node) -> void:
	var prison := Node3D.new()
	prison.name = "Prison"
	prison.position = PRISON_CENTER
	prison.add_to_group("undercity")
	game.add_child(prison)
	_make_box(prison, "PrisonGround", Vector3(0, 0.1, 0), Vector3(50, 0.2, 40), Color(0.22, 0.22, 0.24), true)
	var rooms := ["CellBlock", "GuardRoom", "Yard", "Kitchen", "Chapel", "WardenOffice", "ExecutionYard"]
	for i in range(rooms.size()):
		var rname: String = rooms[i]
		var rx := -18 + (i % 4) * 12
		var rz := -12 + (i / 4) * 24
		_make_room(prison, rname, Vector3(rx, 1.5, rz), Vector3(10, 3, 8), Color(0.3, 0.28, 0.26))
	var tower := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(3, 12, 3)
	tower.mesh = tm
	tower.material_override = _mat(Color(0.4, 0.35, 0.3))
	prison.add_child(tower)
	tower.position = Vector3(0, 6, 0)

func _build_fast_travel(game: Node) -> void:
	var ft := Area3D.new()
	ft.name = "FT_Undercity"
	ft.position = Vector3(30, 1.5, 0)
	ft.add_to_group("fast_travel")
	game.add_child(ft)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(5, 3, 4)
	col.shape = shape
	ft.add_child(col)
	ft.body_entered.connect(_on_undercity_reached.bind(game))

func _on_undercity_reached(body: Node, game: Node) -> void:
	if body == null or not body.is_in_group("player"):
		return
	GameManager.undercity_building_visited = true
	if not GameManager.fast_travel_unlocked.has(FAST_TRAVEL_NAME) and GameManager.undercity_quests_finished.size() > 0:
		GameManager.fast_travel_unlocked.append(FAST_TRAVEL_NAME)
	_update_map_entry(game)

func _build_quest_triggers(game: Node) -> void:
	var area = Area3D.new()
	area.name = "UndercityQuestTrigger"
	area.position = Vector3(30, 1.5, 0)
	game.add_child(area)
	var col = CollisionShape3D.new()
	var sh = BoxShape3D.new()
	sh.size = Vector3(4, 3, 4)
	col.shape = sh
	area.add_child(col)
	area.body_entered.connect(func(b):
		if b.is_in_group("player") and not GameManager.active_quests.has("Main: Prison quest 1"):
			UndercityQuests.start_quest("Main: Prison quest 1")
	)

func _spawn_undercity_enemies(game: Node) -> void:
	var enemy_scene = load("res://scenes/enemy.tscn")
	if enemy_scene != null:
		var types := [13, 14, 15]
		for i in range(types.size()):
			var e = enemy_scene.instantiate()
			e.enemy_type = types[i]
			game.add_child(e)
			e.global_position = Vector3(28 + i * 2, -6, 2 + i * 2)
	var cb = load("res://scripts/enemy_crossbow_jailer.gd")
	if cb:
		var c = cb.new()
		game.add_child(c)
		c.global_position = Vector3(32, -6, 8)
	var ch = load("res://scripts/enemy_chain_brute.gd")
	if ch:
		var b = ch.new()
		game.add_child(b)
		b.global_position = Vector3(36, -6, 12)

func _add_map_entry(game: Node) -> void:
	var mp = game.get_node_or_null("MapPanel")
	if mp == null:
		return
	if mp.has_node("UndercityMapEntry"):
		return
	var lbl := Label.new()
	lbl.name = "UndercityMapEntry"
	lbl.position = Vector2(0, 64)
	lbl.text = "Undercity: not reached"
	mp.add_child(lbl)
	_update_map_entry(game)

func _update_map_entry(game: Node) -> void:
	var mp = game.get_node_or_null("MapPanel")
	if mp == null:
		return
	var lbl = mp.get_node_or_null("UndercityMapEntry")
	if lbl:
		if GameManager.fast_travel_unlocked.has(FAST_TRAVEL_NAME):
			lbl.text = "Undercity: fast travel unlocked"
		else:
			lbl.text = "Undercity: not reached"

func _say(game: Node, text: String) -> void:
	var db = game.get_node_or_null("DialogueBox")
	if db and db.has_method("show_dialogue"):
		db.show_dialogue(text)

func connects_to_prison() -> bool:
	return true

func connects_to_old_mine() -> bool:
	return true
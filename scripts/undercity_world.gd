extends Node3D
## Undercity world: built at runtime, placed below the city.

const Y_OFFSET := -60.0
var door_node: Area3D = null
var ladder_node: Area3D = null

var jailer_spawns: Array = []
var rat_swarm_spawns: Array = []
var brute_spawns: Array = []
var warden_spawn: Marker3D = null
var pump_beast_spawn: Marker3D = null
var spawned_enemies: Array = []
var enemies: Array = []

var lantern_light: OmniLight3D = null
var wet_warning: Label3D = null

func _ready() -> void:
	build_sewers()
	build_prison()
	build_city_door()
	build_sewer_ladder()
	spawn_enemies()
	set_process(true)

func _process(delta: float) -> void:
	_update_lantern()
	refresh_wet_warning()
	_tick_wet(delta)

func _make_box(parent: Node, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	body.add_child(mesh)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	body.add_child(col)
	parent.add_child(body)
	return body

func _add_marker(parent: Node, name: String, pos: Vector3, list: Array) -> Marker3D:
	var m := Marker3D.new()
	m.name = name
	m.position = pos
	parent.add_child(m)
	list.append(m)
	return m

func build_sewers() -> void:
	var root := Node3D.new()
	root.name = "Sewers"
	root.position = Vector3(0, Y_OFFSET, 0)
	add_child(root)
	for i in range(8):
		var z = i * 10.0
		_make_box(root, Vector3(0, 0, z), Vector3(10, 0.5, 10), Color(0.3,0.3,0.35))
		_make_box(root, Vector3(-5, 3, z), Vector3(0.5, 6, 10), Color(0.25,0.25,0.3))
		_make_box(root, Vector3(5, 3, z), Vector3(0.5, 6, 10), Color(0.25,0.25,0.3))
		var light := OmniLight3D.new()
		light.position = Vector3(0, 4, z + 5)
		light.light_color = Color(1.0, 0.7, 0.4)
		light.omni_range = 8.0
		root.add_child(light)
	_make_box(root, Vector3(0, 0.1, 40), Vector3(2, 0.2, 80), Color(0.1,0.2,0.4))
	for i in range(3):
		var m := Marker3D.new()
		m.name = "Ladder%d" % i
		m.position = Vector3(-4, 0, i * 25.0 + 5)
		root.add_child(m)
	for i in range(2):
		var m := Marker3D.new()
		m.name = "GrateExit%d" % i
		m.position = Vector3(4, 0, i * 40.0 + 10)
		root.add_child(m)
	var pump := Node3D.new()
	pump.name = "PumpRoom"
	pump.position = Vector3(0, 0, 75)
	root.add_child(pump)
	_make_box(pump, Vector3(0,0,0), Vector3(12,0.5,12), Color(0.35,0.35,0.4))
	var pm := Marker3D.new()
	pm.name = "PumpBeastSpawn"
	pump.add_child(pm)
	pump_beast_spawn = pm

	_add_marker(root, "JailerSpawn0", Vector3(-8, 0, 5), jailer_spawns)
	_add_marker(root, "JailerSpawn1", Vector3(0, 0, 15), jailer_spawns)
	_add_marker(root, "JailerSpawn2", Vector3(8, 0, 25), jailer_spawns)
	_add_marker(root, "RatSwarmSpawn0", Vector3(-6, 0, 35), rat_swarm_spawns)
	_add_marker(root, "RatSwarmSpawn1", Vector3(6, 0, 45), rat_swarm_spawns)
	_add_marker(root, "BruteSpawn0", Vector3(-4, 0, 55), brute_spawns)
	_add_marker(root, "BruteSpawn1", Vector3(4, 0, 65), brute_spawns)

func build_prison() -> void:
	var root := Node3D.new()
	root.name = "Prison"
	root.position = Vector3(30, Y_OFFSET, 0)
	add_child(root)
	var rooms := ["CellBlock","GuardRoom","Yard","Kitchen","Chapel","WardenOffice","ExecutionYard"]
	for i in range(7):
		var x = (i % 3) * 12.0
		var z = (i / 3) * 12.0
		var r := Node3D.new()
		r.name = rooms[i]
		r.position = Vector3(x, 0, z)
		root.add_child(r)
		_make_box(r, Vector3(0,0,0), Vector3(10,0.5,10), Color(0.4,0.35,0.3))
		_make_box(r, Vector3(-5,3,0), Vector3(0.5,6,10), Color(0.35,0.3,0.25))
		_make_box(r, Vector3(5,3,0), Vector3(0.5,6,10), Color(0.35,0.3,0.25))
		var light := OmniLight3D.new()
		light.position = Vector3(0,4,0)
		light.light_color = Color(0.9,0.8,0.6)
		light.omni_range = 6.0
		r.add_child(light)
		var mk := Marker3D.new()
		mk.name = rooms[i] + "Marker"
		r.add_child(mk)
	var warden_marker := Marker3D.new()
	warden_marker.name = "WardenSpawn"
	warden_marker.position = Vector3(12, 0, 12)
	root.add_child(warden_marker)
	warden_spawn = warden_marker

func build_city_door() -> void:
	door_node = Area3D.new()
	door_node.name = "UndercityDoor"
	door_node.position = Vector3(0, 0, 0)
	var frame := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2, 3, 0.5)
	frame.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.4,0.2,0.1)
	frame.material_override = mat
	door_node.add_child(frame)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2,3,0.5)
	col.shape = box
	door_node.add_child(col)
	add_child(door_node)

func build_sewer_ladder() -> void:
	ladder_node = Area3D.new()
	ladder_node.name = "SewerLadder"
	ladder_node.position = Vector3(-4, Y_OFFSET, 5)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1,3,1)
	col.shape = box
	ladder_node.add_child(col)
	add_child(ladder_node)

func _safe_spawn_position(pos: Vector3) -> Vector3:
	for p in get_tree().get_nodes_in_group("player"):
		if p is Node3D and p.global_position.distance_to(pos) < 2.0:
			return pos + Vector3(5.0, 0.0, 5.0)
	return pos

func spawn_enemies() -> void:
	spawned_enemies.clear()
	enemies.clear()
	var specs = [
		["res://scripts/enemy_jailer.gd", jailer_spawns],
		["res://scripts/enemy_rat_swarm.gd", rat_swarm_spawns],
		["res://scripts/enemy_sewer_brute.gd", brute_spawns],
	]
	for spec in specs:
		var path = spec[0]
		var markers = spec[1]
		for m in markers:
			var script = load(path)
			if script == null:
				continue
			var e = script.new()
			if m is Marker3D:
				e.global_position = _safe_spawn_position(m.global_position)
			add_child(e)
			spawned_enemies.append(e)
			enemies.append(e)
	if warden_spawn:
		var ws = load("res://scripts/boss_prison_warden.gd")
		if ws:
			var w = ws.new()
			w.global_position = _safe_spawn_position(warden_spawn.global_position)
			add_child(w)
			spawned_enemies.append(w)
			enemies.append(w)
	if pump_beast_spawn:
		var ps = load("res://scripts/boss_pump_beast.gd")
		if ps:
			var b = ps.new()
			b.global_position = _safe_spawn_position(pump_beast_spawn.global_position)
			add_child(b)
			spawned_enemies.append(b)
			enemies.append(b)

func get_spawn_count(kind: String) -> int:
	match kind:
		"jailer":
			return jailer_spawns.size()
		"rat", "rat_swarm":
			return rat_swarm_spawns.size()
		"brute":
			return brute_spawns.size()
		"warden":
			return 1 if warden_spawn else 0
		"pump_beast":
			return 1 if pump_beast_spawn else 0
	return 0

func get_enemy_count() -> int:
	return spawned_enemies.size()

func refresh_gear() -> void:
	if UndercityState.has_lantern():
		if lantern_light == null:
			lantern_light = OmniLight3D.new()
			lantern_light.name = "LanternLight"
			lantern_light.light_color = Color(1.0, 0.9, 0.6)
			lantern_light.omni_range = 10.0
			add_child(lantern_light)
	else:
		if lantern_light:
			lantern_light.queue_free()
			lantern_light = null

func _update_lantern() -> void:
	refresh_gear()
	if lantern_light:
		for p in get_tree().get_nodes_in_group("player"):
			if p is Node3D:
				lantern_light.global_position = p.global_position + Vector3(0, 1.5, 0)

func refresh_wet_warning() -> void:
	if UndercityState.wet_status >= 60.0:
		if wet_warning == null:
			wet_warning = Label3D.new()
			wet_warning.name = "WetWarning"
			wet_warning.text = "Wet: movement slowed"
			wet_warning.position = Vector3(0, Y_OFFSET + 3.0, 0)
			add_child(wet_warning)
	else:
		if wet_warning:
			wet_warning.queue_free()
			wet_warning = null

func _tick_wet(delta: float) -> void:
	var in_sewers := false
	var in_city := false
	for p in get_tree().get_nodes_in_group("player"):
		if p is Node3D:
			if p.global_position.y < -30.0:
				in_sewers = true
			else:
				in_city = true
	if in_sewers:
		UndercityState.apply_wet(2.0 * delta)
	elif in_city:
		if UndercityState.wet_status > 0.0:
			UndercityState.reset_wet()

func teleport_player_to_undercity(player: Node3D) -> void:
	if player:
		player.position = Vector3(0, Y_OFFSET + 1, 0)

func teleport_player_to_city(player: Node3D) -> void:
	if player:
		player.position = Vector3(0, 1, 0)
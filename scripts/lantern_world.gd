extends Node3D
## Lantern Row quarter: merchant and festival quarter, built at runtime.

const ROOMS: Array = ["gate_arch", "lamp_market", "spice_row", "money_changers", "puppet_stage", "back_alley"]

var fast_travel_link: String = "city_plaza"
var kiln_link: String = "kiln"
var map_marker: String = "lantern"
var district_name: String = "lantern"

var room_positions: Dictionary = {
	"gate_arch": Vector3(0, 0, 5),
	"lamp_market": Vector3(10, 0, 0),
	"spice_row": Vector3(20, 0, 0),
	"money_changers": Vector3(30, 0, 0),
	"puppet_stage": Vector3(40, 0, 0),
	"back_alley": Vector3(50, 0, 4),
}

var door_to_plaza: Area3D = null
var door_to_kiln: Area3D = null
var return_point: Marker3D = null
var spawned_enemies: Array = []
var lamp_thief_spawns: Array = []
var enforcer_spawns: Array = []
var boss_spawn: Marker3D = null

func _ready() -> void:
	build_lantern()
	spawn_enemies()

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

func _norm(name: String) -> String:
	return name.strip_edges().to_lower().replace(" ", "_")

func build_lantern() -> void:
	var root := Node3D.new()
	root.name = "LanternRow"
	add_child(root)
	for i in range(ROOMS.size()):
		var rname: String = ROOMS[i]
		var r := Node3D.new()
		r.name = rname
		r.position = room_positions[rname]
		root.add_child(r)
		_make_box(r, Vector3(0, 0, 0), Vector3(9, 0.5, 9), Color(0.6, 0.5, 0.3))
		var light := OmniLight3D.new()
		light.position = Vector3(0, 3, 0)
		light.light_color = Color(1.0, 0.9, 0.6)
		light.omni_range = 8.0
		r.add_child(light)
	var t := Marker3D.new()
	t.name = "LampThiefSpawn0"
	t.position = Vector3(10, 0, 5)
	root.add_child(t)
	lamp_thief_spawns.append(t)
	var t2 := Marker3D.new()
	t2.name = "LampThiefSpawn1"
	t2.position = Vector3(30, 0, 5)
	root.add_child(t2)
	lamp_thief_spawns.append(t2)
	var e := Marker3D.new()
	e.name = "RowEnforcerSpawn0"
	e.position = Vector3(20, 0, 5)
	root.add_child(e)
	enforcer_spawns.append(e)
	var bs := Marker3D.new()
	bs.name = "LanternBrokerSpawn"
	bs.position = Vector3(50, 0, 4)
	root.add_child(bs)
	boss_spawn = bs
	door_to_plaza = Area3D.new()
	door_to_plaza.name = "Door_Plaza"
	door_to_plaza.position = Vector3(-5, 0, 0)
	root.add_child(door_to_plaza)
	var c1 := CollisionShape3D.new()
	var s1 := BoxShape3D.new()
	s1.size = Vector3(4, 3, 2)
	c1.shape = s1
	door_to_plaza.add_child(c1)
	door_to_kiln = Area3D.new()
	door_to_kiln.name = "Door_Kiln"
	door_to_kiln.position = Vector3(0, 0, -5)
	root.add_child(door_to_kiln)
	var c2 := CollisionShape3D.new()
	var s2 := BoxShape3D.new()
	s2.size = Vector3(4, 3, 2)
	c2.shape = s2
	door_to_kiln.add_child(c2)
	return_point = Marker3D.new()
	return_point.name = "ReturnPoint"
	return_point.position = Vector3(0, 0, 0)
	root.add_child(return_point)
	var lbl := Label.new()
	lbl.name = "LanternMapEntry"
	lbl.text = "Lantern Row: not reached"
	add_child(lbl)

func spawn_enemies() -> void:
	spawned_enemies.clear()
	var specs = [
		["res://scripts/lantern_enemy_lamp_thief.gd", lamp_thief_spawns],
		["res://scripts/lantern_enemy_row_enforcer.gd", enforcer_spawns],
	]
	for spec in specs:
		var path = spec[0]
		var markers = spec[1]
		for m in markers:
			var script = load(path)
			if script == null:
				continue
			var e = script.new()
			add_child(e)
			if m is Marker3D:
				e.global_position = m.global_position
			spawned_enemies.append(e)
	if boss_spawn:
		var bs = load("res://scripts/lantern_broker.gd")
		if bs:
			var b = bs.new()
			add_child(b)
			b.global_position = boss_spawn.global_position
			spawned_enemies.append(b)

func room_count() -> int:
	return ROOMS.size()

func rooms() -> Array:
	return ROOMS.duplicate()

func room_list() -> Array:
	return rooms()

func has_room(name: String) -> bool:
	return ROOMS.has(_norm(name))

func path() -> Array:
	return ROOMS.duplicate()

func walkable_path() -> Array:
	return path()

func room_position(name: String) -> Vector3:
	var n: String = _norm(name)
	if room_positions.has(n):
		return room_positions[n]
	return Vector3.ZERO

func fast_travel_target() -> String:
	return fast_travel_link

func fast_travel_link_name() -> String:
	return fast_travel_link

func kiln_travel_target() -> String:
	return kiln_link

func map_marker_name() -> String:
	return map_marker

func district() -> String:
	return district_name

func connects_to_plaza() -> bool:
	return true

func connects_to_city() -> bool:
	return true

func connects_to_kiln() -> bool:
	return true

func travel_door_name() -> String:
	return "Door_Plaza"

func door_to_kiln_name() -> String:
	return "Door_Kiln"

func get_spawn_count() -> int:
	return spawned_enemies.size()

func get_enemy_count() -> int:
	return spawned_enemies.size()
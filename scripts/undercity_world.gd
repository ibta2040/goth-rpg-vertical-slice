extends Node3D
## Undercity world: built at runtime, placed below the city.

const Y_OFFSET := -60.0
var door_node: Area3D = null
var ladder_node: Area3D = null

func _ready() -> void:
	build_sewers()
	build_prison()
	build_city_door()
	build_sewer_ladder()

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

func teleport_player_to_undercity(player: Node3D) -> void:
	if player:
		player.position = Vector3(0, Y_OFFSET + 1, 0)

func teleport_player_to_city(player: Node3D) -> void:
	if player:
		player.position = Vector3(0, 1, 0)

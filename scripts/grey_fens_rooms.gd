extends RefCounted
## Geometry builders for Grey Fens rooms, green water and the fen gate.

static func build_room(parent: Node3D, rname: String, pos: Vector3, water_color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = rname
	body.position = pos
	body.add_to_group("grey_fens_rooms")
	body.set_meta("room_name", rname)
	body.set_meta("district", "grey_fens")
	parent.add_child(body)
	var size := Vector3(12.0, 2.0, 10.0)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.31, 0.24) if rname != "mire_throne" else Color(0.2, 0.28, 0.22)
	mi.material_override = mat
	body.add_child(mi)
	var water := MeshInstance3D.new()
	water.name = "GreenWater"
	water.position = Vector3(0.0, 1.04, 0.0)
	water.add_to_group("fen_water")
	var wmesh := BoxMesh.new()
	wmesh.size = Vector3(11.4, 0.08, 9.4)
	water.mesh = wmesh
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = water_color
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.material_override = wmat
	body.add_child(water)
	if rname == "mire_throne":
		var arena := Node3D.new()
		arena.name = "MireThroneArena"
		arena.position = Vector3(0.0, 0.0, -2.0)
		arena.add_to_group("boss_arenas")
		arena.set_meta("boss", "The Mire Sovereign")
		arena.set_meta("district", "grey_fens")
		body.add_child(arena)
	return body

static func build_gate_geometry(room: Node3D, is_open: bool) -> StaticBody3D:
	var gate := StaticBody3D.new()
	gate.name = "LockedFenGate"
	gate.position = Vector3(6.0, 0.0, 0.0)
	gate.add_to_group("locked_gates")
	gate.set_meta("locked", not is_open)
	gate.set_meta("key_item", "fen_token")
	gate.set_meta("district", "grey_fens")
	room.add_child(gate)
	var col := CollisionShape3D.new()
	col.name = "DoorShape"
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 3.0, 6.0)
	col.shape = shape
	gate.add_child(col)
	var mi := MeshInstance3D.new()
	mi.name = "DoorMesh"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.0, 3.0, 6.0)
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.38, 0.3)
	mi.material_override = mat
	gate.add_child(mi)
	return gate

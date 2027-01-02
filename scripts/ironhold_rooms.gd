extends RefCounted
## Geometry builders for the 12 Ironhold rooms and the great forge arena.

static func build_room(parent: Node3D, rname: String, pos: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = rname
	body.position = pos
	body.add_to_group("ironhold_rooms")
	body.set_meta("room_name", rname)
	body.set_meta("district", "ironhold")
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
	mat.albedo_color = Color(0.32, 0.25, 0.2)
	if rname == "great_forge":
		mat.albedo_color = Color(0.42, 0.2, 0.12)
	elif rname == "upper_flat" or rname == "lower_flat":
		mat.albedo_color = Color(0.28, 0.27, 0.3)
	elif rname == "slag_pits":
		mat.albedo_color = Color(0.25, 0.2, 0.16)
	mi.material_override = mat
	body.add_child(mi)
	if rname == "great_forge":
		var arena := Node3D.new()
		arena.name = "GreatForgeArena"
		arena.position = Vector3(0.0, 0.0, -2.0)
		arena.add_to_group("boss_arenas")
		arena.set_meta("boss", "Ironmaster Vek")
		arena.set_meta("district", "ironhold")
		body.add_child(arena)
	if rname == "upper_flat" or rname == "lower_flat":
		var flat := Node3D.new()
		flat.name = "Flat"
		flat.add_to_group("ironhold_flats")
		flat.set_meta("flat_name", rname)
		body.add_child(flat)
	return body

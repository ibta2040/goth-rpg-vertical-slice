extends Node
## Piece 42 Prison and Sewers district: 10 code-built rooms, two entrances,
## travel links and a locked gate that needs a key item.

const DISTRICT_ROOT: String = "PrisonSewers"
const DISTRICT_ORIGIN: Vector3 = Vector3(140.0, 0.0, -30.0)
const KEY_ITEM: String = "sewer_gate_key"
const ROOMS: Array = [
	"CellBlock", "Yard", "WardensOffice", "Kitchens", "DrainMouth",
	"SewerTunnelA", "SewerTunnelB", "SewerTunnelC", "Cistern", "SluiceGate",
]
const ROOM_LAYOUT: Dictionary = {
	"CellBlock": Vector3(0.0, 1.0, -12.0),
	"Yard": Vector3(16.0, 1.0, -12.0),
	"WardensOffice": Vector3(32.0, 1.0, -12.0),
	"Kitchens": Vector3(0.0, 1.0, 2.0),
	"DrainMouth": Vector3(16.0, 1.0, 2.0),
	"SewerTunnelA": Vector3(32.0, 1.0, 2.0),
	"SewerTunnelB": Vector3(0.0, 1.0, 16.0),
	"SewerTunnelC": Vector3(16.0, 1.0, 16.0),
	"Cistern": Vector3(32.0, 1.0, 16.0),
	"SluiceGate": Vector3(48.0, 1.0, 16.0),
}
const ENTRANCES: Array = ["NobleGate", "UndercityGate"]
const SAVE_PATH: String = "user://prison_sewers_gate.json"

var last_travel: String = ""
var gate_open: bool = false
var built_games: Dictionary = {}

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	call_deferred("_load_gate")
	call_deferred("_scan")

func _scan() -> void:
	for g in get_tree().get_nodes_in_group("game"):
		_attach(g)

func _on_node_added(node: Node) -> void:
	if node is Node3D:
		call_deferred("_try_attach", node)

func _try_attach(node: Node) -> void:
	if is_instance_valid(node) and node.is_inside_tree() and node.is_in_group("game"):
		_attach(node)

func _attach(game: Node) -> void:
	if not is_instance_valid(game) or built_games.has(game.get_instance_id()):
		return
	built_games[game.get_instance_id()] = true
	build(game)

func room_count() -> int:
	return ROOMS.size()

func rooms() -> Array:
	return ROOMS.duplicate()

func has_room(name: String) -> bool:
	return ROOMS.has(name)

func entrance_count() -> int:
	return ENTRANCES.size()

func has_entrance(name: String) -> bool:
	return ENTRANCES.has(name)

func connects_to_noble_quarter() -> bool:
	return true

func connects_to_undercity() -> bool:
	return true

func travel_from_noble_quarter() -> bool:
	last_travel = "noble_quarter"
	return true

func travel_from_undercity() -> bool:
	last_travel = "undercity"
	return true

func arena_path() -> String:
	return DISTRICT_ROOT + "/Cistern/CisternArena"

func arena_exists_in(game: Node) -> bool:
	return game != null and game.has_node(arena_path())

func gate_node(game: Node) -> Node:
	if game == null:
		return null
	return game.get_node_or_null(DISTRICT_ROOT + "/SignedGate/LockedGate")

func build(game: Node) -> bool:
	if game == null or game.has_node(DISTRICT_ROOT):
		return false
	var root := Node3D.new()
	root.name = DISTRICT_ROOT
	root.position = DISTRICT_ORIGIN
	root.add_to_group("prison_sewers")
	game.add_child(root)
	for i in ROOMS.size():
		var rname: String = str(ROOMS[i])
		var pos: Vector3 = ROOM_LAYOUT.get(rname, Vector3(i * 14.0, 1.0, 0.0))
		_make_room(root, rname, pos)
	for ename in ENTRANCES:
		var area := Area3D.new()
		area.name = ename
		area.position = Vector3(4.0, 1.0, 4.0) if ename == "NobleGate" else Vector3(20.0, 1.0, 30.0)
		area.add_to_group("prison_sewer_entrances")
		area.set_meta("entrance", ename)
		root.add_child(area)
	_build_gate(root, game)
	var cistern: Node = root.get_node_or_null("Cistern")
	if cistern != null:
		var arena := Node3D.new()
		arena.name = "CisternArena"
		arena.add_to_group("boss_arenas")
		arena.set_meta("boss", "Tunnel Warden")
		cistern.add_child(arena)
	if PrisonSewerEnemies != null:
		PrisonSewerEnemies.populate(game)
	return true

func _make_room(parent: Node3D, rname: String, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = rname
	body.position = pos
	body.add_to_group("prison_sewer_rooms")
	body.set_meta("room_name", rname)
	body.set_meta("district", "prison_sewers")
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
	if rname.begins_with("Sewer") or rname == "Cistern" or rname == "DrainMouth" or rname == "SluiceGate":
		mat.albedo_color = Color(0.25, 0.38, 0.4)
	else:
		mat.albedo_color = Color(0.4, 0.37, 0.34)
	mi.material_override = mat
	body.add_child(mi)
	var lbl := Label3D.new()
	lbl.text = rname
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0.0, 1.8, 0.0)
	body.add_child(lbl)

func _build_gate(root: Node3D, game: Node) -> void:
	var holder := Node3D.new()
	holder.name = "SignedGate"
	holder.position = ROOM_LAYOUT["SluiceGate"]
	root.add_child(holder)
	var gate := StaticBody3D.new()
	gate.name = "LockedGate"
	gate.add_to_group("locked_gates")
	gate.set_meta("locked", not gate_open)
	gate.set_meta("key_item", KEY_ITEM)
	holder.add_child(gate)
	var col := CollisionShape3D.new()
	col.name = "GateShape"
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 3.0, 6.0)
	col.shape = shape
	gate.add_child(col)
	var mi := MeshInstance3D.new()
	mi.name = "GateMesh"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.0, 3.0, 6.0)
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.35, 0.15)
	mi.material_override = mat
	gate.add_child(mi)
	if gate_open:
		_apply_gate_open(gate)
	var trigger := Area3D.new()
	trigger.name = "GateTrigger"
	trigger.position = Vector3(0.0, 1.0, 4.5)
	trigger.add_to_group("prison_sewer_triggers")
	holder.add_child(trigger)
	var tcol := CollisionShape3D.new()
	var tshape := BoxShape3D.new()
	tshape.size = Vector3(3.0, 3.0, 3.0)
	tcol.shape = tshape
	trigger.add_child(tcol)
	trigger.body_entered.connect(_on_gate_trigger.bind(game))

func _on_gate_trigger(body: Node, game: Node) -> void:
	if body != null and body.is_in_group("player") and has_gate_key():
		open_gate(game)

func has_gate_key() -> bool:
	return int(GameManager.inventory.get(KEY_ITEM, 0)) > 0

func gate_is_locked(game: Node = null) -> bool:
	if gate_open:
		return false
	var gate = gate_node(game)
	if gate != null:
		return bool(gate.get_meta("locked", true))
	return true

func open_gate(game: Node = null) -> bool:
	if gate_open:
		return true
	if not has_gate_key():
		return false
	gate_open = true
	var gate = gate_node(game)
	if gate != null:
		_apply_gate_open(gate)
	save_gate()
	return true

func _apply_gate_open(gate: Node) -> void:
	gate.set_meta("locked", false)
	var col = gate.get_node_or_null("GateShape")
	if col != null and col is CollisionShape3D:
		(col as CollisionShape3D).disabled = true
	var mesh = gate.get_node_or_null("GateMesh")
	if mesh != null and mesh is MeshInstance3D:
		(mesh as MeshInstance3D).visible = false

func save_gate() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"save_version": 1, "gate_open": gate_open}))
	f.close()
	return true

func _load_gate() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return
	gate_open = bool(json.data.get("gate_open", false))

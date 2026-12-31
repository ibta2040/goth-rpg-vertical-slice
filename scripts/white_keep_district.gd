extends Node
## Piece 43 White Keep district: 9 code-built rooms, travel from Noble Quarter
## and the Prison gate, a keep_pass locked door, and court music/weather hooks.

const DISTRICT_ROOT: String = "WhiteKeep"
const DISTRICT_ORIGIN: Vector3 = Vector3(200.0, 0.0, 20.0)
const KEY_ITEM: String = "keep_pass"
const MUSIC_HOOK: String = "white_keep_court"
const WEATHER_SET: Array = ["clear", "fog", "rain", "storm"]
const DEFAULT_WEATHER: String = "fog"
const ROOMS: Array = [
	"GreatGate", "LongHall", "CouncilChamber", "Kitchens", "Courtyard",
	"RoyalLibrary", "Solar", "ServantStair", "ThroneRoom",
]
const ROOM_LAYOUT: Dictionary = {
	"GreatGate": Vector3(0.0, 1.0, 0.0),
	"LongHall": Vector3(14.0, 1.0, 0.0),
	"CouncilChamber": Vector3(28.0, 1.0, 0.0),
	"Kitchens": Vector3(0.0, 1.0, 14.0),
	"Courtyard": Vector3(14.0, 1.0, 14.0),
	"RoyalLibrary": Vector3(28.0, 1.0, 14.0),
	"Solar": Vector3(0.0, 1.0, 28.0),
	"ServantStair": Vector3(14.0, 1.0, 28.0),
	"ThroneRoom": Vector3(28.0, 1.0, 28.0),
}
const ENTRANCES: Array = ["NobleBridge", "PrisonGate"]
const SAVE_PATH: String = "user://white_keep_door.json"
const DOOR_PATH: String = "WhiteKeep/GreatGate/LockedKeepDoor"

var last_travel: String = ""
var door_open: bool = false
var built_games: Dictionary = {}
var weather_applied: String = ""

func _ready() -> void:
	_load_door()
	call_deferred("_scan")

func _scan() -> void:
	for g in get_tree().get_nodes_in_group("game"):
		attach(g)

func attach(game: Node) -> void:
	if game == null or built_games.has(game.get_instance_id()):
		return
	built_games[game.get_instance_id()] = true
	build(game)

func tick(_delta: float) -> void:
	pass

func room_count() -> int:
	return ROOMS.size()

func rooms() -> Array:
	return ROOMS.duplicate()

func has_room(room_name: String) -> bool:
	return ROOMS.has(room_name)

func entrance_count() -> int:
	return ENTRANCES.size()

func has_entrance(entrance_name: String) -> bool:
	return ENTRANCES.has(entrance_name)

func music_hook() -> String:
	return MUSIC_HOOK

func music_for(district: String) -> String:
	if district == "white_keep":
		return MUSIC_HOOK
	return ""

func weather_set() -> Array:
	return WEATHER_SET.duplicate()

func default_weather() -> String:
	return DEFAULT_WEATHER

func apply_weather() -> String:
	if Weather != null:
		Weather.set_weather(DEFAULT_WEATHER)
	weather_applied = DEFAULT_WEATHER
	return weather_applied

func connects_to_noble_quarter() -> bool:
	return true

func connects_to_prison_gate() -> bool:
	return true

func travel_from_noble_quarter() -> bool:
	last_travel = "noble_quarter"
	apply_weather()
	return true

func travel_from_prison_gate() -> bool:
	last_travel = "prison_sewers"
	apply_weather()
	return true

func travel_back() -> bool:
	last_travel = "noble_quarter"
	apply_weather()
	return true

func build(game: Node) -> bool:
	if game == null or game.has_node(DISTRICT_ROOT):
		return false
	var root := Node3D.new()
	root.name = DISTRICT_ROOT
	root.position = DISTRICT_ORIGIN
	root.add_to_group("white_keep")
	root.set_meta("music_hook", MUSIC_HOOK)
	root.set_meta("weather_set", WEATHER_SET.duplicate())
	game.add_child(root)
	for i in ROOMS.size():
		var rname: String = str(ROOMS[i])
		var pos: Vector3 = ROOM_LAYOUT.get(rname, Vector3(i * 14.0, 1.0, 0.0))
		_make_room(root, rname, pos)
	for ename in ENTRANCES:
		var area := Area3D.new()
		area.name = ename
		area.position = Vector3(0.0, 1.0, 4.0) if ename == "NobleBridge" else Vector3(20.0, 1.0, -4.0)
		area.add_to_group("white_keep_entrances")
		area.set_meta("entrance", ename)
		root.add_child(area)
	_build_door(root, game)
	return true

func _make_room(parent: Node3D, rname: String, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = rname
	body.position = pos
	body.add_to_group("white_keep_rooms")
	body.set_meta("room_name", rname)
	body.set_meta("district", "white_keep")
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
	if rname == "ThroneRoom" or rname == "CouncilChamber" or rname == "LongHall":
		mat.albedo_color = Color(0.62, 0.56, 0.42)
	elif rname == "Courtyard" or rname == "GreatGate":
		mat.albedo_color = Color(0.55, 0.55, 0.58)
	else:
		mat.albedo_color = Color(0.48, 0.45, 0.4)
	mi.material_override = mat
	body.add_child(mi)
	if rname == "CouncilChamber":
		var desk := Node3D.new()
		desk.name = "DecreeDesk"
		desk.position = Vector3(0.0, 0.0, -2.0)
		desk.add_to_group("white_keep_decree_desks")
		desk.set_meta("district", "white_keep")
		desk.set_meta("room", "CouncilChamber")
		body.add_child(desk)
	if rname == "ThroneRoom":
		var arena := Node3D.new()
		arena.name = "ThroneArena"
		arena.position = Vector3(0.0, 0.0, -2.0)
		arena.add_to_group("boss_arenas")
		arena.set_meta("boss", "Lord Protector")
		arena.set_meta("district", "white_keep")
		body.add_child(arena)

func _build_door(root: Node3D, game: Node) -> void:
	var gate_room: Node = root.get_node_or_null("GreatGate")
	if gate_room == null:
		return
	var door := StaticBody3D.new()
	door.name = "LockedKeepDoor"
	door.position = Vector3(6.0, 0.0, 0.0)
	door.add_to_group("locked_gates")
	door.set_meta("locked", not door_open)
	door.set_meta("key_item", KEY_ITEM)
	door.set_meta("district", "white_keep")
	gate_room.add_child(door)
	var col := CollisionShape3D.new()
	col.name = "DoorShape"
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 3.0, 6.0)
	col.shape = shape
	door.add_child(col)
	var mi := MeshInstance3D.new()
	mi.name = "DoorMesh"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.0, 3.0, 6.0)
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.7, 0.58, 0.25)
	mi.material_override = mat
	door.add_child(mi)
	if door_open:
		_apply_door_open(door)
	var trigger := Area3D.new()
	trigger.name = "DoorTrigger"
	trigger.position = Vector3(6.0, 1.0, 4.5)
	trigger.add_to_group("white_keep_triggers")
	gate_room.add_child(trigger)
	var tcol := CollisionShape3D.new()
	var tshape := BoxShape3D.new()
	tshape.size = Vector3(3.0, 3.0, 3.0)
	tcol.shape = tshape
	trigger.add_child(tcol)
	trigger.body_entered.connect(_on_door_trigger.bind(game))

func _on_door_trigger(body: Node, game: Node) -> void:
	if body != null and body.is_in_group("player") and has_keep_pass():
		open_door(game)

func door_node(game: Node) -> Node:
	if game == null:
		return null
	return game.get_node_or_null(DOOR_PATH)

func has_keep_pass() -> bool:
	return int(GameManager.inventory.get(KEY_ITEM, 0)) > 0

func grant_keep_pass() -> bool:
	GameManager.inventory[KEY_ITEM] = int(GameManager.inventory.get(KEY_ITEM, 0)) + 1
	return true

func door_is_locked(game: Node = null) -> bool:
	if door_open:
		return false
	var door = door_node(game)
	if door != null:
		return bool(door.get_meta("locked", true))
	return true

func open_door(game: Node = null) -> bool:
	if door_open:
		return true
	if not has_keep_pass():
		return false
	door_open = true
	var door = door_node(game)
	if door != null:
		_apply_door_open(door)
	save_door()
	return true

func _apply_door_open(door: Node) -> void:
	door.set_meta("locked", false)
	var col = door.get_node_or_null("DoorShape")
	if col != null and col is CollisionShape3D:
		(col as CollisionShape3D).disabled = true
	var mesh = door.get_node_or_null("DoorMesh")
	if mesh != null and mesh is MeshInstance3D:
		(mesh as MeshInstance3D).visible = false

func save_door() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"save_version": 1, "door_open": door_open}))
	f.close()
	return true

func _load_door() -> void:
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
	door_open = bool(json.data.get("door_open", false))

func reset_door() -> void:
	door_open = false

extends Node
## Piece 44 Grey Fens district: 12 code-built swamp rooms, ferry and leech
## path entrances, a fen_token gate, a two-way travel door and green water.

const FenRooms = preload("res://scripts/grey_fens_rooms.gd")
const DISTRICT_ROOT: String = "GreyFens"
const DISTRICT_ORIGIN: Vector3 = Vector3(260.0, 0.0, 20.0)
const KEY_ITEM: String = "fen_token"
const MUSIC_HOOK: String = "grey_fens_mire"
const WEATHER_SET: Array = ["clear", "fog", "mire_mist"]
const DEFAULT_WEATHER: String = "mire_mist"
const ROOMS: Array = [
	"fens_path", "reed_maze", "sunken_shrine", "mud_hut_village",
	"leech_pool", "stilt_walk", "drowned_chapel", "witch_hollow",
	"bog_heart", "ferry_landing", "old_sluice", "mire_throne",
]
const ROOM_LAYOUT: Dictionary = {
	"fens_path": Vector3(0.0, 1.0, 0.0),
	"reed_maze": Vector3(14.0, 1.0, 0.0),
	"sunken_shrine": Vector3(28.0, 1.0, 0.0),
	"mud_hut_village": Vector3(42.0, 1.0, 0.0),
	"leech_pool": Vector3(0.0, 1.0, 14.0),
	"stilt_walk": Vector3(14.0, 1.0, 14.0),
	"drowned_chapel": Vector3(28.0, 1.0, 14.0),
	"witch_hollow": Vector3(42.0, 1.0, 14.0),
	"bog_heart": Vector3(0.0, 1.0, 28.0),
	"ferry_landing": Vector3(14.0, 1.0, 28.0),
	"old_sluice": Vector3(28.0, 1.0, 28.0),
	"mire_throne": Vector3(42.0, 1.0, 28.0),
}
const ENTRANCES: Array = ["GlassHarbourFerry", "RivercampLeechPath"]
const SAVE_PATH: String = "user://grey_fens_door.json"
const DOOR_PATH: String = "GreyFens/fens_path/LockedFenGate"
const DOOR_LANDING_PATH: String = "GreyFens/ferry_landing/FenTravelDoor"
const WATER_COLOR: Color = Color(0.12, 0.42, 0.25, 0.6)

var last_travel: String = ""
var gate_open: bool = false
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
	if district == "grey_fens":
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

func water_tint() -> Color:
	return WATER_COLOR

func water_tint_for(room_name: String) -> Color:
	return WATER_COLOR if ROOMS.has(room_name) else Color(1, 1, 1, 0)

func connects_to_glass_harbour() -> bool:
	return true

func connects_to_rivercamp() -> bool:
	return true

func travel_from_glass_harbour() -> bool:
	last_travel = "glass_harbour"
	apply_weather()
	return true

func travel_from_rivercamp() -> bool:
	last_travel = "rivercamp"
	apply_weather()
	return true

func connects_to_ironhold() -> bool:
	return true

func travel_from_ironhold() -> bool:
	last_travel = "ironhold"
	apply_weather()
	return true

func travel_back(destination: String = "glass_harbour") -> bool:
	if destination == "rivercamp":
		last_travel = "rivercamp"
	else:
		last_travel = "glass_harbour"
	apply_weather()
	return true

func travel_door_to(destination: String) -> bool:
	if destination != "glass_harbour" and destination != "rivercamp":
		return false
	return travel_back(destination)

func travel_door_destinations() -> Array:
	return ["glass_harbour", "rivercamp"]

func build(game: Node) -> bool:
	if game == null or game.has_node(DISTRICT_ROOT):
		return false
	var root := Node3D.new()
	root.name = DISTRICT_ROOT
	root.position = DISTRICT_ORIGIN
	root.add_to_group("grey_fens")
	root.set_meta("music_hook", MUSIC_HOOK)
	root.set_meta("weather_set", WEATHER_SET.duplicate())
	root.set_meta("water_tint", WATER_COLOR)
	game.add_child(root)
	for i in ROOMS.size():
		var rname: String = str(ROOMS[i])
		var pos: Vector3 = ROOM_LAYOUT.get(rname, Vector3(i * 14.0, 1.0, 0.0))
		FenRooms.build_room(root, rname, pos, WATER_COLOR)
	for ename in ENTRANCES:
		var area := Area3D.new()
		area.name = ename
		area.position = Vector3(28.0, 1.0, 28.0) if ename == "GlassHarbourFerry" else Vector3(0.0, 1.0, 14.0)
		area.add_to_group("grey_fens_entrances")
		area.set_meta("entrance", ename)
		root.add_child(area)
	_build_gate(root, game)
	_build_travel_door(root)
	return true

func _build_gate(root: Node3D, game: Node) -> void:
	var room: Node = root.get_node_or_null("fens_path")
	if room == null:
		return
	var gate: StaticBody3D = FenRooms.build_gate_geometry(room, gate_open)
	if gate_open:
		_apply_gate_open(gate)
	var trigger := Area3D.new()
	trigger.name = "FenGateTrigger"
	trigger.position = Vector3(6.0, 1.0, 4.5)
	trigger.add_to_group("grey_fens_triggers")
	room.add_child(trigger)
	var tcol := CollisionShape3D.new()
	var tshape := BoxShape3D.new()
	tshape.size = Vector3(3.0, 3.0, 3.0)
	tcol.shape = tshape
	trigger.add_child(tcol)
	trigger.body_entered.connect(_on_gate_trigger.bind(game))

func _on_gate_trigger(body: Node, game: Node) -> void:
	if body != null and body.is_in_group("player") and has_fen_token():
		open_fen_gate(game)

func _build_travel_door(root: Node3D) -> void:
	var room: Node = root.get_node_or_null("ferry_landing")
	if room == null:
		return
	var door := Node3D.new()
	door.name = "FenTravelDoor"
	door.position = Vector3(-5.0, 0.0, 0.0)
	door.add_to_group("fen_travel_doors")
	door.set_meta("destinations", ["glass_harbour", "rivercamp"])
	door.set_meta("district", "grey_fens")
	room.add_child(door)

func door_node(game: Node) -> Node:
	if game == null:
		return null
	return game.get_node_or_null(DOOR_PATH)

func travel_door_node(game: Node) -> Node:
	if game == null:
		return null
	return game.get_node_or_null(DOOR_LANDING_PATH)

func has_fen_token() -> bool:
	return int(GameManager.inventory.get(KEY_ITEM, 0)) > 0

func grant_fen_token() -> bool:
	GameManager.inventory[KEY_ITEM] = int(GameManager.inventory.get(KEY_ITEM, 0)) + 1
	return true

func door_is_locked(game: Node = null) -> bool:
	if gate_open:
		return false
	var door = door_node(game)
	if door != null:
		return bool(door.get_meta("locked", true))
	return true

func open_fen_gate(game: Node = null) -> bool:
	if gate_open:
		return true
	if not has_fen_token():
		return false
	gate_open = true
	var door = door_node(game)
	if door != null:
		_apply_gate_open(door)
	save_door()
	return true

func _apply_gate_open(door: Node) -> void:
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
	f.store_string(JSON.stringify({"save_version": 1, "gate_open": gate_open}))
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
	var d: Dictionary = json.data
	gate_open = bool(d.get("gate_open", d.get("door_open", false)))

func reset_door() -> void:
	gate_open = false

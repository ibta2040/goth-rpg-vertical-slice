extends Node
## Piece 45 Ironhold district: 12 code-built forge rooms, entrances from
## Grey Fens and Old Mine, a two-way return door and its own state file.

const IH = preload("res://scripts/ironhold_rooms.gd")
const DISTRICT_ROOT: String = "Ironhold"
const DISTRICT_ORIGIN: Vector3 = Vector3(320.0, 0.0, 20.0)
const DISTRICT_NAME: String = "Ironhold"
const MAP_NAME: String = "Ironhold"
const MUSIC_HOOK: String = "ironhold_forge"
const ROOMS: Array = [
	"entry_hall", "forge_row", "slag_pits", "guild_hall",
	"cells", "great_forge", "upper_flat", "lower_flat",
	"ore_store", "coal_yard", "smelter", "apprentice_wing",
]
const ROOM_LAYOUT: Dictionary = {
	"entry_hall": Vector3(0.0, 1.0, 0.0),
	"forge_row": Vector3(14.0, 1.0, 0.0),
	"slag_pits": Vector3(28.0, 1.0, 0.0),
	"guild_hall": Vector3(42.0, 1.0, 0.0),
	"cells": Vector3(0.0, 1.0, 14.0),
	"great_forge": Vector3(14.0, 1.0, 14.0),
	"upper_flat": Vector3(28.0, 1.0, 14.0),
	"lower_flat": Vector3(42.0, 1.0, 14.0),
	"ore_store": Vector3(0.0, 1.0, 28.0),
	"coal_yard": Vector3(14.0, 1.0, 28.0),
	"smelter": Vector3(28.0, 1.0, 28.0),
	"apprentice_wing": Vector3(42.0, 1.0, 28.0),
}
const ENTRANCES: Array = ["GreyFensFerryGate", "OldMineCraneGate"]
const SAVE_PATH: String = "user://ironhold_state.json"
const DOOR_PATH: String = "Ironhold/entry_hall/IronholdTravelDoor"
const DESTINATIONS: Array = ["grey_fens", "old_mine"]

var last_travel: String = ""
var current_room: String = "entry_hall"
var visited: Array = []
var built_games: Dictionary = {}

func _ready() -> void:
	load_state()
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

func district_name() -> String:
	return DISTRICT_NAME

func map_name() -> String:
	return MAP_NAME

func music_hook() -> String:
	return MUSIC_HOOK

func music_for(district: String) -> String:
	if district == "ironhold":
		return MUSIC_HOOK
	return ""

func connects_to_grey_fens() -> bool:
	return true

func connects_to_old_mine() -> bool:
	return true

func travel_from_grey_fens() -> bool:
	last_travel = "grey_fens"
	return _arrive("entry_hall")

func travel_from_old_mine() -> bool:
	last_travel = "old_mine"
	return _arrive("entry_hall")

func travel_back(destination: String = "grey_fens") -> bool:
	if not DESTINATIONS.has(destination):
		return false
	last_travel = destination
	current_room = "entry_hall"
	save_state()
	return true

func travel_door_to(destination: String) -> bool:
	if not DESTINATIONS.has(destination):
		return false
	return travel_back(destination)

func travel_door_destinations() -> Array:
	return DESTINATIONS.duplicate()

func _arrive(room_name: String) -> bool:
	if not ROOMS.has(room_name):
		return false
	current_room = room_name
	mark_visited(room_name)
	save_state()
	return true

func mark_visited(room_name: String) -> bool:
	if not ROOMS.has(room_name):
		return false
	if not visited.has(room_name):
		visited.append(room_name)
	return true

func visited_rooms() -> Array:
	return visited.duplicate()

func visit(room_name: String) -> bool:
	if not mark_visited(room_name):
		return false
	current_room = room_name
	save_state()
	return true

func build(game: Node) -> bool:
	if game == null or game.has_node(DISTRICT_ROOT):
		return false
	var root := Node3D.new()
	root.name = DISTRICT_ROOT
	root.position = DISTRICT_ORIGIN
	root.add_to_group("ironhold")
	root.set_meta("district", "ironhold")
	root.set_meta("map_name", MAP_NAME)
	root.set_meta("music_hook", MUSIC_HOOK)
	game.add_child(root)
	for i in ROOMS.size():
		var rname: String = str(ROOMS[i])
		var pos: Vector3 = ROOM_LAYOUT.get(rname, Vector3(i * 14.0, 1.0, 0.0))
		IH.build_room(root, rname, pos)
	for ename in ENTRANCES:
		var area := Area3D.new()
		area.name = ename
		area.position = Vector3(0.0, 1.0, 0.0) if ename == "GreyFensFerryGate" else Vector3(0.0, 1.0, 28.0)
		area.add_to_group("ironhold_entrances")
		area.set_meta("entrance", ename)
		root.add_child(area)
	_build_travel_door(root)
	return true

func _build_travel_door(root: Node3D) -> void:
	var room: Node = root.get_node_or_null("entry_hall")
	if room == null:
		return
	var door := Node3D.new()
	door.name = "IronholdTravelDoor"
	door.position = Vector3(-5.0, 0.0, 0.0)
	door.add_to_group("ironhold_travel_doors")
	door.set_meta("destinations", DESTINATIONS.duplicate())
	door.set_meta("district", "ironhold")
	room.add_child(door)

func door_node(game: Node) -> Node:
	if game == null:
		return null
	return game.get_node_or_null(DOOR_PATH)

func travel_door_node(game: Node) -> Node:
	return door_node(game)

func save_state() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({
		"save_version": 1,
		"last_travel": last_travel,
		"current_room": current_room,
		"visited": visited,
	}))
	f.close()
	return true

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = json.data
	last_travel = str(d.get("last_travel", ""))
	var cr: String = str(d.get("current_room", "entry_hall"))
	current_room = cr if ROOMS.has(cr) else "entry_hall"
	visited.clear()
	var raw = d.get("visited", [])
	if typeof(raw) == TYPE_ARRAY:
		for x in raw:
			if ROOMS.has(str(x)) and not visited.has(str(x)):
				visited.append(str(x))
	return true

func reset_state() -> void:
	last_travel = ""
	current_room = "entry_hall"
	visited.clear()
	save_state()

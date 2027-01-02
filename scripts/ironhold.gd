extends Node
## Piece 45 Ironhold coordinator autoload. Loads forge modules when present
## and hooks them to each live game scene.

const MODULE_PATHS: Dictionary = {
	"district": "res://scripts/ironhold_district.gd",
	"melt": "res://scripts/melt_pit.gd",
	"guild": "res://scripts/ironhold_guild.gd",
	"quests": "res://scripts/ironhold_quests.gd",
	"enemies": "res://scripts/ironhold_enemies.gd",
	"boss": "res://scripts/ironmaster_vek.gd",
	"crafting": "res://scripts/iron_crafting.gd",
	"loot": "res://scripts/iron_loot.gd",
	"apprentice": "res://scripts/forge_apprentice.gd",
	"save": "res://scripts/ironhold_save.gd",
}
const ATTACH_ORDER: Array = ["district", "melt", "guild", "quests", "enemies", "boss", "crafting", "loot", "apprentice", "save"]

var modules: Dictionary = {}
var attached: Dictionary = {}
var current_game: Node = null

func _ready() -> void:
	for key in MODULE_PATHS:
		var path: String = str(MODULE_PATHS[key])
		if not ResourceLoader.exists(path):
			continue
		var script = load(path)
		if script == null:
			continue
		var node = script.new()
		node.name = str(key).capitalize()
		add_child(node)
		modules[key] = node
	get_tree().node_added.connect(_on_node_added)
	call_deferred("_scan")

func mod(key: String) -> Node:
	return modules.get(key)

func has_module(key: String) -> bool:
	return modules.has(key)

func module_count() -> int:
	return modules.size()

func _scan() -> void:
	for g in get_tree().get_nodes_in_group("game"):
		attach(g)

func _on_node_added(node: Node) -> void:
	if node is Node3D:
		call_deferred("_try_attach", node)

func _try_attach(node: Node) -> void:
	if is_instance_valid(node) and node.is_inside_tree() and node.is_in_group("game"):
		attach(node)

func attach(game: Node) -> void:
	if not is_instance_valid(game) or attached.has(game.get_instance_id()):
		return
	attached[game.get_instance_id()] = true
	current_game = game
	for key in ATTACH_ORDER:
		var m: Node = modules.get(key)
		if m != null and m.has_method("attach"):
			m.call("attach", game)

func _process(delta: float) -> void:
	for key in modules.keys():
		var m: Node = modules[key]
		if m.has_method("tick"):
			m.call("tick", delta)

func call_module(key: String, method: String, args: Array = []) -> Variant:
	var m: Node = modules.get(key)
	if m == null or not m.has_method(method):
		return null
	return m.callv(method, args)

func district() -> Node:
	return mod("district")

func room_count() -> int:
	return int(call_module("district", "room_count"))

func has_room(room_name: String) -> bool:
	return bool(call_module("district", "has_room", [room_name]))

func room_names() -> Array:
	var r = call_module("district", "rooms")
	return r if typeof(r) == TYPE_ARRAY else []

func entrance_count() -> int:
	return int(call_module("district", "entrance_count"))

func district_name() -> String:
	return str(call_module("district", "district_name"))

func map_name() -> String:
	return str(call_module("district", "map_name"))

func music_hook() -> String:
	return str(call_module("district", "music_hook"))

func connects_to_grey_fens() -> bool:
	return bool(call_module("district", "connects_to_grey_fens"))

func connects_to_old_mine() -> bool:
	return bool(call_module("district", "connects_to_old_mine"))

func travel_from_grey_fens() -> bool:
	return bool(call_module("district", "travel_from_grey_fens"))

func travel_from_old_mine() -> bool:
	return bool(call_module("district", "travel_from_old_mine"))

func travel_door_to(destination: String) -> bool:
	return bool(call_module("district", "travel_door_to", [destination]))

func travel_back(destination: String = "grey_fens") -> bool:
	return bool(call_module("district", "travel_back", [destination]))

func last_travel() -> String:
	return str(call_module("district", "last_travel"))

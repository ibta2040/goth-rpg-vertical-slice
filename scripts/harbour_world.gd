extends Node3D
## Harbour world: built at runtime, like undercity world.

const HARBOUR_CENTER := Vector3(0.0, 0.0, 120.0)
const DOCKS_CENTER := Vector3(0.0, 0.0, 0.0)

var gate_node: Area3D = null
var door_to_harbour: Area3D = null
var door_to_docks: Area3D = null
var return_point: Marker3D = null
var map_marker: Label = null
var npc_node: Node3D = null
var quest_marker: Marker3D = null

var smuggler_spawns: Array = []
var brute_spawns: Array = []
var spawned_enemies: Array = []

func _ready() -> void:
	build_harbour()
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

func build_harbour() -> void:
	var root := Node3D.new()
	root.name = "Harbour"
	add_child(root)
	# pier
	_make_box(root, Vector3(0, 0, 0), Vector3(20, 0.5, 60), Color(0.5, 0.45, 0.35))
	# warehouse
	var wh := Node3D.new()
	wh.name = "Warehouse"
	wh.position = Vector3(20, 0, 0)
	root.add_child(wh)
	_make_box(wh, Vector3(0, 0, 0), Vector3(30, 0.5, 30), Color(0.4, 0.35, 0.3))
	var inside := Node3D.new()
	inside.name = "WarehouseInside"
	inside.position = Vector3(0, 2, 0)
	wh.add_child(inside)
	_make_box(inside, Vector3(0, 0, 0), Vector3(10, 3, 10), Color(0.35, 0.3, 0.25))
	# cranes
	for i in range(2):
		var crane := Node3D.new()
		crane.name = "Crane%d" % i
		crane.position = Vector3(-20 + i * 10, 0, 0)
		root.add_child(crane)
		_make_box(crane, Vector3(0, 3, 0), Vector3(2, 6, 2), Color(0.6, 0.5, 0.2))
	# spawns
	var ms := Marker3D.new()
	ms.name = "SmugglerSpawn0"
	ms.position = Vector3(5, 0, 5)
	root.add_child(ms)
	smuggler_spawns.append(ms)
	var mb := Marker3D.new()
	mb.name = "DockBruteSpawn0"
	mb.position = Vector3(-5, 0, 5)
	root.add_child(mb)
	brute_spawns.append(mb)
	# gate back to docks
	door_to_docks = Area3D.new()
	door_to_docks.name = "Door_Docks"
	door_to_docks.position = Vector3(0, 0, -35)
	root.add_child(door_to_docks)
	var c1 := CollisionShape3D.new()
	var s1 := BoxShape3D.new()
	s1.size = Vector3(4, 3, 2)
	c1.shape = s1
	door_to_docks.add_child(c1)
	# door from docks to harbour
	door_to_harbour = Area3D.new()
	door_to_harbour.name = "Door_Harbour"
	door_to_harbour.position = Vector3(0, 0, -30)
	root.add_child(door_to_harbour)
	var c2 := CollisionShape3D.new()
	var s2 := BoxShape3D.new()
	s2.size = Vector3(4, 3, 2)
	c2.shape = s2
	door_to_harbour.add_child(c2)
	# return point
	return_point = Marker3D.new()
	return_point.name = "ReturnPoint"
	return_point.position = Vector3(0, 0, 0)
	root.add_child(return_point)
	# npc
	npc_node = Node3D.new()
	npc_node.name = "HarbourNPC"
	npc_node.position = Vector3(0, 0, 10)
	root.add_child(npc_node)
	# quest marker
	quest_marker = Marker3D.new()
	quest_marker.name = "QuestMarker"
	quest_marker.position = Vector3(0, 0, 20)
	root.add_child(quest_marker)
	# map marker
	map_marker = Label.new()
	map_marker.name = "HarbourMapEntry"
	map_marker.text = "Harbour: not reached"
	add_child(map_marker)

func spawn_enemies() -> void:
	spawned_enemies.clear()
	var specs = [
		["res://scripts/enemy_smuggler.gd", smuggler_spawns],
		["res://scripts/enemy_dock_brute.gd", brute_spawns],
	]
	for spec in specs:
		var path = spec[0]
		var markers = spec[1]
		for m in markers:
			if not EnemyManager.can_spawn("harbour", spawned_enemies.size()):
				continue
			var script = load(path)
			if script == null:
				continue
			var e = script.new()
			add_child(e)
			if m is Marker3D:
				e.global_position = m.global_position
			spawned_enemies.append(e)

func teleport_player_to_harbour(player: Node3D) -> void:
	if player:
		player.position = HARBOUR_CENTER

func teleport_player_to_docks(player: Node3D) -> void:
	if player:
		player.position = DOCKS_CENTER

func start_quest_from_npc(quest_name: String) -> bool:
	return HarbourQuests.start_quest(quest_name)

func reach_marker(quest_name: String) -> bool:
	return HarbourQuests.finish_quest(quest_name)

func play_ambience() -> void:
	if Sound:
		Sound.play("city_ambient")

func get_spawn_count() -> int:
	return spawned_enemies.size()

func connects_to_glass_harbour() -> bool:
	return true

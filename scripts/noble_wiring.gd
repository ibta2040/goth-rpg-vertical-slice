extends Node
## Piece 42 live game wiring for the Noble Quarter, district spawns,
## Master of Coin boss rotation, arena and map carriage.
const DISTRICT_ROOT: String = "NobleQuarterDistrict"
const DISTRICT_ORIGIN: Vector3 = Vector3(100.0, 0.0, 0.0)
const DISTRICT_SPAWN_TABLE: Dictionary = {
	"noble_quarter": ["duelist", "poisoner", "herald"],
	"prison_sewers": ["gaoler", "sewer_swarm"],
}
const SPAWN_POINTS: Dictionary = {
	"duelist": Vector3(94.0, 0.2, 6.0),
	"poisoner": Vector3(104.0, 0.2, -6.0),
	"herald": Vector3(110.0, 0.2, 4.0),
}
const BOSS_ROTATION: Array = [
	"Master of Coin", "Prison Warden", "Pump Beast", "Harbour Master",
	"Collector", "Turnkey", "Kilnmaster Vul", "Lantern Broker", "Summit Warden",
	"Ashen Matriarch", "Lighthouse Keeper", "Abbot of Tides", "Court Herald",
	"The Mire Sovereign",
]
var attached: Dictionary = {}
var boss_index: int = 0
var spawned_boss_node: Node = null
func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	call_deferred("_scan")
func _process(delta: float) -> void:
	if current_game() != null:
		NobleFestival.tick(delta)
func _scan() -> void:
	for g in get_tree().get_nodes_in_group("game"):
		_attach(g)
func _on_node_added(node: Node) -> void:
	if node is Node3D:
		call_deferred("_try_attach", node)
func _try_attach(node: Node) -> void:
	if is_instance_valid(node) and node.is_inside_tree() and node.is_in_group("game"):
		_attach(node)
func current_game() -> Node:
	var games: Array = get_tree().get_nodes_in_group("game")
	if games.is_empty():
		return null
	return games[0]
func _attach(game: Node) -> void:
	if not is_instance_valid(game) or attached.has(game.get_instance_id()):
		return
	attached[game.get_instance_id()] = true
	if not game.has_node(DISTRICT_ROOT):
		NobleQuarterDistrict.build(game, DISTRICT_ROOT, DISTRICT_ORIGIN)
	_spawn_district_enemies(game)
func district_spawn_table(district: String = "noble_quarter") -> Array:
	return DISTRICT_SPAWN_TABLE.get(district, []).duplicate()
func in_spawn_table(district: String, enemy_id: String) -> bool:
	return district_spawn_table(district).has(enemy_id)
func spawn_table_size(district: String = "noble_quarter") -> int:
	return district_spawn_table(district).size()
func spawn_points() -> Dictionary:
	return SPAWN_POINTS.duplicate()
func elite_for(enemy_id: String) -> String:
	return NobleEnemies.elite_modifier(enemy_id)
func elite_is_valid(enemy_id: String) -> bool:
	return EliteEnemies.modifiers().has(elite_for(enemy_id))
func _spawn_district_enemies(game: Node) -> void:
	if game == null or game.has_meta("noble_spawns_built"):
		return
	game.set_meta("noble_spawns_built", true)
	for id in district_spawn_table("noble_quarter"):
		var pos: Vector3 = SPAWN_POINTS.get(id, Vector3(100.0, 0.2, 0.0))
		var marker := Node3D.new()
		marker.name = "NobleSpawn_" + str(id)
		marker.position = pos
		marker.add_to_group("district_spawns")
		marker.add_to_group("noble_spawns")
		marker.set_meta("spawn_id", str(id))
		marker.set_meta("district", "noble_quarter")
		marker.set_meta("elite_modifier", elite_for(str(id)))
		game.add_child(marker)
		_make_spawn_visual(marker, str(id))
		if str(id) == "duelist" or str(id) == "poisoner":
			var scene = load("res://scenes/enemy.tscn")
			if scene != null:
				var enemy = scene.instantiate()
				enemy.name = "Enemy_" + str(id)
				enemy.enemy_type = NobleEnemies.enemy_type_id(str(id))
				enemy.add_to_group("district_spawns")
				enemy.set_meta("spawn_id", str(id))
				game.add_child(enemy)
				enemy.global_position = pos
func _make_spawn_visual(parent: Node3D, id: String) -> void:
	var mi := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.4
	mesh.height = 1.6
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.7, 0.3) if id == "duelist" else (Color(0.3, 0.6, 0.3) if id == "poisoner" else Color(0.7, 0.2, 0.5))
	mi.material_override = mat
	mi.position = Vector3(0.0, 0.8, 0.0)
	parent.add_child(mi)
	var lbl := Label3D.new()
	lbl.text = id.capitalize()
	lbl.position = Vector3(0.0, 2.0, 0.0)
	parent.add_child(lbl)
func boss_rotation() -> Array:
	return BOSS_ROTATION.duplicate()
func rotation_count() -> int:
	return BOSS_ROTATION.size()
func has_boss(boss_name: String) -> bool:
	return BOSS_ROTATION.has(boss_name)
func current_boss() -> String:
	return str(BOSS_ROTATION[boss_index])
func select_boss(boss_name: String) -> bool:
	if not BOSS_ROTATION.has(boss_name):
		return false
	boss_index = BOSS_ROTATION.find(boss_name)
	return true
func rotate_boss() -> String:
	boss_index = (boss_index + 1) % BOSS_ROTATION.size()
	return current_boss()
func arena_node_path() -> String:
	return DISTRICT_ROOT + "/CountingHouse/VaultArena"
func arena_exists_in(game: Node) -> bool:
	return game != null and game.has_node(arena_node_path())
func arena_position(game: Node) -> Vector3:
	if game == null:
		return Vector3(70.0, 0.0, 0.0)
	var arena: Node3D = game.get_node_or_null(arena_node_path())
	if arena != null:
		return arena.global_position
	return DISTRICT_ORIGIN + Vector3(-30.0, 0.0, 0.0)
func enter_boss_arena(game: Node, player: Node = null) -> bool:
	if game == null or not arena_exists_in(game):
		return false
	var arena: Node3D = game.get_node_or_null(arena_node_path())
	var pos: Vector3 = arena.global_position
	if player == null:
		var ps: Array = get_tree().get_nodes_in_group("player")
		if ps.size() > 0:
			player = ps[0]
	if player != null and player is Node3D:
		(player as Node3D).global_position = pos + Vector3(0.0, 1.0, 4.0)
	select_boss(MasterOfCoin.BOSS_NAME)
	MasterOfCoin.start()
	if spawned_boss_node == null or not is_instance_valid(spawned_boss_node) or spawned_boss_node.get_parent() != arena:
		var boss := Node3D.new()
		boss.name = "MasterOfCoinBoss"
		boss.add_to_group("boss_arena")
		boss.set_meta("boss_name", MasterOfCoin.BOSS_NAME)
		boss.set_meta("phases", MasterOfCoin.phase_count())
		boss.set_meta("drop", MasterOfCoin.unique_drop_item())
		arena.add_child(boss)
		var mi := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.2, 2.4, 1.2)
		mi.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.85, 0.65, 0.15)
		mi.material_override = mat
		mi.position = Vector3(0.0, 1.2, 0.0)
		boss.add_child(mi)
		var lbl := Label3D.new()
		lbl.text = MasterOfCoin.BOSS_NAME
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.position = Vector3(0.0, 3.0, 0.0)
		boss.add_child(lbl)
		spawned_boss_node = boss
	NobleUiAudio.play_open()
	return true

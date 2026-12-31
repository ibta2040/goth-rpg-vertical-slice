extends Node
## Piece 42 Prison and Sewers enemies: Gaoler, Sewer Swarm and the
## Tunnel Warden mini boss with its cistern arena.

const ENEMIES: Dictionary = {
	"gaoler": {"health": 140.0, "damage": 24.0, "speed": 2.0, "type_id": 14, "swing_windup": 1.2, "heavy_chain": true},
	"sewer_swarm": {"health": 24.0, "damage": 6.0, "speed": 4.6, "type_id": 15, "split_once": true, "split_into": 2},
}
const ELITE_VARIANTS: Dictionary = {
	"gaoler": "armoured",
	"sewer_swarm": "swift",
}
const MINI_BOSS: String = "Tunnel Warden"
const BOSS_HEALTH: float = 260.0
const BOSS_PHASES: int = 2
const DROP_KEY: String = "sewer_gate_key"
const DROP_ITEM: String = "warden_token"
const ARENA_PATH: String = "PrisonSewers/Cistern/CisternArena"
const GAOLER_HEAVY_MULTIPLIER: float = 1.6

var boss_defeated: bool = false
var boss_node: Node = null
var populated: Dictionary = {}

func enemy_count() -> int:
	return ENEMIES.size()

func enemies() -> Array:
	return ENEMIES.keys()

func has_enemy(id: String) -> bool:
	return ENEMIES.has(id)

func stats(id: String) -> Dictionary:
	if not ENEMIES.has(id):
		return {}
	return ENEMIES[id].duplicate()

func enemy_type_id(id: String) -> int:
	if not ENEMIES.has(id):
		return -1
	return int(ENEMIES[id].get("type_id", -1))

func elite_count() -> int:
	return ELITE_VARIANTS.size()

func has_elite(id: String) -> bool:
	return ELITE_VARIANTS.has(id)

func elite_modifier(id: String) -> String:
	if not ELITE_VARIANTS.has(id):
		return ""
	return str(ELITE_VARIANTS[id])

func elite_is_valid(id: String) -> bool:
	return EliteEnemies.modifiers().has(elite_modifier(id))

func elite_sign(id: String) -> String:
	return EliteEnemies.visible_sign(elite_modifier(id))

## Gaoler: heavy chain swing, slow but strong.
func gaoler_is_slow(gaoler_speed: float, player_speed: float = 4.5) -> bool:
	return gaoler_speed < player_speed

func gaoler_swing_damage(base_damage: float, heavy: bool = true) -> float:
	if not heavy:
		return base_damage
	return base_damage * GAOLER_HEAVY_MULTIPLIER

## Sewer Swarm: many weak rats that split once.
func make_swarm() -> Dictionary:
	return {
		"count": 4,
		"rat_health": 6.0,
		"split_left": 1,
		"split_total": 0,
		"alive": true,
	}

func swarm_health(state: Dictionary) -> float:
	return float(state.get("rat_health", 6.0)) * float(state.get("count", 0))

func swarm_on_death(state: Dictionary) -> int:
	if not bool(state.get("alive", true)):
		return 0
	if int(state.get("split_left", 0)) <= 0:
		state["alive"] = false
		state["count"] = 0
		return 0
	state["split_left"] = int(state.get("split_left", 1)) - 1
	var new_count: int = max(1, int(state.get("count", 1)) / 2)
	state["count"] = new_count
	state["rat_health"] = max(1.0, float(state.get("rat_health", 6.0)) * 0.5)
	state["split_total"] = int(state.get("split_total", 0)) + new_count
	state["alive"] = true
	return new_count

## Tunnel Warden mini boss in the cistern arena.
func boss_name() -> String:
	return MINI_BOSS

func boss_health() -> float:
	return BOSS_HEALTH

func boss_phase_count() -> int:
	return BOSS_PHASES

func boss_phase_for(health: float) -> int:
	if health > BOSS_HEALTH * 0.5:
		return 1
	return 2

func arena_in_district() -> bool:
	return ARENA_PATH == "PrisonSewers/Cistern/CisternArena"

func arena_exists_in(game: Node) -> bool:
	return game != null and game.has_node(ARENA_PATH)

func boss_arena_path() -> String:
	return ARENA_PATH

func district_spawn_table() -> Array:
	return ["gaoler", "sewer_swarm"]

func populate(game: Node) -> void:
	if game == null or populated.has(game.get_instance_id()):
		return
	populated[game.get_instance_id()] = true
	var points: Dictionary = {
		"gaoler": Vector3(140.0, 0.2, -34.0),
		"sewer_swarm": Vector3(152.0, 0.2, -20.0),
	}
	for id in district_spawn_table():
		var marker := Node3D.new()
		marker.name = "PrisonSpawn_" + str(id)
		marker.position = points.get(id, Vector3(140.0, 0.2, -20.0))
		marker.add_to_group("prison_sewer_spawns")
		marker.add_to_group("district_spawns")
		marker.set_meta("spawn_id", str(id))
		marker.set_meta("district", "prison_sewers")
		marker.set_meta("elite_modifier", elite_modifier(str(id)))
		game.add_child(marker)
		var mi := MeshInstance3D.new()
		var mesh := CapsuleMesh.new()
		mesh.radius = 0.45
		mesh.height = 1.5
		mi.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.45, 0.3, 0.2) if str(id) == "gaoler" else Color(0.5, 0.5, 0.35)
		mi.material_override = mat
		mi.position = Vector3(0.0, 0.75, 0.0)
		marker.add_child(mi)
		var lbl := Label3D.new()
		lbl.text = "Gaoler" if str(id) == "gaoler" else "Sewer Swarm"
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.position = Vector3(0.0, 1.9, 0.0)
		marker.add_child(lbl)
	spawn_mini_boss(game)

func spawn_mini_boss(game: Node) -> bool:
	if game == null:
		return false
	if boss_node != null and is_instance_valid(boss_node) and boss_node.get_parent() != null:
		return true
	var arena: Node3D = game.get_node_or_null(ARENA_PATH)
	if arena == null:
		return false
	var boss := Node3D.new()
	boss.name = "TunnelWardenBoss"
	boss.add_to_group("bosses")
	boss.add_to_group("mini_bosses")
	boss.set_meta("boss_name", MINI_BOSS)
	boss.set_meta("health", BOSS_HEALTH)
	boss.set_meta("phases", BOSS_PHASES)
	boss.set_meta("drop_key", DROP_KEY)
	arena.add_child(boss)
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.3, 2.2, 1.3)
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 0.25, 0.2)
	mi.material_override = mat
	mi.position = Vector3(0.0, 1.1, 0.0)
	boss.add_child(mi)
	var lbl := Label3D.new()
	lbl.text = MINI_BOSS
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0.0, 2.8, 0.0)
	boss.add_child(lbl)
	boss_node = boss
	return true

func defeat_mini_boss() -> Dictionary:
	if boss_defeated:
		return {"boss": MINI_BOSS, "drop": DROP_KEY, "already": true}
	boss_defeated = true
	GameManager.inventory[DROP_KEY] = int(GameManager.inventory.get(DROP_KEY, 0)) + 1
	GameManager.inventory[DROP_ITEM] = int(GameManager.inventory.get(DROP_ITEM, 0)) + 1
	if boss_node != null and is_instance_valid(boss_node):
		boss_node.visible = false
	return {"boss": MINI_BOSS, "drop": DROP_KEY, "already": false}

func boss_is_defeated() -> bool:
	return boss_defeated

func reset() -> void:
	boss_defeated = false

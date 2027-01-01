extends Node
## Piece 44 The Mire Sovereign: three-phase bog boss with telegraphed attacks,
## a mire_throne arena node and the unique Sovereign's Reed drop.

const BOSS_NAME: String = "The Mire Sovereign"
const PHASES: Array = ["reed_veil", "tide_of_mire", "sovereign_wrath"]
const MAX_HEALTH: float = 390.0
const PHASE_THRESHOLDS: Array = [390.0, 260.0, 130.0]
const UNIQUE_DROP: String = "sovereigns_reed"
const ARENA_PATH: String = "GreyFens/mire_throne/MireThroneArena"
const SAVE_PATH: String = "user://mire_sovereign.json"
const TELEGRAPHS: Dictionary = {
	"reed_veil": {"name": "Reed Sweep", "windup": 1.2, "damage": 18.0},
	"tide_of_mire": {"name": "Mire Tide", "windup": 1.5, "damage": 26.0},
	"sovereign_wrath": {"name": "Sovereign's Reed", "windup": 1.8, "damage": 34.0},
}
const ENRAGE_MULTIPLIERS: Array = [1.0, 1.15, 1.35]

var health: float = MAX_HEALTH
var phase_index: int = 0
var defeated: bool = false
var dropped: bool = false
var telegraph_active: bool = false
var telegraph_timer: float = 0.0
var telegraphs_played: int = 0
var built_games: Dictionary = {}

func _ready() -> void:
	load_state()

func attach(game: Node) -> void:
	if game == null or built_games.has(game.get_instance_id()):
		return
	built_games[game.get_instance_id()] = true
	var arena = game.get_node_or_null(ARENA_PATH)
	if arena == null or arena.has_node("MireSovereignBoss"):
		return
	var boss := Node3D.new()
	boss.name = "MireSovereignBoss"
	boss.add_to_group("bosses")
	boss.add_to_group("boss_arenas")
	boss.set_meta("boss_name", BOSS_NAME)
	boss.set_meta("phase_count", PHASES.size())
	boss.set_meta("drop", UNIQUE_DROP)
	boss.set_meta("arena", ARENA_PATH)
	arena.add_child(boss)

func tick(delta: float) -> void:
	tick_telegraph(delta)

func reset() -> void:
	health = MAX_HEALTH
	phase_index = 0
	defeated = false
	dropped = false
	telegraph_active = false
	telegraph_timer = 0.0
	telegraphs_played = 0

func start() -> bool:
	reset()
	start_telegraph()
	return true

func boss_name() -> String:
	return BOSS_NAME

func phase_count() -> int:
	return PHASES.size()

func phases() -> Array:
	return PHASES.duplicate()

func current_phase() -> String:
	return str(PHASES[phase_index])

func telegraph_count() -> int:
	return TELEGRAPHS.size()

func phase_telegraph(phase: String) -> Dictionary:
	if not TELEGRAPHS.has(phase):
		return {}
	return (TELEGRAPHS[phase] as Dictionary).duplicate(true)

func active_telegraph() -> Dictionary:
	if not telegraph_active:
		return {}
	var info: Dictionary = phase_telegraph(current_phase())
	info["time_left"] = telegraph_timer
	info["phase"] = current_phase()
	return info

func has_telegraph(phase: String) -> bool:
	return TELEGRAPHS.has(phase)

func start_telegraph() -> bool:
	var info: Dictionary = phase_telegraph(current_phase())
	if info.is_empty() or defeated:
		return false
	telegraph_active = true
	telegraph_timer = float(info.get("windup", 1.0))
	telegraphs_played += 1
	return true

func tick_telegraph(delta: float) -> Dictionary:
	if not telegraph_active:
		return {}
	telegraph_timer = max(0.0, telegraph_timer - max(0.0, delta))
	if telegraph_timer > 0.0:
		return {}
	telegraph_active = false
	var info: Dictionary = phase_telegraph(current_phase())
	info["damage"] = outgoing_damage(float(info.get("damage", 0.0)))
	info["phase"] = current_phase()
	return info

func take_damage(amount: float) -> int:
	if defeated:
		return phase_index
	health = max(0.0, health - max(0.0, amount))
	var new_index: int = 0
	for i in range(PHASES.size()):
		if health <= float(PHASE_THRESHOLDS[i]):
			new_index = i
	if new_index > phase_index:
		phase_index = new_index
		_enter_phase(phase_index)
	if health <= 0.0:
		defeated = true
		telegraph_active = false
	return phase_index

func _enter_phase(index: int) -> void:
	telegraph_active = false
	telegraph_timer = 0.0
	start_telegraph()

func enrage_multiplier() -> float:
	return float(ENRAGE_MULTIPLIERS[phase_index])

func outgoing_damage(base_damage: float) -> float:
	return base_damage * enrage_multiplier()

func unique_drop_item() -> String:
	return UNIQUE_DROP

func arena_path() -> String:
	return ARENA_PATH

func arena_exists_in(game: Node) -> bool:
	return game != null and game.get_node_or_null(ARENA_PATH) != null

func boss_node(game: Node) -> Node:
	if game == null:
		return null
	return game.get_node_or_null(ARENA_PATH + "/MireSovereignBoss")

func enter_arena(game: Node, player: Node = null) -> bool:
	if game == null or not arena_exists_in(game):
		return false
	var arena: Node3D = game.get_node_or_null(ARENA_PATH)
	if player == null:
		var ps: Array = get_tree().get_nodes_in_group("player")
		if ps.size() > 0:
			player = ps[0]
	if player != null and player is Node3D:
		(player as Node3D).global_position = arena.global_position + Vector3(0.0, 1.0, 4.0)
	start()
	attach(game)
	return true

func on_defeat() -> Dictionary:
	if not defeated:
		return {}
	if not dropped:
		dropped = true
		GameManager.inventory[UNIQUE_DROP] = int(GameManager.inventory.get(UNIQUE_DROP, 0)) + 1
		save_state()
	return {"boss": BOSS_NAME, "drop": UNIQUE_DROP}

func save_state() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	var data: Dictionary = {
		"save_version": 1,
		"health": health,
		"phase_index": phase_index,
		"defeated": defeated,
		"dropped": dropped,
		"telegraphs_played": telegraphs_played,
	}
	f.store_string(JSON.stringify(data))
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
	health = clampf(float(d.get("health", MAX_HEALTH)), 0.0, MAX_HEALTH)
	phase_index = clampi(int(d.get("phase_index", 0)), 0, PHASES.size() - 1)
	defeated = bool(d.get("defeated", false))
	dropped = bool(d.get("dropped", false))
	telegraphs_played = max(0, int(d.get("telegraphs_played", 0)))
	telegraph_active = false
	telegraph_timer = 0.0
	return true

func reset_state() -> void:
	reset()
	save_state()

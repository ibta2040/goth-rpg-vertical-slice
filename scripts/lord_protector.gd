extends Node
## Piece 43 Lord Protector boss: 3 phases in the White Keep throne room arena.

const BOSS_NAME: String = "Lord Protector"
const PHASES: Array = ["shield_oath", "crown_blades", "last_stand"]
const MAX_HEALTH: float = 360.0
const PHASE_THRESHOLDS: Array = [360.0, 240.0, 120.0]
const UNIQUE_DROP: String = "protectors_crest"
const ARENA_PATH: String = "WhiteKeep/ThroneRoom/ThroneArena"
const SAVE_PATH: String = "user://lord_protector.json"

var health: float = MAX_HEALTH
var phase_index: int = 0
var defeated: bool = false
var dropped: bool = false
var guards: int = 0
var shield_active: bool = true
var blades_active: bool = false
var enrage_multiplier: float = 1.0
var built_games: Dictionary = {}

func _ready() -> void:
	load_state()

func attach(game: Node) -> void:
	if game == null or built_games.has(game.get_instance_id()):
		return
	built_games[game.get_instance_id()] = true
	var arena = game.get_node_or_null(ARENA_PATH)
	if arena == null:
		return
	if arena.has_node("LordProtectorBoss"):
		return
	var boss := Node3D.new()
	boss.name = "LordProtectorBoss"
	boss.add_to_group("bosses")
	boss.set_meta("boss_name", BOSS_NAME)
	boss.set_meta("phase_count", PHASES.size())
	boss.set_meta("arena", ARENA_PATH)
	arena.add_child(boss)

func reset() -> void:
	health = MAX_HEALTH
	phase_index = 0
	defeated = false
	dropped = false
	guards = 0
	shield_active = true
	blades_active = false
	enrage_multiplier = 1.0

func start() -> bool:
	reset()
	return true

func phase_count() -> int:
	return PHASES.size()

func phases() -> Array:
	return PHASES.duplicate()

func current_phase() -> String:
	return str(PHASES[phase_index])

func take_damage(amount: float) -> int:
	if defeated:
		return phase_index
	var dmg: float = max(0.0, amount)
	if shield_active and phase_index == 0:
		dmg = dmg * 0.75
	health = max(0.0, health - dmg)
	var new_index: int = 0
	for i in range(PHASES.size()):
		if health <= float(PHASE_THRESHOLDS[i]):
			new_index = i
	if new_index > phase_index:
		phase_index = new_index
		_enter_phase(phase_index)
	if health <= 0.0:
		defeated = true
	return phase_index

func _enter_phase(index: int) -> void:
	match index:
		1:
			shield_active = false
			blades_active = true
			guards = 2
		2:
			blades_active = true
			guards = 0
			enrage_multiplier = 1.5

func guard_count() -> int:
	return guards

func shield_is_active() -> bool:
	return shield_active

func blades_are_active() -> bool:
	return blades_active

func outgoing_damage(base_damage: float) -> float:
	return base_damage * enrage_multiplier

func unique_drop_item() -> String:
	return UNIQUE_DROP

func arena_path() -> String:
	return ARENA_PATH

func arena_exists_in(game: Node) -> bool:
	return game != null and game.get_node_or_null(ARENA_PATH) != null

func boss_node(game: Node) -> Node:
	if game == null:
		return null
	return game.get_node_or_null(ARENA_PATH + "/LordProtectorBoss")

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
	f.store_string(JSON.stringify({"save_version": 1, "health": health, "phase_index": phase_index, "defeated": defeated, "dropped": dropped}))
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
	shield_active = phase_index == 0 and not defeated
	blades_active = phase_index >= 1
	enrage_multiplier = 1.5 if phase_index >= 2 else 1.0
	guards = 2 if phase_index == 1 else 0
	return true

func reset_state() -> void:
	reset()
	save_state()

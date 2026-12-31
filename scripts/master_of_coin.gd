extends Node
## Master of Coin boss: four phases in the counting house arena.

const BOSS_NAME: String = "Master of Coin"
const PHASES: Array = ["coin_toss", "debt_collectors", "vault_lock", "last_ledger"]
const MAX_HEALTH: float = 300.0
const PHASE_THRESHOLDS: Array = [300.0, 225.0, 150.0, 75.0]
const UNIQUE_DROP: String = "masters_ledger"
const ARENA_BUILDING: String = "CountingHouse"
const ARENA_NAME: String = "VaultArena"
const SAVE_PATH: String = "user://master_of_coin.json"

var health: float = MAX_HEALTH
var phase_index: int = 0
var defeated: bool = false
var collectors: int = 0
var vault_locked: bool = false
var last_ledger_active: bool = false
var coin_toss_used: bool = false
var dropped: bool = false

func reset() -> void:
	health = MAX_HEALTH
	phase_index = 0
	defeated = false
	collectors = 0
	vault_locked = false
	last_ledger_active = false
	coin_toss_used = false
	dropped = false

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
	return phase_index

func _enter_phase(index: int) -> void:
	match index:
		1:
			collectors = 2
		2:
			collectors = 0
			vault_locked = true
		3:
			vault_locked = false
			last_ledger_active = true

func coin_toss() -> bool:
	if defeated or phase_index != 0:
		return false
	coin_toss_used = true
	return true

func debt_collector_count() -> int:
	return collectors

func vault_is_locked() -> bool:
	return vault_locked

func last_ledger_multiplier() -> float:
	if last_ledger_active:
		return 2.0
	return 1.0

func unique_drop_item() -> String:
	return UNIQUE_DROP

func arena_in_counting_house() -> bool:
	return ARENA_BUILDING == "CountingHouse" and ARENA_NAME == "VaultArena"

func arena_path() -> String:
	return "NobleQuarter/%s/%s" % [ARENA_BUILDING, ARENA_NAME]

func on_defeat() -> Dictionary:
	if not defeated:
		return {}
	if not dropped:
		dropped = true
		GameManager.inventory[UNIQUE_DROP] = int(GameManager.inventory.get(UNIQUE_DROP, 0)) + 1
	return {"boss": BOSS_NAME, "drop": UNIQUE_DROP}

func save_state() -> bool:
	var data: Dictionary = {
		"save_version": 1,
		"health": health,
		"phase_index": phase_index,
		"defeated": defeated,
		"dropped": dropped,
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	return true

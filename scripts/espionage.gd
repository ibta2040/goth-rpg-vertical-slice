extends Node
## Espionage sabotage contracts from a Lantern Row contact.

const SAVE_PATH := "user://espionage.json"
const SAVE_VERSION := 1
const CONTRACTS: Dictionary = {
	"sabotage_counting_house": {"name": "Sabotage the counting house", "faction": "counting_house", "reward_gold": 40, "standing": 5, "stealth": true},
	"sabotage_docks_union": {"name": "Sabotage the docks union", "faction": "docks_union", "reward_gold": 35, "standing": 5, "stealth": true},
	"sabotage_old_guard": {"name": "Sabotage the old guard", "faction": "old_guard", "reward_gold": 45, "standing": 5, "stealth": true},
}
const HEAT_ON_FAILURE: float = 25.0

var completed: Array = []
var failed: Array = []

func _ready() -> void:
	load_state()

func contract_count() -> int:
	return CONTRACTS.size()

func contracts() -> Array:
	return CONTRACTS.keys()

func has_contract(id: String) -> bool:
	return CONTRACTS.has(id)

func uses_stealth(id: String) -> bool:
	if not CONTRACTS.has(id):
		return false
	return bool(CONTRACTS[id].get("stealth", true))

func is_stealth_contract(id: String) -> bool:
	return uses_stealth(id)

func resolve_contract(id: String, stealth_success: bool) -> bool:
	if not CONTRACTS.has(id):
		return false
	if completed.has(id) or failed.has(id):
		return false
	if stealth_success:
		var c: Dictionary = CONTRACTS[id]
		GameManager.coin += int(c.get("reward_gold", 0))
		HouseWar.add_standing(str(c.get("faction", "")), int(c.get("standing", 0)))
		completed.append(id)
	else:
		EscapeHeat.add_heat(HEAT_ON_FAILURE)
		failed.append(id)
	save_state()
	return true

func is_completed(id: String) -> bool:
	return completed.has(id)

func is_failed(id: String) -> bool:
	return failed.has(id)

func completed_count() -> int:
	return completed.size()

func reward_gold(id: String) -> int:
	if not CONTRACTS.has(id):
		return 0
	return int(CONTRACTS[id].get("reward_gold", 0))

func standing_reward(id: String) -> int:
	if not CONTRACTS.has(id):
		return 0
	return int(CONTRACTS[id].get("standing", 0))

func faction_for(id: String) -> String:
	if not CONTRACTS.has(id):
		return ""
	return str(CONTRACTS[id].get("faction", ""))

func reset() -> void:
	completed.clear()
	failed.clear()
	save_state()

func save_state() -> void:
	var data: Dictionary = {"save_version": SAVE_VERSION, "completed": completed.duplicate(), "failed": failed.duplicate()}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return true
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	var raw_c = d.get("completed", [])
	completed.clear()
	if typeof(raw_c) == TYPE_ARRAY:
		for x in raw_c:
			completed.append(str(x))
	var raw_f = d.get("failed", [])
	failed.clear()
	if typeof(raw_f) == TYPE_ARRAY:
		for x in raw_f:
			failed.append(str(x))
	return true
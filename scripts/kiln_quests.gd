extends Node

const QUESTS := {
	"Main: Fire in the kiln": {"main": true, "steps": 4, "choice": false, "gold": 40, "item": "kiln_key"},
	"Main: Mould and metal": {"main": true, "steps": 4, "choice": false, "gold": 45, "item": "mould"},
	"Main: Coal run": {"main": true, "steps": 4, "choice": false, "gold": 35, "item": "coal"},
	"Main: Kilnmaster's choice": {"main": true, "steps": 4, "choice": true, "gold": 60, "item": "kilnmaster_vul_hammer"},
	"Side: Ash hound hunt": {"main": false, "steps": 2, "choice": false, "gold": 12, "item": "hound_tooth"},
	"Side: Coal delivery": {"main": false, "steps": 2, "choice": false, "gold": 8, "item": "coal"},
	"Side: Overseer's ledger": {"main": false, "steps": 2, "choice": false, "gold": 10, "item": "ledger"}
}

var _state := {}
var _choice := ""

func _ensure() -> void:
	if _state.is_empty():
		for q in QUESTS.keys():
			_state[q] = {"step": 0, "failed": false, "done": false}

func quest_count() -> int:
	_ensure()
	return QUESTS.size()

func main_count() -> int:
	_ensure()
	var c := 0
	for q in QUESTS.keys():
		if QUESTS[q]["main"]:
			c += 1
	return c

func side_count() -> int:
	_ensure()
	var c := 0
	for q in QUESTS.keys():
		if not QUESTS[q]["main"]:
			c += 1
	return c

func has_quest(name: String) -> bool:
	_ensure()
	return QUESTS.has(name)

func is_main(name: String) -> bool:
	_ensure()
	if not QUESTS.has(name):
		return false
	return QUESTS[name]["main"]

func is_side(name: String) -> bool:
	_ensure()
	if not QUESTS.has(name):
		return false
	return not QUESTS[name]["main"]

func fail_step_index(name: String) -> int:
	_ensure()
	if not QUESTS.has(name):
		return 0
	return QUESTS[name]["steps"]

func start_quest(name: String) -> bool:
	_ensure()
	if not QUESTS.has(name):
		return false
	_state[name]["step"] = 1
	return true

func current_step(name: String) -> int:
	_ensure()
	if not _state.has(name):
		return 0
	return _state[name]["step"]

func fail_quest(name: String, step: int) -> bool:
	_ensure()
	if not _state.has(name):
		return false
	_state[name]["failed"] = true
	_state[name]["step"] = step
	return true

func is_failed(name: String) -> bool:
	_ensure()
	if not _state.has(name):
		return false
	return _state[name]["failed"]

func end_state(name: String) -> String:
	_ensure()
	if not _state.has(name):
		return ""
	if _state[name]["failed"]:
		return "failed"
	if _state[name]["done"]:
		return "done"
	return "active"

func finish_quest(name: String) -> bool:
	_ensure()
	if not _state.has(name):
		return false
	_state[name]["done"] = true
	_state[name]["failed"] = false
	_state[name]["step"] = QUESTS[name]["steps"]
	return true

func reward_gold(name: String) -> int:
	_ensure()
	if not QUESTS.has(name):
		return 0
	return QUESTS[name]["gold"]

func reward_item(name: String) -> String:
	_ensure()
	if not QUESTS.has(name):
		return ""
	return QUESTS[name]["item"]

func journal_entry(name: String) -> String:
	_ensure()
	if not QUESTS.has(name):
		return ""
	return "Journal: " + name

func is_choice_quest(name: String) -> bool:
	_ensure()
	if not QUESTS.has(name):
		return false
	return QUESTS[name]["choice"]

func make_choice(value: String) -> bool:
	_ensure()
	if value != "spare" and value != "slay":
		return false
	_choice = value
	return true

func choice_outcome() -> String:
	return _choice

func two_outcomes() -> Array:
	return ["spare", "slay"]

func reset() -> void:
	_state = {}
	_choice = ""
	_ensure()
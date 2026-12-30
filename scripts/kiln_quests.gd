extends Node
## Kiln quests.

const QUESTS: Array = [
	{"name": "Main: Fire in the kiln", "type": "main", "steps": 3, "reward_gold": 20, "reward_item": "kiln_core", "journal": "Fire in the kiln", "choice": false, "fail_step": 1},
	{"name": "Main: Mould and metal", "type": "main", "steps": 3, "reward_gold": 25, "reward_item": "ash_charm", "journal": "Mould and metal", "choice": false, "fail_step": 2},
	{"name": "Main: Coal run", "type": "main", "steps": 2, "reward_gold": 15, "reward_item": "coal", "journal": "Coal run", "choice": false, "fail_step": 1},
	{"name": "Main: Kilnmaster's choice", "type": "main", "steps": 3, "reward_gold": 40, "reward_item": "kilnmaster_vul_hammer", "journal": "Kilnmaster's choice", "choice": true, "fail_step": 2},
	{"name": "Side: Ash hound hunt", "type": "side", "steps": 2, "reward_gold": 12, "reward_item": "ash_charm", "journal": "Ash hound hunt", "choice": false, "fail_step": 1},
	{"name": "Side: Coal delivery", "type": "side", "steps": 2, "reward_gold": 8, "reward_item": "coal", "journal": "Coal delivery", "choice": false, "fail_step": 1},
	{"name": "Side: Overseer's ledger", "type": "side", "steps": 3, "reward_gold": 18, "reward_item": "ledger_page", "journal": "Overseer's ledger", "choice": false, "fail_step": 2},
]

var active: Dictionary = {}
var failed: Dictionary = {}
var choice: String = ""

func quest_count() -> int:
	return QUESTS.size()

func main_count() -> int:
	var c: int = 0
	for q in QUESTS:
		if q["type"] == "main":
			c += 1
	return c

func side_count() -> int:
	var c: int = 0
	for q in QUESTS:
		if q["type"] == "side":
			c += 1
	return c

func has_quest(name: String) -> bool:
	for q in QUESTS:
		if q["name"] == name:
			return true
	return false

func _quest(name: String) -> Dictionary:
	for q in QUESTS:
		if q["name"] == name:
			return q
	return {}

func is_main(name: String) -> bool:
	var q: Dictionary = _quest(name)
	if q.is_empty():
		return false
	return q.get("type", "") == "main"

func is_side(name: String) -> bool:
	var q: Dictionary = _quest(name)
	if q.is_empty():
		return false
	return q.get("type", "") == "side"

func fail_step_index(name: String) -> int:
	var q: Dictionary = _quest(name)
	if q.is_empty():
		return 0
	return int(q.get("fail_step", 1))

func start_quest(name: String) -> bool:
	if not has_quest(name):
		return false
	active[name] = 1
	failed.erase(name)
	return true

func current_step(name: String) -> int:
	return int(active.get(name, 0))

func advance_quest(name: String) -> bool:
	if not active.has(name):
		return false
	var q: Dictionary = _quest(name)
	var steps: int = int(q.get("steps", 1))
	if int(active[name]) < steps:
		active[name] = int(active[name]) + 1
		return true
	return false

func finish_quest(name: String) -> bool:
	if not has_quest(name):
		return false
	active[name] = int(_quest(name).get("steps", 1))
	failed.erase(name)
	return true

func fail_quest(name: String, step: int) -> bool:
	if not has_quest(name):
		return false
	if int(active.get(name, 0)) == 0:
		active[name] = 1
	if int(active[name]) == step:
		failed[name] = true
		return true
	return false

func is_failed(name: String) -> bool:
	return failed.has(name)

func end_state(name: String) -> String:
	if failed.has(name):
		return "failed"
	if int(active.get(name, 0)) >= int(_quest(name).get("steps", 1)):
		return "complete"
	if active.has(name):
		return "in_progress"
	return "not_started"

func reward_gold(name: String) -> int:
	var q: Dictionary = _quest(name)
	if q.is_empty():
		return 0
	return int(q.get("reward_gold", 0))

func reward_item(name: String) -> String:
	var q: Dictionary = _quest(name)
	if q.is_empty():
		return ""
	return str(q.get("reward_item", ""))

func journal_entry(name: String) -> String:
	var q: Dictionary = _quest(name)
	if q.is_empty():
		return ""
	return str(q.get("journal", ""))

func is_choice_quest(name: String) -> bool:
	var q: Dictionary = _quest(name)
	if q.is_empty():
		return false
	return bool(q.get("choice", false))

func make_choice(outcome: String) -> bool:
	if outcome == "spare" or outcome == "slay":
		choice = outcome
		return true
	return false

func choice_outcome() -> String:
	return choice

func two_outcomes() -> Array:
	return ["spare", "slay"]

func reset() -> void:
	active.clear()
	failed.clear()
	choice = ""
extends Node
## Salt Steps quests.

const MAIN_QUESTS: Array = [
	"Main: Switchback gate",
	"Main: Shrine oath",
	"Main: Summit path",
]

const SIDE_QUESTS: Array = [
	"Side: Rope bridge repair",
	"Side: Watch post supplies",
	"Side: Snow shrine offering",
]

const QUESTS: Dictionary = {
	"Main: Switchback gate": {"type": "main", "fail_step": 2, "end_state": "opened", "reward_gold": 0, "reward_item": "", "giver": "the gate keeper", "finisher": "the merchant", "choice": false},
	"Main: Shrine oath": {"type": "main", "fail_step": 2, "end_state": "sworn", "reward_gold": 0, "reward_item": "shrine_token", "giver": "the shrine keeper", "finisher": "the player", "choice": false},
	"Main: Summit path": {"type": "main", "fail_step": 3, "end_state": "decided", "reward_gold": 0, "reward_item": "summit_pass", "giver": "the watch captain", "finisher": "the player", "choice": true},
	"Side: Rope bridge repair": {"type": "side", "fail_step": 1, "end_state": "repaired", "reward_gold": 12, "reward_item": "rope", "giver": "the guide", "finisher": "the builder", "timed": false},
	"Side: Watch post supplies": {"type": "side", "fail_step": 1, "end_state": "delivered", "reward_gold": 10, "reward_item": "supply_pack", "giver": "the quartermaster", "finisher": "the guard", "timed": false},
	"Side: Snow shrine offering": {"type": "side", "fail_step": 1, "end_state": "offered", "reward_gold": 8, "reward_item": "snow_charm", "giver": "the pilgrim", "finisher": "the shrine keeper", "timed": false},
}

var started: Array = []
var finished: Array = []
var failed: Dictionary = {}
var quest_steps: Dictionary = {}
var choice_made: String = ""

const CHOICE_OPTIONS: Array = ["spare", "slay", "mercy", "execute", "free", "kill", "burn", "release", "bargain", "refuse"]

func quest_count() -> int:
	return QUESTS.size()

func main_count() -> int:
	return MAIN_QUESTS.size()

func side_count() -> int:
	return SIDE_QUESTS.size()

func has_quest(name: String) -> bool:
	return QUESTS.has(name)

func is_main(name: String) -> bool:
	return MAIN_QUESTS.has(name)

func is_side(name: String) -> bool:
	return SIDE_QUESTS.has(name)

func quest_list() -> Array:
	return QUESTS.keys()

func main_quests() -> Array:
	return MAIN_QUESTS.duplicate()

func side_quests() -> Array:
	return SIDE_QUESTS.duplicate()

func start_quest(name: String) -> bool:
	if not QUESTS.has(name):
		return false
	if started.has(name):
		return false
	started.append(name)
	quest_steps[name] = 1
	return true

func advance_quest(name: String, step: int) -> bool:
	if not started.has(name):
		return false
	quest_steps[name] = step
	return true

func current_step(name: String) -> int:
	return int(quest_steps.get(name, 0))

func fail_step_index(name: String) -> int:
	if not QUESTS.has(name):
		return 0
	return int(QUESTS[name].get("fail_step", 1))

func fail_quest(name: String, step: int) -> bool:
	if not started.has(name):
		return false
	if step != fail_step_index(name):
		return false
	failed[name] = true
	return true

func is_failed(name: String) -> bool:
	return bool(failed.get(name, false))

func finish_quest(name: String) -> bool:
	if not started.has(name):
		return false
	if is_failed(name):
		return false
	if not finished.has(name):
		finished.append(name)
	return true

func end_state(name: String) -> String:
	if not QUESTS.has(name):
		return ""
	if is_failed(name):
		return "failed"
	if finished.has(name):
		return str(QUESTS[name].get("end_state", "done"))
	return "active"

func reward_gold(name: String) -> int:
	if not QUESTS.has(name):
		return 0
	return int(QUESTS[name].get("reward_gold", 0))

func reward_item(name: String) -> String:
	if not QUESTS.has(name):
		return ""
	return str(QUESTS[name].get("reward_item", ""))

func journal_entry(name: String) -> String:
	if not QUESTS.has(name):
		return ""
	return "journal_" + name.to_lower().replace(" ", "_").replace(":", "")

func is_choice_quest(name: String) -> bool:
	if not QUESTS.has(name):
		return false
	return bool(QUESTS[name].get("choice", false))

func has_choice(name: String) -> bool:
	return is_choice_quest(name)

func choice_options() -> Array:
	return CHOICE_OPTIONS.duplicate()

func make_choice(choice: String) -> bool:
	var c := choice.strip_edges().to_lower()
	if not CHOICE_OPTIONS.has(c):
		return false
	choice_made = c
	return true

func choice_result() -> String:
	return choice_made

func choice_outcome() -> String:
	return choice_made

func chosen_outcome() -> String:
	return choice_made

func two_outcomes() -> Array:
	return ["spare", "slay"]

func reset() -> void:
	started.clear()
	finished.clear()
	failed.clear()
	quest_steps.clear()
	choice_made = ""
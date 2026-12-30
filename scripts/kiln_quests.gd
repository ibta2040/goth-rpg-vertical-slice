extends Node
## Kiln quarter quests.

const MAIN_QUESTS: Array = [
	"Main: Fire in the kiln",
	"Main: Mould and metal",
	"Main: Coal run",
	"Main: Kilnmaster's choice",
]

const SIDE_QUESTS: Array = [
	"Side: Ash hound hunt",
	"Side: Coal delivery",
	"Side: Overseer's ledger",
]

const QUESTS: Dictionary = {
	"Main: Fire in the kiln": {"type": "main", "fail_step": 2, "end_state": "lit", "reward_gold": 0, "reward_item": "", "giver": "the kiln overseer", "finisher": "the ash worker"},
	"Main: Mould and metal": {"type": "main", "fail_step": 2, "end_state": "cast", "reward_gold": 0, "reward_item": "", "giver": "the mould maker", "finisher": "the kiln smith"},
	"Main: Coal run": {"type": "main", "fail_step": 2, "end_state": "delivered", "reward_gold": 0, "reward_item": "", "giver": "the coal hauler", "finisher": "the fireman"},
	"Main: Kilnmaster's choice": {"type": "main", "fail_step": 3, "end_state": "decided", "reward_gold": 0, "reward_item": "kiln_key", "giver": "Kilnmaster Vul", "finisher": "the player", "choice": true},
	"Side: Ash hound hunt": {"type": "side", "fail_step": 1, "end_state": "hunted", "reward_gold": 12, "reward_item": "ash_charm", "giver": "the guard", "finisher": "the hunter"},
	"Side: Coal delivery": {"type": "side", "fail_step": 1, "end_state": "delivered", "reward_gold": 8, "reward_item": "coal", "giver": "the coal hauler", "finisher": "the overseer"},
	"Side: Overseer's ledger": {"type": "side", "fail_step": 1, "end_state": "found", "reward_gold": 15, "reward_item": "ledger_page", "giver": "the clerk", "finisher": "the overseer"},
}

var started: Array = []
var finished: Array = []
var failed: Dictionary = {}
var quest_steps: Dictionary = {}
var choice_made: String = ""

const CHOICE_OPTIONS: Array = ["spare", "slay", "mercy", "execute", "free", "kill", "burn", "release"]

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
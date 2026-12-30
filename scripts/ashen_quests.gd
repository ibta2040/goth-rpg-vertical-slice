extends Node
## Ashen Foothills quests.

const MAIN_QUESTS: Array = [
	"Main: Ruin field",
	"Main: Lava vent",
	"Main: Ash bridge",
	"Main: Gate of ash",
]

const SIDE_QUESTS: Array = [
	"Side: Lost relic",
	"Side: Crater survey",
	"Side: Shrine embers",
	"Side: Vent seal",
]

const QUESTS: Dictionary = {
	"Main: Ruin field": {"type": "main", "fail_step": 2, "end_state": "searched", "reward_gold": 0, "reward_item": "", "giver": "the gate keeper", "finisher": "the merchant", "choice": false},
	"Main: Lava vent": {"type": "main", "fail_step": 2, "end_state": "sealed", "reward_gold": 0, "reward_item": "vent_seal", "giver": "the kiln smith", "finisher": "the quartermaster", "choice": false},
	"Main: Ash bridge": {"type": "main", "fail_step": 2, "end_state": "crossed", "reward_gold": 0, "reward_item": "ash_bridge_pass", "giver": "the watch captain", "finisher": "the guide", "choice": false},
	"Main: Gate of ash": {"type": "main", "fail_step": 3, "end_state": "decided", "reward_gold": 0, "reward_item": "ashen_key", "giver": "the shrine keeper", "finisher": "the player", "choice": true},
	"Side: Lost relic": {"type": "side", "fail_step": 1, "end_state": "found", "reward_gold": 14, "reward_item": "ash_relic", "giver": "the priest", "finisher": "the pilgrim", "timed": false},
	"Side: Crater survey": {"type": "side", "fail_step": 1, "end_state": "surveyed", "reward_gold": 18, "reward_item": "crater_map", "giver": "the captain", "finisher": "the engineer", "timed": false},
	"Side: Shrine embers": {"type": "side", "fail_step": 1, "end_state": "gathered", "reward_gold": 10, "reward_item": "shrine_ember", "giver": "the shrine keeper", "finisher": "the acolyte", "timed": false},
	"Side: Vent seal": {"type": "side", "fail_step": 1, "end_state": "sealed", "reward_gold": 16, "reward_item": "seal_stone", "giver": "the builder", "finisher": "the kiln smith", "timed": false},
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
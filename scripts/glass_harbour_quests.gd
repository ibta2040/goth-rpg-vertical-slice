extends Node
## Glass Harbour arc: four main quests, four side quests, one choice quest.

const MAIN_QUESTS: Array = [
	"Main: Fish market",
	"Main: Glassworks",
	"Main: Lighthouse",
	"Main: Sea gate",
]
const SIDE_QUESTS: Array = [
	"Side: Lost net",
	"Side: Glass order",
	"Side: Drowned bell",
	"Side: Storm cargo",
]
const QUESTS: Dictionary = {
	"Main: Fish market": {"type": "main", "fail_step": 2, "end_state": "met", "reward_gold": 0, "reward_item": "", "giver": "the captain", "finisher": "Lyra", "characters": ["the captain", "Lyra"], "choice": false},
	"Main: Glassworks": {"type": "main", "fail_step": 2, "end_state": "fired", "reward_gold": 0, "reward_item": "glass_token", "giver": "the merchant", "finisher": "the captain", "characters": ["the merchant", "the captain"], "choice": false},
	"Main: Lighthouse": {"type": "main", "fail_step": 3, "end_state": "lit", "reward_gold": 0, "reward_item": "lamp_key", "giver": "the warden", "finisher": "Lyra", "characters": ["the warden", "Lyra"], "choice": false},
	"Main: Sea gate": {"type": "main", "fail_step": 3, "end_state": "decided", "reward_gold": 0, "reward_item": "sea_gate_seal", "giver": "the smuggler", "finisher": "the player", "characters": ["the smuggler", "the captain", "the merchant"], "choice": true},
	"Side: Lost net": {"type": "side", "fail_step": 1, "end_state": "found", "reward_gold": 12, "reward_item": "fishing_net", "giver": "the merchant", "finisher": "Lyra", "characters": ["the merchant", "Lyra"]},
	"Side: Glass order": {"type": "side", "fail_step": 1, "end_state": "delivered", "reward_gold": 16, "reward_item": "glass_lens", "giver": "the merchant", "finisher": "the librarian", "characters": ["the merchant", "the librarian"]},
	"Side: Drowned bell": {"type": "side", "fail_step": 1, "end_state": "rung", "reward_gold": 14, "reward_item": "bell_clapper", "giver": "the captain", "finisher": "the warden", "characters": ["the captain", "the warden"]},
	"Side: Storm cargo": {"type": "side", "fail_step": 1, "end_state": "recovered", "reward_gold": 18, "reward_item": "storm_crate", "giver": "the smuggler", "finisher": "the merchant", "characters": ["the smuggler", "the merchant"]},
}
const CHOICE_OPTIONS: Array = ["sail", "seal", "open", "close", "spare", "slay"]

var started: Array = []
var finished: Array = []
var failed: Dictionary = {}
var quest_steps: Dictionary = {}
var choice_made: String = ""

func reset() -> void:
	started.clear()
	finished.clear()
	failed.clear()
	quest_steps.clear()
	choice_made = ""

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

func characters(name: String) -> Array:
	if not QUESTS.has(name):
		return []
	return QUESTS[name].get("characters", []).duplicate()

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

func is_choice_quest(name: String) -> bool:
	if not QUESTS.has(name):
		return false
	return bool(QUESTS[name].get("choice", false))

func has_choice(name: String) -> bool:
	return is_choice_quest(name)

func choice_options() -> Array:
	return CHOICE_OPTIONS.duplicate()

func choice_outcomes() -> Array:
	return ["sail", "seal"]

func two_outcomes() -> Array:
	return ["sail", "seal"]

func make_choice(choice: String) -> bool:
	var c: String = choice.strip_edges().to_lower()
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

func journal_entry(name: String) -> String:
	if not QUESTS.has(name):
		return ""
	return "journal_" + name.to_lower().replace(" ", "_").replace(":", "")
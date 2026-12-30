extends Node
## The Last Claim: finale arc with five main, four side quests and a faction choice.

const MAIN_QUESTS: Array = [
	"Main: Sunken bell",
	"Main: Drowned oath",
	"Main: Reliquary",
	"Main: Last Claim",
	"Main: Crown of tides",
]
const SIDE_QUESTS: Array = [
	"Side: Salt prayer",
	"Side: Lost censer",
	"Side: Bell rope",
	"Side: Tide lantern",
]
const QUESTS: Dictionary = {
	"Main: Sunken bell": {"type": "main", "fail_step": 2, "end_state": "rung", "giver": "Lyra", "choice": false},
	"Main: Drowned oath": {"type": "main", "fail_step": 2, "end_state": "sworn", "giver": "the warden", "choice": false},
	"Main: Reliquary": {"type": "main", "fail_step": 3, "end_state": "opened", "giver": "the librarian", "choice": false},
	"Main: Last Claim": {"type": "main", "fail_step": 3, "end_state": "claimed", "giver": "the captain", "choice": true},
	"Main: Crown of tides": {"type": "main", "fail_step": 4, "end_state": "crowned", "giver": "the player", "choice": false},
	"Side: Salt prayer": {"type": "side", "fail_step": 1, "end_state": "prayed", "reward_gold": 20, "giver": "Lyra", "choice": false},
	"Side: Lost censer": {"type": "side", "fail_step": 1, "end_state": "found", "reward_gold": 22, "giver": "the merchant", "choice": false},
	"Side: Bell rope": {"type": "side", "fail_step": 1, "end_state": "fixed", "reward_gold": 18, "giver": "the captain", "choice": false},
	"Side: Tide lantern": {"type": "side", "fail_step": 1, "end_state": "lit", "reward_gold": 24, "giver": "the warden", "choice": false},
}
const FACTION_ENDINGS: Dictionary = {
	"abbey": "abbey_dawn",
	"harbour": "tide_throne",
	"crown": "sunken_crown",
}
const FACTION_CHOICES: Array = ["abbey", "harbour", "crown"]

var started: Array = []
var finished: Array = []
var failed: Dictionary = {}
var quest_steps: Dictionary = {}
var faction_choice: String = ""
var ending_set: String = ""

func reset() -> void:
	started.clear()
	finished.clear()
	failed.clear()
	quest_steps.clear()
	faction_choice = ""
	ending_set = ""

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
	if not QUESTS.has(name) or started.has(name):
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

func fail_quest(name: String, step: int) -> bool:
	if not started.has(name) or not QUESTS.has(name):
		return false
	if step != int(QUESTS[name].get("fail_step", 1)):
		return false
	failed[name] = true
	return true

func is_failed(name: String) -> bool:
	return bool(failed.get(name, false))

func finish_quest(name: String) -> bool:
	if not started.has(name) or is_failed(name):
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

func is_choice_quest(name: String) -> bool:
	if not QUESTS.has(name):
		return false
	return bool(QUESTS[name].get("choice", false))

func has_choice(name: String) -> bool:
	return is_choice_quest(name)

func faction_choices() -> Array:
	return FACTION_CHOICES.duplicate()

func make_faction_choice(faction: String) -> bool:
	var f: String = faction.strip_edges().to_lower()
	if not FACTION_ENDINGS.has(f):
		return false
	faction_choice = f
	ending_set = str(FACTION_ENDINGS[f])
	if FinaleEndings:
		FinaleEndings.set_active_ending(ending_set)
	return true

func make_choice(choice: String) -> bool:
	return make_faction_choice(choice)

func chosen_faction() -> String:
	return faction_choice

func chosen_ending() -> String:
	return ending_set

func choice_outcome() -> String:
	return ending_set

func has_faction_ending() -> bool:
	return ending_set != ""

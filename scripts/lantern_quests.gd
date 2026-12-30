extends Node
## Lantern Row quests.

const MAIN_QUESTS: Array = [
	"Main: Lantern gate",
	"Main: Lamp market lights",
	"Main: Spice row secrets",
	"Main: Broker's bargain",
]

const SIDE_QUESTS: Array = [
	"Side: Lamp thief hunt",
	"Side: Spice delivery",
	"Side: Money changer's debt",
	"Side: Puppet show",
]

const TIMED_SIDE_QUESTS: Array = ["Side: Spice delivery"]

const QUESTS: Dictionary = {
	"Main: Lantern gate": {"type": "main", "fail_step": 2, "end_state": "opened", "reward_gold": 0, "reward_item": "", "giver": "the gate keeper", "finisher": "the merchant", "choice": false},
	"Main: Lamp market lights": {"type": "main", "fail_step": 2, "end_state": "lit", "reward_gold": 0, "reward_item": "", "giver": "the lamp seller", "finisher": "the lamplighter", "choice": false},
	"Main: Spice row secrets": {"type": "main", "fail_step": 2, "end_state": "found", "reward_gold": 0, "reward_item": "", "giver": "the spice merchant", "finisher": "the informant", "choice": false},
	"Main: Broker's bargain": {"type": "main", "fail_step": 3, "end_state": "decided", "reward_gold": 0, "reward_item": "lantern_key", "giver": "the Lantern Broker", "finisher": "the player", "choice": true},
	"Side: Lamp thief hunt": {"type": "side", "fail_step": 1, "end_state": "hunted", "reward_gold": 14, "reward_item": "lamp_charm", "giver": "the stall owner", "finisher": "the guard", "timed": false},
	"Side: Spice delivery": {"type": "side", "fail_step": 1, "end_state": "delivered", "reward_gold": 10, "reward_item": "spice", "giver": "the spice merchant", "finisher": "the cook", "timed": true, "time_limit": 90.0},
	"Side: Money changer's debt": {"type": "side", "fail_step": 1, "end_state": "settled", "reward_gold": 18, "reward_item": "coin_purse", "giver": "the money changer", "finisher": "the debtor", "timed": false},
	"Side: Puppet show": {"type": "side", "fail_step": 1, "end_state": "performed", "reward_gold": 6, "reward_item": "puppet_token", "giver": "the puppeteer", "finisher": "the audience", "timed": false},
}

var started: Array = []
var finished: Array = []
var failed: Dictionary = {}
var quest_steps: Dictionary = {}
var choice_made: String = ""
var timed_quest_active: bool = false
var timed_quest_timer: float = 0.0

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
	if is_timed_quest(name):
		timed_quest_active = true
		timed_quest_timer = time_limit(name)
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
	if is_timed_quest(name):
		timed_quest_active = false
		timed_quest_timer = 0.0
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

func is_timed_quest(name: String) -> bool:
	if not QUESTS.has(name):
		return false
	return bool(QUESTS[name].get("timed", false))

func is_timed(name: String) -> bool:
	return is_timed_quest(name)

func timed(name: String) -> bool:
	return is_timed_quest(name)

func timed_delivery(name: String) -> bool:
	return is_timed_quest(name)

func has_timed_delivery(name: String) -> bool:
	return is_timed_quest(name)

func time_limit(name: String) -> float:
	if not QUESTS.has(name):
		return 0.0
	return float(QUESTS[name].get("time_limit", 0.0))

func delivery_time(name: String) -> float:
	return time_limit(name)

func timed_time_limit(name: String) -> float:
	return time_limit(name)

func tick_timed(delta: float) -> void:
	if not timed_quest_active:
		return
	timed_quest_timer = max(0.0, timed_quest_timer - delta)

func is_timed_active() -> bool:
	return timed_quest_active

func reset() -> void:
	started.clear()
	finished.clear()
	failed.clear()
	quest_steps.clear()
	choice_made = ""
	timed_quest_active = false
	timed_quest_timer = 0.0
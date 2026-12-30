extends Node
## Prison and sewer quests.

const MAIN_QUESTS: Array = [
	"Main: Prison visiting day",
	"Main: Cell with a name",
	"Main: Message unseen",
	"Main: Laundry drain escape",
]

const SIDE_QUESTS: Array = [
	"Side: Guard whistle",
	"Side: Quiet prisoner",
	"Side: Smuggled letter",
	"Side: Sewer rat ring",
]

const QUESTS: Dictionary = {
	"Main: Prison visiting day": {"type": "main", "fail_step": 2, "end_state": "entered", "reward_gold": 0, "reward_item": ""},
	"Main: Cell with a name": {"type": "main", "fail_step": 2, "end_state": "found_cell", "reward_gold": 0, "reward_item": ""},
	"Main: Message unseen": {"type": "main", "fail_step": 3, "end_state": "delivered", "reward_gold": 0, "reward_item": ""},
	"Main: Laundry drain escape": {"type": "main", "fail_step": 2, "end_state": "opened", "reward_gold": 0, "reward_item": ""},
	"Side: Guard whistle": {"type": "side", "fail_step": 1, "end_state": "returned", "reward_gold": 15, "reward_item": "whistle"},
	"Side: Quiet prisoner": {"type": "side", "fail_step": 1, "end_state": "quieted", "reward_gold": 10, "reward_item": "earplug"},
	"Side: Smuggled letter": {"type": "side", "fail_step": 1, "end_state": "bought", "reward_gold": 0, "reward_item": "letter"},
	"Side: Sewer rat ring": {"type": "side", "fail_step": 1, "end_state": "caught", "reward_gold": 20, "reward_item": "ring"},
}

var started: Array = []
var finished: Array = []
var failed: Dictionary = {}
var quest_steps: Dictionary = {}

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

func reset() -> void:
	started.clear()
	finished.clear()
	failed.clear()
	quest_steps.clear()

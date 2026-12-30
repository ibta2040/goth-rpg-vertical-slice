extends Node
## Main quest chain: The Missing Ledger.

const QUEST_STEPS: Dictionary = {
	"part1": {"id": "ledger_part1", "title": "Find the missing pages", "target": ["market", "docks", "alley"], "reward": 25},
	"part2": {"id": "ledger_part2", "title": "Name the thief", "target": ["noble_quarter"], "reward": 30},
	"part3": {"id": "ledger_part3", "title": "Chase and fight", "target": ["noble_quarter"], "reward": 50},
}

var current_part: String = ""
var pages_found: Array = []
var thief_name: String = ""
var boss_result: String = ""
var completed: bool = false
var reward_paid: int = 0

func start_quest() -> bool:
	current_part = "part1"
	pages_found.clear()
	thief_name = ""
	boss_result = ""
	completed = false
	reward_paid = 0
	GameManager.start_quest("Main: Missing Ledger part 1")
	return true

func find_page(place: String) -> bool:
	if current_part != "part1":
		return false
	if not QUEST_STEPS["part1"]["target"].has(place):
		return false
	if pages_found.has(place):
		return false
	pages_found.append(place)
	return true

func part1_done() -> bool:
	return pages_found.size() >= 3

func advance_to_part2() -> bool:
	if not part1_done():
		return false
	current_part = "part2"
	GameManager.finish_quest("Main: Missing Ledger part 1")
	GameManager.coin += int(QUEST_STEPS["part1"]["reward"])
	reward_paid += int(QUEST_STEPS["part1"]["reward"])
	GameManager.start_quest("Main: Missing Ledger part 2")
	return true

func name_thief(name: String) -> bool:
	if current_part != "part2" or name == "":
		return false
	thief_name = name
	current_part = "part3"
	GameManager.finish_quest("Main: Missing Ledger part 2")
	GameManager.coin += int(QUEST_STEPS["part2"]["reward"])
	reward_paid += int(QUEST_STEPS["part2"]["reward"])
	GameManager.start_quest("Main: Missing Ledger part 3")
	return true

func resolve_boss(result: String) -> bool:
	if current_part != "part3":
		return false
	if result != "win" and result != "loss" and result != "draw":
		return false
	boss_result = result
	if result == "win":
		completed = true
		GameManager.finish_quest("Main: Missing Ledger part 3")
		GameManager.coin += int(QUEST_STEPS["part3"]["reward"])
		reward_paid += int(QUEST_STEPS["part3"]["reward"])
		if ActSummary:
			ActSummary.show_summary(reward_paid)
	return true

func current_step() -> Dictionary:
	if QUEST_STEPS.has(current_part):
		return QUEST_STEPS[current_part]
	return {}

func step_reward(part: String) -> int:
	if QUEST_STEPS.has(part):
		return int(QUEST_STEPS[part].get("reward", 0))
	return 0

func is_complete() -> bool:
	return completed
extends Node
## Rivercamp quest arc.

const MAIN_QUESTS: Array = [
	{"id": "missing_boat", "title": "Missing boat", "objective": "Find the missing boat", "marker": "boat_shed", "reward": 20},
	{"id": "eel_nets", "title": "Eel in the nets", "objective": "Clear eels from nets", "marker": "drying_rack", "reward": 25},
	{"id": "water_toll", "title": "Water toll", "objective": "Pay or fight the toll", "marker": "watchtower", "reward": 15},
	{"id": "elder_ledger", "title": "Elder's ledger", "objective": "Recover elder's ledger", "marker": "shrine", "reward": 30},
	{"id": "river_pirate", "title": "River pirate", "objective": "Defeat river pirate", "marker": "boat_deck", "reward": 50},
]

const SIDE_QUESTS: Array = [
	{"id": "cook_fish", "title": "Fish for cook", "objective": "Bring fish to cook", "marker": "fish_stall", "reward": 10},
	{"id": "lost_child", "title": "Lost child", "objective": "Find lost child", "marker": "huts", "reward": 15},
	{"id": "mend_net", "title": "Mend big net", "objective": "Mend the big net", "marker": "drying_rack", "reward": 12},
	{"id": "rival_card", "title": "Beat rival", "objective": "Beat rival at cards", "marker": "shrine", "reward": 18},
]

var finished_main: Array = []
var finished_side: Array = []
var rewards_paid: int = 0

func main_quests() -> Array:
	return MAIN_QUESTS

func side_quests() -> Array:
	return SIDE_QUESTS

func find_quest(list: Array, id: String) -> Dictionary:
	for q in list:
		if str(q.get("id", "")) == id:
			return q
	return {}

func start_main(id: String) -> bool:
	var q: Dictionary = find_quest(MAIN_QUESTS, id)
	if q.is_empty():
		return false
	GameManager.start_quest("Main: " + str(q.get("title", id)))
	return true

func finish_main(id: String) -> bool:
	var q: Dictionary = find_quest(MAIN_QUESTS, id)
	if q.is_empty() or finished_main.has(id):
		return false
	finished_main.append(id)
	var r: int = int(q.get("reward", 0))
	rewards_paid += r
	GameManager.coin += r
	GameManager.finish_quest("Main: " + str(q.get("title", id)))
	return true

func start_side(id: String) -> bool:
	var q: Dictionary = find_quest(SIDE_QUESTS, id)
	if q.is_empty():
		return false
	GameManager.start_quest("Side: " + str(q.get("title", id)))
	return true

func finish_side(id: String) -> bool:
	var q: Dictionary = find_quest(SIDE_QUESTS, id)
	if q.is_empty() or finished_side.has(id):
		return false
	finished_side.append(id)
	var r: int = int(q.get("reward", 0))
	rewards_paid += r
	GameManager.coin += r
	GameManager.finish_quest("Side: " + str(q.get("title", id)))
	return true

func is_finished(id: String) -> bool:
	return finished_main.has(id) or finished_side.has(id)

func reward_for(id: String) -> int:
	var q: Dictionary = find_quest(MAIN_QUESTS, id)
	if q.is_empty():
		q = find_quest(SIDE_QUESTS, id)
	if q.is_empty():
		return 0
	return int(q.get("reward", 0))

func journal_text() -> String:
	var lines: Array = ["Rivercamp main:"]
	for q in MAIN_QUESTS:
		var mark: String = "[x]" if finished_main.has(q.get("id", "")) else "[ ]"
		lines.append(mark + " " + str(q.get("title", "")))
	lines.append("Rivercamp side:")
	for q in SIDE_QUESTS:
		var mark2: String = "[x]" if finished_side.has(q.get("id", "")) else "[ ]"
		lines.append(mark2 + " " + str(q.get("title", "")))
	return "\n".join(lines)
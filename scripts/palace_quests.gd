extends Node
## Palace main quests to the throne.

const QUESTS: Array = [
	{"id": "palace_invitation", "title": "The Invitation", "objective": "Reach the palace gate", "marker": "Gate House", "reward": 30},
	{"id": "palace_poisoner", "title": "The Poisoner", "objective": "Find the poisoner", "marker": "Kitchen", "reward": 40},
	{"id": "palace_trial", "title": "The Trial", "objective": "Win the trial", "marker": "Records Hall", "reward": 50},
	{"id": "palace_throne", "title": "The Throne Room", "objective": "Enter the throne room", "reward": 100},
]

var finished: Array = []
const SAVE_PATH := "user://palace_quests.json"

func quests() -> Array:
	return QUESTS

func main_quests() -> Array:
	return QUESTS

func quest_count() -> int:
	return QUESTS.size()

func find(id: String) -> Dictionary:
	for q in QUESTS:
		if str(q.get("id", "")) == id:
			return q
	return {}

func find_quest(list: Array, id: String) -> Dictionary:
	if list == QUESTS or list.is_empty():
		return find(id)
	for q in list:
		if str(q.get("id", "")) == id:
			return q
	return find(id)

func start(id: String) -> bool:
	return start_quest(id)

func start_quest(id: String) -> bool:
	var q: Dictionary = find(id)
	if q.is_empty():
		return false
	GameManager.start_quest("Palace: " + str(q.get("title", id)))
	return true

func start_main(id: String) -> bool:
	return start_quest(id)

func finish(id: String) -> bool:
	return finish_quest(id)

func finish_quest(id: String) -> bool:
	var q: Dictionary = find(id)
	if q.is_empty() or finished.has(id):
		return false
	finished.append(id)
	var r: int = int(q.get("reward", 0))
	GameManager.coin += r
	GameManager.finish_quest("Palace: " + str(q.get("title", id)))
	save_state()
	return true

func finish_main(id: String) -> bool:
	return finish_quest(id)

func is_finished(id: String) -> bool:
	return finished.has(id)

func finished_list() -> Array:
	return finished

func marker(id: String) -> String:
	return str(find(id).get("marker", ""))

func objective(id: String) -> String:
	return str(find(id).get("objective", ""))

func reward(id: String) -> int:
	return int(find(id).get("reward", 0))

func reward_for(id: String) -> int:
	return reward(id)

func journal_text() -> String:
	var lines: Array = ["Palace main:"]
	for q in QUESTS:
		var mark: String = "[x]" if finished.has(q.get("id", "")) else "[ ]"
		lines.append(mark + " " + str(q.get("title", "")))
	return "\n".join(lines)

func journal() -> String:
	return journal_text()

func save_state() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"finished": finished}))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	finished = d.get("finished", [])
	return true
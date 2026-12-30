extends Node
## Act 3 quests and endings.

const QUESTS: Array = [
	{"id": "act3_q1", "title": "Supply lines", "objective": "Secure supplies", "reward": 20},
	{"id": "act3_q2", "title": "Night patrol", "objective": "Patrol at night", "reward": 20},
	{"id": "act3_q3", "title": "Rally allies", "objective": "Rally allies", "reward": 25},
	{"id": "act3_q4", "title": "Cut communications", "objective": "Cut enemy comms", "reward": 25},
	{"id": "act3_q5", "title": "Hold the gate", "objective": "Hold the gate", "reward": 30},
	{"id": "act3_q6", "title": "Final push", "objective": "Final push", "reward": 40},
]

const ENDINGS: Dictionary = {
	"counting_house": "The Counting House takes the city.",
	"docks_union": "The Docks Union takes the city.",
	"old_guard": "The Old Guard takes the city.",
}

var finished: Array = []
var chosen_faction: String = ""
var ending: String = ""
const SAVE_PATH := "user://act3.json"

func quests() -> Array:
	return QUESTS

func quest_count() -> int:
	return QUESTS.size()

func start(id: String) -> bool:
	var q: Dictionary = find(id)
	if q.is_empty():
		return false
	GameManager.start_quest("Act3: " + str(q.get("title", id)))
	return true

func find(id: String) -> Dictionary:
	for q in QUESTS:
		if str(q.get("id", "")) == id:
			return q
	return {}

func finish(id: String) -> bool:
	var q: Dictionary = find(id)
	if q.is_empty() or finished.has(id):
		return false
	finished.append(id)
	GameManager.coin += int(q.get("reward", 0))
	GameManager.finish_quest("Act3: " + str(q.get("title", id)))
	return true

func choose_faction(faction: String) -> bool:
	if not HouseWar.factions().has(faction):
		return false
	chosen_faction = faction
	ending = str(ENDINGS.get(faction, ""))
	save_state()
	return true

func chosen() -> String:
	return chosen_faction

func current_ending() -> String:
	return ending

func ending_for(faction: String) -> String:
	return str(ENDINGS.get(faction, ""))

func save_state() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"chosen": chosen_faction, "ending": ending, "finished": finished}))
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
	chosen_faction = str(d.get("chosen", ""))
	ending = str(d.get("ending", ""))
	finished = d.get("finished", [])
	return true
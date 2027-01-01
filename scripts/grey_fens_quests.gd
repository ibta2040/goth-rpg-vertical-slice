extends Node
## Piece 44 Grey Fens quest logic: start, advance, finish, hints, journal act
## entry and The Mire Pact two-outcome main quest with a changed later line.

const D = preload("res://scripts/grey_fens_quest_data.gd")
const SAVE_PATH: String = "user://grey_fens_quests.json"

var active: Dictionary = {}
var completed: Array = []
var outcomes: Dictionary = {}
var attached_games: Dictionary = {}

func _ready() -> void:
	load_state()

func attach(game: Node) -> void:
	if game != null:
		attached_games[game.get_instance_id()] = true

func quest_count() -> int:
	return D.QUESTS.size()

func main_quests() -> Array:
	var out: Array = []
	for id in D.QUESTS.keys():
		if str(D.QUESTS[id]["type"]) == "main":
			out.append(id)
	return out

func side_quests() -> Array:
	var out: Array = []
	for id in D.QUESTS.keys():
		if str(D.QUESTS[id]["type"]) == "side":
			out.append(id)
	return out

func main_count() -> int:
	return main_quests().size()

func side_count() -> int:
	return side_quests().size()

func quests() -> Array:
	return D.QUESTS.keys()

func has_quest(id: String) -> bool:
	return D.QUESTS.has(id)

func quest_name(id: String) -> String:
	return str(D.QUESTS.get(id, {}).get("name", ""))

func quest_type(id: String) -> String:
	return str(D.QUESTS.get(id, {}).get("type", ""))

func start_text(id: String) -> String:
	return str(D.QUESTS.get(id, {}).get("start", ""))

func steps(id: String) -> Array:
	var raw = D.QUESTS.get(id, {}).get("steps", [])
	return raw.duplicate() if typeof(raw) == TYPE_ARRAY else []

func step_count(id: String) -> int:
	return steps(id).size()

func requires_choice(id: String) -> bool:
	return bool(D.QUESTS.get(id, {}).get("requires_choice", false))

func reward(id: String) -> Dictionary:
	var r = D.QUESTS.get(id, {}).get("reward", {})
	return (r as Dictionary).duplicate() if typeof(r) == TYPE_DICTIONARY else {}

func choices(id: String) -> Array:
	return D.OUTCOMES.get(id, {}).keys()

func outcome_line(id: String, choice: String = "") -> String:
	var ch: String = choice if choice != "" else str(outcomes.get(id, ""))
	var table = D.OUTCOMES.get(id, {})
	if not table.has(ch):
		return ""
	return str(table[ch].get("line", ""))

func later_line(id: String, choice: String = "") -> String:
	var ch: String = choice if choice != "" else str(outcomes.get(id, ""))
	var table = D.OUTCOMES.get(id, {})
	if not table.has(ch):
		return ""
	return str(table[ch].get("later", ""))

func journal_act() -> String:
	return D.JOURNAL_ACT

func journal_entry(id: String) -> String:
	if not D.QUESTS.has(id):
		return ""
	var prefix: String = "Main: " if quest_type(id) == "main" else "Side: "
	var entry: String = prefix + quest_name(id)
	if outcomes.has(id):
		entry += " [" + str(outcomes[id]) + "]"
	return entry

func hint(id: String) -> String:
	if not D.QUESTS.has(id):
		return ""
	if completed.has(id):
		return "Completed: " + quest_name(id)
	if not active.has(id):
		return start_text(id)
	var idx: int = int(active[id])
	var list: Array = steps(id)
	if idx < list.size():
		return str(list[idx])
	return "Return to finish " + quest_name(id)

func start(id: String) -> bool:
	if not D.QUESTS.has(id) or completed.has(id) or active.has(id):
		return false
	active[id] = 0
	var qn: String = ("Main: " if quest_type(id) == "main" else "Side: ") + quest_name(id)
	if not GameManager.active_quests.has(qn):
		GameManager.active_quests.append(qn)
	save_state()
	return true

func is_active(id: String) -> bool:
	return active.has(id)

func is_completed(id: String) -> bool:
	return completed.has(id)

func step_index(id: String) -> int:
	return int(active.get(id, -1))

func advance(id: String) -> bool:
	if not active.has(id):
		return false
	var idx: int = int(active[id])
	if idx >= step_count(id):
		return false
	active[id] = idx + 1
	save_state()
	return true

func complete(id: String, choice: String = "") -> bool:
	if not active.has(id) or int(active[id]) < step_count(id):
		return false
	if requires_choice(id):
		if choice == "" or not D.OUTCOMES.get(id, {}).has(choice):
			return false
		outcomes[id] = choice
	var rew: Dictionary = reward(id)
	if requires_choice(id) and D.OUTCOMES.get(id, {}).has(choice):
		var orw = D.OUTCOMES[id][choice].get("reward", {})
		if typeof(orw) == TYPE_DICTIONARY:
			rew = (orw as Dictionary).duplicate()
	_grant_reward(rew)
	var qn: String = ("Main: " if quest_type(id) == "main" else "Side: ") + quest_name(id)
	GameManager.active_quests.erase(qn)
	if not GameManager.completed_quests.has(qn):
		GameManager.completed_quests.append(qn)
	active.erase(id)
	if not completed.has(id):
		completed.append(id)
	save_state()
	return true

func finish(id: String, choice: String = "") -> bool:
	if not active.has(id):
		return false
	while int(active[id]) < step_count(id):
		active[id] = int(active[id]) + 1
	return complete(id, choice)

func _grant_reward(rew: Dictionary) -> void:
	var coin: int = int(rew.get("coin", 0))
	if coin > 0:
		GameManager.coin += coin
	var item: String = str(rew.get("item", ""))
	if item != "":
		GameManager.inventory[item] = int(GameManager.inventory.get(item, 0)) + 1

func outcome(id: String) -> String:
	return str(outcomes.get(id, ""))

func reset() -> void:
	for id in active.keys():
		var qn: String = ("Main: " if quest_type(str(id)) == "main" else "Side: ") + quest_name(str(id))
		GameManager.active_quests.erase(qn)
	active.clear()
	completed.clear()
	outcomes.clear()
	save_state()

func save_state() -> bool:
	var out_a: Dictionary = {}
	for k in active.keys():
		out_a[str(k)] = int(active[k])
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"save_version": 1, "active": out_a, "completed": completed, "outcomes": outcomes}))
	f.close()
	return true

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	apply_saved(json.data)
	return true

func apply_saved(d: Dictionary) -> void:
	active.clear()
	var raw = d.get("active", {})
	if typeof(raw) == TYPE_DICTIONARY:
		for k in raw.keys():
			if D.QUESTS.has(str(k)):
				active[str(k)] = int(raw[k])
	completed.clear()
	for x in d.get("completed", []):
		if D.QUESTS.has(str(x)) and not completed.has(str(x)):
			completed.append(str(x))
	outcomes.clear()
	var raw_o = d.get("outcomes", {})
	if typeof(raw_o) == TYPE_DICTIONARY:
		for k in raw_o.keys():
			if D.OUTCOMES.has(str(k)) and D.OUTCOMES[str(k)].has(str(raw_o[k])):
				outcomes[str(k)] = str(raw_o[k])

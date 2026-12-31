extends Node
## Piece 43 White Keep quests: 4 main and 3 side quests with steps and rewards.
## One main quest has two outcomes chosen by the player.

const SAVE_PATH: String = "user://white_keep_quests.json"
const QUESTS: Dictionary = {
	"audience_at_the_gate": {
		"name": "Audience at the Gate", "type": "main",
		"start": "Speak to the Keep steward at the Great Gate",
		"steps": ["Enter the White Keep", "Present the keep_pass at the gate door", "Reach the Long Hall"],
		"reward": {"coin": 25, "item": "court_seal"},
	},
	"the_councils_seal": {
		"name": "The Council's Seal", "type": "main",
		"start": "Investigate the Council Chamber",
		"steps": ["Search the Council Chamber", "Use the decree desk", "Report to the Scribe"],
		"reward": {"coin": 30, "item": "council_seal"},
	},
	"weighing_the_court": {
		"name": "Weighing the Court", "type": "main",
		"start": "Hear both petitions in the Solar",
		"steps": ["Hear Lady Vane's petition", "Hear the Steward's petition", "Deliver your verdict"],
		"reward": {"coin": 35, "item": "court_verdict"},
		"requires_choice": true,
	},
	"the_lord_protector": {
		"name": "The Lord Protector", "type": "main",
		"start": "The throne room is sealed; gather your strength",
		"steps": ["Unlock the gate with keep_pass", "Enter the Throne Room", "Defeat the Lord Protector"],
		"reward": {"coin": 50, "item": "protectors_oath"},
	},
	"kitchen_errand": {
		"name": "Kitchen Errand", "type": "side",
		"start": "Help the cooks in the Kitchens",
		"steps": ["Visit the Kitchens", "Collect 3 food", "Return to the cook"],
		"reward": {"coin": 10, "item": "bread"},
	},
	"library_index": {
		"name": "Library Index", "type": "side",
		"start": "Sort the royal library ledgers",
		"steps": ["Visit the Royal Library", "Find the missing index", "Return it to the archivist"],
		"reward": {"coin": 15, "item": "court_chronicle"},
	},
	"stairwell_whisper": {
		"name": "Stairwell Whisper", "type": "side",
		"start": "Check the Servant Stair for spies",
		"steps": ["Visit the Servant Stair", "Drive off the Whisperer", "Report to the Scribe"],
		"reward": {"coin": 20, "item": "whisper_mask"},
	},
}
const OUTCOMES: Dictionary = {
	"weighing_the_court": {
		"support_lady_vane": {
			"line": "Lady Vane keeps her charter; the old houses cheer.",
			"reward": {"coin": 45, "item": "vanes_charter"},
		},
		"support_steward": {
			"line": "The Steward keeps the keys; the servants cheer.",
			"reward": {"coin": 35, "item": "stewards_key"},
		},
	},
}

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
	return QUESTS.size()

func main_quests() -> Array:
	var out: Array = []
	for id in QUESTS.keys():
		if str(QUESTS[id].get("type", "")) == "main":
			out.append(id)
	return out

func side_quests() -> Array:
	var out: Array = []
	for id in QUESTS.keys():
		if str(QUESTS[id].get("type", "")) == "side":
			out.append(id)
	return out

func main_count() -> int:
	return main_quests().size()

func side_count() -> int:
	return side_quests().size()

func quests() -> Array:
	return QUESTS.keys()

func has_quest(id: String) -> bool:
	return QUESTS.has(id)

func quest_name(id: String) -> String:
	return str(QUESTS.get(id, {}).get("name", ""))

func quest_type(id: String) -> String:
	return str(QUESTS.get(id, {}).get("type", ""))

func start_text(id: String) -> String:
	return str(QUESTS.get(id, {}).get("start", ""))

func steps(id: String) -> Array:
	var raw = QUESTS.get(id, {}).get("steps", [])
	return raw.duplicate() if typeof(raw) == TYPE_ARRAY else []

func step_count(id: String) -> int:
	return steps(id).size()

func requires_choice(id: String) -> bool:
	return bool(QUESTS.get(id, {}).get("requires_choice", false))

func reward(id: String) -> Dictionary:
	var r = QUESTS.get(id, {}).get("reward", {})
	return (r as Dictionary).duplicate() if typeof(r) == TYPE_DICTIONARY else {}

func choices(id: String) -> Array:
	return OUTCOMES.get(id, {}).keys()

func outcome_line(id: String, choice: String = "") -> String:
	var ch: String = choice if choice != "" else str(outcomes.get(id, ""))
	var table = OUTCOMES.get(id, {})
	if not table.has(ch):
		return ""
	return str(table[ch].get("line", ""))

func start(id: String) -> bool:
	if not QUESTS.has(id) or completed.has(id) or active.has(id):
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
	if not active.has(id):
		return false
	if int(active[id]) < step_count(id):
		return false
	if requires_choice(id):
		if choice == "" or not OUTCOMES.get(id, {}).has(choice):
			return false
		outcomes[id] = choice
	var rew: Dictionary = reward(id)
	if requires_choice(id) and OUTCOMES.get(id, {}).has(choice):
		var orw = OUTCOMES[id][choice].get("reward", {})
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
			if QUESTS.has(str(k)):
				active[str(k)] = int(raw[k])
	completed.clear()
	for x in d.get("completed", []):
		if QUESTS.has(str(x)) and not completed.has(str(x)):
			completed.append(str(x))
	outcomes.clear()
	var raw_o = d.get("outcomes", {})
	if typeof(raw_o) == TYPE_DICTIONARY:
		for k in raw_o.keys():
			if OUTCOMES.has(str(k)) and OUTCOMES[str(k)].has(str(raw_o[k])):
				outcomes[str(k)] = str(raw_o[k])

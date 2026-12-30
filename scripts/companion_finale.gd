extends Node
## Companion finale: one loyalty quest, ending line and last fight risk for each.

const SAVE_PATH := "user://companion_finale.json"
const SAVE_VERSION := 1
const COMPANIONS: Dictionary = {
	"lyra": {"name": "Lyra", "quest": "Loyalty: Lyra's last map", "line": "Lyra: I will hold the door while you climb."},
	"rivercamp": {"name": "Rivercamp Ferry Girl", "quest": "Loyalty: The last crossing", "line": "I will row you to the steps, friend."},
	"lantern_scout": {"name": "Lantern Scout", "quest": "Loyalty: Lamp in the dark", "line": "I will light the crypt for you."},
	"estate_guard": {"name": "Estate Guard", "quest": "Loyalty: The last watch", "line": "I will guard your back, my lord."},
}

var loyal: Array = []
var at_risk: Array = []
var fallen: Array = []
var saved: Array = []

func _ready() -> void:
	load_state()

func reset() -> void:
	loyal.clear()
	at_risk.clear()
	fallen.clear()
	saved.clear()

func companion_count() -> int:
	return COMPANIONS.size()

func companions() -> Array:
	return COMPANIONS.keys()

func companion_names() -> Array:
	var names: Array = []
	for id in companions():
		names.append(str(COMPANIONS[id]["name"]))
	return names

func has_companion(id: String) -> bool:
	return COMPANIONS.has(resolve_id(id))

func resolve_id(value: String) -> String:
	var v: String = value.strip_edges().to_lower().replace(" ", "_")
	if COMPANIONS.has(v):
		return v
	for id in COMPANIONS.keys():
		if str(COMPANIONS[id]["name"]).to_lower() == value.strip_edges().to_lower():
			return id
	return ""

func loyalty_quest(id: String) -> String:
	var key: String = resolve_id(id)
	if key == "":
		return ""
	return str(COMPANIONS[key]["quest"])

func loyalty_quests() -> Array:
	var list: Array = []
	for id in companions():
		list.append(str(COMPANIONS[id]["quest"]))
	return list

func complete_loyalty(id: String) -> bool:
	var key: String = resolve_id(id)
	if key == "":
		return false
	if not loyal.has(key):
		loyal.append(key)
	save_state()
	return true

func is_loyal(id: String) -> bool:
	var key: String = resolve_id(id)
	return key != "" and loyal.has(key)

func ending_line(id: String) -> String:
	var key: String = resolve_id(id)
	if key == "":
		return ""
	return str(COMPANIONS[key]["line"])

func final_line(id: String) -> String:
	return ending_line(id)

func can_fall(id: String) -> bool:
	return has_companion(id)

func mark_at_risk(id: String) -> bool:
	var key: String = resolve_id(id)
	if key == "":
		return false
	if not at_risk.has(key):
		at_risk.append(key)
	save_state()
	return true

func is_at_risk(id: String) -> bool:
	var key: String = resolve_id(id)
	return key != "" and at_risk.has(key)

func save_companion(id: String, method: String = "call") -> bool:
	var key: String = resolve_id(id)
	if key == "":
		return false
	if at_risk.has(key):
		at_risk.erase(key)
	if fallen.has(key):
		fallen.erase(key)
	if not saved.has(key):
		saved.append(key)
	save_state()
	return true

func let_fall(id: String) -> bool:
	var key: String = resolve_id(id)
	if key == "":
		return false
	if not at_risk.has(key):
		mark_at_risk(key)
	at_risk.erase(key)
	if not fallen.has(key):
		fallen.append(key)
	save_state()
	return true

func has_fallen(id: String) -> bool:
	var key: String = resolve_id(id)
	return key != "" and fallen.has(key)

func is_saved(id: String) -> bool:
	var key: String = resolve_id(id)
	return key != "" and saved.has(key)

func who_stood() -> Array:
	var out: Array = []
	for id in companions():
		if loyal.has(id) and not fallen.has(id):
			out.append(id)
	return out

func all_loyal() -> bool:
	return loyal.size() >= COMPANIONS.size()

func save_state() -> bool:
	var data: Dictionary = {"save_version": SAVE_VERSION, "loyal": loyal.duplicate(), "at_risk": at_risk.duplicate(), "fallen": fallen.duplicate(), "saved": saved.duplicate()}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
		return true
	return false

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	loyal.clear()
	at_risk.clear()
	fallen.clear()
	saved.clear()
	for key in ["loyal", "at_risk", "fallen", "saved"]:
		var raw = d.get(key, [])
		if typeof(raw) == TYPE_ARRAY:
			for v in raw:
				var id: String = resolve_id(str(v))
				if id == "":
					continue
				var target: Array = []
				if key == "loyal":
					target = loyal
				elif key == "at_risk":
					target = at_risk
				elif key == "fallen":
					target = fallen
				else:
					target = saved
				if not target.has(id):
					target.append(id)
	return true

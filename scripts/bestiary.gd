extends Node
## Bestiary: fills in as enemies are killed.

const SAVE_PATH := "user://bestiary.json"
const SAVE_VERSION := 1
const ENEMIES: Array = [
	{"id": "smuggler", "name": "Smuggler"},
	{"id": "dock_brute", "name": "Dock Brute"},
	{"id": "trustee", "name": "Trustee"},
	{"id": "crawler", "name": "Crawler"},
	{"id": "ash_hound", "name": "Ash Hound"},
	{"id": "kiln_smith", "name": "Kiln Smith"},
	{"id": "lamp_thief", "name": "Lamp Thief"},
	{"id": "row_enforcer", "name": "Row Enforcer"},
	{"id": "frost_ram", "name": "Frost Ram"},
	{"id": "pass_raider", "name": "Pass Raider"},
	{"id": "ash_wraith", "name": "Ash Wraith"},
	{"id": "cinder_hound", "name": "Cinder Hound"},
	{"id": "glass_archer", "name": "Glass Archer"},
	{"id": "drowned_sailor", "name": "Drowned Sailor"},
]

var kills: Dictionary = {}

func _ready() -> void:
	load_bestiary()

func reset() -> void:
	kills.clear()

func enemy_count() -> int:
	return ENEMIES.size()

func enemies() -> Array:
	var ids: Array = []
	for e in ENEMIES:
		ids.append(e["id"])
	return ids

func has_enemy(enemy_id: String) -> bool:
	return enemies().has(enemy_id)

func enemy_name(enemy_id: String) -> String:
	for e in ENEMIES:
		if e["id"] == enemy_id:
			return str(e["name"])
	return ""

func resolve_id(value: String) -> String:
	var v: String = value.strip_edges().to_lower().replace(" ", "_")
	if has_enemy(v):
		return v
	for e in ENEMIES:
		if str(e["name"]).to_lower() == value.strip_edges().to_lower():
			return str(e["id"])
	return ""

func record_kill(enemy_id: String) -> bool:
	var id: String = resolve_id(enemy_id)
	if id == "":
		return false
	kills[id] = int(kills.get(id, 0)) + 1
	save_bestiary()
	return true

func kills_for(enemy_id: String) -> int:
	var id: String = resolve_id(enemy_id)
	if id == "":
		return 0
	return int(kills.get(id, 0))

func is_discovered(enemy_id: String) -> bool:
	return kills_for(enemy_id) > 0

func discovered_count() -> int:
	var n: int = 0
	for id in enemies():
		if int(kills.get(id, 0)) > 0:
			n += 1
	return n

func progress() -> float:
	if ENEMIES.is_empty():
		return 0.0
	return float(discovered_count()) / float(ENEMIES.size())

func fill_percent() -> int:
	return int(round(progress() * 100.0))

func entry_text(enemy_id: String) -> String:
	var id: String = resolve_id(enemy_id)
	if id == "" or not is_discovered(id):
		return "Unknown"
	return enemy_name(id)

func entries() -> Array:
	var list: Array = []
	for e in ENEMIES:
		var id: String = str(e["id"])
		var known: bool = is_discovered(id)
		list.append({"id": id, "name": enemy_name(id) if known else "Unknown", "kills": int(kills.get(id, 0)), "discovered": known})
	return list

func all_discovered() -> bool:
	return discovered_count() >= ENEMIES.size()

func save_bestiary() -> bool:
	var data: Dictionary = {"save_version": SAVE_VERSION, "kills": kills.duplicate()}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
		return true
	return false

func load_bestiary() -> bool:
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
	kills.clear()
	var raw = d.get("kills", {})
	if typeof(raw) == TYPE_DICTIONARY:
		for k in raw.keys():
			var id: String = resolve_id(str(k))
			if id != "":
				kills[id] = int(raw[k])
	return true
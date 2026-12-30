extends Node
## Trophy room: lists every boss the player has beaten.

const SAVE_PATH := "user://trophy_room.json"
const SAVE_VERSION := 1
const BOSSES: Array = [
	{"id": "prison_warden", "name": "Prison Warden"},
	{"id": "pump_beast", "name": "Pump Beast"},
	{"id": "harbour_master", "name": "Harbour Master"},
	{"id": "collector", "name": "Collector"},
	{"id": "turnkey", "name": "Turnkey"},
	{"id": "foreman", "name": "Foreman"},
	{"id": "kilnmaster_vul", "name": "Kilnmaster Vul"},
	{"id": "lantern_broker", "name": "Lantern Broker"},
	{"id": "regent", "name": "Regent"},
	{"id": "gate_warden", "name": "Gate Warden"},
	{"id": "pale_envoy", "name": "Pale Envoy"},
	{"id": "summit_warden", "name": "Summit Warden"},
	{"id": "ashen_matriarch", "name": "Ashen Matriarch"},
	{"id": "lighthouse_keeper", "name": "Lighthouse Keeper"},
]

var beaten: Array = []

func _ready() -> void:
	load_room()

func reset() -> void:
	beaten.clear()

func boss_count() -> int:
	return BOSSES.size()

func bosses() -> Array:
	var ids: Array = []
	for b in BOSSES:
		ids.append(b["id"])
	return ids

func boss_names() -> Array:
	var names: Array = []
	for b in BOSSES:
		names.append(b["name"])
	return names

func has_boss(boss_id: String) -> bool:
	return bosses().has(boss_id)

func boss_name(boss_id: String) -> String:
	for b in BOSSES:
		if b["id"] == boss_id:
			return str(b["name"])
	return ""

func resolve_id(value: String) -> String:
	var v: String = value.strip_edges().to_lower().replace(" ", "_")
	if has_boss(v):
		return v
	for b in BOSSES:
		if str(b["name"]).to_lower() == value.strip_edges().to_lower():
			return str(b["id"])
	return ""

func record_boss(boss_id: String) -> bool:
	var id: String = resolve_id(boss_id)
	if id == "":
		return false
	if not beaten.has(id):
		beaten.append(id)
	save_room()
	return true

func is_beaten(boss_id: String) -> bool:
	var id: String = resolve_id(boss_id)
	return id != "" and beaten.has(id)

func beaten_bosses() -> Array:
	return beaten.duplicate()

func beaten_names() -> Array:
	var names: Array = []
	for id in beaten:
		names.append(boss_name(id))
	return names

func beaten_count() -> int:
	return beaten.size()

func trophy_count() -> int:
	return beaten.size()

func all_beaten() -> bool:
	return beaten.size() >= BOSSES.size()

func trophies() -> Array:
	var list: Array = []
	for b in BOSSES:
		if beaten.has(b["id"]):
			list.append({"id": b["id"], "name": b["name"]})
	return list

func save_room() -> bool:
	var data: Dictionary = {"save_version": SAVE_VERSION, "beaten": beaten.duplicate()}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
		return true
	return false

func load_room() -> bool:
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
	beaten.clear()
	var raw = d.get("beaten", [])
	if typeof(raw) == TYPE_ARRAY:
		for v in raw:
			var id: String = resolve_id(str(v))
			if id != "" and not beaten.has(id):
				beaten.append(id)
	return true
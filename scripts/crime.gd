extends Node
## Crime and wanted level per district.

const DISTRICTS: Array[String] = ["city_plaza", "docks", "market_temple", "noble_quarter", "undercity", "harbour"]
const SAVE_PATH := "user://crime.json"

var wanted: Dictionary = {}

func _ready() -> void:
	for d in DISTRICTS:
		if not wanted.has(d):
			wanted[d] = 0
	load_wanted()

func get_wanted(district: String) -> int:
	if not wanted.has(district):
		wanted[district] = 0
	return int(wanted[district])

func raise_wanted(district: String, amount: int = 1) -> void:
	if not DISTRICTS.has(district):
		return
	if not wanted.has(district):
		wanted[district] = 0
	wanted[district] = int(wanted[district]) + amount
	save_wanted()

func clear_wanted(district: String) -> void:
	if not DISTRICTS.has(district):
		return
	wanted[district] = 0
	save_wanted()

func pay_fine(district: String) -> bool:
	if not DISTRICTS.has(district):
		return false
	if GameManager.gold < 50:
		return false
	GameManager.gold -= 50
	clear_wanted(district)
	return true

func guards_chase(district: String) -> bool:
	return get_wanted(district) >= 2

func save_wanted() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(wanted))
		f.close()

func load_wanted() -> bool:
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
	for key in d.keys():
		if DISTRICTS.has(key):
			wanted[key] = int(d[key])
	return true

func reset() -> void:
	for d in DISTRICTS:
		wanted[d] = 0
	save_wanted()
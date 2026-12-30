extends Node
## Reputation for each district. Score changes affect shop prices and greetings.

const DISTRICTS: Array[String] = ["city_plaza", "docks", "market_temple", "noble_quarter", "undercity"]
const SAVE_PATH := "user://reputation.json"

var scores: Dictionary = {}

func _ready() -> void:
	for d in DISTRICTS:
		if not scores.has(d):
			scores[d] = 0
	load_scores()

func get_score(district: String) -> int:
	if not scores.has(district):
		scores[district] = 0
	return int(scores[district])

func add_score(district: String, amount: int) -> void:
	if not DISTRICTS.has(district):
		return
	if not scores.has(district):
		scores[district] = 0
	scores[district] = int(scores[district]) + amount

func price_multiplier(district: String) -> float:
	var s: int = get_score(district)
	if s >= 50:
		return 0.85
	if s <= -50:
		return 1.25
	return 1.0

func greeting_line(district: String) -> String:
	var s: int = get_score(district)
	if s >= 50:
		return "Welcome back, friend."
	if s <= -50:
		return "You are not welcome here."
	return "Hello, traveler."

func market_quest_open() -> bool:
	return get_score("city_plaza") >= 30

func save_scores() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(scores))
		f.close()

func load_scores() -> bool:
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
			scores[key] = int(d[key])
	return true

func reset_scores() -> void:
	for d in DISTRICTS:
		scores[d] = 0
	save_scores()
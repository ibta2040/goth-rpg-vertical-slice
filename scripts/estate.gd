extends Node
## Player estate in the noble quarter.

const SAVE_PATH := "user://estate.json"
const SAVE_VERSION := 1
const TRACKS: Array = ["workshop", "garden", "great_hall"]
const MAX_TIER: int = 3
const COSTS: Dictionary = {
	"workshop": [10, 20, 30],
	"garden": [8, 16, 24],
	"great_hall": [12, 24, 36],
}
const BONUSES: Dictionary = {
	"workshop": [1, 2, 3],
	"garden": [1, 2, 3],
	"great_hall": [1, 2, 3],
}

var tiers: Dictionary = {}

func _ready() -> void:
	for t in TRACKS:
		if not tiers.has(t):
			tiers[t] = 0
	load_state()

func track_count() -> int:
	return TRACKS.size()

func tracks() -> Array:
	return TRACKS.duplicate()

func max_tier() -> int:
	return MAX_TIER

func tier_level(track: String) -> int:
	if not TRACKS.has(track):
		return 0
	if not tiers.has(track):
		tiers[track] = 0
	return int(tiers[track])

func upgrade_cost(track: String) -> int:
	if not TRACKS.has(track):
		return 0
	var level: int = tier_level(track)
	if level >= MAX_TIER:
		return 0
	var list: Array = COSTS.get(track, [])
	if level >= list.size():
		return 0
	return int(list[level])

func can_upgrade(track: String) -> bool:
	if not TRACKS.has(track):
		return false
	if tier_level(track) >= MAX_TIER:
		return false
	return GameManager.coin >= upgrade_cost(track)

func upgrade(track: String) -> bool:
	if not can_upgrade(track):
		return false
	var cost: int = upgrade_cost(track)
	GameManager.coin -= cost
	tiers[track] = tier_level(track) + 1
	save_state()
	return true

func passive_bonus(track: String) -> int:
	if not TRACKS.has(track):
		return 0
	var level: int = tier_level(track)
	if level <= 0:
		return 0
	var list: Array = BONUSES.get(track, [])
	if level - 1 >= list.size():
		return 0
	return int(list[level - 1])

func total_bonus() -> int:
	var total: int = 0
	for t in TRACKS:
		total += passive_bonus(t)
	return total

func reset() -> void:
	for t in TRACKS:
		tiers[t] = 0
	save_state()

func save_state() -> void:
	var data: Dictionary = {"save_version": SAVE_VERSION, "tiers": tiers.duplicate()}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		for t in TRACKS:
			if not tiers.has(t):
				tiers[t] = 0
		return true
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return _bad_save()
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return _bad_save()
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return _bad_save()
	var raw = d.get("tiers", {})
	if typeof(raw) == TYPE_DICTIONARY:
		for t in TRACKS:
			tiers[t] = int(raw.get(t, 0))
	for t in TRACKS:
		if not tiers.has(t):
			tiers[t] = 0
		tiers[t] = clampi(int(tiers[t]), 0, MAX_TIER)
	if int(d.get("save_version", 1)) < SAVE_VERSION:
		_migrate(d)
	save_state()
	return true

func _migrate(d: Dictionary) -> void:
	if not d.has("tiers"):
		for t in TRACKS:
			tiers[t] = 0

func _bad_save() -> bool:
	for t in TRACKS:
		if not tiers.has(t):
			tiers[t] = 0
	return false
extends Node
## Tournament arena event.

const SAVE_PATH := "user://tournament.json"
const SAVE_VERSION := 1
const ROUNDS: int = 3
const TROPHY: String = "tournament_trophy"

var game_week: int = 1
var last_tournament_week: int = 0
var current_round: int = 0
var active: bool = false
var best_round: int = 0
var trophy_awarded: bool = false

func _ready() -> void:
	load_state()

func round_count() -> int:
	return ROUNDS

func rounds_total() -> int:
	return ROUNDS

func can_start(week: int = -1) -> bool:
	if week > 0:
		game_week = week
	if game_week <= last_tournament_week:
		return false
	return true

func start_tournament(week: int = -1) -> bool:
	if not can_start(week):
		return false
	if week > 0:
		game_week = week
	last_tournament_week = game_week
	active = true
	current_round = 0
	trophy_awarded = false
	next_round()
	return true

func next_round() -> void:
	if not active:
		return
	if current_round >= ROUNDS:
		active = false
		if not trophy_awarded:
			GameManager.inventory[TROPHY] = GameManager.inventory.get(TROPHY, 0) + 1
			trophy_awarded = true
		if current_round > best_round:
			best_round = current_round
		save_state()
		return
	current_round += 1

func complete_round() -> void:
	if not active:
		return
	next_round()

func round_difficulty() -> int:
	return current_round

func is_harder_each_round() -> bool:
	return true

func trophy_item() -> String:
	return TROPHY

func best_round_saved() -> int:
	return best_round

func save_state() -> void:
	var data: Dictionary = {"save_version": SAVE_VERSION, "game_week": game_week, "last_tournament_week": last_tournament_week, "current_round": current_round, "active": active, "best_round": best_round, "trophy_awarded": trophy_awarded}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return true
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
	game_week = int(d.get("game_week", game_week))
	last_tournament_week = int(d.get("last_tournament_week", last_tournament_week))
	current_round = int(d.get("current_round", current_round))
	active = bool(d.get("active", active))
	best_round = int(d.get("best_round", best_round))
	trophy_awarded = bool(d.get("trophy_awarded", trophy_awarded))
	return true

func reset() -> void:
	game_week = 1
	last_tournament_week = 0
	current_round = 0
	active = false
	best_round = 0
	trophy_awarded = false
	save_state()
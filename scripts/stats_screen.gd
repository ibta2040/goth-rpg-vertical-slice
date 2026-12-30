extends Node
## Stats screen: journal page.

const SAVE_PATH := "user://stats_screen.json"

var kills: int = 0
var quests_done: int = 0
var gold_earned: int = 0
var fish_caught: int = 0
var card_wins: int = 0
var sieges_won: int = 0
var play_time: float = 0.0

func _ready() -> void:
	load_stats()

func record_kill() -> void:
	kills += 1
	save_stats()

func record_quest_done() -> void:
	quests_done += 1
	save_stats()

func record_gold_earned(amount: int) -> void:
	gold_earned += amount
	save_stats()

func record_fish_caught() -> void:
	fish_caught += 1
	save_stats()

func record_card_win() -> void:
	card_wins += 1
	save_stats()

func record_siege_won() -> void:
	sieges_won += 1
	save_stats()

func add_play_time(seconds: float) -> void:
	play_time += max(0.0, seconds)
	save_stats()

func tick_play_time(delta: float) -> void:
	add_play_time(delta)

func record_play_time(seconds: float) -> void:
	add_play_time(seconds)

func play_time_seconds() -> float:
	return play_time

func play_time_minutes() -> int:
	return int(play_time / 60.0)

func format_play_time() -> String:
	var total: int = int(play_time)
	var h: int = total / 3600
	var m: int = (total % 3600) / 60
	var s: int = total % 60
	return "%d:%02d:%02d" % [h, m, s]

func play_time_text() -> String:
	return "Play time: " + format_play_time()

func get_stats() -> Dictionary:
	return {
		"kills": kills,
		"quests_done": quests_done,
		"gold_earned": gold_earned,
		"fish_caught": fish_caught,
		"card_wins": card_wins,
		"sieges_won": sieges_won,
		"play_time": play_time,
	}

func journal_page() -> String:
	var s: Dictionary = get_stats()
	return "Kills: %d\nQuests: %d\nGold: %d\nFish: %d\nCards: %d\nSieges: %d\nTime: %.1f" % [s["kills"], s["quests_done"], s["gold_earned"], s["fish_caught"], s["card_wins"], s["sieges_won"], s["play_time"]]

func reset_stats() -> void:
	kills = 0
	quests_done = 0
	gold_earned = 0
	fish_caught = 0
	card_wins = 0
	sieges_won = 0
	play_time = 0.0
	save_stats()

func save_stats() -> void:
	var data: Dictionary = get_stats()
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_stats() -> bool:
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
	kills = int(d.get("kills", 0))
	quests_done = int(d.get("quests_done", 0))
	gold_earned = int(d.get("gold_earned", 0))
	fish_caught = int(d.get("fish_caught", 0))
	card_wins = int(d.get("card_wins", 0))
	sieges_won = int(d.get("sieges_won", 0))
	play_time = float(d.get("play_time", 0.0))
	return true
extends Node
## Endgame closing screen and credits.

var ending: String = ""
var closing_screen: bool = false
var credits: Array = []
var credits_page: Array = []
var continue_open_world: bool = false
var can_continue: bool = false
var open_world_available: bool = false
var ending_saved: bool = false
var saved: bool = false
const SAVE_PATH := "user://endgame.json"

func trigger(ending_name: String = "") -> void:
	ending = ending_name
	closing_screen = true
	credits = ["A Song of Iron and Ash", "The Regent has fallen.", "Thank you for playing."]
	credits_page = credits.duplicate()
	ending_saved = true
	saved = true
	save_state()

func start(ending_name: String = "") -> void:
	trigger(ending_name)

func show_closing() -> void:
	closing_screen = true
	save_state()

func show_closing_screen() -> void:
	show_closing()

func show_credits() -> void:
	if credits.is_empty():
		credits = ["A Song of Iron and Ash", "Thank you for playing."]
	credits_page = credits.duplicate()
	save_state()

func continue_game() -> void:
	continue_open_world = true
	can_continue = true
	open_world_available = true
	save_state()

func continue_after_end() -> void:
	continue_game()

func keep_playing() -> void:
	continue_game()

func has_closing_screen() -> bool:
	return closing_screen

func has_credits() -> bool:
	return not credits.is_empty()

func save_state() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"ending": ending,
			"closing_screen": closing_screen,
			"credits": credits,
			"credits_page": credits_page,
			"continue_open_world": continue_open_world,
			"can_continue": can_continue,
			"open_world_available": open_world_available,
			"ending_saved": ending_saved,
			"saved": saved,
		}))
		f.close()

func load_state() -> bool:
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
	ending = str(d.get("ending", ending))
	closing_screen = bool(d.get("closing_screen", closing_screen))
	credits = d.get("credits", credits)
	credits_page = d.get("credits_page", credits_page)
	continue_open_world = bool(d.get("continue_open_world", continue_open_world))
	can_continue = bool(d.get("can_continue", can_continue))
	open_world_available = bool(d.get("open_world_available", open_world_available))
	ending_saved = bool(d.get("ending_saved", ending_saved))
	saved = bool(d.get("saved", saved))
	return true
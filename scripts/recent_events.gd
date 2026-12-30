extends Node
## Recent events journal (last 10).

const MAX_EVENTS: int = 10
const SAVE_PATH := "user://recent_events.json"

var events: Array = []

func _ready() -> void:
	load_events()

func add_event(text: String) -> void:
	events.append(text)
	while events.size() > MAX_EVENTS:
		events.pop_front()
	save_events()

func clear_events() -> void:
	events.clear()
	save_events()

func get_events() -> Array:
	return events.duplicate()

func save_events() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(events))
		f.close()

func load_events() -> bool:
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
	if typeof(d) != TYPE_ARRAY:
		return false
	events = d.duplicate()
	return true

func reset() -> void:
	events.clear()
	save_events()
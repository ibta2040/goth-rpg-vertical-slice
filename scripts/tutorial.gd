extends Node
## First-time tutorial. Runs once per save and never again after it is finished.

const STEPS: Array = ["move", "attack", "dodge", "talk", "journal", "map", "shop"]
const PROMPTS: Dictionary = {
	"move": "Use WASD to move",
	"attack": "Use left click to attack",
	"dodge": "Use Ctrl to dodge",
	"talk": "Use E to talk",
	"journal": "Open the journal with J",
	"map": "Open the map with M",
	"shop": "Use E at a shop to buy",
}
const SAVE_PATH: String = "user://tutorial.json"

var active: bool = false
var finished: bool = false
var current_save: String = ""
var completed: Array = []

func _ready() -> void:
	load_state()

func steps() -> Array:
	return STEPS.duplicate()

func step_count() -> int:
	return STEPS.size()

func has_step(step: String) -> bool:
	return STEPS.has(step)

func prompt_for(step: String) -> String:
	return str(PROMPTS.get(step, ""))

func begin(save_id: String = "default") -> bool:
	current_save = save_id
	if finished:
		active = false
		completed.clear()
		return false
	active = true
	completed.clear()
	return true

func is_active() -> bool:
	return active

func is_finished() -> bool:
	return finished

func current_index() -> int:
	return completed.size()

func current_step() -> String:
	if not active or completed.size() >= STEPS.size():
		return ""
	return str(STEPS[completed.size()])

func completed_steps() -> Array:
	return completed.duplicate()

func complete_step(step: String) -> bool:
	if not active:
		return false
	if current_step() != step:
		return false
	completed.append(step)
	if completed.size() >= STEPS.size():
		finished = true
		active = false
		save_state()
	return true

func progress_text() -> String:
	if finished:
		return "Tutorial complete"
	if not active:
		return ""
	var step: String = current_step()
	var idx: int = min(completed.size() + 1, STEPS.size())
	return "Tutorial %d/%d: %s - %s" % [idx, STEPS.size(), step, prompt_for(step)]

func tutorial_text() -> String:
	return progress_text()

func save_state() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"finished": finished, "current_save": current_save, "version": 1}))
	f.close()
	return true

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	finished = bool(json.data.get("finished", false))
	current_save = str(json.data.get("current_save", ""))
	if finished:
		active = false
	return true

func reset() -> void:
	active = false
	finished = false
	current_save = ""
	completed.clear()

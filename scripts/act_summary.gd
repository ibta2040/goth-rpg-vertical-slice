extends Node
## End of act summary screen.

const SAVE_PATH := "user://act_summary.json"

var completed: bool = false
var reward_paid: int = 0
var changes: Array = []
var visible: bool = false

func show_summary(reward: int = 0) -> void:
	completed = true
	reward_paid = reward
	changes = ["The ledger is found.", "The Collector is defeated.", "The noble quarter is safe."]
	visible = true
	save_state()

func summary_text() -> String:
	var lines: Array = ["End of Act", "Reward paid: %d" % reward_paid]
	for c in changes:
		lines.append("- " + str(c))
	if completed:
		lines.append("Status: done")
	return "\n".join(lines)

func reset() -> void:
	completed = false
	reward_paid = 0
	changes.clear()
	visible = false
	save_state()

func save_state() -> void:
	var data: Dictionary = {
		"completed": completed,
		"reward_paid": reward_paid,
		"changes": changes,
		"visible": visible,
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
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
	completed = bool(d.get("completed", false))
	reward_paid = int(d.get("reward_paid", 0))
	changes = d.get("changes", [])
	visible = bool(d.get("visible", false))
	return true
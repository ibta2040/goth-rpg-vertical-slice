extends Node
## Journey page in the journal.

var best_siege_time: float = 0.0
const SAVE_PATH := "user://journey_page.json"

func endings_seen() -> Array:
	var out: Array = []
	if Act3Quests and Act3Quests.current_ending() != "":
		if not out.has(Act3Quests.current_ending()):
			out.append(Act3Quests.current_ending())
	if Endgame and Endgame.ending != "":
		if not out.has(Endgame.ending):
			out.append(Endgame.ending)
	return out

func achievements() -> Array:
	if Achievements:
		return Achievements.unlocked.duplicate()
	return []

func quests_done() -> int:
	if GameManager:
		return GameManager.completed_quests.size()
	return 0

func set_best_siege_time(value: float) -> void:
	best_siege_time = value
	save_state()

func page_text() -> String:
	var lines: Array = ["Journey", "Endings seen: " + str(endings_seen().size())]
	for e in endings_seen():
		lines.append("- " + str(e))
	lines.append("Achievements: " + str(achievements().size()))
	lines.append("Quests done: " + str(quests_done()))
	lines.append("Best siege time: " + str(best_siege_time))
	return "\n".join(lines)

func save_state() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"best_siege_time": best_siege_time, "endings": endings_seen(), "quests_done": quests_done()}))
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
	best_siege_time = float(d.get("best_siege_time", best_siege_time))
	return true
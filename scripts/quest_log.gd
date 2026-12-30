extends Node
## Quest log journal page.

func active_objectives() -> Array:
	var out: Array = []
	if MissingLedger:
		var step: Dictionary = MissingLedger.current_step()
		out.append({"text": str(step.get("title", "No active quest")), "done": false})
		if MissingLedger.current_part == "part1":
			for place in ["market", "docks", "alley"]:
				out.append({"text": "Find page in " + place, "done": MissingLedger.pages_found.has(place)})
		elif MissingLedger.current_part == "part2":
			out.append({"text": "Name the thief", "done": MissingLedger.thief_name != ""})
		elif MissingLedger.current_part == "part3":
			out.append({"text": "Defeat the Collector", "done": MissingLedger.boss_result == "win"})
	if out.is_empty():
		out.append({"text": "No active quest", "done": false})
	return out

func finished_quests() -> Array:
	var out: Array = []
	if GameManager:
		for q in GameManager.completed_quests:
			out.append(str(q))
	return out

func text() -> String:
	var lines: Array = []
	lines.append("Active quest:")
	for o in active_objectives():
		var mark: String = "[x]" if bool(o.get("done", false)) else "[ ]"
		lines.append(mark + " " + str(o.get("text", "")))
	lines.append("Finished:")
	for q in finished_quests():
		lines.append("- " + q)
	return "\n".join(lines)
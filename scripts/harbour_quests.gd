extends Node

const HARBOUR_MAIN_QUESTS: Array = ["Main: Harbour quest 1", "Main: Harbour quest 2", "Main: Harbour quest 3"]
const HARBOUR_SIDE_QUESTS: Array = ["Side: Harbour side 1", "Side: Harbour side 2", "Side: Harbour side 3", "Side: Harbour side 4"]
const HARBOUR_ENDINGS: Array = ["harbour_peace", "harbour_takeover"]
const HARBOUR_QUESTS: Dictionary = {
	"Main: Harbour quest 1": {"type": "main", "giver": "the harbour master", "finisher": "the captain", "objective": "Inspect the harbour warehouse."},
	"Main: Harbour quest 2": {"type": "main", "giver": "the captain", "finisher": "the smuggler", "objective": "Break the smuggling ring."},
	"Main: Harbour quest 3": {"type": "main", "giver": "the harbour master", "finisher": "the player", "objective": "Choose the harbour fate."},
	"Side: Harbour side 1": {"type": "side", "giver": "the fisherman", "finisher": "the fisherman", "objective": "Catch three fish."},
	"Side: Harbour side 2": {"type": "side", "giver": "the crane operator", "finisher": "the crane operator", "objective": "Lift the cargo."},
	"Side: Harbour side 3": {"type": "side", "giver": "the tavern keeper", "finisher": "the tavern keeper", "objective": "Serve the guests."},
	"Side: Harbour side 4": {"type": "side", "giver": "the guard", "finisher": "the guard", "objective": "Patrol the pier."},
}

func start_quest(quest_name: String) -> bool:
	if not HARBOUR_QUESTS.has(quest_name):
		return false
	return GameManager.start_quest(quest_name)

func finish_quest(quest_name: String) -> bool:
	if not HARBOUR_QUESTS.has(quest_name):
		return false
	return GameManager.finish_quest(quest_name)

func get_quest_line(quest_name: String, line_kind: String) -> String:
	if not HARBOUR_QUESTS.has(quest_name):
		return ""
	var q: Dictionary = HARBOUR_QUESTS[quest_name]
	return str(q.get(line_kind, ""))

func main_done() -> bool:
	for q in HARBOUR_MAIN_QUESTS:
		if not GameManager.completed_quests.has(q):
			return false
	return true

func make_choice(choice: String) -> bool:
	if choice == "peace" or choice == "takeover":
		return true
	return false

func can_choose_ending(ending: String) -> bool:
	if not HARBOUR_ENDINGS.has(ending):
		return false
	if not main_done():
		return false
	return true

func trigger_ending(ending: String) -> String:
	if not can_choose_ending(ending):
		return ""
	GameManager.ending_choice = ending
	GameManager.ending_scene = ending
	return ending
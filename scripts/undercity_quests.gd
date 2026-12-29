extends Node
## Undercity quest data and logic, delegated from GameManager.

const UNDERCITY_MAIN_QUESTS: Array = ["Main: Prison quest 1", "Main: Prison quest 2", "Main: Prison quest 3", "Main: Prison quest 4"]
const UNDERCITY_SIDE_QUESTS: Array = ["Side: Undercity side 1", "Side: Undercity side 2", "Side: Undercity side 3", "Side: Undercity side 4"]
const UNDERCITY_ENDINGS: Array = ["expose_warden", "take_warden_place", "burn_ledgers"]
const UNDERCITY_QUESTS: Dictionary = {
	"Main: Prison quest 1": {"type": "main", "giver": "the prisoner", "finisher": "the guard", "start_line": "The prisoner: Free me and I will name who sold the quarter.", "objective": "Free the prisoner from the cell block.", "finish_line": "The guard: The cell is open. The prisoner is free.", "characters": ["the prisoner", "the guard"]},
	"Main: Prison quest 2": {"type": "main", "giver": "the warden", "finisher": "the librarian", "start_line": "The warden: Find who sold the quarter to the losing house.", "objective": "Trace the sale of the quarter.", "finish_line": "The librarian: The ledger names the seller. The warden has his answer.", "characters": ["the warden", "the librarian"]},
	"Main: Prison quest 3": {"type": "main", "giver": "the smuggler", "finisher": "the captain", "start_line": "The smuggler: The ring runs through the sewers. Follow the trail.", "objective": "Trace the smuggling ring through the sewers.", "finish_line": "The captain: The ring is broken. The sewers are clear.", "characters": ["the smuggler", "the captain"]},
	"Main: Prison quest 4": {"type": "main", "giver": "the warden", "finisher": "the prisoner", "start_line": "The warden: Choose now: expose me, take my place, or burn the ledgers.", "objective": "Make the final choice in the prison.", "finish_line": "The choice is made. The prison falls quiet.", "characters": ["the warden", "the prisoner"]},
	"Side: Undercity side 1": {"type": "side", "giver": "the jailer", "finisher": "the rat catcher", "start_line": "The jailer: Rats swarm the tunnels. The rat catcher needs help.", "objective": "Clear the rat swarm in the sewers.", "finish_line": "The rat catcher: The tunnels are clear. The jailer thanks you.", "characters": ["the jailer", "the rat catcher"]},
	"Side: Undercity side 2": {"type": "side", "giver": "the pump keeper", "finisher": "the engineer", "start_line": "The pump keeper: The pump is broken. The engineer has the tools.", "objective": "Repair the pump in the pump room.", "finish_line": "The engineer: The pump runs. The pump keeper is relieved.", "characters": ["the pump keeper", "the engineer"]},
	"Side: Undercity side 3": {"type": "side", "giver": "the chaplain", "finisher": "the acolyte", "start_line": "The chaplain: The chapel needs light. The acolyte has the candle.", "objective": "Light the chapel lantern.", "finish_line": "The acolyte: The chapel glows. The chaplain smiles.", "characters": ["the chaplain", "the acolyte"]},
	"Side: Undercity side 4": {"type": "side", "giver": "the companion", "finisher": "Lyra", "start_line": "Lyra: I can slip past the guards. Let me scout the prison.", "objective": "Complete an undercity side quest to unlock the companion ability.", "finish_line": "Lyra: The prison is mapped. My ability is ready.", "characters": ["Lyra"], "unlocks_ability": true},
}

func start_quest(quest_name: String) -> bool:
	if not UNDERCITY_QUESTS.has(quest_name):
		return false
	if not GameManager.start_quest(quest_name):
		return false
	if not UndercityState.undercity_quests_started.has(quest_name):
		UndercityState.undercity_quests_started.append(quest_name)
	var q: Dictionary = UNDERCITY_QUESTS[quest_name]
	if q.get("unlocks_ability", false):
		GameManager.companion_ability_unlocked = true
	UndercityState.save_state()
	return true

func finish_quest(quest_name: String) -> bool:
	if not UNDERCITY_QUESTS.has(quest_name):
		return false
	if not GameManager.finish_quest(quest_name):
		return false
	if not UndercityState.undercity_quests_finished.has(quest_name):
		UndercityState.undercity_quests_finished.append(quest_name)
	var q: Dictionary = UNDERCITY_QUESTS[quest_name]
	if q.get("unlocks_ability", false):
		GameManager.companion_ability_unlocked = true
	if not GameManager.fast_travel_unlocked.has("Undercity"):
		GameManager.fast_travel_unlocked.append("Undercity")
		if not UndercityState.fast_travel_unlocked.has("Undercity"):
			UndercityState.fast_travel_unlocked.append("Undercity")
	UndercityState.save_state()
	return true

func get_quest_line(quest_name: String, line_kind: String) -> String:
	if not UNDERCITY_QUESTS.has(quest_name):
		return ""
	var q: Dictionary = UNDERCITY_QUESTS[quest_name]
	return str(q.get(line_kind, ""))

func journal_hint(quest_name: String) -> String:
	if not UNDERCITY_QUESTS.has(quest_name):
		return ""
	return str(UNDERCITY_QUESTS[quest_name].get("objective", "Finish this quest."))

func main_done() -> bool:
	for q in UNDERCITY_MAIN_QUESTS:
		if not GameManager.completed_quests.has(q):
			return false
	return true

func make_choice(choice: String) -> bool:
	if choice == "expose" or choice == "take_place" or choice == "burn":
		UndercityState.undercity_decision = choice
		UndercityState.save_state()
		return true
	return false

func can_choose_ending(ending: String) -> bool:
	if not UNDERCITY_ENDINGS.has(ending):
		return false
	if not main_done():
		return false
	if ending == "expose_warden":
		return UndercityState.undercity_decision == "expose"
	if ending == "take_warden_place":
		return UndercityState.undercity_decision == "take_place"
	if ending == "burn_ledgers":
		return UndercityState.undercity_decision == "burn"
	return false

func trigger_ending(ending: String) -> String:
	if not can_choose_ending(ending):
		return ""
	GameManager.ending_choice = ending
	GameManager.ending_scene = ending
	GameManager.main_quest_step = 30
	UndercityState.save_state()
	GameManager.save_game()
	return ending
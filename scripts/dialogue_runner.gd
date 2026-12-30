extends Node
## Runs dialogue choices and applies effects.

var last_effect: Dictionary = {}

func apply(conv_id: String, choice_index: int) -> Dictionary:
	last_effect = {}
	var conv: Dictionary = DialogueData.get_conversation(conv_id)
	if conv.is_empty():
		return last_effect
	var choices: Array = conv.get("choices", [])
	if choice_index < 0 or choice_index >= choices.size():
		return last_effect
	var choice: Dictionary = choices[choice_index]
	last_effect = choice.duplicate()
	var reps: Dictionary = choice.get("reputation", {})
	for d in reps.keys():
		var amt: int = int(reps[d])
		if Reputation and Reputation.DISTRICTS.has(d):
			Reputation.add_score(d, amt)
		elif GameManager and GameManager.reputation.has(d):
			GameManager.reputation[d] = int(GameManager.reputation.get(d, 0)) + amt
	var item: String = str(choice.get("item", ""))
	if item != "" and GameManager:
		GameManager.inventory[item] = int(GameManager.inventory.get(item, 0)) + 1
	return last_effect

func choose(conv_id: String, choice_index: int) -> Dictionary:
	return apply(conv_id, choice_index)

func choice_count(conv_id: String) -> int:
	var conv: Dictionary = DialogueData.get_conversation(conv_id)
	return conv.get("choices", []).size()
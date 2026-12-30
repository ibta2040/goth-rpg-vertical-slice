extends Node
## Dialogue choices for six places.

const CONVERSATIONS: Dictionary = {
	"plaza": {
		"text": "The clerk asks for help.",
		"choices": [
			{"text": "Help", "reputation": {"city_plaza": 5}, "item": ""},
			{"text": "Refuse", "reputation": {"city_plaza": -5}, "item": ""},
			{"text": "Bribe", "reputation": {"city_plaza": -2}, "item": "coin_pouch"},
		],
	},
	"docks": {
		"text": "The sailor needs a hand.",
		"choices": [
			{"text": "Help", "reputation": {"docks": 5}, "item": ""},
			{"text": "Ignore", "reputation": {"docks": -3}, "item": ""},
		],
	},
	"market": {
		"text": "The merchant offers a deal.",
		"choices": [
			{"text": "Buy", "reputation": {"market_temple": 2}, "item": "spice"},
			{"text": "Decline", "reputation": {"market_temple": 0}, "item": ""},
		],
	},
	"noble": {
		"text": "The lord asks a favour.",
		"choices": [
			{"text": "Agree", "reputation": {"noble_quarter": 5}, "item": ""},
			{"text": "Refuse", "reputation": {"noble_quarter": -5}, "item": ""},
		],
	},
	"canteen": {
		"text": "The keeper tells a tale.",
		"choices": [
			{"text": "Listen", "reputation": {"Vane": 3}, "item": ""},
			{"text": "Leave", "reputation": {"Vane": 0}, "item": ""},
		],
	},
	"undercity": {
		"text": "The prisoner whispers.",
		"choices": [
			{"text": "Free", "reputation": {"undercity": 5}, "item": "key"},
			{"text": "Report", "reputation": {"undercity": -5}, "item": ""},
		],
	},
}

func conversation_ids() -> Array:
	return CONVERSATIONS.keys()

func get_conversation(id: String) -> Dictionary:
	if CONVERSATIONS.has(id):
		return CONVERSATIONS[id]
	return {}
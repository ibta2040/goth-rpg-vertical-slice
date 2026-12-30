extends Node
## Finale endings: three new endings plus every earlier ending stays valid.

const NEW_ENDINGS: Array = ["abbey_dawn", "tide_throne", "sunken_crown"]
const EARLIER_ENDINGS: Array = [
	"vane", "krell", "morren", "kael",
	"temple_bless", "temple_claim",
	"noble_vane", "noble_krell", "noble_morren", "noble_peace",
	"harbour_peace", "harbour_takeover",
	"expose_warden", "take_warden_place", "burn_ledgers",
	"counting_house", "docks_union", "old_guard",
]
const ENDING_LINES: Dictionary = {
	"abbey_dawn": "The abbey doors open at dawn. The tide people keep their vows.",
	"tide_throne": "The harbour claims the crown. Ships rule from the drowned throne.",
	"sunken_crown": "The old crown rises from the water. The city kneels to the bell.",
}
const FACTION_ENDINGS: Dictionary = {
	"abbey": "abbey_dawn",
	"harbour": "tide_throne",
	"crown": "sunken_crown",
}

var active_ending: String = ""
var unlocked_endings: Array = []

func new_endings() -> Array:
	return NEW_ENDINGS.duplicate()

func new_ending_count() -> int:
	return NEW_ENDINGS.size()

func earlier_endings() -> Array:
	return EARLIER_ENDINGS.duplicate()

func earlier_ending_count() -> int:
	return EARLIER_ENDINGS.size()

func all_endings() -> Array:
	var out: Array = EARLIER_ENDINGS.duplicate()
	for e in NEW_ENDINGS:
		if not out.has(e):
			out.append(e)
	return out

func has_ending(ending_name: String) -> bool:
	return all_endings().has(ending_name)

func is_new_ending(ending_name: String) -> bool:
	return NEW_ENDINGS.has(ending_name)

func ending_for_faction(faction: String) -> String:
	return str(FACTION_ENDINGS.get(faction, ""))

func set_active_ending(ending_name: String) -> bool:
	if not has_ending(ending_name):
		return false
	active_ending = ending_name
	if not unlocked_endings.has(ending_name):
		unlocked_endings.append(ending_name)
	if GameManager:
		GameManager.ending_choice = ending_name
		GameManager.ending_scene = ending_name
	return true

func resolve_ending(choice: String) -> String:
	if not has_ending(choice):
		return ""
	return choice

func ending_line(ending_name: String) -> String:
	return str(ENDING_LINES.get(ending_name, ""))

func keeps_earlier_endings() -> bool:
	for e in EARLIER_ENDINGS:
		if not all_endings().has(e):
			return false
	return true

func reset() -> void:
	active_ending = ""
	unlocked_endings.clear()

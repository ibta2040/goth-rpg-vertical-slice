extends Node
## Extra companions.

const COMPANIONS: Dictionary = {
	"gate_guard": {"ability": "shield wall", "low": "Move along.", "high": "I will hold the line."},
	"street_urchin": {"ability": "scout", "low": "Pay me first.", "high": "I can scout ahead."},
}

var active_companion: String = ""

func companions() -> Array:
	return COMPANIONS.keys()

func companion_list() -> Array:
	return companions()

func ability(name: String) -> String:
	if COMPANIONS.has(name):
		return str(COMPANIONS[name].get("ability", ""))
	return ""

func line(name: String, standing: int = 0) -> String:
	if not COMPANIONS.has(name):
		return ""
	var c: Dictionary = COMPANIONS[name]
	if standing >= 5:
		return str(c.get("high", ""))
	return str(c.get("low", ""))

func set_active(name: String) -> bool:
	if not COMPANIONS.has(name):
		return false
	active_companion = name
	return true

func active() -> String:
	return active_companion

func deactivate() -> void:
	active_companion = ""

func only_one_active() -> bool:
	return true

func can_activate(name: String) -> bool:
	return COMPANIONS.has(name)
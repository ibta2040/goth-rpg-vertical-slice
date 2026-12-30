extends Node
## Extra companions.

const COMPANIONS: Dictionary = {
	"gate_guard": {"ability": "shield wall", "low": "Move along.", "high": "I will hold the line."},
	"street_urchin": {"ability": "scout", "low": "Pay me first.", "high": "I can scout ahead."},
	"lantern_scout": {"ability": "scout", "low": "I watch the row.", "high": "I know every alley."},
	"estate_guard": {"ability": "shield wall", "low": "Post me at the gate.", "high": "The estate is safe."},
}

const RECRUIT_QUESTS: Dictionary = {
	"lantern_scout": "Recruit the lantern scout",
	"estate_guard": "Recruit the estate guard",
}

const MAX_GROWTH: int = 2

var active_companion: String = ""
var recruited: Array = []
var growth_levels: Dictionary = {}

func _ready() -> void:
	for c in COMPANIONS.keys():
		if not growth_levels.has(c):
			growth_levels[c] = 0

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

func new_companion_count() -> int:
	return 2

func recruit_quest(name: String) -> String:
	if not RECRUIT_QUESTS.has(name):
		return ""
	return str(RECRUIT_QUESTS[name])

func recruit(name: String) -> bool:
	if not COMPANIONS.has(name):
		return false
	if recruited.has(name):
		return true
	recruited.append(name)
	if not growth_levels.has(name):
		growth_levels[name] = 0
	return true

func is_recruited(name: String) -> bool:
	return recruited.has(name)

func growth_level(name: String) -> int:
	if not growth_levels.has(name):
		growth_levels[name] = 0
	return int(growth_levels[name])

func grow(name: String) -> bool:
	if not COMPANIONS.has(name):
		return false
	if not recruited.has(name):
		return false
	var level: int = growth_level(name)
	if level >= MAX_GROWTH:
		return false
	growth_levels[name] = level + 1
	return true

func max_growth() -> int:
	return MAX_GROWTH

func reset() -> void:
	recruited.clear()
	for c in COMPANIONS.keys():
		growth_levels[c] = 0
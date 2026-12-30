extends Node
## House war factions and standing.

const FACTIONS: Array = ["counting_house", "docks_union", "old_guard"]

const LEADERS: Dictionary = {
	"counting_house": "Countess Vane",
	"docks_union": "Dockmaster Krell",
	"old_guard": "Captain Morren",
}

const INTROS: Dictionary = {
	"counting_house": "Money keeps the city alive.",
	"docks_union": "Workers keep the docks alive.",
	"old_guard": "Order keeps everyone alive.",
}

const DEMANDS: Dictionary = {
	"counting_house": "Lower the city debt.",
	"docks_union": "Raise worker pay.",
	"old_guard": "Enforce the curfew.",
}

var standing: Dictionary = {
	"counting_house": 0,
	"docks_union": 0,
	"old_guard": 0,
}

func factions() -> Array:
	return FACTIONS

func leader(faction: String) -> String:
	return str(LEADERS.get(faction, ""))

func intro(faction: String) -> String:
	return str(INTROS.get(faction, ""))

func demand(faction: String) -> String:
	return str(DEMANDS.get(faction, ""))

func get_standing(faction: String) -> int:
	if not standing.has(faction):
		standing[faction] = 0
	return int(standing[faction])

func add_standing(faction: String, amount: int) -> void:
	if not FACTIONS.has(faction):
		return
	if not standing.has(faction):
		standing[faction] = 0
	standing[faction] = int(standing[faction]) + amount

func rank(faction: String) -> int:
	var s: int = get_standing(faction)
	if s < 0:
		return 0
	if s < 10:
		return 1
	return 2

func shop_multiplier(faction: String) -> float:
	if rank(faction) == 2:
		return 0.85
	if rank(faction) == 0:
		return 1.15
	return 1.0

func guard_tolerance(faction: String) -> int:
	return get_standing(faction)

func perk(faction: String) -> String:
	match faction:
		"counting_house":
			return "cheaper shops"
		"docks_union":
			return "free fast travel"
		"old_guard":
			return "higher wanted tolerance"
	return ""
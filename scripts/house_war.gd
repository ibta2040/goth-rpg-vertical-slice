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

const REWARDS: Dictionary = {
	"counting_house": "counting_house_seal",
	"docks_union": "docks_union_charm",
	"old_guard": "old_guard_medal",
}

const MAX_STANDING: int = 10
const SAVE_PATH := "user://faction_endgame.json"

var standing: Dictionary = {
	"counting_house": 0,
	"docks_union": 0,
	"old_guard": 0,
}

var claimed_rewards: Array = []
var meetings_played: Array = []

func _ready() -> void:
	load_state()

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

func max_standing() -> int:
	return MAX_STANDING

func faction_endgame_available(faction: String) -> bool:
	if not FACTIONS.has(faction):
		return false
	return get_standing(faction) >= MAX_STANDING

func endgame_available(faction: String) -> bool:
	return faction_endgame_available(faction)

func reward_item(faction: String) -> String:
	if not REWARDS.has(faction):
		return ""
	return str(REWARDS[faction])

func unique_reward(faction: String) -> String:
	return reward_item(faction)

func claim_faction_reward(faction: String) -> bool:
	if not faction_endgame_available(faction):
		return false
	if claimed_rewards.has(faction):
		return false
	var item: String = reward_item(faction)
	if item == "":
		return false
	GameManager.inventory[item] = int(GameManager.inventory.get(item, 0)) + 1
	claimed_rewards.append(faction)
	save_state()
	return true

func claim_reward(faction: String) -> bool:
	return claim_faction_reward(faction)

func has_claimed(faction: String) -> bool:
	return claimed_rewards.has(faction)

func play_faction_meeting(faction: String) -> bool:
	if not FACTIONS.has(faction):
		return false
	if not faction_endgame_available(faction):
		return false
	if meetings_played.has(faction):
		return false
	meetings_played.append(faction)
	save_state()
	return true

func meeting_played(faction: String) -> bool:
	return meetings_played.has(faction)

func reset_endgame() -> void:
	claimed_rewards.clear()
	meetings_played.clear()
	save_state()

func save_state() -> void:
	var data: Dictionary = {"claimed": claimed_rewards.duplicate(), "meetings": meetings_played.duplicate()}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return true
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	var raw_c = d.get("claimed", [])
	claimed_rewards.clear()
	if typeof(raw_c) == TYPE_ARRAY:
		for x in raw_c:
			claimed_rewards.append(str(x))
	var raw_m = d.get("meetings", [])
	meetings_played.clear()
	if typeof(raw_m) == TYPE_ARRAY:
		for x in raw_m:
			meetings_played.append(str(x))
	return true
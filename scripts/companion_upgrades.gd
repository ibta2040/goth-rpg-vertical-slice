extends Node
## Companion upgrades: each of the four companions gets one new ability and
## one new gear slot with three tiers, saved with the save file.

const SAVE_PATH: String = "user://companion_upgrades.json"
const COMPANIONS: Array = ["lyra", "rivercamp", "lantern_scout", "estate_guard"]
const ABILITIES: Dictionary = {
	"lyra": {"ability": "Moonlit Volley", "cooldown": 12.0, "power": 18.0},
	"rivercamp": {"ability": "Tidal Ferry", "cooldown": 15.0, "power": 10.0},
	"lantern_scout": {"ability": "Lantern Flare", "cooldown": 10.0, "power": 14.0},
	"estate_guard": {"ability": "Gate Bulwark", "cooldown": 14.0, "power": 8.0},
}
const GEAR_SLOT: String = "relic"
const GEAR_TIERS: Array = ["bronze", "silver", "gold"]
const TIER_BONUSES: Array = [0, 5, 10, 18]

var unlocked: Dictionary = {
	"lyra": false, "rivercamp": false, "lantern_scout": false, "estate_guard": false,
}
var gear_tiers: Dictionary = {
	"lyra": 0, "rivercamp": 0, "lantern_scout": 0, "estate_guard": 0,
}

func reset() -> void:
	for id in COMPANIONS:
		unlocked[id] = false
		gear_tiers[id] = 0

func companion_count() -> int:
	return COMPANIONS.size()

func companions() -> Array:
	return COMPANIONS.duplicate()

func has_companion(id: String) -> bool:
	return COMPANIONS.has(id)

func new_ability(id: String) -> String:
	if not ABILITIES.has(id):
		return ""
	return str(ABILITIES[id].get("ability", ""))

func ability_cooldown(id: String) -> float:
	if not ABILITIES.has(id):
		return 0.0
	return float(ABILITIES[id].get("cooldown", 0.0))

func ability_power(id: String) -> float:
	if not ABILITIES.has(id):
		return 0.0
	return float(ABILITIES[id].get("power", 0.0))

func unlock_ability(id: String) -> bool:
	if not has_companion(id) or bool(unlocked.get(id, false)):
		return false
	unlocked[id] = true
	save_state()
	return true

func is_unlocked(id: String) -> bool:
	return has_companion(id) and bool(unlocked.get(id, false))

func gear_slot(id: String) -> String:
	if not has_companion(id):
		return ""
	return GEAR_SLOT

func gear_slot_count() -> int:
	return 1

func tier_names() -> Array:
	return GEAR_TIERS.duplicate()

func max_gear_tier() -> int:
	return GEAR_TIERS.size()

func gear_tier(id: String) -> int:
	if not has_companion(id):
		return 0
	return int(gear_tiers.get(id, 0))

func tier_name(id: String) -> String:
	var tier: int = gear_tier(id)
	if tier <= 0 or tier > GEAR_TIERS.size():
		return "none"
	return str(GEAR_TIERS[tier - 1])

func gear_bonus(id: String) -> int:
	return int(TIER_BONUSES[gear_tier(id)])

func upgrade_gear(id: String) -> bool:
	if not has_companion(id) or gear_tier(id) >= GEAR_TIERS.size():
		return false
	gear_tiers[id] = gear_tier(id) + 1
	save_state()
	return true

func total_gear_bonus() -> int:
	var total: int = 0
	for id in COMPANIONS:
		total += gear_bonus(id)
	return total

func save_state() -> bool:
	var data: Dictionary = {
		"save_version": 1,
		"unlocked": unlocked.duplicate(),
		"gear_tiers": gear_tiers.duplicate(),
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	return true

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = json.data
	var raw_u = d.get("unlocked", {})
	if typeof(raw_u) == TYPE_DICTIONARY:
		for id in COMPANIONS:
			unlocked[id] = bool(raw_u.get(id, false))
	var raw_g = d.get("gear_tiers", {})
	if typeof(raw_g) == TYPE_DICTIONARY:
		for id in COMPANIONS:
			gear_tiers[id] = clampi(int(raw_g.get(id, 0)), 0, GEAR_TIERS.size())
	return true

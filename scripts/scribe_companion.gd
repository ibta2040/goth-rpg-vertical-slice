extends Node
const SAVE_PATH: String = "user://scribe_companion.json"
const COMPANION_NAME: String = "The Scribe"
const ABILITY_NAME: String = "Ink Ward"
const ABILITY_ID: String = "scribe_ink_ward"
const MAX_GROWTH: int = 2
const LOYALTY_HIGH: int = 5
const GROWTH_NAMES: Array = ["Apprentice Scribe", "Court Scribe", "Royal Chronicler"]
const RECRUIT_QUEST: String = "Ink and Ledger"
const RECRUIT_STEPS: Array = ["Find the Scribe in the Royal Library", "Recover the missing court ledger", "Bring the ledger to the Scribe"]
const REWARD_COIN: int = 20
const REWARD_ITEM: String = "scribes_quill"
const ROOMS: Array = ["GreatGate", "LongHall", "CouncilChamber", "Kitchens", "Courtyard", "RoyalLibrary", "Solar", "ServantStair", "ThroneRoom"]
const BANTER: Dictionary = {
	"GreatGate": {"low": "Keep your pass ready. The gate guards count every breath.", "high": "Stand tall. I will record this gate opening for the chronicle."},
	"LongHall": {"low": "Long hall, longer debts. Watch who bows too low.", "high": "Every banner here tells a story. I will write yours kindly."},
	"CouncilChamber": {"low": "Mind the decree desk. Ink outlives kings.", "high": "Your decrees are neat as a prayer book. The court is listening."},
	"Kitchens": {"low": "The cooks know more than the council. Eat something first.", "high": "A warm loaf for my patron. The kitchen gossip is free."},
	"Courtyard": {"low": "Open sky, open knives. Stay near the walls.", "high": "The courtyard is quiet today. A good page for a quiet oath."},
	"RoyalLibrary": {"low": "This is where I belong. Try not to breathe on the ledgers.", "high": "My library pass is yours too. Ask me for any sealed record."},
	"Solar": {"low": "Ladies and stewards smile here. Read the margins, not the words.", "high": "I noted every pause in their petitions. Ask, and I will share."},
	"ServantStair": {"low": "Whispers travel far on these steps. Keep your voice low.", "high": "The stairwell keeps no secrets from me now."},
	"ThroneRoom": {"low": "The throne is empty. That never means the room is safe.", "high": "When the Lord Protector falls, I will write the last line myself."},
}
var recruited: bool = false
var loyalty: int = 0
var growth: int = 0
var recruit_step: int = 0
var recruit_quest_active: bool = false
var ability_cooldown: float = 0.0
var current_room: String = ""
var attached_huds: Dictionary = {}
var banter_label: Label = null
func _ready() -> void:
	load_state()
func attach(game: Node) -> void:
	if game == null or attached_huds.has(game.get_instance_id()):
		return
	var hud = game.get_node_or_null("HUD")
	if hud == null:
		return
	attached_huds[game.get_instance_id()] = true
	if hud.has_node("CompanionBanterLabel"):
		return
	banter_label = Label.new()
	banter_label.name = "CompanionBanterLabel"
	banter_label.visible = false
	banter_label.position = Vector2(16, 560)
	banter_label.size = Vector2(760, 44)
	banter_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	banter_label.modulate = Color(0.85, 0.92, 1.0)
	hud.add_child(banter_label)
	refresh_banter_ui()
func tick(delta: float) -> void:
	if ability_cooldown > 0.0:
		ability_cooldown = maxf(0.0, ability_cooldown - delta)
func companion_name() -> String:
	return COMPANION_NAME
func is_recruited() -> bool:
	return recruited
func recruit_quest_name() -> String:
	return RECRUIT_QUEST
func recruit_quest_steps() -> Array:
	return RECRUIT_STEPS.duplicate()
func recruit_step_count() -> int:
	return RECRUIT_STEPS.size()
func start_recruit_quest() -> bool:
	if recruited or recruit_quest_active:
		return false
	recruit_quest_active = true
	recruit_step = 0
	var qn: String = "Side: " + RECRUIT_QUEST
	if not GameManager.active_quests.has(qn):
		GameManager.active_quests.append(qn)
	save_state()
	return true
func advance_recruit_quest() -> bool:
	if not recruit_quest_active or recruit_step >= RECRUIT_STEPS.size():
		return false
	recruit_step += 1
	save_state()
	return true
func complete_recruit_quest() -> bool:
	if recruited:
		return false
	if not recruit_quest_active:
		start_recruit_quest()
	while recruit_step < RECRUIT_STEPS.size():
		recruit_step += 1
	recruited = true
	recruit_quest_active = false
	GameManager.coin += REWARD_COIN
	GameManager.inventory[REWARD_ITEM] = int(GameManager.inventory.get(REWARD_ITEM, 0)) + 1
	var qn: String = "Side: " + RECRUIT_QUEST
	GameManager.active_quests.erase(qn)
	if not GameManager.completed_quests.has(qn):
		GameManager.completed_quests.append(qn)
	refresh_banter_ui()
	save_state()
	return true
func recruit() -> bool:
	if recruited:
		return true
	recruited = true
	recruit_quest_active = false
	refresh_banter_ui()
	save_state()
	return true
func ability_name() -> String:
	return ABILITY_NAME
func ability_id() -> String:
	return ABILITY_ID
func ability_unlocked() -> bool:
	return recruited
func ability_power() -> float:
	return 1.0 + 0.25 * float(growth)
func ability_cooldown_left() -> float:
	return ability_cooldown
func trigger_ability() -> bool:
	if not recruited or ability_cooldown > 0.0:
		return false
	ability_cooldown = maxf(1.0, 20.0 - 2.0 * float(growth))
	save_state()
	return true
func max_growth() -> int:
	return MAX_GROWTH
func growth_level() -> int:
	return growth
func growth_title() -> String:
	return str(GROWTH_NAMES[clampi(growth, 0, GROWTH_NAMES.size() - 1)])
func grow() -> bool:
	if not recruited or growth >= MAX_GROWTH:
		return false
	growth += 1
	save_state()
	return true
func loyalty_value() -> int:
	return loyalty
func add_loyalty(amount: int) -> int:
	loyalty = max(0, loyalty + amount)
	save_state()
	return loyalty
func is_high_loyalty() -> bool:
	return loyalty >= LOYALTY_HIGH
func banter_rooms() -> Array:
	return ROOMS.duplicate()
func has_banter(room_name: String) -> bool:
	return BANTER.has(room_name)
func banter_for(room_name: String) -> String:
	if not recruited or not BANTER.has(room_name):
		return ""
	var entry: Dictionary = BANTER[room_name]
	return str(entry.get("high", "")) if is_high_loyalty() else str(entry.get("low", ""))
func banter_low(room_name: String) -> String:
	return str(BANTER.get(room_name, {}).get("low", ""))
func banter_high(room_name: String) -> String:
	return str(BANTER.get(room_name, {}).get("high", ""))
func distinct_banter_count() -> int:
	var seen: Dictionary = {}
	for r in ROOMS:
		for k in ["low", "high"]:
			var t: String = str(BANTER.get(r, {}).get(k, ""))
			if t != "":
				seen[t] = true
	return seen.size()
func enter_room(room_name: String) -> String:
	current_room = room_name if ROOMS.has(room_name) else ""
	refresh_banter_ui()
	return banter_for(current_room)
func banter_text() -> String:
	if banter_label != null and banter_label.visible:
		return banter_label.text
	return banter_for(current_room)
func refresh_banter_ui() -> void:
	if banter_label == null:
		return
	var line: String = banter_for(current_room)
	banter_label.visible = line != ""
	banter_label.text = (COMPANION_NAME + ": " + line) if line != "" else ""
func reset() -> void:
	recruited = false
	loyalty = 0
	growth = 0
	recruit_step = 0
	recruit_quest_active = false
	ability_cooldown = 0.0
	current_room = ""
	refresh_banter_ui()
	save_state()
func save_state() -> bool:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({
		"save_version": 1,
		"recruited": recruited,
		"loyalty": loyalty,
		"growth": growth,
		"recruit_step": recruit_step,
		"recruit_quest_active": recruit_quest_active,
	}))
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
	apply_saved(json.data)
	return true
func apply_saved(d: Dictionary) -> void:
	recruited = bool(d.get("recruited", false))
	loyalty = max(0, int(d.get("loyalty", 0)))
	growth = clampi(int(d.get("growth", 0)), 0, MAX_GROWTH)
	recruit_step = clampi(int(d.get("recruit_step", 0)), 0, RECRUIT_STEPS.size())
	recruit_quest_active = bool(d.get("recruit_quest_active", false))
	refresh_banter_ui()

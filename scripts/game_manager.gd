extends Node

var master_volume: float = 0.8
var music_volume: float = 0.8
var sfx_volume: float = 0.8
var mouse_sensitivity: float = 1.0

# Player stats
var player_name: String = "Kael"
var health: float = 100.0
var max_health: float = 100.0
var stamina: float = 100.0
var max_stamina: float = 100.0
var level: int = 1
var xp: int = 0
var coin: int = 50

# Economy upgrades
var weapon_bonus: int = 0
var armor_bonus: int = 0
var weapon_level: int = 0
var armor_level: int = 0

# Inventory
var inventory: Dictionary = {"sword": 1, "potion": 2, "food": 1}

# Quest log
var active_quests: Array = []
var completed_quests: Array = []
var failed_quests: Array = []

# Timed quest
var timed_quest_active: bool = false
var timed_quest_timer: float = 0.0
var fast_travel_unlocked: Array = []

# Houses reputation: Vane, Krell, Morren
var reputation: Dictionary = {"Vane": 0, "Krell": 0, "Morren": 0}

# Wanted level (0-5)
var wanted_level: int = 0
var wanted_timer: float = 0.0

# Main quest progress
var main_quest_step: int = 0
var ending_choice: String = ""
var save_version: int = 2
var game_version: String = "v0.7"
var difficulty: String = "Normal"
var last_load_message: String = ""
var companion_name: String = "Lyra"
var companion_quest_step: int = 0
var companion_ability_unlocked: bool = false
var ending_scene: String = ""
var save_slots: Array = [false, false, false]

# Market Temple quarter state
const MARKET_TEMPLE_MAIN_QUESTS: Array = ["Main: Temple quest 1", "Main: Temple quest 2", "Main: Temple quest 3"]
const MARKET_TEMPLE_SIDE_QUESTS: Array = ["Side: Temple side 1", "Side: Temple side 2", "Side: Temple side 3", "Side: Temple side 4"]
const MARKET_TEMPLE_ENDINGS: Array = ["temple_bless", "temple_claim"]
const OLD_ENDINGS: Array = ["vane", "krell", "morren", "kael"]
const MARKET_TEMPLE_QUESTS: Dictionary = {
	"Main: Temple quest 1": {
		"type": "main",
		"giver": "Sadif Rahman",
		"finisher": "the warden",
		"start_line": "Sadif Rahman: The temple relic is gone. Tisha Chowdhury saw it last near the shrine, and Jalal and Nupur guard the gate. Ask the warden where the relic went.",
		"objective": "Find the warden at the temple and ask about the missing relic.",
		"finish_line": "The warden: The relic is safe in the vault. Tisha Chowdhury and Jalal can rest easy now.",
		"characters": ["Sadif Rahman", "Tisha Chowdhury", "the warden", "Jalal", "Nupur"],
	},
	"Main: Temple quest 2": {
		"type": "main",
		"giver": "Rafiq",
		"finisher": "the cook",
		"start_line": "Rafiq: Karim and Monir saw a stranger at the market. Babul and the cook heard him ask about the offering box. Farhana, Nadia and Rafi are watching the stalls.",
		"objective": "Question the cook at the market hall about the stranger.",
		"finish_line": "The cook: The stranger paid with temple coin. Karim, Monir, Babul, Farhana, Nadia and Rafi all saw him leave for the temple.",
		"characters": ["Rafiq", "Karim", "Monir", "Babul", "the cook", "Farhana", "Nadia", "Rafi"],
	},
	"Main: Temple quest 3": {
		"type": "main",
		"giver": "Nabila",
		"finisher": "the librarian",
		"start_line": "Nabila: Shirin and Nazma say the vault seal is broken. Alam and Sarim sir wait by the library. Speak to the librarian and Salam sir.",
		"objective": "Enter the temple vault with the librarian.",
		"finish_line": "The librarian: The vault is open and the seal is whole. Tell Nabila, Shirin, Nazma, Alam, Sarim sir and Salam sir the relic is safe.",
		"characters": ["Nabila", "Shirin", "Nazma", "Alam", "Sarim sir", "the librarian", "Salam sir"],
	},
	"Side: Temple side 1": {
		"type": "side",
		"giver": "Rumana",
		"finisher": "the carpenter",
		"start_line": "Rumana: Nafis and Rifat broke a cart wheel near the carpenter. Hamid says the carpenter can fix it if you bring this parcel.",
		"objective": "Deliver the parcel to the carpenter at the workshop.",
		"finish_line": "The carpenter: A new wheel is ready. Rumana, Nafis, Rifat and Hamid can collect the cart at noon.",
		"characters": ["Rumana", "Nafis", "Rifat", "Hamid", "the carpenter"],
		"requires_item": "parcel",
	},
	"Side: Temple side 2": {
		"type": "side",
		"giver": "Salma",
		"finisher": "the caretaker",
		"start_line": "Salma: The shrine steps are dirty. Salam sir asked Tanvir and Nafisa to help, and the caretaker has the brooms. Please help the caretaker.",
		"objective": "Help the caretaker clean the shrine steps.",
		"finish_line": "The caretaker: The steps are clean. Salma, Salam sir, Tanvir and Nafisa will be pleased.",
		"characters": ["Salma", "Salam sir", "Tanvir", "Nafisa", "the caretaker"],
	},
	"Side: Temple side 3": {
		"type": "side",
		"giver": "the lab attendant",
		"finisher": "the class clerk",
		"start_line": "The lab attendant: Arif and Momena lost the attendance roll, and Shamim needs it for the class. Bring it to the class clerk.",
		"objective": "Bring the attendance roll to the class clerk at the library.",
		"finish_line": "The class clerk: The roll is complete. Tell Arif, Momena, Shamim and the lab attendant that the class can start.",
		"characters": ["the lab attendant", "the class clerk", "Arif", "Momena", "Shamim"],
		"requires_item": "attendance_roll",
	},
	"Side: Temple side 4": {
		"type": "side",
		"giver": "the night guard",
		"finisher": "the conductor",
		"start_line": "The night guard: The market lane is dark. Walk with the conductor and check the lamps. The warden asked me to keep the gate safe.",
		"objective": "Walk the market lane with the conductor.",
		"finish_line": "The conductor: The lane is safe and the lamps burn. The night guard and the warden can rest.",
		"characters": ["the night guard", "the conductor", "the warden"],
	},
}
var temple_quests_started: Array = []
var temple_quests_finished: Array = []
var temple_decision: String = ""
var temple_building_visited: bool = false

# Noble quarter state
const NOBLE_QUARTER_MAIN_QUESTS: Array = ["Main: Noble quest 1", "Main: Noble quest 2", "Main: Noble quest 3", "Main: Noble quest 4"]
const NOBLE_QUARTER_SIDE_QUESTS: Array = ["Side: Noble side 1", "Side: Noble side 2", "Side: Noble side 3", "Side: Noble side 4"]
const NOBLE_QUARTER_ENDINGS: Array = ["noble_vane", "noble_krell", "noble_morren", "noble_peace"]
const NOBLE_QUARTER_QUESTS: Dictionary = {
	"Main: Noble quest 1": {"type": "main", "giver": "Lord Vane", "finisher": "the steward", "start_line": "Lord Vane: The quarter is restless. Speak to the steward at the manor.", "objective": "Meet the steward at the manor gate.", "finish_line": "The steward: The manor is ready. Lord Vane may hold court.", "characters": ["Lord Vane", "the steward"]},
	"Main: Noble quest 2": {"type": "main", "giver": "Krell", "finisher": "the captain", "start_line": "Krell: Guard the gate. The captain knows the watch.", "objective": "Report to the captain at the gate house.", "finish_line": "The captain: The gate is secure. Krell and the house are safe.", "characters": ["Krell", "the captain"]},
	"Main: Noble quest 3": {"type": "main", "giver": "Morren", "finisher": "the banker", "start_line": "Morren: The ledger is missing. Ask the banker at the guild hall.", "objective": "Find the banker at the guild hall.", "finish_line": "The banker: The ledger is found. Morren and the house are content.", "characters": ["Morren", "the banker"]},
	"Main: Noble quest 4": {"type": "main", "giver": "the master of coin", "finisher": "the champion", "start_line": "The master of coin: The champion waits in the manor. Settle the house war.", "objective": "Defeat the manor boss and settle the house war.", "finish_line": "The champion falls. The quarter chooses a new lord.", "characters": ["the master of coin", "the champion"]},
	"Side: Noble side 1": {"type": "side", "giver": "the bath keeper", "finisher": "the attendant", "start_line": "The bath keeper: The bath house needs water. Ask the attendant.", "objective": "Help the attendant carry water.", "finish_line": "The attendant: The baths are full. The bath keeper thanks you.", "characters": ["the bath keeper", "the attendant"]},
	"Side: Noble side 2": {"type": "side", "giver": "the priest", "finisher": "the acolyte", "start_line": "The priest: The chapel bell is silent. The acolyte has the rope.", "objective": "Ring the chapel bell with the acolyte.", "finish_line": "The acolyte: The bell rings. The priest is pleased.", "characters": ["the priest", "the acolyte"]},
	"Side: Noble side 3": {"type": "side", "giver": "the stable hand", "finisher": "the farrier", "start_line": "The stable hand: The horse is lame. The farrier can shoe it.", "objective": "Bring the horse to the farrier.", "finish_line": "The farrier: The horse is shod. The stable hand thanks you.", "characters": ["the stable hand", "the farrier"]},
	"Side: Noble side 4": {"type": "side", "giver": "the companion", "finisher": "Lyra", "start_line": "Lyra: I can draw their gaze. Let me stand for the house.", "objective": "Complete a noble side quest to unlock the companion ability.", "finish_line": "Lyra: The house trusts me now. My ability is ready.", "characters": ["Lyra"], "unlocks_ability": true},
}
var noble_quests_started: Array = []
var noble_quests_finished: Array = []
var noble_decision: String = ""
var noble_building_visited: bool = false

# Crafting recipes: result -> {materials: {name: count}, bonus?}
const CRAFT_RECIPES: Dictionary = {
	"iron_sword": {"materials": {"iron_ore": 2}, "result_item": "iron_sword", "weapon_bonus": 5},
	"steel_blade": {"materials": {"iron_ore": 4, "crystal": 1}, "result_item": "steel_blade", "weapon_bonus": 10},
	"kite_shield": {"materials": {"iron_ore": 3, "wood": 2}, "result_item": "kite_shield", "armor_bonus": 6},
	"healing_potion": {"materials": {"herb": 2}, "result_item": "healing_potion"},
	"stamina_potion": {"materials": {"herb": 1, "crystal": 1}, "result_item": "stamina_potion"},
	"lucky_charm": {"materials": {"crystal": 2, "gold_dust": 1}, "result_item": "lucky_charm"},
}

func can_craft(recipe: String) -> bool:
	if not CRAFT_RECIPES.has(recipe):
		return false
	var r: Dictionary = CRAFT_RECIPES[recipe]
	var mats: Dictionary = r.get("materials", {})
	for m in mats.keys():
		if int(inventory.get(m, 0)) < int(mats[m]):
			return false
	return true

func craft_item(recipe: String) -> bool:
	if not can_craft(recipe):
		return false
	var r: Dictionary = CRAFT_RECIPES[recipe]
	var mats: Dictionary = r.get("materials", {})
	for m in mats.keys():
		inventory[m] = int(inventory.get(m, 0)) - int(mats[m])
	var result: String = str(r.get("result_item", recipe))
	inventory[result] = int(inventory.get(result, 0)) + 1
	if r.has("weapon_bonus"):
		weapon_bonus += int(r["weapon_bonus"])
	if r.has("armor_bonus"):
		armor_bonus += int(r["armor_bonus"])
	Sound.play("coin_pickup")
	return true

# Settings file path
const SETTINGS_PATH := "user://settings.cfg"
const SAVE_PATH := "user://save.json"

func _ready() -> void:
	load_settings()

func set_volume(v: float) -> void:
	master_volume = v
	var idx = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(idx, linear_to_db(v))

func set_music_volume(v: float) -> void:
	music_volume = v
	var midx = AudioServer.get_bus_index("Music")
	if midx >= 0:
		AudioServer.set_bus_volume_db(midx, linear_to_db(v))

func set_sfx_volume(v: float) -> void:
	sfx_volume = v
	var sidx = AudioServer.get_bus_index("SFX")
	if sidx >= 0:
		AudioServer.set_bus_volume_db(sidx, linear_to_db(v))

func load_settings() -> void:
	var cfg = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		master_volume = cfg.get_value("audio", "volume", 0.8)
		music_volume = cfg.get_value("audio", "music", 0.8)
		sfx_volume = cfg.get_value("audio", "sfx", 0.8)
		mouse_sensitivity = cfg.get_value("input", "sensitivity", 1.0)
		difficulty = cfg.get_value("game", "difficulty", "Normal")
	set_volume(master_volume)
	set_music_volume(music_volume)
	set_sfx_volume(sfx_volume)

func save_settings() -> void:
	var cfg = ConfigFile.new()
	cfg.set_value("audio", "volume", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("input", "sensitivity", mouse_sensitivity)
	cfg.set_value("game", "difficulty", difficulty)
	cfg.save(SETTINGS_PATH)

func add_coin(amount: int) -> void:
	coin += amount
	Sound.play("coin_pickup")

func add_reputation(house: String, amount: int) -> void:
	if reputation.has(house):
		reputation[house] += amount

func set_wanted(level: int) -> void:
	wanted_level = clamp(level, 0, 5)
	wanted_timer = 30.0 if wanted_level > 0 else 0.0

func add_wanted(amount: int) -> void:
	set_wanted(wanted_level + amount)

func decay_wanted(delta: float) -> void:
	if wanted_level > 0:
		wanted_timer -= delta
		if wanted_timer <= 0.0:
			wanted_level = max(0, wanted_level - 1)
			wanted_timer = 30.0 if wanted_level > 0 else 0.0

func set_difficulty(d: String) -> bool:
	if d == "Story" or d == "Normal" or d == "Hard":
		difficulty = d
		return true
	return false

func difficulty_multiplier(damage: bool) -> float:
	if difficulty == "Story":
		return 0.7
	if difficulty == "Hard":
		return 1.3
	return 1.0

func quest_hint(quest_name: String) -> String:
	if MARKET_TEMPLE_QUESTS.has(quest_name):
		return str(MARKET_TEMPLE_QUESTS[quest_name].get("objective", "Finish this quest."))
	if NOBLE_QUARTER_QUESTS.has(quest_name):
		return str(NOBLE_QUARTER_QUESTS[quest_name].get("objective", "Finish this quest."))
	if quest_name.begins_with("Bounty:"):
		return "Hunt the target and claim the reward."
	if quest_name.begins_with("Timed:"):
		return "Reach the keep before time runs out."
	if quest_name.begins_with("Side:"):
		return "Follow the quest marker to the next step."
	if quest_name.begins_with("Main:"):
		return "Follow the main road to the next step."
	if quest_name == "":
		return ""
	return "Talk to the quest giver to continue."

func journal_entries() -> Array:
	var entries: Array = []
	for q in active_quests:
		entries.append({"name": str(q), "state": "active", "hint": quest_hint(str(q))})
	for q in completed_quests:
		entries.append({"name": str(q), "state": "finished", "hint": quest_hint(str(q))})
	for q in failed_quests:
		entries.append({"name": str(q), "state": "failed", "hint": quest_hint(str(q))})
	return entries

func can_start_quest(quest_name: String) -> bool:
	if quest_name == "":
		return false
	if active_quests.has(quest_name) or completed_quests.has(quest_name) or failed_quests.has(quest_name):
		return false
	return true

func start_quest(quest_name: String) -> bool:
	if not can_start_quest(quest_name):
		return false
	active_quests.append(quest_name)
	Sound.play("quest_accepted")
	return true

func finish_quest(quest_name: String) -> bool:
	if not active_quests.has(quest_name):
		return false
	active_quests.erase(quest_name)
	if not completed_quests.has(quest_name):
		completed_quests.append(quest_name)
	Sound.play("quest_completed")
	return true

func start_temple_quest(quest_name: String) -> bool:
	if not MARKET_TEMPLE_QUESTS.has(quest_name):
		return false
	if not can_start_quest(quest_name):
		return false
	active_quests.append(quest_name)
	if not temple_quests_started.has(quest_name):
		temple_quests_started.append(quest_name)
	var q: Dictionary = MARKET_TEMPLE_QUESTS[quest_name]
	var req: String = str(q.get("requires_item", ""))
	if req != "":
		inventory[req] = int(inventory.get(req, 0)) + 1
	Sound.play("quest_accepted")
	return true

func finish_temple_quest(quest_name: String) -> bool:
	if not MARKET_TEMPLE_QUESTS.has(quest_name):
		return false
	if not active_quests.has(quest_name):
		return false
	var q: Dictionary = MARKET_TEMPLE_QUESTS[quest_name]
	var req: String = str(q.get("requires_item", ""))
	if req != "" and int(inventory.get(req, 0)) < 1:
		return false
	if req != "":
		inventory[req] = int(inventory.get(req, 0)) - 1
	active_quests.erase(quest_name)
	if not completed_quests.has(quest_name):
		completed_quests.append(quest_name)
	if not temple_quests_finished.has(quest_name):
		temple_quests_finished.append(quest_name)
	Sound.play("quest_completed")
	return true

func get_temple_quest_line(quest_name: String, line_kind: String) -> String:
	if not MARKET_TEMPLE_QUESTS.has(quest_name):
		return ""
	var q: Dictionary = MARKET_TEMPLE_QUESTS[quest_name]
	return str(q.get(line_kind, ""))

func temple_main_done() -> bool:
	for q in MARKET_TEMPLE_MAIN_QUESTS:
		if not completed_quests.has(q):
			return false
	return true

func make_temple_choice(choice: String) -> bool:
	if choice == "bless":
		if not temple_main_done():
			return false
	elif choice == "claim":
		if not completed_quests.has("Main: Temple quest 3"):
			return false
	else:
		return false
	temple_decision = choice
	return true

func start_noble_quest(quest_name: String) -> bool:
	if not NOBLE_QUARTER_QUESTS.has(quest_name):
		return false
	if not can_start_quest(quest_name):
		return false
	active_quests.append(quest_name)
	if not noble_quests_started.has(quest_name):
		noble_quests_started.append(quest_name)
	var q: Dictionary = NOBLE_QUARTER_QUESTS[quest_name]
	if q.get("unlocks_ability", false):
		companion_ability_unlocked = true
	Sound.play("quest_accepted")
	return true

func finish_noble_quest(quest_name: String) -> bool:
	if not NOBLE_QUARTER_QUESTS.has(quest_name):
		return false
	if not active_quests.has(quest_name):
		return false
	var q: Dictionary = NOBLE_QUARTER_QUESTS[quest_name]
	active_quests.erase(quest_name)
	if not completed_quests.has(quest_name):
		completed_quests.append(quest_name)
	if not noble_quests_finished.has(quest_name):
		noble_quests_finished.append(quest_name)
	if q.get("unlocks_ability", false):
		companion_ability_unlocked = true
	# unlock noble fast travel after first noble quest finishes
	if not fast_travel_unlocked.has("Noble Quarter"):
		fast_travel_unlocked.append("Noble Quarter")
	Sound.play("quest_completed")
	return true

func get_noble_quest_line(quest_name: String, line_kind: String) -> String:
	if not NOBLE_QUARTER_QUESTS.has(quest_name):
		return ""
	var q: Dictionary = NOBLE_QUARTER_QUESTS[quest_name]
	return str(q.get(line_kind, ""))

func noble_main_done() -> bool:
	for q in NOBLE_QUARTER_MAIN_QUESTS:
		if not completed_quests.has(q):
			return false
	return true

func make_noble_choice(choice: String) -> bool:
	if choice == "vane" or choice == "krell" or choice == "morren" or choice == "peace":
		noble_decision = choice
		return true
	return false

func can_choose_noble_ending(ending: String) -> bool:
	if not NOBLE_QUARTER_ENDINGS.has(ending):
		return false
	if ending == "noble_peace":
		return noble_main_done()
	return noble_main_done() and noble_decision == ending.replace("noble_", "")

func trigger_noble_ending(ending: String) -> String:
	if not can_choose_noble_ending(ending):
		return ""
	ending_choice = ending
	ending_scene = ending
	main_quest_step = 20
	save_game()
	return ending

func can_choose_temple_ending(ending: String) -> bool:
	if ending == "temple_bless":
		return temple_main_done() and temple_decision == "bless"
	if ending == "temple_claim":
		return completed_quests.has("Main: Temple quest 3") and temple_decision == "claim"
	return false

func trigger_temple_ending(ending: String) -> String:
	if not can_choose_temple_ending(ending):
		return ""
	ending_choice = ending
	ending_scene = ending
	main_quest_step = 12
	save_game()
	return ending

func resolve_ending(choice: String) -> String:
	if OLD_ENDINGS.has(choice):
		return choice
	if MARKET_TEMPLE_ENDINGS.has(choice):
		if can_choose_temple_ending(choice):
			return choice
		return ""
	if NOBLE_QUARTER_ENDINGS.has(choice):
		if can_choose_noble_ending(choice):
			return choice
		return ""
	return ""

func save_game() -> void:
	var data = {
		"player_name": player_name,
		"health": health,
		"max_health": max_health,
		"stamina": stamina,
		"max_stamina": max_stamina,
		"level": level,
		"xp": xp,
		"coin": coin,
		"inventory": inventory,
		"active_quests": active_quests,
		"completed_quests": completed_quests,
		"failed_quests": failed_quests,
		"timed_quest_active": timed_quest_active,
		"timed_quest_timer": timed_quest_timer,
		"fast_travel_unlocked": fast_travel_unlocked,
		"reputation": reputation,
		"wanted_level": wanted_level,
		"main_quest_step": main_quest_step,
		"weapon_bonus": weapon_bonus,
		"armor_bonus": armor_bonus,
		"weapon_level": weapon_level,
		"armor_level": armor_level,
		"ending_choice": ending_choice,
		"temple_quests_started": temple_quests_started,
		"temple_quests_finished": temple_quests_finished,
		"temple_decision": temple_decision,
		"temple_building_visited": temple_building_visited,
		"noble_quests_started": noble_quests_started,
		"noble_quests_finished": noble_quests_finished,
		"noble_decision": noble_decision,
		"noble_building_visited": noble_building_visited,
		"companion_ability_unlocked": companion_ability_unlocked,
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"mouse_sensitivity": mouse_sensitivity,
		"difficulty": difficulty,
		"game_version": game_version,
		"save_version": save_version
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func _bad_save() -> bool:
	last_load_message = "Save file could not be read. A new game was started."
	print(last_load_message)
	reset_game()
	return false

func _apply_saved_audio() -> void:
	set_volume(clampf(master_volume, 0.0, 1.0))
	set_music_volume(clampf(music_volume, 0.0, 1.0))
	set_sfx_volume(clampf(sfx_volume, 0.0, 1.0))

func _migrate_old_save(d: Dictionary) -> void:
	if not d.has("fast_travel_unlocked"):
		fast_travel_unlocked = ["Castle Gate", "Docks", "Market Temple"]
	else:
		for place in ["Castle Gate", "Docks", "Market Temple"]:
			if not fast_travel_unlocked.has(place):
				fast_travel_unlocked.append(place)
	if not d.has("temple_building_visited"):
		temple_building_visited = true
	if not d.has("noble_quests_started"):
		noble_quests_started = []
	if not d.has("noble_quests_finished"):
		noble_quests_finished = []
	if not d.has("noble_decision"):
		noble_decision = ""
	if not d.has("noble_building_visited"):
		noble_building_visited = false
	if not d.has("companion_ability_unlocked"):
		companion_ability_unlocked = false
	# noble fast travel not unlocked for old saves by default
	if not d.has("active_quests"):
		active_quests = []
	if not d.has("completed_quests"):
		completed_quests = []
	if not d.has("failed_quests"):
		failed_quests = []
	if not d.has("temple_quests_started"):
		temple_quests_started = []
	if not d.has("temple_quests_finished"):
		temple_quests_finished = []
	if not d.has("ending_choice"):
		ending_choice = ""
	if not d.has("ending_scene"):
		ending_scene = ""
	if not d.has("temple_decision"):
		temple_decision = ""
	if not d.has("master_volume"):
		master_volume = 0.8
	if not d.has("music_volume"):
		music_volume = 0.8
	if not d.has("sfx_volume"):
		sfx_volume = 0.8
	if not d.has("mouse_sensitivity"):
		mouse_sensitivity = 1.0
	if not d.has("difficulty"):
		difficulty = "Normal"
	save_version = 2
	game_version = "v0.7"

func load_game() -> bool:
	last_load_message = ""
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return _bad_save()
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	var err = json.parse(txt)
	if err != OK:
		return _bad_save()
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return _bad_save()
	reset_game()
	var old_version: int = 1
	if d.has("save_version"):
		old_version = int(d["save_version"])
	var known = ["player_name", "health", "max_health", "stamina", "max_stamina", "level", "xp", "coin", "inventory", "active_quests", "completed_quests", "failed_quests", "fast_travel_unlocked", "reputation", "wanted_level", "main_quest_step", "ending_choice", "weapon_bonus", "armor_bonus", "weapon_level", "armor_level", "timed_quest_active", "timed_quest_timer", 		"temple_quests_started", "temple_quests_finished", "temple_decision", "temple_building_visited", "noble_quests_started", "noble_quests_finished", "noble_decision", "noble_building_visited", "companion_ability_unlocked", "master_volume", "music_volume", "sfx_volume", "mouse_sensitivity", "difficulty"]
	for k in known:
		if d.has(k):
			set(k, d[k])
	if old_version < 2:
		_migrate_old_save(d)
		print("Old save loaded; migrated to v0.5 (save_version 2).")
	else:
		save_version = 2
		game_version = "v0.7"
	_apply_saved_audio()
	return true

func save_slot(slot: int) -> void:
	if slot < 1 or slot > 3:
		return
	var path = "user://save_slot_%d.json" % slot
	var data = {
		"player_name": player_name,
		"health": health,
		"max_health": max_health,
		"stamina": stamina,
		"max_stamina": max_stamina,
		"level": level,
		"xp": xp,
		"coin": coin,
		"inventory": inventory,
		"active_quests": active_quests,
		"completed_quests": completed_quests,
		"failed_quests": failed_quests,
		"main_quest_step": main_quest_step,
		"ending_choice": ending_choice,
		"companion_quest_step": companion_quest_step,
		"ending_scene": ending_scene,
		"temple_quests_started": temple_quests_started,
		"temple_quests_finished": temple_quests_finished,
		"temple_decision": temple_decision,
		"temple_building_visited": temple_building_visited,
		"noble_quests_started": noble_quests_started,
		"noble_quests_finished": noble_quests_finished,
		"noble_decision": noble_decision,
		"noble_building_visited": noble_building_visited,
		"companion_ability_unlocked": companion_ability_unlocked,
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"mouse_sensitivity": mouse_sensitivity,
		"difficulty": difficulty,
		"game_version": game_version,
		"save_version": save_version
	}
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
	if slot - 1 < save_slots.size():
		save_slots[slot - 1] = true

func load_slot(slot: int) -> bool:
	last_load_message = ""
	if slot < 1 or slot > 3:
		return false
	var path = "user://save_slot_%d.json" % slot
	if not FileAccess.file_exists(path):
		return false
	var f = FileAccess.open(path, FileAccess.READ)
	if not f:
		return _bad_save()
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return _bad_save()
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return _bad_save()
	reset_game()
	var old_version: int = 1
	if d.has("save_version"):
		old_version = int(d["save_version"])
	var known = ["player_name", "health", "max_health", "stamina", "max_stamina", "level", "xp", "coin", "inventory", "active_quests", "completed_quests", "failed_quests", "main_quest_step", "ending_choice", "companion_quest_step", "ending_scene", 		"temple_quests_started", "temple_quests_finished", "temple_decision", "temple_building_visited", "noble_quests_started", "noble_quests_finished", "noble_decision", "noble_building_visited", "companion_ability_unlocked", "fast_travel_unlocked", "master_volume", "music_volume", "sfx_volume", "mouse_sensitivity", "difficulty"]
	for k in known:
		if d.has(k):
			set(k, d[k])
	if old_version < 2:
		_migrate_old_save(d)
	else:
		save_version = 2
		game_version = "v0.7"
	_apply_saved_audio()
	return true

func slot_exists(slot: int) -> bool:
	if slot < 1 or slot > 3:
		return false
	return FileAccess.file_exists("user://save_slot_%d.json" % slot)

func reset_game() -> void:
	health = 100.0
	max_health = 100.0
	stamina = 100.0
	max_stamina = 100.0
	level = 1
	xp = 0
	coin = 50
	inventory = {"sword": 1, "potion": 2, "food": 1}
	active_quests = []
	completed_quests = []
	failed_quests = []
	timed_quest_active = false
	timed_quest_timer = 0.0
	fast_travel_unlocked = []
	reputation = {"Vane": 0, "Krell": 0, "Morren": 0}
	wanted_level = 0
	wanted_timer = 0.0
	main_quest_step = 0
	ending_choice = ""
	companion_quest_step = 0
	ending_scene = ""
	save_slots = [false, false, false]
	weapon_bonus = 0
	armor_bonus = 0
	weapon_level = 0
	armor_level = 0
	temple_quests_started = []
	temple_quests_finished = []
	temple_decision = ""
	temple_building_visited = false
	noble_quests_started = []
	noble_quests_finished = []
	noble_decision = ""
	noble_building_visited = false
	companion_ability_unlocked = false
	save_version = 2

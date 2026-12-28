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
var game_version: String = "v0.5"
var companion_name: String = "Lyra"
var companion_quest_step: int = 0
var ending_scene: String = ""
var save_slots: Array = [false, false, false]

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
	set_volume(master_volume)
	set_music_volume(music_volume)
	set_sfx_volume(sfx_volume)

func save_settings() -> void:
	var cfg = ConfigFile.new()
	cfg.set_value("audio", "volume", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("input", "sensitivity", mouse_sensitivity)
	cfg.save(SETTINGS_PATH)

func add_coin(amount: int) -> void:
	coin += amount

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
		"save_version": save_version
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	var err = json.parse(txt)
	if err != OK:
		print("Save file invalid; resetting.")
		reset_game()
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		print("Save file invalid; resetting.")
		reset_game()
		return false
	# known keys only, with type tolerance
	var known = ["player_name", "health", "max_health", "stamina", "max_stamina", "level", "xp", "coin", "inventory", "active_quests", "completed_quests", "failed_quests", "fast_travel_unlocked", "reputation", "wanted_level", "main_quest_step", "ending_choice", "weapon_bonus", "armor_bonus", "weapon_level", "armor_level", "timed_quest_active", "timed_quest_timer"]
	for k in known:
		if d.has(k):
			set(k, d[k])
	# version migration: old saves without save_version are accepted
	if d.has("save_version"):
		save_version = int(d["save_version"])
		if save_version < 2:
			print("Migrated save to v2.")
			save_version = 2
	else:
		print("Old save loaded; migrated.")
		save_version = 2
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
		"save_version": save_version
	}
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
	if slot - 1 < save_slots.size():
		save_slots[slot - 1] = true

func load_slot(slot: int) -> bool:
	if slot < 1 or slot > 3:
		return false
	var path = "user://save_slot_%d.json" % slot
	if not FileAccess.file_exists(path):
		return false
	var f = FileAccess.open(path, FileAccess.READ)
	if not f:
		return false
	var txt = f.get_as_text()
	f.close()
	var json = JSON.new()
	if json.parse(txt) != OK:
		return false
	var d = json.data
	if typeof(d) != TYPE_DICTIONARY:
		return false
	var known = ["player_name", "health", "max_health", "stamina", "max_stamina", "level", "xp", "coin", "inventory", "active_quests", "completed_quests", "failed_quests", "main_quest_step", "ending_choice", "companion_quest_step", "ending_scene"]
	for k in known:
		if d.has(k):
			set(k, d[k])
	if d.has("save_version"):
		save_version = int(d["save_version"])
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

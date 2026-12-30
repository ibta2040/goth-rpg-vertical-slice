extends Node
## Lighthouse mini-dungeon: five floors, locked lamp room and reward chest.

const SAVE_PATH := "user://lighthouse_dungeon.json"
const SAVE_VERSION := 1
const FLOORS: Array = [
	{"id": "landing", "name": "Shore Landing"},
	{"id": "stair_one", "name": "First Stair"},
	{"id": "stair_two", "name": "Second Stair"},
	{"id": "gallery", "name": "Lantern Gallery"},
	{"id": "lamp_room", "name": "Lamp Room"},
]
const KEY_ITEM: String = "keeper_key"
const REWARD_GOLD: int = 80
const REWARD_ITEM: String = "keeper_lantern"

var current_floor: int = 0
var has_key: bool = false
var lamp_room_open: bool = false
var chest_opened: bool = false

func _ready() -> void:
	load_state()

func reset() -> void:
	current_floor = 0
	has_key = false
	lamp_room_open = false
	chest_opened = false
	save_state()

func floor_count() -> int:
	return FLOORS.size()

func floors() -> Array:
	var names: Array = []
	for f in FLOORS:
		names.append(f["name"])
	return names

func floor_ids() -> Array:
	var ids: Array = []
	for f in FLOORS:
		ids.append(f["id"])
	return ids

func floor_name(index: int) -> String:
	if index < 0 or index >= FLOORS.size():
		return ""
	return str(FLOORS[index]["name"])

func current_floor_number() -> int:
	return current_floor + 1

func current_floor_name() -> String:
	return floor_name(current_floor)

func is_top_floor() -> bool:
	return current_floor == FLOORS.size() - 1

func lamp_room_unlocked() -> bool:
	return has_key

func is_lamp_room_locked() -> bool:
	return not lamp_room_open

func has_keeper_key() -> bool:
	return has_key

func gain_key(key: String) -> bool:
	if key != KEY_ITEM:
		return false
	has_key = true
	save_state()
	return true

func unlock_with_key(key: String) -> bool:
	if key != KEY_ITEM:
		return false
	has_key = true
	lamp_room_open = true
	save_state()
	return true

func unlock_lamp_room(key: String) -> bool:
	return unlock_with_key(key)

func climb_next() -> bool:
	if current_floor >= FLOORS.size() - 1:
		return false
	var next_id: String = str(FLOORS[current_floor + 1]["id"])
	if next_id == "lamp_room" and not lamp_room_open:
		return false
	current_floor += 1
	save_state()
	return true

func climb_to_floor(index: int) -> bool:
	if index < 0 or index >= FLOORS.size():
		return false
	if index <= current_floor:
		return true
	for i in range(current_floor, index):
		if not climb_next():
			return false
	return true

func climb_to_lamp_room() -> bool:
	if not lamp_room_open:
		return false
	return climb_to_floor(FLOORS.size() - 1)

func reward_chest_available() -> bool:
	return current_floor == FLOORS.size() - 1 and not chest_opened

func reward_chest() -> Dictionary:
	if not reward_chest_available():
		return {}
	chest_opened = true
	GameManager.coin += REWARD_GOLD
	if GameManager.inventory.has(REWARD_ITEM):
		GameManager.inventory[REWARD_ITEM] = int(GameManager.inventory[REWARD_ITEM]) + 1
	else:
		GameManager.inventory[REWARD_ITEM] = 1
	save_state()
	return {"gold": REWARD_GOLD, "item": REWARD_ITEM}

func open_reward_chest() -> Dictionary:
	return reward_chest()

func is_chest_opened() -> bool:
	return chest_opened

func chest_loot() -> Array:
	return [REWARD_ITEM, REWARD_GOLD]

func save_state() -> bool:
	var data: Dictionary = {
		"save_version": SAVE_VERSION,
		"current_floor": current_floor,
		"has_key": has_key,
		"lamp_room_open": lamp_room_open,
		"chest_opened": chest_opened,
	}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()
		return true
	return false

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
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
	current_floor = clampi(int(d.get("current_floor", current_floor)), 0, FLOORS.size() - 1)
	has_key = bool(d.get("has_key", has_key))
	lamp_room_open = bool(d.get("lamp_room_open", lamp_room_open))
	chest_opened = bool(d.get("chest_opened", chest_opened))
	return true
extends Node
## Horse travel upgrade bought at the plaza stable.

const SAVE_PATH := "user://horse.json"
const SAVE_VERSION := 1
const HORSE_COST: int = 100
const FAST_TRAVEL_MULTIPLIER: float = 2.0
const CHARGE_DAMAGE: float = 20.0

var owned: bool = false

func _ready() -> void:
	load_state()

func cost() -> int:
	return HORSE_COST

func buy_horse() -> bool:
	if owned:
		return true
	if GameManager.coin < HORSE_COST:
		return false
	GameManager.coin -= HORSE_COST
	owned = true
	save_state()
	return true

func buy() -> bool:
	return buy_horse()

func is_owned() -> bool:
	return owned

func has_horse() -> bool:
	return owned

func fast_travel_multiplier() -> float:
	if owned:
		return FAST_TRAVEL_MULTIPLIER
	return 1.0

func fast_travel_time(base_time: float) -> float:
	if base_time <= 0.0:
		return 0.0
	return base_time / fast_travel_multiplier()

func charge_damage() -> float:
	if not owned:
		return 0.0
	return CHARGE_DAMAGE

func charge(enemy: Variant) -> float:
	if not owned:
		return 0.0
	if enemy != null and enemy.has_method("take_damage"):
		enemy.take_damage(CHARGE_DAMAGE, null)
	return CHARGE_DAMAGE

func mounted_charge() -> float:
	return charge_damage()

func reset() -> void:
	owned = false
	save_state()

func save_state() -> void:
	var data: Dictionary = {"save_version": SAVE_VERSION, "owned": owned}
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
	owned = bool(d.get("owned", false))
	return true
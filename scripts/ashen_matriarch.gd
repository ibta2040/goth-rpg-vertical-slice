extends Node
## Ashen Matriarch boss.

const SAVE_PATH := "user://ashen_matriarch.json"
const SAVE_VERSION := 1
const PHASES: int = 3
const UNIQUE_DROP: String = "matriarch_ember"
const FIRE_RESISTANCE: float = 0.5
const CLONE_COUNT: int = 2

var health: float = 300.0
var phase: int = 1
var defeated: bool = false
var clone_split_active: bool = false
var clones: int = 0
var fire_pillars_active: bool = false
var ash_storm_active: bool = false
var blocks_sight_value: bool = false
var fire_resistance: float = 0.0

func _ready() -> void:
	load_state()

func phase_count() -> int:
	return PHASES

func phases() -> int:
	return PHASES

func max_health() -> float:
	return 300.0

func reset() -> void:
	health = 300.0
	phase = 1
	defeated = false
	clone_split_active = false
	clones = 0
	fire_pillars_active = false
	ash_storm_active = false
	blocks_sight_value = false
	fire_resistance = 0.0
	save_state()

func take_damage(amount: float) -> void:
	if defeated:
		return
	health = max(0.0, health - amount)
	if health <= 200.0 and phase == 1:
		phase = 2
		clone_split_active = true
		clones = CLONE_COUNT
	if health <= 100.0 and phase == 2:
		phase = 3
		fire_pillars_active = true
		ash_storm_active = true
		blocks_sight_value = true
	if health <= 0.0:
		defeated = true
		fire_resistance = FIRE_RESISTANCE
		fire_pillars_active = false
		ash_storm_active = false
		blocks_sight_value = false
	save_state()

func is_phase_two() -> bool:
	return phase >= 2

func is_phase_three() -> bool:
	return phase >= 3

func clone_split() -> bool:
	return clone_split_active

func clone_count() -> int:
	return clones

func fire_pillars() -> bool:
	return fire_pillars_active

func ash_storm() -> bool:
	return ash_storm_active

func blocks_sight() -> bool:
	return blocks_sight_value

func unique_drop_item() -> String:
	return UNIQUE_DROP

func grants_fire_resistance() -> bool:
	return true

func fire_resistance_value() -> float:
	return fire_resistance

func on_defeat() -> Dictionary:
	defeated = true
	fire_resistance = FIRE_RESISTANCE
	return {UNIQUE_DROP: true, "item": UNIQUE_DROP, "fire_resistance": fire_resistance}

func save_state() -> void:
	var data: Dictionary = {"save_version": SAVE_VERSION, "health": health, "phase": phase, "defeated": defeated, "fire_resistance": fire_resistance}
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
	health = float(d.get("health", health))
	phase = int(d.get("phase", phase))
	defeated = bool(d.get("defeated", defeated))
	fire_resistance = float(d.get("fire_resistance", fire_resistance))
	return true
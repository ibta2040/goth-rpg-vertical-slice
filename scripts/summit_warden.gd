extends Node
## Summit Warden boss.

const SAVE_PATH := "user://summit_warden.json"
const SAVE_VERSION := 1
const PHASES: int = 3
const STONE_RAIN_DAMAGE: float = 10.0
const ICE_PATCH_SLOW: float = 0.5
const GUARD_COUNT: int = 2
const UNIQUE_DROP: String = "cold_resistance_charm"

var health: float = 100.0
var phase: int = 1
var defeated: bool = false
var stone_rain_active: bool = false
var ice_patch_active: bool = false
var guards_summoned: int = 0
var cold_resistance: float = 0.0

func _ready() -> void:
	load_state()

func phase_count() -> int:
	return PHASES

func phases() -> int:
	return PHASES

func reset() -> void:
	health = 100.0
	phase = 1
	defeated = false
	stone_rain_active = false
	ice_patch_active = false
	guards_summoned = 0
	cold_resistance = 0.0
	save_state()

func take_damage(amount: float) -> void:
	if defeated:
		return
	health = max(0.0, health - amount)
	if health <= 66.0 and phase == 1:
		phase = 2
		stone_rain_active = true
	if health <= 33.0 and phase == 2:
		phase = 3
		ice_patch_active = true
		summon_guards()
	if health <= 0.0:
		defeated = true
		cold_resistance = 0.5
		stone_rain_active = false
		ice_patch_active = false
	save_state()

func is_phase_two() -> bool:
	return phase >= 2

func is_phase_three() -> bool:
	return phase >= 3

func stone_rain() -> bool:
	return stone_rain_active

func ice_patch() -> bool:
	return ice_patch_active

func ice_patch_slow() -> float:
	return ICE_PATCH_SLOW

func slows_player() -> bool:
	return ice_patch_active

func summon_guards() -> int:
	guards_summoned = GUARD_COUNT
	return guards_summoned

func guard_summons() -> int:
	return guards_summoned

func unique_drop_item() -> String:
	return UNIQUE_DROP

func on_defeat() -> Dictionary:
	defeated = true
	cold_resistance = 0.5
	return {"item": UNIQUE_DROP, "cold_resistance": cold_resistance}

func raises_cold_resistance() -> bool:
	return true

func cold_resistance_value() -> float:
	return cold_resistance

func save_state() -> void:
	var data: Dictionary = {"save_version": SAVE_VERSION, "health": health, "phase": phase, "defeated": defeated, "cold_resistance": cold_resistance, "guards_summoned": guards_summoned}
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
	cold_resistance = float(d.get("cold_resistance", cold_resistance))
	guards_summoned = int(d.get("guards_summoned", guards_summoned))
	return true

func reset_for_test() -> void:
	reset()
extends Node
## Abbot of Tides boss: four phases with its own arena in the crypt.

const SAVE_PATH := "user://abbot_of_tides.json"
const SAVE_VERSION := 1
const PHASES: int = 4
const UNIQUE_DROP: String = "abbot_tide_pearl"
const MAX_HEALTH: float = 400.0
const SUMMON_COUNT: int = 3
const ARENA_NAME: String = "Crypt Arena"
const ARENA_ROOM: String = "crypt"

var health: float = 400.0
var phase: int = 1
var defeated: bool = false
var bell_shockwave_active: bool = true
var rising_flood_active: bool = false
var drowned_summons_active: bool = false
var summons: int = 0
var last_stand_active: bool = false
var arena_active: bool = true

func _ready() -> void:
	load_state()

func reset() -> void:
	health = MAX_HEALTH
	phase = 1
	defeated = false
	bell_shockwave_active = true
	rising_flood_active = false
	drowned_summons_active = false
	summons = 0
	last_stand_active = false
	arena_active = true
	save_state()

func phase_count() -> int:
	return PHASES

func phasing() -> int:
	return PHASES

func max_health() -> float:
	return MAX_HEALTH

func take_damage(amount: float) -> void:
	if defeated:
		return
	health = max(0.0, health - amount)
	if health <= 300.0 and phase == 1:
		phase = 2
		bell_shockwave_active = false
		rising_flood_active = true
	if health <= 200.0 and phase == 2:
		phase = 3
		rising_flood_active = false
		drowned_summons_active = true
		summons = SUMMON_COUNT
	if health <= 100.0 and phase == 3:
		phase = 4
		drowned_summons_active = false
		summons = 0
		last_stand_active = true
	if health <= 0.0:
		defeated = true
		last_stand_active = false
		arena_active = false
	save_state()

func is_phase(which: int) -> bool:
	return phase >= which

func is_phase_two() -> bool:
	return phase >= 2

func is_phase_three() -> bool:
	return phase >= 3

func is_phase_four() -> bool:
	return phase >= 4

func bell_shockwave() -> bool:
	return bell_shockwave_active

func rising_flood() -> bool:
	return rising_flood_active

func drowned_summons() -> bool:
	return drowned_summons_active

func summon_count() -> int:
	return summons

func last_stand() -> bool:
	return last_stand_active

func unique_drop_item() -> String:
	return UNIQUE_DROP

func arena_name() -> String:
	return ARENA_NAME

func arena_room() -> String:
	return ARENA_ROOM

func arena_in_crypt() -> bool:
	return ARENA_ROOM == "crypt" and arena_active

func on_defeat() -> Dictionary:
	defeated = true
	bell_shockwave_active = false
	rising_flood_active = false
	drowned_summons_active = false
	last_stand_active = false
	arena_active = false
	save_state()
	return {UNIQUE_DROP: true, "item": UNIQUE_DROP, "arena": ARENA_ROOM}

func save_state() -> bool:
	var data: Dictionary = {
		"save_version": SAVE_VERSION,
		"health": health,
		"phase": phase,
		"defeated": defeated,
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
	health = float(d.get("health", health))
	phase = int(d.get("phase", phase))
	defeated = bool(d.get("defeated", defeated))
	return true

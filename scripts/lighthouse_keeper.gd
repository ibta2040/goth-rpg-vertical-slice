extends Node
## Lighthouse Keeper boss: beam sweep, wave summon, climb to the lamp.

const SAVE_PATH := "user://lighthouse_keeper.json"
const SAVE_VERSION := 1
const PHASES: int = 3
const UNIQUE_DROP: String = "keeper_lantern"
const KEY_ITEM: String = "keeper_key"
const MAX_HEALTH: float = 320.0

var health: float = 320.0
var phase: int = 1
var defeated: bool = false
var beam_sweep_active: bool = true
var blinds_player: bool = true
var wave_summon_active: bool = false
var waves_summoned: int = 0
var climb_to_lamp_active: bool = false
var lights_in_dark: bool = false

func _ready() -> void:
	load_state()

func phase_count() -> int:
	return PHASES

func phases() -> int:
	return PHASES

func max_health() -> float:
	return MAX_HEALTH

func reset() -> void:
	health = MAX_HEALTH
	phase = 1
	defeated = false
	beam_sweep_active = true
	blinds_player = true
	wave_summon_active = false
	waves_summoned = 0
	climb_to_lamp_active = false
	lights_in_dark = false
	save_state()

func take_damage(amount: float) -> void:
	if defeated:
		return
	health = max(0.0, health - amount)
	if health <= 210.0 and phase == 1:
		phase = 2
		beam_sweep_active = false
		blinds_player = false
		wave_summon_active = true
		waves_summoned = 2
	if health <= 100.0 and phase == 2:
		phase = 3
		wave_summon_active = false
		climb_to_lamp_active = true
	if health <= 0.0:
		defeated = true
		climb_to_lamp_active = false
		lights_in_dark = true
	save_state()

func is_phase_two() -> bool:
	return phase >= 2

func is_phase_three() -> bool:
	return phase >= 3

func beam_sweep() -> bool:
	return beam_sweep_active

func blinds() -> bool:
	return blinds_player

func blinds_player_now() -> bool:
	return blinds_player

func wave_summon() -> bool:
	return wave_summon_active

func wave_summoned() -> bool:
	return waves_summoned > 0

func wave_count() -> int:
	return waves_summoned

func climb_to_lamp() -> bool:
	return climb_to_lamp_active

func unique_drop_item() -> String:
	return UNIQUE_DROP

func lights_in_dark_item() -> bool:
	return true

func lights_player_in_dark() -> bool:
	return lights_in_dark

func key_item() -> String:
	return KEY_ITEM

func drops_key() -> bool:
	return true

func on_defeat() -> Dictionary:
	defeated = true
	beam_sweep_active = false
	wave_summon_active = false
	climb_to_lamp_active = false
	blinds_player = false
	lights_in_dark = true
	save_state()
	return {UNIQUE_DROP: true, KEY_ITEM: true, "item": UNIQUE_DROP, "key": KEY_ITEM, "lights_in_dark": true}

func save_state() -> bool:
	var data: Dictionary = {
		"save_version": SAVE_VERSION,
		"health": health,
		"phase": phase,
		"defeated": defeated,
		"lights_in_dark": lights_in_dark,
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
	lights_in_dark = bool(d.get("lights_in_dark", lights_in_dark))
	return true
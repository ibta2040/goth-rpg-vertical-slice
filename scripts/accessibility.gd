extends Node
## Accessibility settings.

var text_size: int = 1
var enemy_windup_slow: bool = false
var star_pattern: bool = false
var wanted_star_pattern: bool = false
var hold_to_act: bool = false
var hold_key: bool = false
const SAVE_PATH := "user://accessibility.json"

func text_sizes() -> int:
	return 3

func has_three_text_sizes() -> bool:
	return true

func set_text_size(value: int) -> void:
	text_size = clamp(value, 0, 2)
	save_state()

func text_size_step() -> int:
	return 1

func step_text_size() -> void:
	set_text_size(text_size + 1)

func set_enemy_windup_slow(value: bool) -> void:
	enemy_windup_slow = value
	save_state()

func slows_enemy_windup() -> bool:
	return enemy_windup_slow

func enemy_windup_slow_enabled() -> bool:
	return enemy_windup_slow

func set_star_pattern(value: bool) -> void:
	star_pattern = value
	wanted_star_pattern = value
	save_state()

func set_wanted_star_pattern(value: bool) -> void:
	set_star_pattern(value)

func set_hold_to_act(value: bool) -> void:
	hold_to_act = value
	hold_key = value
	save_state()

func set_hold_key(value: bool) -> void:
	set_hold_to_act(value)

func save_state() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"text_size": text_size,
			"enemy_windup_slow": enemy_windup_slow,
			"star_pattern": star_pattern,
			"wanted_star_pattern": wanted_star_pattern,
			"hold_to_act": hold_to_act,
			"hold_key": hold_key,
		}))
		f.close()

func load_state() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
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
	text_size = int(d.get("text_size", text_size))
	enemy_windup_slow = bool(d.get("enemy_windup_slow", enemy_windup_slow))
	star_pattern = bool(d.get("star_pattern", star_pattern))
	wanted_star_pattern = bool(d.get("wanted_star_pattern", wanted_star_pattern))
	hold_to_act = bool(d.get("hold_to_act", hold_to_act))
	hold_key = bool(d.get("hold_key", hold_key))
	return true
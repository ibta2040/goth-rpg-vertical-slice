extends Node
## Fishing at the harbour pier.

const FISH_TYPES: Array = [
	{"name": "mackerel", "rarity": "common", "value": 4},
	{"name": "trout", "rarity": "uncommon", "value": 8},
	{"name": "salmon", "rarity": "rare", "value": 15},
	{"name": "goldfish", "rarity": "legendary", "value": 40},
]

var active: bool = false
var hook_position: float = 0.0
var green_start: float = 0.4
var green_end: float = 0.6
var catch_log: Array = []
var escaped_count: int = 0
var next_fish_index: int = 0

func start_fish() -> void:
	active = true
	hook_position = 0.0
	green_start = 0.4
	green_end = 0.6

func set_hook_position(value: float) -> void:
	hook_position = clampf(value, 0.0, 1.0)

func press() -> int:
	if not active:
		return -1
	if hook_position >= green_start and hook_position <= green_end:
		var idx: int = next_fish_index % FISH_TYPES.size()
		catch_log.append(str(FISH_TYPES[idx].get("name", "fish")))
		next_fish_index += 1
		active = false
		if StatsScreen:
			StatsScreen.record_fish_caught()
		return idx
	escaped_count += 1
	active = false
	return -1

func fish_count() -> int:
	return catch_log.size()

func has_fish(name: String) -> bool:
	return catch_log.has(name)

func clear_log() -> void:
	catch_log.clear()
	escaped_count = 0
	next_fish_index = 0
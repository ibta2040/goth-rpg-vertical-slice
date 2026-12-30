extends Node
## Player-facing strings for the Old Mine.

const STRINGS: Dictionary = {
	"room_entrance": "Old Mine Entrance",
	"room_tunnel": "Mine Tunnel",
	"room_lift": "Lift Room",
	"room_flooded": "Flooded Shaft",
	"room_hoard": "Hoard Room",
	"room_foreman": "Foreman's Hall",
	"trap_spike_floor_warning": "Spike floor ahead",
	"trap_falling_rock_warning": "Loose rock above",
	"trap_gas_vent_warning": "Gas in the air",
	"foreman_phase_one": "The Foreman attacks",
	"foreman_phase_two": "The Foreman calls miners",
	"loot_common": "Common",
	"loot_fine": "Fine",
	"loot_rare": "Rare",
	"button_move": "Move",
	"button_jump": "Jump",
	"button_attack": "Attack",
	"button_interact": "Interact",
}

func string_count() -> int:
	return STRINGS.size()

func keys() -> Array:
	return STRINGS.keys()

func has(key: String) -> bool:
	return STRINGS.has(key)

func get(key: String) -> String:
	return str(STRINGS.get(key, key))

func value(key: String) -> String:
	return get(key)
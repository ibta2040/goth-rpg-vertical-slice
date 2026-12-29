extends Node
## Undercity traps and secrets: 6 trap types, hidden walls, locked doors.

var trap_types: Array = ["spike", "poison_gas", "tripwire", "pit", "blade", "flame_jet"]
var hidden_walls: Dictionary = {"prison": true, "sewers": true}
var locked_doors: Dictionary = {"prison": true, "sewers": true}
var treasure_rooms: Dictionary = {"prison": "prison_treasure", "sewers": "sewers_treasure"}

func trigger_trap(trap_type: String, player_pos: Vector3) -> float:
	if not trap_types.has(trap_type):
		return 0.0
	match trap_type:
		"spike":
			return 15.0
		"poison_gas":
			return 8.0
		"tripwire":
			return 5.0
		"pit":
			return 20.0
		"blade":
			return 18.0
		"flame_jet":
			return 22.0
	return 0.0

func open_hidden_wall(part: String) -> String:
	if hidden_walls.get(part, false):
		hidden_walls[part] = false
		return treasure_rooms.get(part, "")
	return ""

func unlock_door(part: String, has_key: bool) -> bool:
	if not locked_doors.get(part, false):
		return true
	if has_key:
		locked_doors[part] = false
		return true
	return false

func unlock_door_with_key_ring(part: String) -> bool:
	return unlock_door(part, UndercityState.has_key_ring())

func can_open_door(part: String) -> bool:
	return unlock_door_with_key_ring(part)
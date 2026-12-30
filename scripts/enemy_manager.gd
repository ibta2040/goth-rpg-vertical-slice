extends Node
## Balance: cap live enemies per district and clear far ones.

const MAX_ENEMIES_PER_DISTRICT: int = 12
const CLEAR_DISTANCE: float = 40.0

var district_caps: Dictionary = {
	"city_plaza": 8,
	"docks": 10,
	"market_temple": 10,
	"noble_quarter": 8,
	"undercity": 12,
}

func cap_for(district: String) -> int:
	if district_caps.has(district):
		return int(district_caps[district])
	return MAX_ENEMIES_PER_DISTRICT

func can_spawn(district: String, current_count: int) -> bool:
	return current_count < cap_for(district)

func clear_far_enemies(player_pos: Vector3, enemies: Array) -> Array:
	var kept: Array = []
	for e in enemies:
		if e is Node3D:
			if (e as Node3D).global_position.distance_to(player_pos) <= CLEAR_DISTANCE:
				kept.append(e)
	return kept

func max_cap() -> int:
	return MAX_ENEMIES_PER_DISTRICT
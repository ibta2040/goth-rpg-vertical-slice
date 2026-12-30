extends Node
## Cap active enemies.

const MAX_ACTIVE: int = 12

var district_caps: Dictionary = {
	"city_plaza": 8,
	"docks": 10,
	"market": 10,
	"undercity": 12,
	"old_mine": 6,
}

func max_active() -> int:
	return MAX_ACTIVE

func max_cap() -> int:
	return MAX_ACTIVE

func cap_for(district: String) -> int:
	if district_caps.has(district):
		return int(district_caps[district])
	return MAX_ACTIVE

func can_spawn(district: String, current_count: int) -> bool:
	return current_count < cap_for(district)

func cap_active(enemies: Array) -> Array:
	var limit: int = MAX_ACTIVE
	var result: Array = []
	for e in enemies:
		if result.size() >= limit:
			break
		result.append(e)
	return result

func active_cap() -> int:
	return MAX_ACTIVE
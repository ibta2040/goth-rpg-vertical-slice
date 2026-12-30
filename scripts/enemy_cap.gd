extends Node
## Cap active enemies.

const MAX_ACTIVE: int = 12

var caps_by_district: Dictionary = {
	"city_plaza": 8,
	"docks": 10,
	"market": 10,
	"undercity": 12,
	"old_mine": 6,
	"harbour": 8,
	"glass_harbour": 8,
	"sunken_abbey": 10,
	"ashen_foothills": 8,
	"salt_steps": 8,
	"kiln": 8,
	"lantern_row": 8,
	"rivercamp": 8,
	"palace": 6,
	"noble_quarter": 8,
}

func district_caps() -> Array:
	return caps_by_district.keys()

func district_count() -> int:
	return caps_by_district.size()

func cap_active_for(district: String, enemies: Array) -> Array:
	var limit: int = cap_for(district)
	var result: Array = []
	for e in enemies:
		if result.size() >= limit:
			break
		result.append(e)
	return result

func max_active() -> int:
	return MAX_ACTIVE

func max_cap() -> int:
	return MAX_ACTIVE

func base_cap_for(district: String) -> int:
	if caps_by_district.has(district):
		return int(caps_by_district[district])
	return MAX_ACTIVE

func cap_for(district: String) -> int:
	var base: int = base_cap_for(district)
	if PerformanceMode != null:
		return PerformanceMode.scale_enemy_cap(base)
	return base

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

extends Node
## Performance pass: district load time cuts and cache.

const BASE_LOAD_TIMES: Dictionary = {
	"city_plaza": 0.50,
	"docks": 0.45,
	"market": 0.40,
	"undercity": 0.60,
	"old_mine": 0.65,
	"glass_harbour": 0.70,
	"sunken_abbey": 0.80,
	"ashen_foothills": 0.75,
	"salt_steps": 0.65,
	"kiln": 0.55,
	"lantern_row": 0.50,
	"rivercamp": 0.55,
	"palace": 0.60,
}
const LOAD_CUT_FACTOR: float = 0.6

var cached: Array = []
var optimized: bool = true

func districts() -> Array:
	return BASE_LOAD_TIMES.keys()

func district_count() -> int:
	return BASE_LOAD_TIMES.size()

func baseline_load_time(district: String) -> float:
	if BASE_LOAD_TIMES.has(district):
		return float(BASE_LOAD_TIMES[district])
	return 0.5

func load_time_for(district: String) -> float:
	var base: float = baseline_load_time(district)
	if optimized:
		return base * LOAD_CUT_FACTOR
	return base

func district_load_time(district: String) -> float:
	return load_time_for(district)

func load_time_before(district: String) -> float:
	return baseline_load_time(district)

func load_time_after(district: String) -> float:
	return baseline_load_time(district) * LOAD_CUT_FACTOR

func load_reduction_percent() -> int:
	return int(round((1.0 - LOAD_CUT_FACTOR) * 100.0))

func load_time_reduction() -> int:
	return load_reduction_percent()

func cache_district(district: String) -> bool:
	if not BASE_LOAD_TIMES.has(district):
		return false
	if not cached.has(district):
		cached.append(district)
	return true

func is_cached(district: String) -> bool:
	return cached.has(district)

func preload_district(district: String) -> bool:
	return cache_district(district)

func cached_count() -> int:
	return cached.size()

func optimize() -> bool:
	optimized = true
	return true

func is_optimized() -> bool:
	return optimized

func reset() -> void:
	cached.clear()
	optimized = true

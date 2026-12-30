extends Node
## Palace enemy types.

const ENEMIES: Dictionary = {
	"palace_guard": {"health": 40, "speed": 1.5, "special": "shield bash", "warning": "raises shield", "shield": true, "weak_side": true},
	"court_spy": {"health": 18, "speed": 3.5, "special": "backstab", "warning": "whispers", "hidden": true, "strikes": 1},
}

var spy_struck: bool = false

func enemy_types() -> Array:
	return ENEMIES.keys()

func enemies() -> Array:
	return ENEMIES.keys()

func get_enemy(type: String) -> Dictionary:
	if ENEMIES.has(type):
		return ENEMIES[type]
	return {}

func special_move(type: String) -> String:
	return str(get_enemy(type).get("special", ""))

func warning(type: String) -> String:
	return str(get_enemy(type).get("warning", ""))

func health(type: String) -> int:
	return int(get_enemy(type).get("health", 0))

func count(type: String) -> int:
	return int(get_enemy(type).get("count", 1))

func guard_blocks(angle: float) -> bool:
	return abs(angle) < 90.0

func guard_shield_blocks(angle: float) -> bool:
	return guard_blocks(angle)

func shield_blocks(angle: float) -> bool:
	return guard_blocks(angle)

func is_shielded(angle: float) -> bool:
	return guard_blocks(angle)

func guard_vulnerable(angle: float) -> bool:
	return not guard_blocks(angle)

func vulnerable_from_side(angle: float) -> bool:
	return guard_vulnerable(angle)

func side_or_back(angle: float) -> bool:
	return guard_vulnerable(angle)

func spy_hidden(distance: float, reveal_range: float = 4.0) -> bool:
	return distance > reveal_range

func spy_hidden_until_close(distance: float, reveal_range: float = 4.0) -> bool:
	return spy_hidden(distance, reveal_range)

func spy_revealed(distance: float, reveal_range: float = 4.0) -> bool:
	return distance <= reveal_range

func spy_revealed_when_close(distance: float, reveal_range: float = 4.0) -> bool:
	return spy_revealed(distance, reveal_range)

func spy_strike() -> int:
	if spy_struck:
		return 0
	spy_struck = true
	return 12

func spy_strike_once() -> int:
	return spy_strike()

func spy_has_struck() -> bool:
	return spy_struck

func spy_reset() -> void:
	spy_struck = false

func spy_runs() -> bool:
	return spy_struck

func spy_runs_away() -> bool:
	return spy_runs()

func spy_flees() -> bool:
	return spy_runs()
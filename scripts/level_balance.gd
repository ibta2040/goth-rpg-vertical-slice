extends Node
## Balance pass: damage and health curves per level.

const MAX_LEVEL: int = 50
const PLAYER_BASE_DAMAGE: float = 10.0
const PLAYER_DAMAGE_PER_LEVEL: float = 3.0
const ENEMY_BASE_DAMAGE: float = 6.0
const ENEMY_DAMAGE_PER_LEVEL: float = 2.0
const PLAYER_BASE_HEALTH: float = 100.0
const PLAYER_HEALTH_PER_LEVEL: float = 12.0
const ENEMY_BASE_HEALTH: float = 40.0
const ENEMY_HEALTH_PER_LEVEL: float = 14.0
const XP_BASE: int = 100
const XP_PER_LEVEL: int = 40

func player_damage_for_level(level: int) -> float:
	var l: int = clampi(level, 1, MAX_LEVEL)
	return PLAYER_BASE_DAMAGE + float(l - 1) * PLAYER_DAMAGE_PER_LEVEL

func enemy_damage_for_level(level: int) -> float:
	var l: int = clampi(level, 1, MAX_LEVEL)
	return ENEMY_BASE_DAMAGE + float(l - 1) * ENEMY_DAMAGE_PER_LEVEL

func player_health_for_level(level: int) -> float:
	var l: int = clampi(level, 1, MAX_LEVEL)
	return PLAYER_BASE_HEALTH + float(l - 1) * PLAYER_HEALTH_PER_LEVEL

func enemy_health_for_level(level: int) -> float:
	var l: int = clampi(level, 1, MAX_LEVEL)
	return ENEMY_BASE_HEALTH + float(l - 1) * ENEMY_HEALTH_PER_LEVEL

func damage_for_level(level: int) -> float:
	return player_damage_for_level(level)

func xp_for_level(level: int) -> int:
	var l: int = clampi(level, 1, MAX_LEVEL)
	return XP_BASE + (l - 1) * XP_PER_LEVEL

func max_level() -> int:
	return MAX_LEVEL

func player_damage(level: int) -> float:
	return player_damage_for_level(level)

func enemy_damage(level: int) -> float:
	return enemy_damage_for_level(level)

func damage_curve() -> Array:
	var out: Array = []
	for l in range(1, MAX_LEVEL + 1):
		out.append(player_damage_for_level(l))
	return out

func enemy_damage_curve() -> Array:
	var out: Array = []
	for l in range(1, MAX_LEVEL + 1):
		out.append(enemy_damage_for_level(l))
	return out

func curve_rises() -> bool:
	var prev: float = 0.0
	for v in damage_curve():
		if float(v) <= prev:
			return false
		prev = float(v)
	return true

func tuned() -> bool:
	return curve_rises() and PLAYER_DAMAGE_PER_LEVEL > 0.0 and ENEMY_DAMAGE_PER_LEVEL > 0.0

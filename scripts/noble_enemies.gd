extends Node
## Three Noble Quarter enemies: Duelist, Poisoner and Herald.
## Each has an elite variant through the existing EliteEnemies modifiers.

const SLOW_ATTACK_WINDUP: float = 0.5
const DUELIST_PUNISH_MULTIPLIER: float = 1.8
const POISON_CLOUD_RADIUS: float = 4.0
const POISON_CLOUD_DURATION: float = 6.0
const POISON_CLOUD_DPS: float = 5.0
const HERALD_AURA_RADIUS: float = 6.0
const HERALD_BUFF_MULTIPLIER: float = 1.35
const ENEMIES: Dictionary = {
	"duelist": {"health": 70.0, "damage": 14.0, "speed": 4.2, "type_id": 11},
	"poisoner": {"health": 50.0, "damage": 8.0, "speed": 3.5, "type_id": 8},
	"herald": {"health": 65.0, "damage": 10.0, "speed": 3.0, "type_id": 13},
}
const ELITE_VARIANTS: Dictionary = {
	"duelist": "swift",
	"poisoner": "cursed",
	"herald": "armoured",
}

func enemy_count() -> int:
	return ENEMIES.size()

func enemies() -> Array:
	return ENEMIES.keys()

func has_enemy(id: String) -> bool:
	return ENEMIES.has(id)

func stats(id: String) -> Dictionary:
	if not ENEMIES.has(id):
		return {}
	return ENEMIES[id].duplicate()

func enemy_type_id(id: String) -> int:
	if not ENEMIES.has(id):
		return -1
	return int(ENEMIES[id].get("type_id", -1))

func elite_count() -> int:
	return ELITE_VARIANTS.size()

func has_elite(id: String) -> bool:
	return ELITE_VARIANTS.has(id)

func elite_modifier(id: String) -> String:
	if not ELITE_VARIANTS.has(id):
		return ""
	return str(ELITE_VARIANTS[id])

func elite_is_valid(id: String) -> bool:
	return EliteEnemies.modifiers().has(elite_modifier(id))

func elite_sign(id: String) -> String:
	return EliteEnemies.visible_sign(elite_modifier(id))

## Duelist parries slow attacks and punishes them.
func duelist_parries(attack_windup: float) -> bool:
	return attack_windup >= SLOW_ATTACK_WINDUP

func duelist_punish_damage(base_damage: float, parried: bool) -> float:
	if not parried:
		return base_damage
	return base_damage * DUELIST_PUNISH_MULTIPLIER

## Poisoner leaves a damage cloud.
func make_poison_cloud() -> Dictionary:
	return {
		"radius": POISON_CLOUD_RADIUS,
		"duration": POISON_CLOUD_DURATION,
		"timer": POISON_CLOUD_DURATION,
		"dps": POISON_CLOUD_DPS,
	}

func cloud_active(cloud: Dictionary) -> bool:
	return float(cloud.get("timer", 0.0)) > 0.0

func tick_poison_cloud(cloud: Dictionary, delta: float, in_range: bool) -> float:
	if not cloud_active(cloud):
		return 0.0
	var step: float = max(0.0, delta)
	var dmg: float = 0.0
	if in_range and step <= POISON_CLOUD_DURATION:
		dmg = float(cloud.get("dps", 0.0)) * step
	cloud["timer"] = max(0.0, float(cloud.get("timer", 0.0)) - step)
	return dmg

## Herald buffs nearby enemies.
func herald_in_aura(distance: float) -> bool:
	return distance <= HERALD_AURA_RADIUS

func herald_damage(base_damage: float, distance: float) -> float:
	if not herald_in_aura(distance):
		return base_damage
	return base_damage * HERALD_BUFF_MULTIPLIER

func herald_speed(base_speed: float, distance: float) -> float:
	if not herald_in_aura(distance):
		return base_speed
	return base_speed * HERALD_BUFF_MULTIPLIER

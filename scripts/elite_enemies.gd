extends Node
## Elite enemy modifiers.

const MODIFIERS: Dictionary = {
	"armoured": {"sign": "metal plates", "front_multiplier": 0.5, "speed_multiplier": 1.0, "drain": 0.0, "range": 0.0},
	"swift": {"sign": "dust trail", "front_multiplier": 1.0, "speed_multiplier": 1.6, "drain": 0.0, "range": 0.0},
	"cursed": {"sign": "purple mist", "front_multiplier": 1.0, "speed_multiplier": 1.0, "drain": 2.0, "range": 3.0},
}

func modifier_count() -> int:
	return MODIFIERS.size()

func modifiers() -> Array:
	return MODIFIERS.keys()

func visible_sign(name: String) -> String:
	if MODIFIERS.has(name):
		return str(MODIFIERS[name].get("sign", ""))
	return ""

func front_damage_multiplier(name: String) -> float:
	if MODIFIERS.has(name):
		return float(MODIFIERS[name].get("front_multiplier", 1.0))
	return 1.0

func speed_multiplier(name: String) -> float:
	if MODIFIERS.has(name):
		return float(MODIFIERS[name].get("speed_multiplier", 1.0))
	return 1.0

func health_drain(name: String) -> float:
	if MODIFIERS.has(name):
		return float(MODIFIERS[name].get("drain", 0.0))
	return 0.0

func apply_front_damage(name: String, damage: float) -> float:
	return damage * front_damage_multiplier(name)

func drain_range(name: String) -> float:
	if MODIFIERS.has(name):
		return float(MODIFIERS[name].get("range", 0.0))
	return 0.0

func drain_near(name: String, distance: float) -> float:
	if distance <= drain_range(name):
		return health_drain(name)
	return 0.0
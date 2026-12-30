extends Node
## Elite enemy modifiers.

const MODIFIERS: Dictionary = {
	"armoured": {"sign": "metal plates", "front_damage_mult": 0.5, "speed_mult": 1.0, "drain": 0.0},
	"swift": {"sign": "dust trail", "front_damage_mult": 1.0, "speed_mult": 1.6, "drain": 0.0},
	"cursed": {"sign": "purple mist", "front_damage_mult": 1.0, "speed_mult": 1.0, "drain": 2.0},
}

func modifiers() -> Array:
	return MODIFIERS.keys()

func modifier_count() -> int:
	return MODIFIERS.size()

func find(id: String) -> Dictionary:
	if MODIFIERS.has(id):
		return MODIFIERS[id]
	return {}

func visible_sign(id: String) -> String:
	return str(find(id).get("sign", ""))

func front_damage_multiplier(id: String) -> float:
	return float(find(id).get("front_damage_mult", 1.0))

func speed_multiplier(id: String) -> float:
	return float(find(id).get("speed_mult", 1.0))

func health_drain(id: String) -> float:
	return float(find(id).get("drain", 0.0))

func is_elite(id: String) -> bool:
	return MODIFIERS.has(id)

func apply_front_damage(id: String, damage: float) -> float:
	return damage * front_damage_multiplier(id)

func drain_near(id: String, distance: float) -> float:
	if distance <= 3.0:
		return health_drain(id)
	return 0.0
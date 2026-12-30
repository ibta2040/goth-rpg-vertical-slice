extends Node
## Turnkey boss in the warden office.

var health: float = 180.0
var max_health: float = 180.0
var phase: int = 1
var phase2_threshold: float = 0.5
var summon_count: int = 2
var summoned: Array = []
var door_locked: bool = false
var keys_dropped: bool = false

func reset() -> void:
	health = max_health
	phase = 1
	summoned.clear()
	door_locked = false
	keys_dropped = false

func take_damage(amount: float) -> void:
	health -= amount
	if health < 0.0:
		health = 0.0
	if phase == 1 and health <= max_health * phase2_threshold:
		phase = 2

func current_phase() -> int:
	return phase

func is_phase_two() -> bool:
	return phase == 2

func phase_count() -> int:
	return 2

func lock_door() -> bool:
	door_locked = true
	return door_locked

func is_door_locked() -> bool:
	return door_locked

func summon_trustees() -> Array:
	summoned.clear()
	for i in range(summon_count):
		summoned.append("prison_trustee_elite")
	return summoned.duplicate()

func summoned_trustees() -> Array:
	return summoned.duplicate()

func drop_keys() -> bool:
	keys_dropped = true
	return keys_dropped

func keys_are_dropped() -> bool:
	return keys_dropped

func on_defeat() -> Array:
	if not keys_dropped:
		drop_keys()
	return ["turnkey_keys", "warden_badge"]

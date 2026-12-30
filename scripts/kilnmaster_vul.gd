extends Node3D
## Kilnmaster Vul boss of the kiln.

var health: float = 300.0
var max_health: float = 300.0
var phase: int = 1
var phase2_threshold: float = 0.66
var phase3_threshold: float = 0.33
var hammer_sweep_damage: float = 25.0
var coal_burst_damage: float = 15.0
var burning_patch: bool = false
var burning_patch_name: String = "coal_patch"
var summoned: Array = []
var summon_count: int = 2
var door_locked: bool = false
var keys_dropped: bool = false
var unique_drop: String = "kilnmaster_vul_hammer"

func reset() -> void:
	health = max_health
	phase = 1
	burning_patch = false
	summoned.clear()
	door_locked = false
	keys_dropped = false

func take_damage(amount: float) -> void:
	health -= amount
	if health < 0.0:
		health = 0.0
	if phase == 1 and health <= max_health * phase2_threshold:
		phase = 2
	if phase == 2 and health <= max_health * phase3_threshold:
		phase = 3

func current_phase() -> int:
	return phase

func is_phase_two() -> bool:
	return phase == 2

func is_phase_three() -> bool:
	return phase == 3

func phase_count() -> int:
	return 3

func phase_name() -> String:
	match phase:
		1:
			return "hammer_sweep"
		2:
			return "coal_burst"
		3:
			return "ash_hounds"
	return ""

func hammer_sweep() -> float:
	return hammer_sweep_damage

func coal_burst() -> float:
	burning_patch = true
	return coal_burst_damage

func has_burning_patch() -> bool:
	return burning_patch

func burning_patch_name_value() -> String:
	return burning_patch_name

func clear_burning_patch() -> void:
	burning_patch = false

func summon_ash_hounds() -> Array:
	summoned.clear()
	for i in range(summon_count):
		summoned.append("ash_hound_elite")
	return summoned.duplicate()

func summoned_hounds() -> Array:
	return summoned.duplicate()

func summoned_count() -> int:
	return summoned.size()

func lock_door() -> bool:
	door_locked = true
	return door_locked

func is_door_locked() -> bool:
	return door_locked

func drop_unique() -> String:
	return unique_drop

func unique_drop_item() -> String:
	return unique_drop

func on_defeat() -> Array:
	if not keys_dropped:
		keys_dropped = true
	return [unique_drop, "kiln_key"]
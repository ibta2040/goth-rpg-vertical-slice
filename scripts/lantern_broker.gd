extends Node3D
## Lantern Broker boss of Lantern Row.

var health: float = 320.0
var max_health: float = 320.0
var phase: int = 1
var phase2_threshold: float = 0.66
var phase3_threshold: float = 0.33
var coin_toss_damage: float = 18.0
var smoke_blind_duration: float = 4.0
var hud_blinded: bool = false
var blind_timer: float = 0.0
var summoned: Array = []
var summon_count: int = 2
var door_locked: bool = false
var keys_dropped: bool = false
var unique_drop: String = "lantern_of_hidden_chests"

func reset() -> void:
	health = max_health
	phase = 1
	hud_blinded = false
	blind_timer = 0.0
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
			return "coin_toss"
		2:
			return "smoke"
		3:
			return "guards"
	return ""

func coin_toss() -> float:
	return coin_toss_damage

func coin_toss_volley() -> float:
	return coin_toss()

func smoke() -> bool:
	hud_blinded = true
	blind_timer = smoke_blind_duration
	return true

func smoke_blind() -> bool:
	return smoke()

func blinds_hud() -> bool:
	return hud_blinded

func is_blinded() -> bool:
	return hud_blinded

func blind_duration() -> float:
	return smoke_blind_duration

func blind_time() -> float:
	return smoke_blind_duration

func tick_blind(delta: float) -> void:
	if not hud_blinded:
		return
	blind_timer = max(0.0, blind_timer - delta)
	if blind_timer <= 0.0:
		hud_blinded = false

func buy_guards() -> Array:
	summoned.clear()
	for i in range(summon_count):
		summoned.append("row_enforcer")
	return summoned.duplicate()

func summon_guards() -> Array:
	return buy_guards()

func summoned_guards() -> Array:
	return summoned.duplicate()

func summoned_count() -> int:
	return summoned.size()

func guard_count() -> int:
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
	return [unique_drop, "lantern_key"]
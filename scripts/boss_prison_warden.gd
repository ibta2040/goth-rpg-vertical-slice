extends Node
## Prison Warden boss: phase 1 slow, phase 2 fast; telegraphs; trophy + reward.

var boss_type: int = 20
var health: float = 300.0
var phase: int = 1
var phase2_threshold: float = 0.5
var telegraph_time: float = 1.0
var reward: String = "warden_key"
var trophy: String = "warden_trophy"

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 300.0 * phase2_threshold and phase == 1:
		phase = 2

func is_phase2() -> bool:
	return phase == 2

func telegraphed_attack_can_hit(dodging: bool) -> bool:
	return not dodging

func on_defeat() -> Array:
	return [trophy, reward]

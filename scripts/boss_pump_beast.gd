extends Node
## Pump Beast boss: phase 1 water jets, phase 2 slam; telegraphs; trophy + reward.

var boss_type: int = 21
var health: float = 250.0
var phase: int = 1
var phase2_threshold: float = 0.4
var telegraph_time: float = 0.8
var reward: String = "pump_core"
var trophy: String = "pump_beast_trophy"

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 250.0 * phase2_threshold and phase == 1:
		phase = 2

func is_phase2() -> bool:
	return phase == 2

func telegraphed_attack_can_hit(dodging: bool) -> bool:
	return not dodging

func on_defeat() -> Array:
	return [trophy, reward]

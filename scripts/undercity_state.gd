extends Node
## Undercity wet status and speed scaling.

var wet_status: float = 0.0
var _last_gain: float = 0.0

func _process(delta: float) -> void:
	var in_sewers: bool = false
	for p in get_tree().get_nodes_in_group("player"):
		if p is Node3D and p.global_position.y < -30.0:
			in_sewers = true
	if in_sewers:
		var gain := 0.02 * GameManager.difficulty_multiplier(false)
		wet_status = clamp(wet_status + gain * delta, 0.0, 1.0)
		_last_gain = gain
	else:
		wet_status = max(0.0, wet_status - 0.05 * delta)

func speed_multiplier() -> float:
	return 1.0 - wet_status * 0.35

func reset() -> void:
	wet_status = 0.0
	_last_gain = 0.0

func last_gain() -> float:
	return _last_gain

extends Node
## Scales player speed by wet status in the sewers without editing player.gd.

func _process(_delta: float) -> void:
	for p in get_tree().get_nodes_in_group("player"):
		if not (p is Node3D):
			continue
		if not ("walk_speed" in p):
			continue
		var iid := p.get_instance_id()
		var key := "_wet_base_" + str(iid)
		if not has_meta(key):
			set_meta(key, {
				"walk": p.walk_speed,
				"run": p.run_speed,
				"sprint": p.sprint_speed,
			})
		var base: Dictionary = get_meta(key)
		var in_sewers: bool = p.global_position.y < -30.0
		var mult := 1.0
		if in_sewers:
			mult = UndercityState.speed_multiplier()
		p.walk_speed = float(base["walk"]) * mult
		p.run_speed = float(base["run"]) * mult
		p.sprint_speed = float(base["sprint"]) * mult

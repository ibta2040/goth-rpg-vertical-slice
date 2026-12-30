extends Node
## Hit flash, freeze and damage numbers for undercity combat.

const MAX_LABELS := 12
var _labels: Array = []
var _freeze: float = 0.0

func _process(delta: float) -> void:
	if _freeze > 0.0:
		_freeze -= delta
		Engine.time_scale = 0.1
	else:
		Engine.time_scale = 1.0
	_labels = _labels.filter(func(l): return is_instance_valid(l))

func flash(node: Node) -> void:
	if node and node.has_method("set_modulate"):
		node.modulate = Color(2, 2, 2)
		var tw = node.create_tween()
		tw.tween_property(node, "modulate", Color(1, 1, 1), 0.15)

func freeze(seconds: float) -> void:
	_freeze = max(_freeze, seconds)

func spawn_damage_number(pos: Vector3, amount: float) -> void:
	if _labels.size() >= MAX_LABELS:
		var old = _labels.pop_front()
		if is_instance_valid(old):
			old.queue_free()
	var lbl := Label3D.new()
	lbl.text = str(int(amount))
	lbl.position = pos + Vector3(0, 1.5, 0)
	get_tree().root.add_child(lbl)
	_labels.append(lbl)
	var tw = lbl.create_tween()
	tw.tween_property(lbl, "position", lbl.position + Vector3(0, 1, 0), 0.6)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.6)
	tw.finished.connect(func(): lbl.queue_free())

extends Node
## City <-> undercity fast travel on interact.

var _layer: CanvasLayer = null
var _rect: ColorRect = null
var _label: Label = null
var _cooldown: float = 0.0

func _process(delta: float) -> void:
	_cooldown = max(0.0, _cooldown - delta)
	if _cooldown > 0.0:
		return
	for p in get_tree().get_nodes_in_group("player"):
		if not (p is Node3D):
			continue
		if not Input.is_action_just_pressed("interact"):
			continue
		if enemies_near(p.global_position, 6.0):
			_show("Enemies nearby")
			continue
		var door = UndercityWorld.door_node
		var ladder = UndercityWorld.ladder_node
		if door and p.global_position.distance_to(door.global_position) <= 3.0:
			_travel(p, true)
		elif ladder and p.global_position.distance_to(ladder.global_position) <= 3.0:
			_travel(p, false)

func enemies_near(point: Vector3, radius: float) -> bool:
	for group_name in ["enemy", "enemies"]:
		for e in get_tree().get_nodes_in_group(group_name):
			if not is_instance_valid(e) or not (e is Node3D):
				continue
			var dead := false
			var dead_val = e.get("is_dead")
			if dead_val != null:
				dead = bool(dead_val)
			if dead:
				continue
			if e.global_position.distance_to(point) <= radius:
				return true
	return false

func _enemy_near(p: Node3D) -> bool:
	return enemies_near(p.global_position, 6.0)

func _ui() -> void:
	if _layer:
		return
	_layer = CanvasLayer.new()
	get_tree().root.add_child(_layer)
	_rect = ColorRect.new()
	_rect.color = Color(0, 0, 0, 0)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_rect)
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_label)

func _travel(p: Node3D, to_undercity: bool) -> void:
	_ui()
	_cooldown = 1.0
	_rect.color = Color(0, 0, 0, 1)
	_label.text = "Undercity" if to_undercity else "City"
	_label.modulate.a = 1.0
	if to_undercity:
		UndercityWorld.teleport_player_to_undercity(p)
	else:
		UndercityWorld.teleport_player_to_city(p)
	var tw = create_tween()
	tw.tween_property(_rect, "color:a", 0.0, 0.4)
	tw.tween_property(_label, "modulate:a", 0.0, 0.4)

func _show(text: String) -> void:
	_ui()
	_label.text = text
	_label.modulate.a = 1.0
	var tw = create_tween()
	tw.tween_property(_label, "modulate:a", 0.0, 0.8)
